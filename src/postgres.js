import postgres from "postgres";
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { postgresAdapter } from "./db-adapter.js";

const read = (name) =>
  readFileSync(new URL(`../database/${name}`, import.meta.url), "utf8")
    .replace(/^\uFEFF/, "")
    .replace(/\r\n/g, "\n");
export const postgresSchema = () => read("postgres/001-schema.sql");
export const postgresSeed = () =>
  read("seed.sql")
    .replace(/^BEGIN;\s*/, "")
    .replace(/COMMIT;\s*$/, "");

export async function migratePostgres(client) {
  await client.begin(async (tx) => {
    // Serializa migrações quando duas instâncias iniciam juntas.
    await tx.unsafe("SELECT pg_advisory_xact_lock(735501)");
    await tx.unsafe("CREATE SCHEMA IF NOT EXISTS grimorio");
    await tx.unsafe("SET LOCAL search_path TO grimorio");
    await tx.unsafe(
      "CREATE TABLE IF NOT EXISTS schema_migrations(version INTEGER PRIMARY KEY, checksum TEXT NOT NULL, applied_at TIMESTAMPTZ NOT NULL DEFAULT now())",
    );
    const schema = postgresSchema(),
      seed = postgresSeed();
    const checksum = createHash("sha256")
      .update(schema)
      .update(seed)
      .digest("hex");
    const rows = await tx.unsafe(
      "SELECT version,checksum FROM schema_migrations ORDER BY version",
    );
    if (rows.some((row) => row.version > 15))
      throw new Error(
        "Banco PostgreSQL possui versão mais recente que esta API.",
      );
    if (rows.length) {
      if (rows[0].checksum !== checksum)
        throw new Error(
          "A migração aplicada foi alterada. Crie uma nova migração.",
        );
    } else {
      await tx.unsafe(schema);
      await tx.unsafe(seed);
      for (const table of [
        "users",
        "sources",
        "schools",
        "classes",
        "spells",
        "class_spells",
        "characters",
      ]) {
        await tx.unsafe(
          `SELECT setval(pg_get_serial_sequence('${table}','id'), COALESCE((SELECT MAX(id) FROM ${table}),1), EXISTS(SELECT 1 FROM ${table}))`,
        );
      }
      await tx.unsafe(
        "INSERT INTO schema_migrations(version,checksum) VALUES(1,$1)",
        [checksum],
      );
    }
    const slots = read("postgres/002-spell-slots.sql");
    const slotsChecksum = createHash("sha256").update(slots).digest("hex");
    const applied = rows.find((row) => row.version === 2);
    if (applied) {
      if (applied.checksum !== slotsChecksum)
        throw new Error("A migração de espaços aplicada foi alterada.");
    } else {
      await tx.unsafe(slots);
      await tx.unsafe(
        "INSERT INTO schema_migrations(version,checksum) VALUES(2,$1)",
        [slotsChecksum],
      );
    }
    const casting = read("postgres/003-casting.sql");
    const castingChecksum = createHash("sha256").update(casting).digest("hex");
    const castingApplied = rows.find((row) => row.version === 3);
    if (castingApplied) {
      if (castingApplied.checksum !== castingChecksum)
        throw new Error("A migração de conjuração aplicada foi alterada.");
    } else {
      await tx.unsafe(casting);
      await tx.unsafe(
        "INSERT INTO schema_migrations(version,checksum) VALUES(3,$1)",
        [castingChecksum],
      );
    }
    const upcast = read("postgres/004-upcast.sql");
    const upcastChecksum = createHash("sha256").update(upcast).digest("hex");
    const upcastApplied = rows.find((row) => row.version === 4);
    if (upcastApplied) {
      if (upcastApplied.checksum !== upcastChecksum)
        throw new Error(
          "A migração de círculo superior aplicada foi alterada.",
        );
    } else {
      await tx.unsafe(upcast);
      await tx.unsafe(
        "INSERT INTO schema_migrations(version,checksum) VALUES(4,$1)",
        [upcastChecksum],
      );
    }
    const magic = read("postgres/005-character-magic.sql");
    const magicChecksum = createHash("sha256").update(magic).digest("hex");
    const magicApplied = rows.find((row) => row.version === 5);
    if (magicApplied) {
      if (magicApplied.checksum !== magicChecksum)
        throw new Error("A migração de atributos de conjuração foi alterada.");
    } else {
      await tx.unsafe(magic);
      await tx.unsafe(
        "INSERT INTO schema_migrations(version,checksum) VALUES(5,$1)",
        [magicChecksum],
      );
    }
    const subclasses=read('postgres/006-subclasses.sql');
    const subclassesChecksum=createHash('sha256').update(subclasses).digest('hex');
    const subclassesApplied=rows.find(row=>row.version===6);
    if(subclassesApplied){
      if(subclassesApplied.checksum!==subclassesChecksum)throw new Error('A migração de subclasses aplicada foi alterada.');
    }else{
      await tx.unsafe(subclasses);
      await tx.unsafe('INSERT INTO schema_migrations(version,checksum) VALUES(6,$1)',[subclassesChecksum]);
    }
    const artificer=read('postgres/007-artificer-ua.sql');
    const artificerChecksum=createHash('sha256').update(artificer).digest('hex');
    const artificerApplied=rows.find(row=>row.version===7);
    if(artificerApplied){
      if(artificerApplied.checksum!==artificerChecksum)throw new Error('A migração do Artífice UA aplicada foi alterada.');
    }else{
      await tx.unsafe(artificer);
      await tx.unsafe('INSERT INTO schema_migrations(version,checksum) VALUES(7,$1)',[artificerChecksum]);
    }
    const feats=read('postgres/008-feats.sql');
    const featsChecksum=createHash('sha256').update(feats).digest('hex');
    const featsApplied=rows.find(row=>row.version===8);
    if(featsApplied){if(featsApplied.checksum!==featsChecksum)throw new Error('A migração de talentos aplicada foi alterada.');}
    else{await tx.unsafe(feats);await tx.unsafe('INSERT INTO schema_migrations(version,checksum) VALUES(8,$1)',[featsChecksum]);}
    const sheet=read('postgres/009-character-sheet.sql');
    const sheetChecksum=createHash('sha256').update(sheet).digest('hex');
    const sheetApplied=rows.find(row=>row.version===9);
    if(sheetApplied){if(sheetApplied.checksum!==sheetChecksum)throw new Error('A migração da ficha foi alterada.');}
    else{await tx.unsafe(sheet);await tx.unsafe('INSERT INTO schema_migrations(version,checksum) VALUES(9,$1)',[sheetChecksum]);}
    const combat=read('postgres/010-character-combat.sql');
    const combatChecksum=createHash('sha256').update(combat).digest('hex');
    const combatApplied=rows.find(row=>row.version===10);
    if(combatApplied){if(combatApplied.checksum!==combatChecksum)throw new Error('A migração de estado de jogo foi alterada.');}
    else{await tx.unsafe(combat);await tx.unsafe('INSERT INTO schema_migrations(version,checksum) VALUES(10,$1)',[combatChecksum]);}
    const species=read('postgres/011-species-features.sql');
    const speciesChecksum=createHash('sha256').update(species).digest('hex');
    const speciesApplied=rows.find(row=>row.version===11);
    if(speciesApplied){if(speciesApplied.checksum!==speciesChecksum)throw new Error('A migração de características de espécie foi alterada.');}
    else{await tx.unsafe(species);await tx.unsafe('INSERT INTO schema_migrations(version,checksum) VALUES(11,$1)',[speciesChecksum]);}
    const armor=read('postgres/012-armor-class.sql');
    const armorChecksum=createHash('sha256').update(armor).digest('hex');
    const armorApplied=rows.find(row=>row.version===12);
    if(armorApplied){if(armorApplied.checksum!==armorChecksum)throw new Error('A migração de CA foi alterada.');}
    else{await tx.unsafe(armor);await tx.unsafe('INSERT INTO schema_migrations(version,checksum) VALUES(12,$1)',[armorChecksum]);}
    const featureChoices=read('postgres/013-feature-choices.sql');
    const featureChecksum=createHash('sha256').update(featureChoices).digest('hex');
    const featureApplied=rows.find(row=>row.version===13);
    if(featureApplied){if(featureApplied.checksum!==featureChecksum)throw new Error('A migração de escolhas de poderes foi alterada.');}
    else{await tx.unsafe(featureChoices);await tx.unsafe('INSERT INTO schema_migrations(version,checksum) VALUES(13,$1)',[featureChecksum]);}
    const selections=read('postgres/014-power-selections.sql');
    const selectionsChecksum=createHash('sha256').update(selections).digest('hex');
    const selectionsApplied=rows.find(row=>row.version===14);
    if(selectionsApplied){if(selectionsApplied.checksum!==selectionsChecksum)throw new Error('A migração de seleções dos poderes foi alterada.');}
    else{await tx.unsafe(selections);await tx.unsafe('INSERT INTO schema_migrations(version,checksum) VALUES(14,$1)',[selectionsChecksum]);}
    const resets=read('postgres/015-password-reset.sql');
    const resetsChecksum=createHash('sha256').update(resets).digest('hex');
    const resetsApplied=rows.find(row=>row.version===15);
    if(resetsApplied){if(resetsApplied.checksum!==resetsChecksum)throw new Error('A migração de recuperação de senha foi alterada.');}
    else{await tx.unsafe(resets);await tx.unsafe('INSERT INTO schema_migrations(version,checksum) VALUES(15,$1)',[resetsChecksum]);}

  });
}

export async function openPostgres(url = process.env.DATABASE_URL) {
  if (!url)
    throw new Error("Configure DATABASE_URL para conectar ao PostgreSQL.");
  const max = Number(process.env.DATABASE_POOL_MAX ?? 5);
  if (!Number.isInteger(max) || max < 1 || max > 20)
    throw new Error("DATABASE_POOL_MAX deve estar entre 1 e 20.");
  const client = postgres(url, {
    ssl: process.env.DATABASE_SSL === "disable" ? false : "require",
    max,
    prepare: false,
    connect_timeout: 15,
    idle_timeout: 20,
    connection: { search_path: "grimorio", application_name: "grimorio-api" },
    types: {
      bigint: {
        to: 20,
        from: [20],
        serialize: String,
        parse: (value) => {
          const number = Number(value);
          if (!Number.isSafeInteger(number))
            throw new Error("Inteiro fora do intervalo seguro.");
          return number;
        },
      },
    },
  });
  try {
    await migratePostgres(client);
    return postgresAdapter(client);
  } catch (error) {
    await client.end({ timeout: 5 });
    throw error;
  }
}
