import test from 'node:test';
import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
import { postgresFixture } from './postgres-fixture.js';
import { migratePostgres } from '../src/postgres.js';
import { openDatabase } from '../src/database.js';
import { postgresQuery } from '../src/db-adapter.js';

test('PostgreSQL: migração repetível, sequências, texto intacto e rollback', async t => {
  const { adapter: db, client } = await postgresFixture();
  t.after(() => db.close());
  await migratePostgres(client);
  assert.equal((await db.get('SELECT COUNT(*) AS n FROM schema_migrations')).n, 12);
  assert.equal((await db.get('SELECT COUNT(*) AS n FROM spells')).n, 392);
  assert.equal((await db.get('SELECT COUNT(*) AS n FROM species')).n, 10);
  assert.equal((await db.get('SELECT COUNT(*) AS n FROM species_features')).n, 67);
  assert.ok(JSON.parse((await db.get('SELECT rules_json AS rulesJson FROM species WHERE id=5')).rulesJson).variants.includes('Gnomo do Bosque'));
  assert.equal((await db.get('SELECT COUNT(*) AS n FROM class_features')).n, 192);
  const catalog=JSON.parse(readFileSync(new URL('../database/character-sheet-2024.json',import.meta.url),'utf8'));
  for(const species of catalog.species){const stored=await db.get('SELECT name,description FROM species WHERE id=?',species.id);assert.equal(stored.description,species.description);assert.equal(stored.name,species.name);}
  assert.equal((await db.get('SELECT COUNT(*) AS n FROM spells WHERE can_upcast=1')).n,135);
  await assert.rejects(()=>db.run('UPDATE spells SET can_upcast=1 WHERE level=0'));
  await assert.rejects(()=>db.run('UPDATE spells SET can_upcast=2 WHERE id=8'));
  const backfill=readFileSync(new URL('../database/backfill-upcast.sql',import.meta.url),'utf8');
  assert.equal((await db.run(backfill)).changes,0);
  await db.run('UPDATE spells SET can_upcast=0 WHERE id=8');
  assert.equal((await db.run(backfill)).changes,1);
  const sqlite = openDatabase(':memory:');
  try {
    assert.deepEqual(await db.all('SELECT id,subclass_id,level,name,description,source_page FROM subclass_features ORDER BY id'),sqlite.prepare('SELECT id,subclass_id,level,name,description,source_page FROM subclass_features ORDER BY id').all().map(row=>({...row})));
    assert.deepEqual(await db.all('SELECT id,class_id,level,name,description,source_page FROM class_features ORDER BY id'),sqlite.prepare('SELECT id,class_id,level,name,description,source_page FROM class_features ORDER BY id').all().map(row=>({...row})));
    const columns = 'id,name,components_text,casting_time_text,range_text,duration_text,description_text,source_school_text,original_entry_json';
    assert.deepEqual(await db.all(`SELECT ${columns} FROM spells ORDER BY id`), sqlite.prepare(`SELECT ${columns} FROM spells ORDER BY id`).all().map(row => ({ ...row })));
  } finally { sqlite.close(); }
  await assert.rejects(db.transaction(async () => {
    await db.run("INSERT INTO users(name,email,password_hash) VALUES('Rollback','rollback@example.test','hash')");
    throw new Error('rollback');
  }), /rollback/);
  assert.equal((await db.get('SELECT COUNT(*) AS n FROM users')).n, 0);
  const inserted = await db.run("INSERT INTO sources(name,kind) VALUES('Novo compêndio','compendium')");
  assert.ok(inserted.lastInsertRowid > 1);
  await assert.rejects(db.run('UPDATE spells SET source_id=? WHERE id=1', inserted.lastInsertRowid), /imutável/);
  const owner=await db.run("INSERT INTO users(name,email,password_hash) VALUES('Persistente','persistente@example.test','hash')");
  const character=await db.run("INSERT INTO characters(name,user_id,class_id) VALUES('Persistente',?,2)",owner.lastInsertRowid);
  // Simula a versão anterior apenas no banco isolado do teste.
  await client.unsafe('DROP TABLE character_spell_slots');
  await client.unsafe('DELETE FROM schema_migrations WHERE version=2');
  await migratePostgres(client);
  assert.equal((await db.get('SELECT name FROM characters WHERE id=?',character.lastInsertRowid)).name,'Persistente');
  await db.run('INSERT INTO character_spell_slots(character_id,level,total,used) VALUES(?,1,4,2)',character.lastInsertRowid);
  await migratePostgres(client);
  assert.equal((await db.get('SELECT used FROM character_spell_slots WHERE character_id=?',character.lastInsertRowid)).used,2);
});

test('parâmetros PostgreSQL preservam literais e aliases do contrato', () => {
  assert.equal(postgresQuery("SELECT '?' AS text,owner_user_id AS ownerUserId FROM sources WHERE id=? AND name='It''s ?'"), "SELECT '?' AS text,owner_user_id AS \"ownerUserId\" FROM sources WHERE id=$1 AND name='It''s ?'");
});
