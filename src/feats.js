import {randomUUID} from 'node:crypto';
export function featScore(base,ability,bonuses=[],level=20){
 if(base===null||base===undefined)return null;
 let value=base;
 for(const b of bonuses){if(b.ability===ability&&level>=b.requiredLevel&&value<b.max)value=Math.min(b.max,value+b.amount);}
 return value;
}
export function featService({get,all,run,fail,integer,object,featureData}){
 const select=`SELECT f.id,f.name,f.category,f.min_level AS minLevel,f.prerequisites,f.description,f.rules_json AS rulesJson,f.source_page AS sourcePage,src.name AS source FROM feats f JOIN sources src ON src.id=f.source_id`;
 const view=({rulesJson,...f})=>({...f,rules:JSON.parse(rulesJson)});
 async function record(id,userId){const f=await get(select+' WHERE f.id=? AND (src.owner_user_id IS NULL OR src.owner_user_id=?)',id,userId);if(!f)fail(404,'NOT_FOUND','Talento não encontrado.');return view(f);}
 async function rows(characterIds){
  if(!characterIds.length)return [];
  const data=await all(`SELECT cf.id,cf.character_id AS characterId,cf.feat_id AS featId,cf.choices_json AS choicesJson,cf.acquired_level AS acquiredLevel,cf.choice_key AS choiceKey,cf.notes,cf.shared_free_used AS sharedFreeUsed,f.name,f.category,f.min_level AS minLevel,f.rules_json AS rulesJson FROM character_feats cf JOIN feats f ON f.id=cf.feat_id WHERE cf.character_id IN (${characterIds.map(()=>'?').join(',')}) ORDER BY cf.id`,...characterIds);
  return data.map(({choicesJson,rulesJson,...r})=>({...r,choices:JSON.parse(choicesJson),rules:JSON.parse(rulesJson)}));
 }
 function bonuses(entries){return entries.flatMap(r=>(r.choices.increases||[]).map(a=>({...a,max:r.rules.abilityIncrease.max,requiredLevel:Math.max(r.minLevel,r.acquiredLevel),entryId:r.id,featName:r.name})));}
 async function options(feat,userId,classId){
  const magic=feat.rules.magic;if(!magic)return {classes:[],fixed:[],groups:[]};
  let classes=[];
  if(magic.classNames){classes=await all(`SELECT cl.id,cl.name FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name IN (${magic.classNames.map(()=>'?').join(',')}) AND src.owner_user_id IS NULL AND src.kind='book' ORDER BY cl.name`,...magic.classNames);
   if(classId!==undefined&&classId!==null&&!classes.some(c=>c.id===classId))fail(400,'VALIDATION_ERROR','Escolha uma lista de magias válida para o talento.');
  }
  const fixed=[];
  for(const name of magic.fixed){const sp=await get('SELECT s.id,s.name,s.level FROM spells s JOIN sources src ON src.id=s.source_id WHERE s.name=? AND src.owner_user_id IS NULL ORDER BY s.id LIMIT 1',name);if(!sp)fail(409,'FEAT_CATALOG_INCOMPLETE','Uma magia do talento não foi encontrada no catálogo.');fixed.push(sp);}
  const groups=[];
  for(const group of magic.groups){
   const args=[group.level,userId];let where='s.level=? AND (src.owner_user_id IS NULL OR src.owner_user_id=?)';
   if(magic.classNames){if(!classId){groups.push({...group,spells:[]});continue;}where+=` AND EXISTS(SELECT 1 FROM class_spells cs JOIN sources ls ON ls.id=cs.source_id WHERE cs.spell_id=s.id AND cs.class_id=? AND (ls.owner_user_id IS NULL OR ls.owner_user_id=?))`;args.push(classId,userId);}
   if(group.schools){where+=` AND sc.name IN (${group.schools.map(()=>'?').join(',')})`;args.push(...group.schools);}
   if(group.ritual)where+=" AND LOWER(s.casting_time_text) LIKE '%ritual%'";
   const spells=await all(`SELECT s.id,s.name,s.level,sc.name AS school FROM spells s JOIN schools sc ON sc.id=s.school_id JOIN sources src ON src.id=s.source_id WHERE ${where} ORDER BY s.search_name,s.id`,...args);
   groups.push({...group,spells});
  }
  return {classes,fixed,groups};
 }
 async function save(c,userId,body,entryId){
  object(body,['featId','increases','castingAbility','classId','spellIds','repeatChoice','confirmPrerequisites','notes']);
  const previous=entryId?(await rows([c.id])).find(r=>r.id===entryId):null;
  if(entryId&&!previous)fail(404,'NOT_FOUND','Talento do personagem não encontrado.');
  const featId=previous?.featId??integer(body.featId,'featId');
  if(previous&&body.featId!==undefined&&body.featId!==featId)fail(400,'VALIDATION_ERROR','Remova o talento para escolher outro.');
  const feat=await record(featId,userId),rules=feat.rules;
  if(feat.category==='fighting'&&await featureData.hasStyle(c,featId))fail(409,'FEATURE_CHOICE_DUPLICATE','Este estilo já foi escolhido em uma característica de classe.');
  if(c.level<feat.minLevel)fail(422,'FEAT_LEVEL',`Este talento exige nível ${feat.minLevel}.`);
  if(rules.externalPrerequisites&&body.confirmPrerequisites!==true)fail(422,'FEAT_PREREQUISITES','Confirme os pré-requisitos descritos no talento.');
  if(rules.requiresSpellcasting){const caster=await get('SELECT 1 FROM class_spells WHERE class_id=? LIMIT 1',c.classId);if(!caster&&![30,36].includes(c.subclassId))fail(422,'FEAT_PREREQUISITES','Este talento exige Conjuração ou Magia de Pacto da classe.');}
  const increases=body.increases??[];
  if(!Array.isArray(increases))fail(400,'VALIDATION_ERROR','increases deve ser uma lista.');
  let total=0;const used=new Set();
  for(const a of increases){object(a,['ability','amount']);if(!rules.abilityIncrease?.choices.includes(a.ability)||used.has(a.ability))fail(400,'VALIDATION_ERROR','Aumento de atributo inválido ou repetido.');used.add(a.ability);total+=integer(a.amount,'amount',1,2);}
  if(total!==(rules.abilityIncrease?.points??0))fail(400,'VALIDATION_ERROR','Distribua exatamente os aumentos de atributo indicados no talento.');
  let castingAbility=null,classId=null;
  if(rules.magic){
   castingAbility=rules.magic.castingFromIncrease?increases[0].ability:body.castingAbility;
   if(!['int','wis','cha'].includes(castingAbility))fail(400,'VALIDATION_ERROR','Escolha Inteligência, Sabedoria ou Carisma para as magias do talento.');
   if(rules.magic.classNames)classId=integer(body.classId,'classId');
  }
  const choices=await options(feat,userId,classId);
  const ids=body.spellIds??[];if(!Array.isArray(ids)||ids.some(id=>!Number.isSafeInteger(id)||id<1)||new Set(ids).size!==ids.length)fail(400,'VALIDATION_ERROR','Escolha magias válidas sem repetições.');
  const expected=choices.groups.reduce((n,g)=>n+(g.count==='proficiency'?c.proficiencyBonus:g.count),0);
  if(ids.length!==expected)fail(400,'VALIDATION_ERROR',`Escolha ${expected} magias para este talento.`);
  const grants=choices.fixed.map(sp=>({...sp,key:'fixed:'+sp.id}));
  for(const group of choices.groups){const selected=ids.filter(id=>group.spells.some(s=>s.id===id));const needed=group.count==='proficiency'?c.proficiencyBonus:group.count;if(selected.length!==needed)fail(400,'VALIDATION_ERROR','As magias não atendem às escolhas do talento.');selected.sort((a,b)=>a-b).forEach((id,index)=>grants.push({...group.spells.find(s=>s.id===id),key:group.id+':'+index}));}
  if(new Set(grants.map(g=>g.id)).size!==grants.length)fail(400,'VALIDATION_ERROR','Uma magia fixa não pode ser escolhida novamente.');
  const repeatChoice=body.repeatChoice??'';
  if(typeof repeatChoice!=='string'||repeatChoice.length>100)fail(400,'VALIDATION_ERROR','Escolha de talento inválida.');
  if(rules.repeatChoices&&!rules.repeatChoices.includes(repeatChoice))fail(400,'VALIDATION_ERROR','Escolha uma opção válida para o talento repetível.');
  const choiceKey=rules.magic?.type==='initiate'?String(classId):rules.repeatChoices?repeatChoice:rules.repeat?(previous?.choiceKey??randomUUID()):'';
  const duplicate=await get('SELECT id FROM character_feats WHERE character_id=? AND feat_id=? AND choice_key=?',c.id,featId,choiceKey);
  if(duplicate&&duplicate.id!==entryId)fail(409,'FEAT_ALREADY_SELECTED','Este talento ou esta opção já está no personagem.');
  const notes=body.notes??'';if(typeof notes!=='string'||notes.length>4000)fail(400,'VALIDATION_ERROR','As notas devem ter até 4000 caracteres.');
  const json=JSON.stringify({increases,castingAbility,classId,spellIds:ids,repeatChoice});
  let id=entryId;
  if(previous)await run('UPDATE character_feats SET choices_json=?,choice_key=?,notes=? WHERE id=?',json,choiceKey,notes,id);
  else id=Number((await run('INSERT INTO character_feats(character_id,feat_id,choices_json,choice_key,acquired_level,notes) VALUES(?,?,?,?,?,?)',c.id,featId,json,choiceKey,c.level,notes)).lastInsertRowid);
  const old=previous?await all('SELECT grant_key AS key,free_used AS used FROM character_feat_spells WHERE character_feat_id=?',id):[];
  await run('DELETE FROM character_feat_spells WHERE character_feat_id=?',id);
  for(const g of grants){const max=rules.magic?.freeUse==='per-spell'&&g.level>0?1:0;const spent=old.find(r=>r.key===g.key)?.used??0;await run('INSERT INTO character_feat_spells(character_feat_id,spell_id,grant_key,free_max,free_used) VALUES(?,?,?,?,?)',id,g.id,g.key,max,Math.min(max,spent));}
  await run('UPDATE character_casting SET last_use=NULL WHERE character_id=?',c.id);
  return id;
 }
 async function grants(c){
  if(!c.hasFeats)return [];
  const data=await all(`SELECT sp.name AS spellName,p.spell_id AS spellId,p.free_max AS freeMax,p.free_used AS freeUsed,cf.id AS characterFeatId,cf.choices_json AS choicesJson,cf.shared_free_used AS sharedFreeUsed,f.id AS featId,f.name,f.rules_json AS rulesJson FROM character_feat_spells p JOIN spells sp ON sp.id=p.spell_id JOIN character_feats cf ON cf.id=p.character_feat_id JOIN feats f ON f.id=cf.feat_id WHERE cf.character_id=? AND cf.acquired_level<=? AND f.min_level<=? ORDER BY cf.id`,c.id,c.level,c.level);
  return data.map(({choicesJson,rulesJson,...r})=>{const choices=JSON.parse(choicesJson),rules=JSON.parse(rulesJson);const castingAbility=choices.castingAbility;const modifier=castingAbility===c.spellcastingAbility?c.spellcastingModifier:null;
   return {...r,castingAbility,freeRemaining:rules.magic?.freeUse==='shared'?1-r.sharedFreeUsed:r.freeMax-r.freeUsed,sharedFree:rules.magic?.freeUse==='shared',spellSaveDc:modifier===null?null:8+c.proficiencyBonus+modifier,spellAttackBonus:modifier===null?null:c.proficiencyBonus+modifier};});
 }
 async function spendFree(c,entryId,spellId){
  const available=await grants(c);
  let grant=available.find(g=>g.characterFeatId===entryId&&g.spellId===spellId);
  if(!grant){const pool=available.find(g=>g.characterFeatId===entryId&&g.sharedFree);const spell=pool?await get('SELECT casting_time_text AS time FROM spells WHERE id=?',spellId):null;if(pool&&/ritual/i.test(spell?.time||''))grant={...pool,spellId};}
  if(!grant)fail(422,'FEAT_SPELL_UNAVAILABLE','Esta magia não foi concedida por este talento.');
  const result=grant.sharedFree?await run('UPDATE character_feats SET shared_free_used=shared_free_used+1 WHERE id=? AND character_id=? AND shared_free_used<1',entryId,c.id):await run('UPDATE character_feat_spells SET free_used=free_used+1 WHERE character_feat_id=? AND spell_id=? AND free_used<free_max',entryId,spellId);
  if(!result.changes)fail(409,'FEAT_USES_EXHAUSTED','Este uso gratuito já foi gasto. Restaure os usos ao completar um Descanso Longo.');
  return grant;
 }
 async function list(c){
  const entries=await rows([c.id]),spellGrants=await grants(c);
  const featIds=[...new Set(entries.map(e=>e.featId))],spellIds=[...new Set(spellGrants.map(g=>g.spellId))];
  const details=featIds.length?await all(`SELECT f.id AS featId,f.description,f.prerequisites,f.source_page AS sourcePage,src.name AS source FROM feats f JOIN sources src ON src.id=f.source_id WHERE f.id IN (${featIds.map(()=>'?').join(',')})`,...featIds):[];
  const descriptions=spellIds.length?await all(`SELECT id,description_text AS description FROM spells WHERE id IN (${spellIds.map(()=>'?').join(',')})`,...spellIds):[];
  return entries.map(r=>({...r,...details.find(f=>f.featId===r.featId),active:c.level>=Math.max(r.acquiredLevel,r.minLevel),missingSpellChoices:r.rules.magic?.type==='ritual'?Math.max(0,c.proficiencyBonus-r.choices.spellIds.length):0,spells:spellGrants.filter(g=>g.characterFeatId===r.id).map(g=>({...g,spellDescription:descriptions.find(s=>s.id===g.spellId)?.description??''})),abilityBonusApplied:(c.featBonuses||[]).filter(b=>b.entryId===r.id&&b.ability===c.spellcastingAbility)}));
 }
 return {record,view,select,rows,bonuses,options,save,grants,spendFree,list};
}
