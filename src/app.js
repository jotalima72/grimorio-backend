import {passwordResetService} from './password-reset.js';
import {powerSelectionService} from './power-selections.js';
import {featureChoiceService} from './feature-choices.js';
import {sheetService} from './character-sheet.js';
import {featService,featScore} from './feats.js';
import { subclassService } from './subclasses.js';
import { readSessionCookie, sessionCookie } from "./session-cookie.js";
import { createServer } from "node:http";
import { randomUUID,randomInt } from "node:crypto";
import {
  hashPassword,
  verifyPassword,
  createSession,
  tokenHash,
} from "./auth.js";
import { adaptDatabase } from "./db-adapter.js";
import {
  HttpError,
  fail,
  normalize,
  object,
  string,
  integer,
  queryInteger,
  ids,
  email,
  password,
} from "./validation.js";

const summarySelect = `SELECT s.id,s.name,s.level,s.can_upcast AS canUpcast,s.duration_text AS duration,s.school_id AS schoolId,sc.name AS school,
 s.source_id AS sourceId,src.name AS source,src.kind AS sourceKind,
 src.owner_user_id AS ownerUserId FROM spells s
 JOIN schools sc ON sc.id=s.school_id JOIN sources src ON src.id=s.source_id`;
const detailSelect = summarySelect.replace(
  " FROM spells s",
  `,
 s.components_text AS components,s.casting_time_text AS castingTime,
 s.range_text AS range,s.description_text AS description,
 s.image_path AS imagePath,s.source_page AS sourcePage,
 s.created_at AS createdAt,s.updated_at AS updatedAt FROM spells s`,
);
const spellFields = [
  "name",
  "level",
  "schoolId",
  "components",
  "castingTime",
  "range",
  "duration",
  "description",
  "imagePath",
  "canUpcast",
];
const columns = {
  name: "name",
  level: "level",
  schoolId: "school_id",
  components: "components_text",
  castingTime: "casting_time_text",
  range: "range_text",
  duration: "duration_text",
  description: "description_text",
  imagePath: "image_path",
  canUpcast: "can_upcast",
};

export function createApp({
  db,
  corsOrigins = ["http://localhost:5173", "http://127.0.0.1:5173"],
  sessionTtlHours = 168,
  authLimit = 30,
  passwordReset = null,
  passwordResetLimit = 10,
  logger = console,
  rollD4=()=>randomInt(1,5),
  cookieSecure = process.env.NODE_ENV === "production",
}) {
  if (!Number.isFinite(sessionTtlHours) || sessionTtlHours <= 0)
    throw new Error("SESSION_TTL_HOURS inválido.");
  db = adaptDatabase(db);
  const transaction = (_db, fn) => db.transaction(fn);
  const resetPasswords=passwordResetService({db,get:(sql,...args)=>db.get(sql,...args),run:(sql,...args)=>db.run(sql,...args),fail,logger,config:passwordReset});
  const routes = [],
    buckets = new Map();
  const get = (sql, ...args) => db.get(sql, ...args);
  const all = (sql, ...args) => db.all(sql, ...args);
  const run = (sql, ...args) => db.run(sql, ...args);
  const route = (method, path, handler, isPublic = false) => {
    const keys = [];
    const pattern = new RegExp(
      "^" +
        path.replace(/:([a-zA-Z]+)/g, (_, k) => {
          keys.push(k);
          return "(\\d+)";
        }) +
        "/?$",
    );
    routes.push({ method, path, pattern, keys, handler, isPublic });
  };
  const featureData=featureChoiceService({get,all,run,fail,integer,object});
  const powerData=powerSelectionService({get,all,run,fail,object,integer,featureData});
  const sheetData=sheetService({get,all,run,fail,object,integer,normalize,powerData});
  route('PATCH','/api/characters/:id/combat',async({params,user,body})=>{await character(params.id,user.id);return transaction(db,async()=>{await lockCasting(params.id);return {data:await sheetData.updateCombat(await character(params.id,user.id),body)};});});
  route('GET','/api/characters/:id/species',async({params,user})=>({data:await sheetData.speciesFeatures(await character(params.id,user.id))}));
  route('GET','/api/species',async()=>({data:await sheetData.speciesList()}));
  route('GET','/api/characters/:id/sheet',async({params,user})=>({data:await sheetData.read(await character(params.id,user.id))}));
  route('PUT','/api/characters/:id/sheet',async({params,user,body})=>{
    await character(params.id,user.id);
    return transaction(db,async()=>{await lockCasting(params.id);const c=await character(params.id,user.id);const {featureChoices=[],powerSelections=[],characterOptions,...sheetBody}=body;
      if(characterOptions!==undefined){object(characterOptions,['subclassId','subclassVariant']);const sub=await subclassData.validate(characterOptions,c,user.id);if(sub.id!==c.subclassId||sub.variant!==c.subclassVariant){await run('UPDATE characters SET subclass_id=?,subclass_variant=? WHERE id=?',sub.id,sub.variant,c.id);await run('DELETE FROM character_subclass_prepared WHERE character_id=?',c.id);await run('UPDATE character_casting SET last_use=NULL WHERE character_id=?',c.id);c.subclassId=sub.id;c.subclassVariant=sub.variant;}}
      if(!Array.isArray(powerSelections)||powerSelections.length>150)fail(400,'VALIDATION_ERROR','Lista de escolhas inválida.');
      if(!Array.isArray(featureChoices)||featureChoices.length>20)fail(400,'VALIDATION_ERROR','Lista de escolhas de características inválida.');
      const keys=new Set();for(const entry of featureChoices){object(entry,['featureId','kind','revision','optionIds','spellIds']);integer(entry.featureId,'featureId');const key=entry.kind+':'+entry.featureId;if(keys.has(key))fail(400,'VALIDATION_ERROR','Uma característica não pode ser enviada duas vezes.');keys.add(key);}
      await sheetData.save(c,sheetBody);for(const {featureId,...choice} of featureChoices)await featureData.save(c,featureId,choice);await powerData.saveMany(c,powerSelections);
      return {data:await sheetData.read(await character(params.id,user.id))};});
  });
  const visible = (owner, userId) => owner === null || owner === userId;
  async function source(id, userId, own = false) {
    const s = await get(
      "SELECT id,name,kind,owner_user_id AS ownerUserId,reference FROM sources WHERE id=?",
      id,
    );
    if (!s || !visible(s.ownerUserId, userId))
      fail(404, "NOT_FOUND", "Origem não encontrada.");
    if (own && s.ownerUserId !== userId)
      fail(403, "FORBIDDEN", "Use uma origem sua.");
    return s;
  }
  function characterMagic(c,entries=[]) {
    const proficiencyBonus = 2 + Math.floor((c.level - 1) / 4);
    const featBonuses=featData.bonuses(entries);
    const effectiveSpellcastingScore=featScore(c.spellcastingScore,c.spellcastingAbility,featBonuses,c.level);
    const spellcastingModifier=effectiveSpellcastingScore===null?null:Math.floor((effectiveSpellcastingScore-10)/2);
    return {
      ...c,
      hasFeats:!!c.hasFeats,featBonuses,effectiveSpellcastingScore,featAbilityBonus:effectiveSpellcastingScore===null?0:effectiveSpellcastingScore-c.spellcastingScore,
      spellRecall:entries.some(r=>r.rules.spellRecall&&c.level>=Math.max(r.minLevel,r.acquiredLevel)),
      concentrationAdvantage:entries.some(r=>r.rules.concentrationAdvantage&&c.level>=Math.max(r.minLevel,r.acquiredLevel)),
      proficiencyBonus,
      spellcastingModifier,
      spellSaveDc:
        spellcastingModifier === null
          ? null
          : 8 + proficiencyBonus + spellcastingModifier,
      spellAttackBonus:
        spellcastingModifier === null
          ? null
          : proficiencyBonus + spellcastingModifier,
    };
  }
  function magicInput(
    body,
    current = { spellcastingAbility: null, spellcastingScore: null },
  ) {
    const ability =
      body.spellcastingAbility === undefined
        ? current.spellcastingAbility
        : body.spellcastingAbility;
    const score =
      body.spellcastingScore === undefined
        ? current.spellcastingScore
        : body.spellcastingScore;
    if (ability === null && score === null) return { ability, score };
    if (!["str", "dex", "con", "int", "wis", "cha"].includes(ability))
      fail(
        400,
        "VALIDATION_ERROR",
        "Escolha um atributo de conjuração válido e informe seu valor.",
      );
    return { ability, score: integer(score, "spellcastingScore", 1, 30) };
  }

  const subclassData=subclassService({get,all,fail,featureData,powerData});
  const featData=featService({get,all,run,fail,integer,object,featureData});
  async function decorateCharacters(data){
    const rows=await featData.rows(data.filter(c=>c.hasFeats).map(c=>c.id));
    return data.map(c=>characterMagic(c,rows.filter(r=>r.characterId===c.id)));
  }
  async function preparedFor(c){
    const base=await all(detailSelect.replace(" FROM spells s",", p.prepared_at AS preparedAt FROM spells s")+` JOIN class_spells cs ON cs.spell_id=s.id JOIN prepared_spells p ON p.class_spell_id=cs.id WHERE p.character_id=?`,c.id);
    const grants=await subclassData.spells(c);
    const selected=grants.filter(g=>g.alwaysPrepared||g.selected);
    const map=new Map(base.map(s=>[s.id,{...s,canUpcast:!!s.canUpcast}]));
    if(selected.length){
      const extra=await all(detailSelect+` WHERE s.id IN (${selected.map(()=>'?').join(',')})`,...selected.map(g=>g.spellId));
      for(const sp of extra){const grant=selected.find(g=>g.spellId===sp.id);map.set(sp.id,{...sp,canUpcast:!!sp.canUpcast,alwaysPrepared:!!grant.alwaysPrepared,subclassGrant:!grant.featureGrant,featureGrant:!!grant.featureGrant,grantNote:grant.note});}
    }
    const feats=await featData.grants(c);
    const missing=[...new Set(feats.filter(g=>!map.has(g.spellId)).map(g=>g.spellId))];
    if(missing.length){for(const sp of await all(detailSelect+` WHERE s.id IN (${missing.map(()=>'?').join(',')})`,...missing))map.set(sp.id,{...sp,canUpcast:!!sp.canUpcast});}
    for(const sp of map.values()){
      const grants=feats.filter(g=>g.spellId===sp.id);
      if(grants.length){sp.featGrants=grants;sp.featGrant=true;sp.alwaysPrepared=true;sp.grantNote=[sp.grantNote,...grants.map(g=>`${g.name}: atributo de conjuração ${g.castingAbility}. Consulte as condições no talento.`)].filter(Boolean).join(' ');}
      if(/ritual/i.test(sp.castingTime||'')){const pools=[...new Map(feats.filter(g=>g.sharedFree).map(g=>[g.characterFeatId,g])).values()];const extras=pools.filter(g=>!grants.some(r=>r.characterFeatId===g.characterFeatId)).map(g=>({...g,spellId:sp.id}));if(extras.length)sp.featGrants=[...grants,...extras];}
    }
    return [...map.values()].sort((a,b)=>a.level-b.level||a.name.localeCompare(b.name,'pt-BR'));
  }
  async function character(id, userId) {
    const c = await get(
      `SELECT c.id,c.name,c.level,EXISTS(SELECT 1 FROM character_feature_choices fc WHERE fc.character_id=c.id) AS hasFeatureChoices,EXISTS(SELECT 1 FROM character_power_selections ps WHERE ps.character_id=c.id) AS hasPowerSelections,EXISTS(SELECT 1 FROM character_feats cf WHERE cf.character_id=c.id) AS hasFeats,c.subclass_id AS subclassId,c.subclass_variant AS subclassVariant,(SELECT sub.name FROM subclasses sub WHERE sub.id=c.subclass_id) AS subclassName,c.spellcasting_ability AS spellcastingAbility,c.spellcasting_score AS spellcastingScore,c.class_id AS classId,cl.name AS class,
     c.user_id AS userId,c.created_at AS createdAt FROM characters c
     JOIN classes cl ON cl.id=c.class_id WHERE c.id=? AND c.user_id=?`,
      id,
      userId,
    );
    if (!c) fail(404, "NOT_FOUND", "Personagem não encontrado.");
    return characterMagic(c,c.hasFeats?await featData.rows([c.id]):[]);
  }
  async function classRecord(id, userId) {
    const c = await get(
      "SELECT id,name,source_id AS sourceId FROM classes WHERE id=?",
      id,
    );
    if (!c) fail(404, "NOT_FOUND", "Classe não encontrada.");
    await source(c.sourceId, userId);
    return c;
  }
  async function spell(id, userId) {
    const s = await get(detailSelect + " WHERE s.id=?", id);
    if (!s || !visible(s.ownerUserId, userId))
      fail(404, "NOT_FOUND", "Magia não encontrada.");
    s.classes = await all(
      `SELECT cl.id,cl.name,cl.source_id AS sourceId FROM class_spells cs
     JOIN classes cl ON cl.id=cs.class_id JOIN sources ls ON ls.id=cs.source_id
     JOIN sources cls ON cls.id=cl.source_id WHERE cs.spell_id=?
     AND (ls.owner_user_id IS NULL OR ls.owner_user_id=?)
     AND (cls.owner_user_id IS NULL OR cls.owner_user_id=?) GROUP BY cl.id,cl.name,cl.source_id,cl.search_name ORDER BY cl.search_name,cl.id`,
      id,
      userId,
      userId,
    );
    s.canUpcast = !!s.canUpcast;
    return s;
  }
  async function homebrewSource(userId) {
    const existing = await get(
      "SELECT id FROM sources WHERE kind='homebrew' AND owner_user_id=? ORDER BY id LIMIT 1",
      userId,
    );
    return (
      existing?.id ??
      Number(
        (
          await run(
            "INSERT INTO sources(name,kind,owner_user_id) VALUES('Meus homebrews','homebrew',?)",
            userId,
          )
        ).lastInsertRowid,
      )
    );
  }
  async function resolveLink(c, spellId, userId) {
    return await get(
      `SELECT cs.id FROM class_spells cs JOIN sources ls ON ls.id=cs.source_id
     JOIN spells s ON s.id=cs.spell_id JOIN sources ss ON ss.id=s.source_id
     JOIN classes cl ON cl.id=cs.class_id JOIN sources cls ON cls.id=cl.source_id
     WHERE cs.class_id=? AND cs.spell_id=?
     AND (ls.owner_user_id IS NULL OR ls.owner_user_id=?)
     AND (ss.owner_user_id IS NULL OR ss.owner_user_id=?)
     AND (cls.owner_user_id IS NULL OR cls.owner_user_id=?)
     ORDER BY (ls.owner_user_id IS NOT NULL),cs.id LIMIT 1`,
      c.classId,
      spellId,
      userId,
      userId,
      userId,
    );
  }
  async function validateSpell(body, partial = false) {
    const result = {};
    for (const field of spellFields) {
      if (partial && body[field] === undefined) continue;
      if (field === "canUpcast") {
        const value = body[field] === undefined ? false : body[field];
        if (typeof value !== "boolean")
          fail(400, "VALIDATION_ERROR", "canUpcast deve ser booleano.");
        result[field] = value ? 1 : 0;
      } else if (field === "imagePath") {
        const v = body[field] ?? null;
        if (
          v !== null &&
          (typeof v !== "string" ||
            v.length > 2000 ||
            !/^(\/images\/[a-zA-Z0-9_./-]+|https:\/\/[^\s]+)$/.test(v) ||
            v.includes(".."))
        )
          fail(
            400,
            "VALIDATION_ERROR",
            "imagePath deve ser uma URL https ou caminho /images/.",
          );
        result[field] = v;
      } else if (field === "level")
        result[field] = integer(body[field], field, 0, 9);
      else if (field === "schoolId") {
        result[field] = integer(body[field], field);
        if (!(await get("SELECT id FROM schools WHERE id=?", result[field])))
          fail(400, "VALIDATION_ERROR", "Escola inválida.");
      } else
        result[field] = string(
          body[field],
          field,
          field === "description" ? 120000 : field === "name" ? 200 : 8000,
          false,
        );
    }
    if (!Object.keys(result).length)
      fail(400, "VALIDATION_ERROR", "Informe ao menos um campo para editar.");
    return result;
  }
  const userView = (u) => ({ id: u.id, name: u.name, email: u.email });
  route(
    "GET",
    "/api/health",
    async () => ({ data: { status: "ok", database: await db.version() } }),
    true,
  );
  route(
    "POST",
    "/api/auth/register",
    async ({ body }) => {
      object(body, ["name", "email", "password"]);
      const name = string(body.name, "name"),
        address = email(body.email),
        pass = password(body.password);
      const hash = await hashPassword(pass);
      return await transaction(db, async () => {
        if (await get("SELECT id FROM users WHERE email=?", address))
          fail(409, "EMAIL_IN_USE", "Email já cadastrado.");
        const id = Number(
          (
            await run(
              "INSERT INTO users(name,email,password_hash) VALUES(?,?,?)",
              name,
              address,
              hash,
            )
          ).lastInsertRowid,
        );
        const session = await createSession(db, id, sessionTtlHours);
        return {
          status: 201,
          data: { user: { id, name, email: address }, ...session },
        };
      });
    },
    true,
  );
  route('POST','/api/auth/password-reset/request',async({body})=>{object(body,['email']);return {status:202,data:await resetPasswords.request(email(body.email))};},true);
  route('POST','/api/auth/password-reset/confirm',async({body})=>{object(body,['token','password','passwordConfirmation']);const pass=password(body.password);if(body.passwordConfirmation!==pass)fail(400,'VALIDATION_ERROR','As senhas não coincidem.');return {data:await resetPasswords.confirm(body.token,pass)};},true);
  // Um hash válido também é verificado quando a conta não existe.
  let dummyHash;
  route(
    "POST",
    "/api/auth/login",
    async ({ body }) => {
      object(body, ["email", "password"]);
      const address = email(body.email),
        pass = string(body.password, "password", 256, false);
      const u = await get("SELECT * FROM users WHERE email=?", address);
      dummyHash ??= hashPassword("senha-ficticia-para-tempo-de-verificacao");
      const valid = await verifyPassword(
        pass,
        u?.password_hash ?? (await dummyHash),
      );
      if (!u || !valid)
        fail(401, "INVALID_CREDENTIALS", "Email ou senha inválidos.");
      return transaction(db,async()=>{const current=await run('UPDATE users SET password_hash=password_hash WHERE id=? AND password_hash=?',u.id,u.password_hash);if(!current.changes)fail(401,'INVALID_CREDENTIALS','Email ou senha inválidos.');return {data:{user:userView(u),...(await createSession(db,u.id,sessionTtlHours))}};});
    },
    true,
  );
  route("GET", "/api/auth/me", async ({ user }) => ({
    data: userView(user),
    meta: { expiresAt: new Date(user.sessionExpiresAt).toISOString() },
  }));
  route("POST", "/api/auth/logout", async ({ session }) => {
    await run("DELETE FROM sessions WHERE token_hash=?", session);
    return { status: 204 };
  });
  route("GET", "/api/schools", async () => ({
    data: await all("SELECT id,name FROM schools ORDER BY name"),
  }));
  route("GET", "/api/sources", async ({ user }) => ({
    data: await all(
      "SELECT id,name,kind,owner_user_id AS ownerUserId,reference FROM sources WHERE owner_user_id IS NULL OR owner_user_id=? ORDER BY name,id",
      user.id,
    ),
  }));
  route("POST", "/api/sources", async ({ body, user }) => {
    object(body, ["name", "kind", "reference"]);
    const name = string(body.name, "name");
    if (!["homebrew", "compendium"].includes(body.kind))
      fail(400, "VALIDATION_ERROR", "kind deve ser homebrew ou compendium.");
    const reference =
      body.reference == null ? null : string(body.reference, "reference", 2000);
    const id = Number(
      (
        await run(
          "INSERT INTO sources(name,kind,owner_user_id,reference) VALUES(?,?,?,?)",
          name,
          body.kind,
          user.id,
          reference,
        )
      ).lastInsertRowid,
    );
    return { status: 201, data: await source(id, user.id) };
  });
  route("GET", "/api/classes", async ({ user }) => ({
    data: await all(
      `SELECT cl.id,cl.name,cl.source_id AS sourceId,src.name AS source,src.kind AS sourceKind
   FROM classes cl JOIN sources src ON src.id=cl.source_id
   WHERE src.owner_user_id IS NULL OR src.owner_user_id=? ORDER BY cl.search_name,cl.id`,
      user.id,
    ),
  }));
  route("POST", "/api/classes", async ({ body, user }) => {
    object(body, ["name", "sourceId"]);
    const name = string(body.name, "name");
    return await transaction(db, async () => {
      const sourceId =
        body.sourceId === undefined
          ? await homebrewSource(user.id)
          : integer(body.sourceId, "sourceId");
      await source(sourceId, user.id, true);
      const id = Number(
        (
          await run(
            "INSERT INTO classes(name,search_name,source_id) VALUES(?,?,?)",
            name,
            normalize(name),
            sourceId,
          )
        ).lastInsertRowid,
      );
      return { status: 201, data: await classRecord(id, user.id) };
    });
  });
  route("POST", "/api/classes/:id/spells", async ({ params, body, user }) => {
    object(body, ["spellId", "sourceId"]);
    await classRecord(params.id, user.id);
    const spellId = integer(body.spellId, "spellId");
    await spell(spellId, user.id);
    return await transaction(db, async () => {
      const sourceId =
        body.sourceId === undefined
          ? await homebrewSource(user.id)
          : integer(body.sourceId, "sourceId");
      await source(sourceId, user.id, true);
      const existing = await get(
        "SELECT id FROM class_spells WHERE class_id=? AND spell_id=? AND source_id=?",
        params.id,
        spellId,
        sourceId,
      );
      const id =
        existing?.id ??
        Number(
          (
            await run(
              "INSERT INTO class_spells(class_id,spell_id,source_id) VALUES(?,?,?)",
              params.id,
              spellId,
              sourceId,
            )
          ).lastInsertRowid,
        );
      return {
        status: existing ? 200 : 201,
        data: { id, classId: params.id, spellId, sourceId },
      };
    });
  });
  route(
    "POST",
    "/api/classes/:id/spells/batch",
    async ({ params, body, user }) => {
      object(body, ["spellIds"]);
      const spellIds = ids(body.spellIds, "spellIds", 500);
      if (!spellIds.length)
        fail(400, "VALIDATION_ERROR", "Selecione pelo menos uma magia.");
      await classRecord(params.id, user.id);
      return await transaction(db, async () => {
        const marks = spellIds.map(() => "?").join(",");
        const available = await all(
          `SELECT s.id FROM spells s JOIN sources src ON src.id=s.source_id
       WHERE s.id IN (${marks}) AND (src.owner_user_id IS NULL OR src.owner_user_id=?)`,
          ...spellIds,
          user.id,
        );
        if (available.length !== spellIds.length)
          fail(
            404,
            "NOT_FOUND",
            "Uma ou mais magias não estão disponíveis. Nenhum vínculo foi adicionado.",
          );
        const sourceId = await homebrewSource(user.id);
        const result = await run(
          `INSERT INTO class_spells(class_id,spell_id,source_id)
       SELECT ?,s.id,? FROM spells s WHERE s.id IN (${marks})
       AND NOT EXISTS(SELECT 1 FROM class_spells cs JOIN sources ls ON ls.id=cs.source_id
         WHERE cs.class_id=? AND cs.spell_id=s.id AND (ls.owner_user_id IS NULL OR ls.owner_user_id=?))
       ON CONFLICT(class_id,spell_id,source_id) DO NOTHING`,
          params.id,
          sourceId,
          ...spellIds,
          params.id,
          user.id,
        );
        return {
          data: {
            classId: params.id,
            sourceId,
            added: result.changes,
            skipped: spellIds.length - result.changes,
          },
        };
      });
    },
  );
  route('GET','/api/classes/:id/features',async({params,user})=>{await classRecord(params.id,user.id);return {data:await subclassData.classFeatures(params.id,user.id)};});
  route('GET','/api/classes/:id/subclasses',async({params,user})=>{
    await classRecord(params.id,user.id);
    const data=await all(`SELECT sub.id,sub.class_id AS classId,sub.name,sub.description,sub.source_page AS sourcePage,sub.min_level AS minLevel,sub.variants_json AS variantsJson,src.name AS source FROM subclasses sub JOIN sources src ON src.id=sub.source_id WHERE sub.class_id=? AND (src.owner_user_id IS NULL OR src.owner_user_id=?) ORDER BY sub.name`,params.id,user.id);
    return {data:data.map(({variantsJson,...s})=>({...s,variants:JSON.parse(variantsJson)}))};
  });
  route('GET','/api/subclasses/:id',async({params,user})=>{
    const sub=await subclassData.record(params.id,user.id);
    return {data:await subclassData.detail({id:0,classId:sub.classId,subclassId:sub.id,level:20,userId:user.id})};
  });
  route('PUT','/api/characters/:id/features/:featureId/choices',async({params,user,body})=>{await character(params.id,user.id);return transaction(db,async()=>{await lockCasting(params.id);return {data:await featureData.save(await character(params.id,user.id),params.featureId,body)};});});
  route('GET','/api/characters/:id/choices',async({params,user,query})=>{
    const c=await character(params.id,user.id),preview={};
    if(query.has('subclassId')){const id=queryInteger(query.get('subclassId'),'subclassId',0);const sub=await subclassData.validate({subclassId:id||null,subclassVariant:query.get('subclassVariant')||null},c,user.id);c.subclassId=sub.id;c.subclassVariant=sub.variant;}
    if(query.has('speciesId')){preview.speciesId=queryInteger(query.get('speciesId'),'speciesId',0)||null;if(preview.speciesId){const species=(await sheetData.speciesList()).find(s=>s.id===preview.speciesId);if(!species)fail(400,'VALIDATION_ERROR','Espécie inválida.');preview.variant=query.get('variant')||'';if(species.rules.variants.length&&!species.rules.variants.includes(preview.variant))preview.variant='';}}
    return {data:await powerData.manifest(c,preview)};
  });
  route('GET','/api/characters/:id/subclass',async({params,user})=>({data:await subclassData.detail(await character(params.id,user.id))}));
  route("GET", "/api/characters", async ({ user }) => ({
    data: await decorateCharacters(
      await all(
        `SELECT c.id,c.name,c.level,EXISTS(SELECT 1 FROM character_feature_choices fc WHERE fc.character_id=c.id) AS hasFeatureChoices,EXISTS(SELECT 1 FROM character_power_selections ps WHERE ps.character_id=c.id) AS hasPowerSelections,EXISTS(SELECT 1 FROM character_feats cf WHERE cf.character_id=c.id) AS hasFeats,c.subclass_id AS subclassId,c.subclass_variant AS subclassVariant,(SELECT sub.name FROM subclasses sub WHERE sub.id=c.subclass_id) AS subclassName,c.spellcasting_ability AS spellcastingAbility,c.spellcasting_score AS spellcastingScore,c.class_id AS classId,cl.name AS class,c.created_at AS createdAt,
   (SELECT COUNT(*) FROM (
      SELECT cs.spell_id FROM prepared_spells p JOIN class_spells cs ON cs.id=p.class_spell_id WHERE p.character_id=c.id
      UNION SELECT ss.spell_id FROM subclass_spells ss WHERE ss.subclass_id=c.subclass_id AND ss.min_level<=c.level AND (ss.variant='' OR ss.variant=c.subclass_variant)
      AND (ss.always_prepared=1 OR EXISTS(SELECT 1 FROM character_subclass_prepared cp WHERE cp.character_id=c.id AND cp.subclass_spell_id=ss.id))
      UNION SELECT fs.spell_id FROM character_feat_spells fs JOIN character_feats cf ON cf.id=fs.character_feat_id JOIN feats f ON f.id=cf.feat_id WHERE cf.character_id=c.id AND cf.acquired_level<=c.level AND f.min_level<=c.level
    ) available) AS preparedCount
   FROM characters c JOIN classes cl ON cl.id=c.class_id WHERE c.user_id=? ORDER BY c.id`,
        user.id,
      )
    ),
  }));
  route("POST", "/api/characters", async ({ body, user }) => {
    object(body, [
      "name",
      "classId",
      "level",
      "spellcastingAbility",
      "spellcastingScore",
      "subclassId", "subclassVariant",
    ]);
    const name = string(body.name, "name"),
      classId = integer(body.classId, "classId"),
      level =
        body.level === undefined ? 1 : integer(body.level, "level", 1, 20);
    const magic = magicInput(body);
    await classRecord(classId, user.id);
    const sub=await subclassData.validate(body,{classId,level},user.id);
    const id = Number(
      (
        await run(
          "INSERT INTO characters(name,user_id,class_id,level,spellcasting_ability,spellcasting_score,subclass_id,subclass_variant) VALUES(?,?,?,?,?,?,?,?)",
          name,
          user.id,
          classId,
          level,
          magic.ability,
          magic.score,
          sub.id,sub.variant,
        )
      ).lastInsertRowid,
    );
    return { status: 201, data: await character(id, user.id) };
  });
  route("GET", "/api/characters/:id", async ({ params, user }) => ({
    data: await character(params.id, user.id),
  }));
  route("PATCH", "/api/characters/:id", async ({ params, body, user }) => {
    object(body, [
      "name",
      "classId",
      "level",
      "clearPrepared",
      "spellcastingAbility",
      "spellcastingScore",
      "subclassId", "subclassVariant",
    ]);
    const c = await character(params.id, user.id);
    const magic = magicInput(body, c);
    if (
      ![
        "name",
        "classId",
        "level",
        "spellcastingAbility",
        "spellcastingScore",
      "subclassId", "subclassVariant",
      ].some((k) => body[k] !== undefined)
    )
      fail(400, "VALIDATION_ERROR", "Informe um campo do personagem.");
    if (
      body.clearPrepared !== undefined &&
      typeof body.clearPrepared !== "boolean"
    )
      fail(400, "VALIDATION_ERROR", "clearPrepared deve ser booleano.");
    const name = body.name === undefined ? c.name : string(body.name, "name"),
      level =
        body.level === undefined
          ? c.level
          : integer(body.level, "level", 1, 20),
      classId =
        body.classId === undefined
          ? c.classId
          : integer(body.classId, "classId");
    await classRecord(classId, user.id);
    const sub=await subclassData.validate(body,{...c,classId,level,...(classId!==c.classId?{subclassId:null,subclassVariant:null}:{})},user.id);
    return await transaction(db, async () => {
      const changing = classId !== c.classId;
      if (
        changing &&
        (await get(
          "SELECT 1 FROM prepared_spells WHERE character_id=?",
          c.id,
        )) &&
        body.clearPrepared !== true
      )
        fail(
          409,
          "PREPARED_SPELLS_EXIST",
          "Confirme clearPrepared=true para trocar a classe e limpar as preparadas.",
        );
      if (changing && body.clearPrepared === true)
        await run("DELETE FROM prepared_spells WHERE character_id=?", c.id);
      await run(
        "UPDATE characters SET name=?,level=?,class_id=?,spellcasting_ability=?,spellcasting_score=?,subclass_id=?,subclass_variant=? WHERE id=?",
        name,
        level,
        classId,
        magic.ability,
        magic.score,
        sub.id,sub.variant,
        c.id,
      );
      await sheetData.sync(c,magic);
      if(sub.id!==c.subclassId||sub.variant!==c.subclassVariant){
        await run('DELETE FROM character_subclass_prepared WHERE character_id=?',c.id);
        await run('UPDATE character_casting SET concentration_spell_id=NULL,last_use=NULL WHERE character_id=?',c.id);
      }
      return { data: await character(c.id, user.id) };
    });
  });
  route("DELETE", "/api/characters/:id", async ({ params, user }) => {
    await character(params.id, user.id);
    await run("DELETE FROM characters WHERE id=?", params.id);
    return { status: 204 };
  });
  route("GET", "/api/spells", async ({ query, user }) => {
    const allowed = [
      "name",
      "schoolId",
      "classId",
      "excludeClassId",
      "characterId",
      "level",
      "limit",
      "offset",
    ];
    for (const key of query.keys())
      if (!allowed.includes(key))
        fail(400, "VALIDATION_ERROR", `Filtro desconhecido: ${key}.`);
    const filterCharacter=query.has('characterId')?await character(queryInteger(query.get('characterId'),'characterId'),user.id):null;
    const name = query.get("name") ?? "";
    if (name.length > 200) fail(400, "VALIDATION_ERROR", "Busca muito longa.");
    const limit = query.has("limit")
      ? queryInteger(query.get("limit"), "limit", 1, 500)
      : 100;
    const offset = query.has("offset")
      ? queryInteger(query.get("offset"), "offset", 0)
      : 0;
    let where =
      " WHERE (src.owner_user_id IS NULL OR src.owner_user_id=?) AND s.search_name LIKE ? ESCAPE '\\'";
    const args = [
      user.id,
      "%" + normalize(name).replace(/[\\%_]/g, "\\$&") + "%",
    ];
    if (query.has("schoolId")) {
      where += " AND s.school_id=?";
      args.push(queryInteger(query.get("schoolId"), "schoolId"));
    }
    if (query.has("level")) {
      where += " AND s.level=?";
      args.push(queryInteger(query.get("level"), "level", 0, 9));
    }
    if (query.has("classId")) {
      const classId = queryInteger(query.get("classId"), "classId");
      await classRecord(classId, user.id);
      where += ` AND (EXISTS(SELECT 1 FROM class_spells cs JOIN sources ls ON ls.id=cs.source_id
       WHERE cs.spell_id=s.id AND cs.class_id=? AND (ls.owner_user_id IS NULL OR ls.owner_user_id=?))`;
      args.push(classId,user.id);
      if(filterCharacter?.subclassId&&filterCharacter.classId===classId){
        where+=` OR EXISTS(SELECT 1 FROM subclass_spells ss WHERE ss.spell_id=s.id AND ss.subclass_id=? AND ss.min_level<=? AND (ss.variant='' OR ss.variant=?))`;
        args.push(filterCharacter.subclassId,filterCharacter.level,filterCharacter.subclassVariant??'');
      }
      if(filterCharacter?.hasFeats&&filterCharacter.classId===classId){
        where+=` OR EXISTS(SELECT 1 FROM character_feat_spells fs JOIN character_feats cf ON cf.id=fs.character_feat_id JOIN feats f ON f.id=cf.feat_id WHERE fs.spell_id=s.id AND cf.character_id=? AND cf.acquired_level<=? AND f.min_level<=?)`;
        args.push(filterCharacter.id,filterCharacter.level,filterCharacter.level);
      }
      where+=')';
    }
    if (query.has("excludeClassId")) {
      const classId = queryInteger(
        query.get("excludeClassId"),
        "excludeClassId",
      );
      await classRecord(classId, user.id);
      where += ` AND NOT EXISTS(SELECT 1 FROM class_spells cs JOIN sources ls ON ls.id=cs.source_id
       WHERE cs.spell_id=s.id AND cs.class_id=? AND (ls.owner_user_id IS NULL OR ls.owner_user_id=?))`;
      args.push(classId, user.id);
    }
    const total = (
      await get(
        "SELECT COUNT(*) AS n FROM spells s JOIN sources src ON src.id=s.source_id" +
          where,
        ...args,
      )
    ).n;
    const data = await all(
      summarySelect +
        where +
        " ORDER BY s.level,s.search_name,s.id LIMIT ? OFFSET ?",
      ...args,
      limit,
      offset,
    );
    if (query.has("characterId")) {
      const c = filterCharacter;
      const prepared = new Set(
        (
          await all(
            "SELECT cs.spell_id AS id FROM prepared_spells p JOIN class_spells cs ON cs.id=p.class_spell_id WHERE p.character_id=?",
            c.id,
          )
        ).map((s) => s.id),
      );
      const eligible = new Set(
        data.length
          ? (
              await all(
                `SELECT DISTINCT cs.spell_id AS id
       FROM class_spells cs JOIN sources ls ON ls.id=cs.source_id
       JOIN spells s ON s.id=cs.spell_id JOIN sources ss ON ss.id=s.source_id
       JOIN classes cl ON cl.id=cs.class_id JOIN sources cls ON cls.id=cl.source_id
       WHERE cs.class_id=? AND cs.spell_id IN (${data.map(() => "?").join(",")})
       AND (ls.owner_user_id IS NULL OR ls.owner_user_id=?)
       AND (ss.owner_user_id IS NULL OR ss.owner_user_id=?)
       AND (cls.owner_user_id IS NULL OR cls.owner_user_id=?)`,
                c.classId,
                ...data.map((s) => s.id),
                user.id,
                user.id,
                user.id,
              )
            ).map((s) => s.id)
          : [],
      );
      const grants=await subclassData.spells(c);
      const featGrants=await featData.grants(c);
      for(const g of featGrants){eligible.add(g.spellId);prepared.add(g.spellId);}
      for(const grant of grants){eligible.add(grant.spellId);if(grant.alwaysPrepared||grant.selected)prepared.add(grant.spellId);}
      for (const s of data) {
        s.canPrepare = eligible.has(s.id);
        s.isPrepared = prepared.has(s.id);
        const grant=grants.find(g=>g.spellId===s.id);s.alwaysPrepared=!!grant?.alwaysPrepared||featGrants.some(g=>g.spellId===s.id);s.subclassGrant=!!grant&&!grant.featureGrant;s.featureGrant=!!grant?.featureGrant;s.featGrant=featGrants.some(g=>g.spellId===s.id);
      }
    }
    for (const s of data) s.canUpcast = !!s.canUpcast;
    return { data, meta: { total, limit, offset } };
  });
  route("GET", "/api/spells/:id", async ({ params, user }) => ({
    data: await spell(params.id, user.id),
  }));
  route("POST", "/api/spells", async ({ body, user }) => {
    object(body, [...spellFields, "classIds"]);
    const values = await validateSpell(body),
      classIds = body.classIds === undefined ? [] : ids(body.classIds);
    if (values.canUpcast && (values.level === 0 || values.level === 9))
      fail(
        400,
        "VALIDATION_ERROR",
        "Só magias do 1º ao 8º círculo podem permitir aprimoramento por círculo superior.",
      );
    for (const id of classIds) await classRecord(id, user.id);
    return await transaction(db, async () => {
      const sourceId = await homebrewSource(user.id);
      const fields = Object.keys(values),
        names = fields.map((k) => columns[k]);
      const id = Number(
        (
          await run(
            `INSERT INTO spells(${names.join(",")},search_name,source_id) VALUES(${fields.map(() => "?").join(",")},?,?)`,
            ...fields.map((k) => values[k]),
            normalize(values.name),
            sourceId,
          )
        ).lastInsertRowid,
      );
      for (const classId of classIds)
        await run(
          "INSERT INTO class_spells(class_id,spell_id,source_id) VALUES(?,?,?)",
          classId,
          id,
          sourceId,
        );
      return { status: 201, data: await spell(id, user.id) };
    });
  });
  route("PATCH", "/api/spells/:id", async ({ params, body, user }) => {
    object(body, spellFields);
    const s = await spell(params.id, user.id);
    if (s.ownerUserId !== user.id || s.sourceKind !== "homebrew")
      fail(403, "FORBIDDEN", "Só é permitido editar uma magia homebrew sua.");
    const values = await validateSpell(body, true),
      fields = Object.keys(values);
    if (
      (values.canUpcast ?? s.canUpcast) &&
      [0, 9].includes(values.level ?? s.level)
    )
      fail(
        400,
        "VALIDATION_ERROR",
        "Desative o aprimoramento para truques e magias do 9º círculo.",
      );
    const updates = fields.map((k) => columns[k] + "=?"),
      args = fields.map((k) => values[k]);
    if (values.name !== undefined) {
      updates.push("search_name=?");
      args.push(normalize(values.name));
    }
    updates.push("updated_at=?");
    args.push(new Date().toISOString());
    await run(
      `UPDATE spells SET ${updates.join(",")} WHERE id=?`,
      ...args,
      s.id,
    );
    return { data: await spell(s.id, user.id) };
  });
  async function castingView(id) {
    const row = await get(
      `SELECT c.concentration_spell_id AS spellId,s.name,s.duration_text AS duration,c.last_use AS lastUse
      FROM character_casting c LEFT JOIN spells s ON s.id=c.concentration_spell_id WHERE c.character_id=?`,
      id,
    );
    const last = row?.lastUse ? JSON.parse(row.lastUse) : null;
    return {
      concentration: row?.spellId
        ? { spellId: row.spellId, name: row.name, duration: row.duration }
        : null,
      lastUse: last
        ? {
            id: last.id,
            spellId: last.spellId,
            name: last.name,
            level: last.level,
            freeUse:!!last.freeUse,slotSpent:last.slotSpent,spellRecall:last.spellRecall,
          }
        : null,
    };
  }
  async function lockCasting(id) {
    // Serializa conjurações e alterações de espaços do mesmo personagem no PostgreSQL.
    await run("UPDATE characters SET name=name WHERE id=?", id);
    await run(
      "INSERT INTO character_casting(character_id) VALUES(?) ON CONFLICT(character_id) DO NOTHING",
      id,
    );
  }
  route("GET", "/api/characters/:id/casting", async ({ params, user }) => {
    await character(params.id, user.id);
    return { data: await castingView(params.id) };
  });
  route(
    "DELETE",
    "/api/characters/:id/concentration",
    async ({ params, user }) => {
      await character(params.id, user.id);
      return transaction(db, async () => {
        await lockCasting(params.id);
        await run(
          "UPDATE character_casting SET concentration_spell_id=NULL,last_use=NULL WHERE character_id=?",
          params.id,
        );
        return { data: await castingView(params.id) };
      });
    },
  );
  route(
    "POST",
    "/api/characters/:id/casting/undo",
    async ({ params, body, user }) => {
      object(body, ["useId"]);
      const useId = string(body.useId, "useId", 100);
      await character(params.id, user.id);
      return transaction(db, async () => {
        await lockCasting(params.id);
        const row = await get(
          "SELECT last_use AS lastUse FROM character_casting WHERE character_id=?",
          params.id,
        );
        const last = row.lastUse ? JSON.parse(row.lastUse) : null;
        if (!last || last.id !== useId)
          fail(
            409,
            "UNDO_UNAVAILABLE",
            "Este uso não pode mais ser desfeito. Atualize a página.",
          );
        if(last.freeUse){
          const result=last.sharedFree?await run('UPDATE character_feats SET shared_free_used=shared_free_used-1 WHERE id=? AND character_id=? AND shared_free_used>0',last.featGrantId,params.id):await run('UPDATE character_feat_spells SET free_used=free_used-1 WHERE character_feat_id=? AND spell_id=? AND free_used>0',last.featGrantId,last.spellId);
          if(!result.changes)fail(409,'UNDO_UNAVAILABLE','O uso gratuito já foi restaurado.');
        }
        if (last.level > 0 && !last.freeUse && last.slotSpent!==false) {
          const result = await run(
            "UPDATE character_spell_slots SET used=used-1 WHERE character_id=? AND level=? AND used>0",
            params.id,
            last.level,
          );
          if (!result.changes)
            fail(409, "UNDO_UNAVAILABLE", "O espaço já foi recuperado.");
        }
        await run(
          "UPDATE character_casting SET concentration_spell_id=?,last_use=NULL WHERE character_id=?",
          last.previousConcentration,
          params.id,
        );
        return {
          data: {
            ...(await castingView(params.id)),
            featGrants:await featData.grants(await character(params.id,user.id)),
            slot: last.level&&!last.freeUse
              ? (await slotView(params.id)).find((r) => r.level === last.level)
              : null,
          },
        };
      });
    },
  );
  route(
    "POST",
    "/api/characters/:id/prepared-spells/:spellId/use",
    async ({ params, body, user }) => {
      object(body, ["slotLevel", "replaceConcentration", "featGrantId", "useFeatFree"]);
      await character(params.id, user.id);
      if(body.useFeatFree!==undefined&&typeof body.useFeatFree!=='boolean')fail(400,'VALIDATION_ERROR','useFeatFree deve ser booleano.');
      const featGrantId=body.useFeatFree?integer(body.featGrantId,'featGrantId'):null;
      if (
        body.replaceConcentration !== undefined &&
        typeof body.replaceConcentration !== "boolean"
      )
        fail(
          400,
          "VALIDATION_ERROR",
          "replaceConcentration deve ser booleano.",
        );
      return transaction(db, async () => {
        await lockCasting(params.id);
        const c=await character(params.id,user.id);
      const prepared=(await preparedFor(c)).find(sp=>sp.id===params.spellId);
      if (!prepared)
          fail(
            422,
            "SPELL_NOT_PREPARED",
            "Prepare esta magia antes de usá-la.",
          );
        const level =
          body.slotLevel === undefined
            ? prepared.level
            : integer(
                body.slotLevel,
                "slotLevel",
                prepared.level,
                prepared.level === 0 ? 0 : 9,
              );
        if (level > prepared.level && !prepared.canUpcast)
          fail(
            422,
            "UPCAST_NOT_ALLOWED",
            "Esta magia não permite aprimoramento por círculo superior.",
          );
        const previous = await get(
          "SELECT concentration_spell_id AS spellId FROM character_casting WHERE character_id=?",
          params.id,
        );
        const concentration = /concentra[cç][aã]o/i.test(prepared.duration);
        if (concentration && previous.spellId && !body.replaceConcentration)
          fail(
            409,
            "CONCENTRATION_ACTIVE",
            "Você já está concentrando em uma magia. Confirme a substituição.",
          );
        const featGrant=body.useFeatFree?await featData.spendFree(c,featGrantId,params.spellId):null;
        if(featGrant&&level!==prepared.level)fail(400,'VALIDATION_ERROR','O uso gratuito utiliza o círculo original da magia.');
        if (level > 0 && !featGrant) {
          const result = await run(
            "UPDATE character_spell_slots SET used=used+1 WHERE character_id=? AND level=? AND used<total",
            params.id,
            level,
          );
          if (!result.changes)
            fail(
              409,
              "SLOT_LIMIT",
              "Não há espaços restantes no círculo escolhido.",
            );
        }
        let spellRecall=null;
        if(!featGrant&&level>0&&level<=4&&c.spellRecall){
          const roll=rollD4();if(!Number.isInteger(roll)||roll<1||roll>4)throw new Error('Invalid d4 result');
          spellRecall={roll,level,retained:roll===level};
          if(spellRecall.retained)await run('UPDATE character_spell_slots SET used=used-1 WHERE character_id=? AND level=? AND used>0',params.id,level);
        }
        const last = {
          id: randomUUID(),
          spellId: params.spellId,
          name: prepared.name,
          level,
          previousConcentration: previous.spellId,
          freeUse:!!featGrant,featGrantId,sharedFree:!!featGrant?.sharedFree,spellRecall,slotSpent:level>0&&!featGrant&&!spellRecall?.retained,
        };
        await run(
          "UPDATE character_casting SET concentration_spell_id=?,last_use=? WHERE character_id=?",
          concentration ? params.spellId : previous.spellId,
          JSON.stringify(last),
          params.id,
        );
        return {
          data: {
            spellId: params.spellId,
            level,
            freeUse:!!featGrant,spellRecall,featGrants:await featData.grants(c),
            slot: level&&!featGrant
              ? (await slotView(params.id)).find((row) => row.level === level)
              : null,
            ...(await castingView(params.id)),
          },
        };
      });
    },
  );
  async function slotView(id) {
    const rows = await all(
      "SELECT level,total,used FROM character_spell_slots WHERE character_id=? ORDER BY level",
      id,
    );
    return Array.from({ length: 9 }, (_, index) => {
      const level = index + 1;
      const row = rows.find((s) => s.level === level) ?? {
        level,
        total: 0,
        used: 0,
      };
      return { ...row, remaining: row.total - row.used };
    });
  }
  route("GET", "/api/characters/:id/spell-slots", async ({ params, user }) => {
    await character(params.id, user.id);
    const configured = !!(await get(
      "SELECT 1 FROM character_spell_slots WHERE character_id=? LIMIT 1",
      params.id,
    ));
    return { data: await slotView(params.id), meta: { configured } };
  });
  route(
    "PUT",
    "/api/characters/:id/spell-slots",
    async ({ params, body, user }) => {
      object(body, ["slots"]);
      if (!Array.isArray(body.slots) || body.slots.length !== 9)
        fail(400, "VALIDATION_ERROR", "Informe os totais dos nove círculos.");
      const slots = body.slots.map((row) => {
        object(row, ["level", "total"]);
        return {
          level: integer(row.level, "level", 1, 9),
          total: integer(row.total, "total", 0, 20),
        };
      });
      if (new Set(slots.map((row) => row.level)).size !== 9)
        fail(400, "VALIDATION_ERROR", "Não repita círculos.");
      await character(params.id, user.id);
      return await transaction(db, async () => {
        await lockCasting(params.id);
        await run(
          "UPDATE character_casting SET last_use=NULL WHERE character_id=?",
          params.id,
        );
        for (const row of slots) {
          const result = await run(
            `INSERT INTO character_spell_slots(character_id,level,total,used) VALUES(?,?,?,0)
         ON CONFLICT(character_id,level) DO UPDATE SET total=excluded.total WHERE character_spell_slots.used<=excluded.total`,
            params.id,
            row.level,
            row.total,
          );
          if (!result.changes)
            fail(
              409,
              "SLOT_LIMIT",
              "Recupere os espaços gastos antes de reduzir o total abaixo da quantidade gasta.",
            );
        }
        return { data: await slotView(params.id) };
      });
    },
  );
  route(
    "PATCH",
    "/api/characters/:id/spell-slots/:level",
    async ({ params, body, user }) => {
      object(body, ["total", "action"]);
      await character(params.id, user.id);
      const level = integer(params.level, "level", 1, 9);
      if ((body.total === undefined) === (body.action === undefined))
        fail(400, "VALIDATION_ERROR", "Informe total ou action.");
      return transaction(db, async () => {
        await lockCasting(params.id);
        let result;
        if (body.total !== undefined) {
          const total = integer(body.total, "total", 0, 20);
          result = await run(
            `INSERT INTO character_spell_slots(character_id,level,total,used) VALUES(?,?,?,0)
       ON CONFLICT(character_id,level) DO UPDATE SET total=excluded.total WHERE character_spell_slots.used<=excluded.total`,
            params.id,
            level,
            total,
          );
        } else {
          if (!["spend", "recover"].includes(body.action))
            fail(400, "VALIDATION_ERROR", "action deve ser spend ou recover.");
          const delta = body.action === "spend" ? 1 : -1;
          result = await run(
            "UPDATE character_spell_slots SET used=used+? WHERE character_id=? AND level=? AND used+? BETWEEN 0 AND total",
            delta,
            params.id,
            level,
            delta,
          );
        }
        if (!result.changes)
          fail(
            409,
            "SLOT_LIMIT",
            "Não há espaços para essa alteração. O total não pode ser menor que a quantidade gasta.",
          );
        await run(
          "UPDATE character_casting SET last_use=NULL WHERE character_id=?",
          params.id,
        );
        return {
          data: (await slotView(params.id)).find((s) => s.level === level),
        };
      });
    },
  );
  route(
    "POST",
    "/api/characters/:id/spell-slots/reset",
    async ({ params, body, user }) => {
      object(body, []);
      await character(params.id, user.id);
      return transaction(db, async () => {
        await lockCasting(params.id);
        await run(
          "UPDATE character_spell_slots SET used=0 WHERE character_id=?",
          params.id,
        );
        await run(
          "UPDATE character_casting SET last_use=NULL WHERE character_id=?",
          params.id,
        );
        return { data: await slotView(params.id) };
      });
    },
  );
  route(
    "GET",
    "/api/characters/:id/prepared-spells",
    async ({ params, user }) => {
      const c=await character(params.id,user.id);
      return {data:await preparedFor(c)};
    },
  );
  route(
    "PUT",
    "/api/characters/:id/prepared-spells/:spellId",
    async ({ params, user, body }) => {
      object(body, []);
      await character(params.id,user.id);
      return transaction(db,async()=>{
      await lockCasting(params.id);
      const c=await character(params.id,user.id);
      await spell(params.spellId, user.id);
      if((await featData.grants(c)).some(g=>g.spellId===params.spellId))return {data:await spell(params.spellId,user.id)};
      const grants=await subclassData.spells(c);
      const grant=grants.find(g=>g.spellId===params.spellId);
      if(grant?.alwaysPrepared|| (grant&&!(await resolveLink(c,params.spellId,user.id)))){if(!grant.alwaysPrepared){
        if(!grant.selected){
          const selectedGrants=grants.filter(g=>g.selected&&!g.alwaysPrepared);
          const chosen=selectedGrants.length?await all(`SELECT level FROM spells WHERE id IN (${selectedGrants.map(()=>'?').join(',')})`,...selectedGrants.map(g=>g.spellId)):[];
          const target=await get('SELECT level FROM spells WHERE id=?',params.spellId);
          let limit=Infinity,count=chosen.length;
          if(c.subclassId===7)limit=2;
          if([30,36].includes(c.subclassId)){
            if(target.level===0){limit=2+(c.level>=10?1:0);count=chosen.filter(s=>s.level===0).length;}
            else{limit=[3,4,4,4,5,6,6,7,8,8,9,10,10,11,11,11,12,13][c.level-3];count=chosen.filter(s=>s.level>0).length;}
          }
          if(count>=limit)fail(409,'SUBCLASS_CHOICE_LIMIT','Limite de escolhas da subclasse atingido. Remova uma escolha antes de preparar outra.');
        }
        await run('INSERT INTO character_subclass_prepared(character_id,subclass_spell_id) VALUES(?,?) ON CONFLICT(character_id,subclass_spell_id) DO NOTHING',c.id,grant.linkId);
      }return {data:await spell(params.spellId,user.id)};}


        const existing = await get(
          `SELECT 1 FROM prepared_spells p JOIN class_spells cs ON cs.id=p.class_spell_id WHERE p.character_id=? AND cs.spell_id=?`,
          c.id,
          params.spellId,
        );
        if (!existing) {
          const link = await resolveLink(c, params.spellId, user.id);
          if (!link)
            fail(
              422,
              "SPELL_NOT_ELIGIBLE",
              "Esta magia não pertence à lista acessível da classe do personagem.",
            );
          await run(
            "INSERT INTO prepared_spells(character_id,class_spell_id) VALUES(?,?)",
            c.id,
            link.id,
          );
        }
        return { data: await spell(params.spellId, user.id) };
      });
    },
  );
  route(
    "DELETE",
    "/api/characters/:id/prepared-spells/:spellId",
    async ({ params, user }) => {
      const c=await character(params.id,user.id);
      if((await featData.grants(c)).some(g=>g.spellId===params.spellId))fail(409,'FEAT_ALWAYS_PREPARED','Esta magia foi concedida por um talento. Edite o talento para alterar a escolha.');
      const grants=await subclassData.spells(c);
      if(grants.some(g=>g.spellId===params.spellId&&g.alwaysPrepared))fail(409,'SUBCLASS_ALWAYS_PREPARED','Esta magia está sempre preparada pela subclasse.');
      await transaction(db,async()=>{
        await run('DELETE FROM character_subclass_prepared WHERE character_id=? AND subclass_spell_id IN (SELECT id FROM subclass_spells WHERE spell_id=?)',params.id,params.spellId);
        await run('DELETE FROM prepared_spells WHERE character_id=? AND class_spell_id IN (SELECT id FROM class_spells WHERE spell_id=?)',params.id,params.spellId);
      });
      return { status: 204 };
    },
  );

  route('GET','/api/feats',async({query,user})=>{
    for(const k of query.keys())if(!['name','category','limit','offset'].includes(k))fail(400,'VALIDATION_ERROR','Filtro de talento desconhecido.');
    const name=query.get('name')??'';if(name.length>200)fail(400,'VALIDATION_ERROR','Busca muito longa.');
    const category=query.get('category')??'';if(category&&!['origin','general','fighting','epic'].includes(category))fail(400,'VALIDATION_ERROR','Categoria de talento inválida.');
    const limit=query.has('limit')?queryInteger(query.get('limit'),'limit',1,100):40,offset=query.has('offset')?queryInteger(query.get('offset'),'offset',0):0;
    let where=' WHERE (src.owner_user_id IS NULL OR src.owner_user_id=?)',args=[user.id];
    if(name){where+=" AND f.search_name LIKE ? ESCAPE '!'";args.push('%'+normalize(name).replace(/[!%_]/g,m=>'!'+m)+'%');}
    if(category){where+=' AND f.category=?';args.push(category);}
    const total=(await get('SELECT COUNT(*) AS n FROM feats f JOIN sources src ON src.id=f.source_id'+where,...args)).n;
    const rows=await all(featData.select+where+' ORDER BY f.search_name,f.id LIMIT ? OFFSET ?',...args,limit,offset);
    return {data:rows.map(featData.view),meta:{total,limit,offset}};
  });
  route('GET','/api/feats/:id',async({params,user})=>({data:await featData.record(params.id,user.id)}));
  route('GET','/api/feats/:id/spell-options',async({params,query,user})=>({data:await featData.options(await featData.record(params.id,user.id),user.id,query.has('classId')?queryInteger(query.get('classId'),'classId'):null)}));
  route('GET','/api/characters/:id/feats',async({params,user})=>({data:await featData.list(await character(params.id,user.id))}));
  route('POST','/api/characters/:id/feats',async({params,body,user})=>{
    await character(params.id,user.id);return transaction(db,async()=>{await lockCasting(params.id);const c=await character(params.id,user.id);const id=await featData.save(c,user.id,body);return {status:201,data:{id,character:await character(c.id,user.id)}};});
  });
  route('PUT','/api/characters/:id/feats/:entryId',async({params,body,user})=>{
    await character(params.id,user.id);return transaction(db,async()=>{await lockCasting(params.id);const c=await character(params.id,user.id);const id=await featData.save(c,user.id,body,params.entryId);return {data:{id,character:await character(c.id,user.id)}};});
  });
  route('DELETE','/api/characters/:id/feats/:entryId',async({params,user})=>{
    await character(params.id,user.id);return transaction(db,async()=>{await lockCasting(params.id);const result=await run('DELETE FROM character_feats WHERE id=? AND character_id=?',params.entryId,params.id);if(!result.changes)fail(404,'NOT_FOUND','Talento do personagem não encontrado.');await run("DELETE FROM character_power_selections WHERE character_id=? AND item_kind='feat' AND item_id=?",params.id,params.entryId);await run('UPDATE character_casting SET last_use=NULL WHERE character_id=?',params.id);return {status:204};});
  });
  route('POST','/api/characters/:id/feats/reset',async({params,body,user})=>{
    object(body,[]);await character(params.id,user.id);return transaction(db,async()=>{await lockCasting(params.id);await run('UPDATE character_feats SET shared_free_used=0 WHERE character_id=?',params.id);await run('UPDATE character_feat_spells SET free_used=0 WHERE character_feat_id IN (SELECT id FROM character_feats WHERE character_id=?)',params.id);await run('UPDATE character_casting SET last_use=NULL WHERE character_id=?',params.id);return {data:await featData.list(await character(params.id,user.id))};});
  });
  const server = createServer(async (req, res) => {
    const requestId = randomUUID(),
      started = performance.now();
    let routePath = "[unmatched]",
      responseCode,
      userId,
      internalError,
      logged = false;
    res.setHeader("X-Request-Id", requestId);
    const writeLog = (status) => {
      if (logged || status < 400) return;
      logged = true;
      const level = status >= 500 ? "error" : "warn";
      const safeCode = (value) =>
        typeof value === "string" && /^[A-Z0-9_]{1,64}$/.test(value)
          ? value
          : undefined;
      const entry = {
        timestamp: new Date().toISOString(),
        level,
        event: "http_request_failed",
        requestId,
        method: req.method,
        route: routePath,
        status,
        code: safeCode(responseCode),
        userId,
        durationMs: Math.round(performance.now() - started),
      };
      if (internalError)
        entry.error = {
          type: /^[A-Za-z]{1,64}$/.test(internalError.name ?? "")
            ? internalError.name
            : "Error",
          code: safeCode(internalError.code),
        };
      // Não inclui corpo, query string, headers ou mensagens brutas do driver.
      try {
        logger[level]?.(JSON.stringify(entry));
      } catch {
        /* Falha do logger não altera a resposta HTTP. */
      }
    };
    res.once("finish", () => writeLog(res.statusCode));
    res.once("close", () => {
      if (!res.writableFinished) {
        responseCode = "REQUEST_ABORTED";
        writeLog(499);
      }
    });
    res.setHeader("X-Content-Type-Options", "nosniff");
    res.setHeader("Cache-Control", "no-store");
    const send = (status, payload) => {
      responseCode = payload?.error?.code;
      if (status === 401 && responseCode === "UNAUTHENTICATED")
        res.setHeader("Set-Cookie", sessionCookie(null, null, cookieSecure));
      res.setHeader(
        "Server-Timing",
        `api;dur=${(performance.now() - started).toFixed(1)}`,
      );
      res.statusCode = status;
      if (status === 204) {
        res.end();
        return;
      }
      res.setHeader("Content-Type", "application/json; charset=utf-8");
      res.end(JSON.stringify(payload));
    };
    try {
      const url = new URL(req.url, "http://localhost");
      const candidates = routes.filter((r) => r.pattern.test(url.pathname));
      const found = candidates.find((r) => r.method === req.method);
      routePath = found?.path ?? candidates[0]?.path ?? "[unmatched]";
      const origin = req.headers.origin;
      if (origin) {
        if (!corsOrigins.includes(origin))
          fail(403, "CORS_FORBIDDEN", "Origem não autorizada.");
        res.setHeader("Access-Control-Allow-Origin", origin);
        res.setHeader("Access-Control-Allow-Credentials", "true");
        res.setHeader("Vary", "Origin");
      }
      if (req.method === "OPTIONS") {
        res.setHeader(
          "Access-Control-Allow-Methods",
          "GET,POST,PATCH,PUT,DELETE,OPTIONS",
        );
        res.setHeader(
          "Access-Control-Allow-Headers",
          "Authorization,Content-Type",
        );
        res.setHeader("Access-Control-Max-Age", "600");
        send(204);
        return;
      }
      if (!found) {
        if (candidates.length) {
          res.setHeader("Allow", candidates.map((r) => r.method).join(", "));
          fail(405, "METHOD_NOT_ALLOWED", "Método não permitido.");
        }
        fail(404, "NOT_FOUND", "Rota não encontrada.");
      }
      const match = url.pathname.match(found.pattern),
        params = {};
      found.keys.forEach((k, i) => (params[k] = queryInteger(match[i + 1], k)));
      let user, session, authToken;
      if (!found.isPublic) {
        const bearer = req.headers.authorization?.match(
          /^Bearer ([a-f0-9]{64})$/,
        )?.[1];
        const cookie = readSessionCookie(req.headers.cookie);
        const token = bearer ?? cookie;
        if (
          cookie &&
          !bearer &&
          !["GET", "HEAD"].includes(req.method) &&
          !origin
        )
          fail(
            403,
            "CSRF_FORBIDDEN",
            "Origem obrigatória para operações com cookie.",
          );
        authToken = token;
        if (!token)
          fail(401, "UNAUTHENTICATED", "Informe um token Bearer válido.");
        session = tokenHash(token);
        user = await get(
          `SELECT u.id,u.name,u.email,ses.expires_at AS sessionExpiresAt FROM users u JOIN sessions ses ON ses.user_id=u.id WHERE ses.token_hash=? AND ses.expires_at>?`,
          session,
          Date.now(),
        );
        if (!user) fail(401, "UNAUTHENTICATED", "Sessão inválida ou expirada.");
        userId = user.id;
      }
      if (
        url.pathname === "/api/auth/login" ||
        url.pathname === "/api/auth/register" ||
        url.pathname.startsWith("/api/auth/password-reset/")
      ) {
        const now = Date.now();
        for (const [k, v] of buckets) if (v.until <= now) buckets.delete(k);
        const resetPath=url.pathname.startsWith("/api/auth/password-reset/");
        const key=(resetPath?url.pathname+':':'')+(req.socket.remoteAddress??'local');
        const bucket = buckets.get(key) ?? { n: 0, until: now + 900000 };
        if (bucket.n >= (resetPath?passwordResetLimit:authLimit)) {
          res.setHeader(
            "Retry-After",
            String(Math.ceil((bucket.until - now) / 1000)),
          );
          fail(
            429,
            "RATE_LIMITED",
            "Muitas tentativas. Tente novamente mais tarde.",
          );
        }
        bucket.n++;
        buckets.set(key, bucket);
      }
      let body = {};
      if (["POST", "PUT", "PATCH"].includes(req.method)) {
        let size = 0,
          tooLarge = false;
        const chunks = [];
        for await (const chunk of req) {
          size += chunk.length;
          if (size > 256 * 1024) {
            tooLarge = true;
            chunks.length = 0;
          } else if (!tooLarge) chunks.push(chunk);
        }
        if (tooLarge)
          fail(413, "BODY_TOO_LARGE", "Corpo da requisição excede 256 KiB.");
        if (size) {
          if (
            !/^application\/json(?:\s*;|$)/i.test(
              req.headers["content-type"] ?? "",
            )
          )
            fail(
              415,
              "UNSUPPORTED_MEDIA_TYPE",
              "Use Content-Type: application/json.",
            );
          try {
            body = JSON.parse(Buffer.concat(chunks).toString("utf8"));
          } catch {
            fail(400, "INVALID_JSON", "JSON inválido.");
          }
        }
      }
      const result = await found.handler({
        body,
        params,
        query: url.searchParams,
        user,
        session,
      });
      if (
        ["/api/auth/register", "/api/auth/login"].includes(url.pathname) &&
        result.data?.token
      ) {
        res.setHeader(
          "Set-Cookie",
          sessionCookie(result.data.token, result.data.expiresAt, cookieSecure),
        );
      } else if (url.pathname === "/api/auth/me" && authToken) {
        res.setHeader(
          "Set-Cookie",
          sessionCookie(authToken, user.sessionExpiresAt, cookieSecure),
        );
      } else if (url.pathname === "/api/auth/logout" || url.pathname === "/api/auth/password-reset/confirm")
        res.setHeader("Set-Cookie", sessionCookie(null, null, cookieSecure));
      const { status = 200, ...payload } = result;
      send(status, payload);
    } catch (error) {
      if (error instanceof HttpError) {
        send(error.status, {
          error: { code: error.code, message: error.message },
        });
        return;
      }
      if (
        error.code === "23505" ||
        (error.code?.startsWith("ERR_SQLITE") &&
          /UNIQUE constraint failed/.test(error.message))
      ) {
        send(409, {
          error: {
            code: "CONFLICT",
            message: "Já existe um registro com esses dados nesta origem.",
          },
        });
        return;
      }
      if (
        ["23503", "23514", "P0001"].includes(error.code) ||
        (error.code?.startsWith("ERR_SQLITE") &&
          /constraint failed|Magia|Desprepare|imutável/.test(error.message))
      ) {
        send(409, {
          error: {
            code: "CONSTRAINT_VIOLATION",
            message: "A operação viola uma regra do banco.",
          },
        });
        return;
      }
      internalError = error;
      send(500, {
        error: { code: "INTERNAL_ERROR", message: "Erro interno do servidor." },
      });
    }
  });
  server.waitForPasswordResetEmails=resetPasswords.drain;
  server.requestTimeout = 30000;
  server.headersTimeout = 15000;
  return server;
}
