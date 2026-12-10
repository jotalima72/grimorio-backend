import test from 'node:test';
import assert from 'node:assert/strict';
import {mkdtempSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {openDatabase} from '../src/database.js';
test('migração de espécies preserva a seleção antiga de Gnomo e não duplica traços',t=>{
 const dir=mkdtempSync(join(tmpdir(),'species-migration-'));t.after(()=>rmSync(dir,{recursive:true,force:true}));const path=join(dir,'test.sqlite');let db=openDatabase(path);
 db.prepare("INSERT INTO users(id,name,email,password_hash) VALUES(1,'Jogador','species@example.test','hash')").run();db.prepare("INSERT INTO characters(id,user_id,class_id,name) VALUES(1,1,2,'Gnomo existente')").run();
 db.prepare("INSERT INTO character_sheets(character_id,abilities_json,skills_json,saves_json,species_id,choices_json,notes,revision) VALUES(1,'{}','{}','[]',5,?,'Preservar',1)").run(JSON.stringify({size:'Pequeno',variant:'Gnomo da Floresta',castingAbility:'int'}));
 db.exec('DROP TABLE password_reset_tokens; DROP TABLE character_power_selections; DROP TABLE character_feature_choices; ALTER TABLE character_sheets DROP COLUMN armor_class_base; ALTER TABLE character_sheets DROP COLUMN shield_magic_bonus; DROP TABLE species_features; PRAGMA user_version=11');db.close();db=openDatabase(path);const row=db.prepare('SELECT choices_json,notes,revision FROM character_sheets WHERE character_id=1').get();assert.equal(JSON.parse(row.choices_json).variant,'Gnomo do Bosque');assert.equal(row.notes,'Preservar');assert.equal(row.revision,2);assert.equal(db.prepare('SELECT name FROM characters WHERE id=1').get().name,'Gnomo existente');db.close();db=openDatabase(path);assert.equal(db.prepare('SELECT COUNT(*) AS n FROM species_features').get().n,67);assert.equal(db.prepare('SELECT revision FROM character_sheets WHERE character_id=1').get().revision,2);db.close();
});
