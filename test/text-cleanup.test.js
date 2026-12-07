import test from 'node:test';
import assert from 'node:assert/strict';
import {openDatabase} from '../src/database.js';
import {sqliteAdapter} from '../src/db-adapter.js';
import {postgresFixture} from './postgres-fixture.js';
import {normalizeBookText,textLexicon,planTextCleanup,applyTextCleanup,restoreTextCleanup} from '../src/text-cleanup.js';

test('limpeza preserva pontuação, parágrafos, títulos, listas, tabelas e hífens reais',()=>{
 const lexicon=textLexicon(['salvaguarda criatura conjuração alvo metros']);
 const text='Escolha uma criatura no\nalcance da magia.\nEla realiza uma salva-\nguarda de Sabedoria.\n\nAprimoramento de Truque. O alcance\naumenta para 9 metros.\nTorna-\nse invisível.';
 const expected='Escolha uma criatura no alcance da magia.\nEla realiza uma salvaguarda de Sabedoria.\n\nAprimoramento de Truque. O alcance aumenta para 9 metros.\nTorna-se invisível.';
 assert.equal(normalizeBookText(text,lexicon),expected);
 assert.equal(normalizeBookText(expected,lexicon),expected);
 const table='Magias do Círculo da Lua\nNível de Druida Magias Preparadas\n3 Curar Ferimentos, Raio\nLunar\n5 Invocar Animais';
 const normalized=normalizeBookText(table,lexicon);
 assert.match(normalized,/\n3 Curar/);assert.match(normalized,/\n5 Invocar/);
 assert.equal(normalizeBookText('• Primeira opção\n• Segunda opção',lexicon),'• Primeira opção\n• Segunda opção');
 assert.equal(normalizeBookText('Uma palavra desco-\nnhecida.',lexicon),'Uma palavra desconhecida.');
 assert.equal(normalizeBookText('Ao conjurá-\n-la, use uma ação.',lexicon),'Ao conjurá-la, use uma ação.');
 assert.equal(normalizeBookText('Uma criatura arco-\níris.',lexicon),'Uma criatura arco-íris.');
 assert.equal(normalizeBookText('Um alvo faz um teste de\nSabedoria contra a magia.',lexicon),'Um alvo faz um teste de Sabedoria contra a magia.');
});
for(const dialect of ['sqlite','postgres'])test(`${dialect}: backup, aplicação transacional, restauração e proteção contra edição concorrente`,async t=>{
 const db=dialect==='sqlite'?sqliteAdapter(openDatabase(':memory:')):(await postgresFixture()).adapter;t.after(()=>db.close());
 const changes=(await planTextCleanup(db)).filter(c=>c.table==='spells'&&c.column==='description_text').slice(0,2);assert.equal(changes.length,2);
 const original=(await db.get('SELECT original_entry_json AS original FROM spells WHERE id=?',changes[0].id)).original;
 const id=await applyTextCleanup(db,changes);assert.equal((await db.get('SELECT description_text AS text FROM spells WHERE id=?',changes[0].id)).text,changes[0].after);
 assert.equal((await db.get('SELECT original_entry_json AS original FROM spells WHERE id=?',changes[0].id)).original,original);
 assert.equal(await restoreTextCleanup(db,id),2);
 assert.equal((await db.get('SELECT description_text AS text FROM spells WHERE id=?',changes[0].id)).text,changes[0].before);
 const id2=await applyTextCleanup(db,changes);
 await db.run('UPDATE spells SET description_text=? WHERE id=?','Edição posterior.',changes[1].id);
 await assert.rejects(()=>restoreTextCleanup(db,id2),/modified/);
 assert.equal((await db.get('SELECT description_text AS text FROM spells WHERE id=?',changes[0].id)).text,changes[0].after);
 const fake=[{...changes[0],before:changes[0].after,after:'Texto novo.'},{...changes[1],before:'Valor desatualizado',after:'Sobrescrever'}];
 await assert.rejects(()=>applyTextCleanup(db,fake),/Concurrent/);
 assert.equal((await db.get('SELECT description_text AS text FROM spells WHERE id=?',changes[0].id)).text,changes[0].after);
});
