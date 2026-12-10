import test from 'node:test';
import assert from 'node:assert/strict';
import { once } from 'node:events';
import { mkdtempSync, rmSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { openDatabase } from '../src/database.js';
import { createApp } from '../src/app.js';
import { hashPassword } from '../src/auth.js';
import { postgresFixture } from './postgres-fixture.js';

test('cadastro exige oito caracteres, maiúscula, minúscula e número; login mantém contas existentes',async t=>{
  const f=await fixture();t.after(f.close);
  for(const password of ['Abcdef1','abcdefgh1','ABCDEFGH1','Abcdefgh']) {
    const r=await f.request('/api/auth/register',{method:'POST',body:{name:'Teste',email:'regra@example.test',password}});
    assert.equal(r.status,400,password);
    assert.equal(r.error.code,'VALIDATION_ERROR');
  }
  for(const [i,password] of ['Abcdefg1','Ábcdefg1'].entries()) {
    assert.equal((await f.request('/api/auth/register',{method:'POST',body:{name:'Teste',email:`regra${i}@example.test`,password}})).status,201);
  }
  const hash=await hashPassword('senha-antiga-123');
  (await f.db.prepare('INSERT INTO users(name,email,password_hash) VALUES(?,?,?)').run('Antigo','antigo@example.test',hash));
  assert.equal((await f.request('/api/auth/login',{method:'POST',body:{email:'antigo@example.test',password:'senha-antiga-123'}})).status,200);
});

async function fixture(options={}) {
  const db=process.env.TEST_POSTGRES ? (await postgresFixture()).adapter : openDatabase(':memory:');
  const errors=[];
  const server=createApp({db,logger:{error:e=>errors.push(e)},authLimit:1000,...options});
  server.listen(0,'127.0.0.1');await once(server,'listening');
  const base=`http://127.0.0.1:${server.address().port}`;
  async function request(path,{method='GET',token,body,headers={}}={}) {
    if(token)headers.Authorization=`Bearer ${token}`;
    if(body!==undefined)headers['Content-Type']='application/json';
    const response=await fetch(base+path,{method,headers,body:body===undefined?undefined:JSON.stringify(body)});
    const payload=response.status===204?null:await response.json();
    return {status:response.status,...payload};
  }
  async function register(name) {
    const r=await request('/api/auth/register',{method:'POST',body:{name,email:name+'@example.test',password:'Uma-senha-segura-123'}});
    assert.equal(r.status,201);return r.data;
  }
  const close=async()=>{server.closeAllConnections();await new Promise(resolve=>server.close(resolve));await db.close();assert.deepEqual(errors,[]);};
  return {db,server,base,request,register,close};
}

test('vínculos homebrew em lote: exclusão, isolamento, repetição e rollback',async t=>{
  const f=await fixture();t.after(f.close);const {request,register,db}=f;
  const ana=await register('lote-ana'),beto=await register('lote-beto');
  const token=ana.token;
  const classes=(await request('/api/classes',{token})).data;
  const classId=classes.find(c=>c.name==='Clérigo').id;
  const before=await request(`/api/spells?excludeClassId=${classId}&limit=500`,{token});
  assert.equal(before.status,200);assert.ok(before.data.length>2);
  const spellIds=before.data.slice(0,2).map(s=>s.id);
  const textBefore=(await request(`/api/spells/${spellIds[0]}`,{token})).data.description;
  const path=`/api/classes/${classId}/spells/batch`;
  const added=await request(path,{method:'POST',token,body:{spellIds}});
  assert.equal(added.status,200);assert.equal(added.data.added,2);assert.equal(added.data.skipped,0);
  const source=(await db.prepare('SELECT kind,owner_user_id AS ownerUserId FROM sources WHERE id=?').get(added.data.sourceId));
  assert.equal(source.kind,'homebrew');assert.equal(source.ownerUserId,ana.user.id);
  const after=await request(`/api/spells?excludeClassId=${classId}&limit=500`,{token});
  assert.equal(after.meta.total,before.meta.total-2);assert.ok(after.data.every(s=>!spellIds.includes(s.id)));
  assert.equal((await request(`/api/spells?excludeClassId=${classId}&limit=500`,{token:beto.token})).meta.total,before.meta.total);
  assert.equal((await request(`/api/spells/${spellIds[0]}`,{token})).data.description,textBefore);
  const repeated=await request(path,{method:'POST',token,body:{spellIds}});
  assert.equal(repeated.data.added,0);assert.equal(repeated.data.skipped,2);
  const pending=after.data[0].id;
  assert.equal((await request(path,{method:'POST',token,body:{spellIds:[pending,999999]}})).status,404);
  assert.equal((await request(`/api/spells?excludeClassId=${classId}&limit=500`,{token})).meta.total,after.meta.total);
  for(const ids of [[],[pending,pending],Array.from({length:501},(_,i)=>i+1)])assert.equal((await request(path,{method:'POST',token,body:{spellIds:ids}})).status,400);
  const privateClass=await request('/api/classes',{method:'POST',token,body:{name:'Classe privada'}});
  assert.equal((await request(`/api/classes/${privateClass.data.id}/spells/batch`,{method:'POST',token:beto.token,body:{spellIds}})).status,404);
  assert.equal((await request(`/api/spells?excludeClassId=${privateClass.data.id}`,{token:beto.token})).status,404);
  const privateSpell=await request('/api/spells',{method:'POST',token:beto.token,body:{name:'Segredo do lote',level:1,schoolId:1,components:'V',castingTime:'Ação',range:'Toque',duration:'Instantânea',description:'Descrição privada.'}});
  assert.equal(privateSpell.status,201);
  assert.equal((await request(path,{method:'POST',token,body:{spellIds:[pending,privateSpell.data.id]}})).status,404);
});

test('espaços por personagem: limites, concorrência, recuperação, configuração atômica e isolamento',async t=>{
 const f=await fixture();t.after(f.close);const {request,register,db}=f;
 const ana=await register('slots-ana'),beto=await register('slots-beto');const token=ana.token;
 const made=await request('/api/characters',{method:'POST',token,body:{name:'Conjurador',classId:2,level:3}});const id=made.data.id;
 const path=`/api/characters/${id}/spell-slots`;
 const initial=await request(path,{token});assert.equal(initial.data.length,9);assert.ok(initial.data.every(s=>s.total===0&&s.remaining===0));
 assert.equal(initial.meta.configured,false);
 const zeroSlots=Array.from({length:9},(_,i)=>({level:i+1,total:0}));
 assert.equal((await request(path,{method:'PUT',token,body:{slots:zeroSlots}})).status,200);
 assert.equal((await request(path,{token})).meta.configured,true);
 const slots=Array.from({length:9},(_,i)=>({level:i+1,total:i===0?2:i===1?1:0}));
 assert.equal((await request(path,{method:'PUT',token,body:{slots}})).status,200);
 const attempts=await Promise.all(Array.from({length:3},()=>request(path+'/1',{method:'PATCH',token,body:{action:'spend'}})));
 assert.deepEqual(attempts.map(r=>r.status).sort(),[200,200,409]);
 const recover=await request(path+'/1',{method:'PATCH',token,body:{action:'recover'}});assert.equal(recover.data.used,1);assert.equal(recover.data.remaining,1);
 assert.equal((await request(path+'/1',{method:'PATCH',token,body:{total:0}})).status,409);
 await request(path+'/2',{method:'PATCH',token,body:{action:'spend'}});
 const invalid=slots.map(s=>({...s,total:s.level===1?3:s.level===2?0:0}));
 assert.equal((await request(path,{method:'PUT',token,body:{slots:invalid}})).status,409);
 const persisted=await request(path,{token});assert.equal(persisted.data[0].total,2);assert.equal(persisted.data[0].used,1);assert.equal(persisted.data[1].used,1);
 for(const [suffix,method,body] of [['','GET',undefined],['/1','PATCH',{action:'spend'}],['','PUT',{slots}],['/reset','POST',{}]])assert.equal((await request(path+suffix,{token:beto.token,method,body})).status,404);
 assert.equal((await request(path+'/0',{method:'PATCH',token,body:{action:'spend'}})).status,400);
 assert.equal((await request(path+'/1',{method:'PATCH',token,body:{total:21}})).status,400);
 const reset=await request(path+'/reset',{method:'POST',token});assert.ok(reset.data.every(s=>s.used===0&&s.remaining===s.total));assert.equal(reset.data[0].total,2);
 assert.equal((await request(path+'/1',{method:'PATCH',token,body:{action:'recover'}})).status,409);
 const castable=(await db.prepare('SELECT s.id,s.level FROM spells s JOIN class_spells cs ON cs.spell_id=s.id WHERE cs.class_id=2 AND s.level IN (0,1) ORDER BY s.level,s.id').all());
 const cantrip=castable.find(s=>s.level===0),leveled=castable.find(s=>s.level===1);
 for(const spell of [cantrip,leveled])assert.equal((await request(`/api/characters/${id}/prepared-spells/${spell.id}`,{method:'PUT',token})).status,200);
 const usePath=`/api/characters/${id}/prepared-spells/${leveled.id}/use`;
 const casts=await Promise.all(Array.from({length:3},()=>request(usePath,{method:'POST',token,body:{replaceConcentration:true}})));
 assert.deepEqual(casts.map(r=>r.status).sort(),[200,200,409]);
 assert.equal((await request(path,{token})).data[0].used,2);
 const free=await request(`/api/characters/${id}/prepared-spells/${cantrip.id}/use`,{method:'POST',token});assert.equal(free.status,200);assert.equal(free.data.slot,null);
 assert.equal((await request(path,{token})).data[0].used,2);
 assert.equal((await request(usePath,{method:'POST',token:beto.token})).status,404);
 await request(`/api/characters/${id}/prepared-spells/${leveled.id}`,{method:'DELETE',token});
 assert.equal((await request(usePath,{method:'POST',token})).status,422);
 await request(`/api/characters/${id}`,{method:'DELETE',token});
 assert.equal((await db.prepare('SELECT COUNT(*) AS n FROM character_spell_slots WHERE character_id=?').get(id)).n,0);
});

test('contrato completo: autenticação, catálogo, personagens, homebrew e preparação',async t=>{
  const f=await fixture();t.after(f.close);const {request,register,db}=f;
  let ana,beto,token,classes,schools,c,privateSource,newClass,newSpell;
  await t.test('health e autenticação com sessão persistida e hash de senha',async()=>{
    assert.equal((await request('/api/health')).status,200);
    assert.equal((await request('/api/spells')).status,401);
    ana=await register('ana');beto=await register('beto');token=ana.token;
    const stored=(await db.prepare('SELECT password_hash FROM users WHERE id=?').get(ana.user.id)).password_hash;
    assert.match(stored,/^scrypt\$/);assert.notEqual(stored,'Uma-senha-segura-123');
    assert.equal((await db.prepare('SELECT COUNT(*) AS n FROM sessions').get()).n,2);
    assert.equal((await db.prepare('SELECT 1 FROM sessions WHERE token_hash=?').get(token)),undefined);
    assert.equal((await request('/api/auth/me',{token})).data.id,ana.user.id);
    assert.equal((await request('/api/auth/register',{method:'POST',body:{name:'Outra',email:'ANA@example.test',password:'Uma-senha-segura-123'}})).status,409);
    for(const address of ['ana@example.test','inexistente@example.test']){
      const r=await request('/api/auth/login',{method:'POST',body:{email:address,password:'senha-errada-123'}});
      assert.equal(r.status,401);assert.equal(r.error.code,'INVALID_CREDENTIALS');
    }
    const login=await request('/api/auth/login',{method:'POST',body:{email:'ANA@example.test',password:'Uma-senha-segura-123'}});
    assert.equal(login.status,200);assert.equal(login.data.user.id,ana.user.id);
  });
  await t.test('catálogo com escolas separadas, filtros sem acento e texto preservado',async()=>{
    classes=(await request('/api/classes',{token})).data;schools=(await request('/api/schools',{token})).data;
    assert.equal(classes.length,13);assert.equal(schools.length,8);
    const r=await request('/api/spells?limit=500',{token});assert.equal(r.data.length,392);assert.equal(r.meta.total,392);
    for(const level of [0,1,9]) {
      const expected=r.data.filter(s=>s.level===level);
      const filtered=await request(`/api/spells?level=${level}&limit=500`,{token});
      assert.equal(filtered.status,200);
      assert.equal(filtered.meta.total,expected.length);
      assert.deepEqual(filtered.data.map(s=>s.id),expected.map(s=>s.id));
      const page=await request(`/api/spells?level=${level}&limit=2&offset=1`,{token});
      assert.equal(page.meta.total,expected.length);
      assert.deepEqual(page.data.map(s=>s.id),expected.slice(1,3).map(s=>s.id));
    }
    const combined=await request('/api/spells?level=0&name=moribundos&schoolId=2',{token});
    assert.ok(combined.data.every(s=>s.level===0&&s.schoolId===2));
    for(const value of ['10','-1','1.5','abc','']) assert.equal((await request(`/api/spells?level=${value}`,{token})).status,400);
    assert.equal(r.data[0].description,undefined);assert.equal(r.data[0].original_entry_json,undefined);
    const search=await request('/api/spells?name=emocoes',{token});assert.equal(search.data[0].name,'Acalmar Emoções');
    const a=(await request('/api/spells/2',{token})).data;
    assert.equal(a.components,'V, S');assert.equal(a.school,'Necromancia');assert.ok(a.classes.some(x=>x.name==='Druida'));
    assert.match(a.description,/18 me-\ntros/);
    assert.equal(a.original_entry_json,undefined);
    const classId=classes.find(x=>x.name==='Clérigo').id;
    assert.equal((await request(`/api/spells?classId=${classId}&limit=500`,{token})).meta.total,117);
    const schoolId=schools.find(x=>x.name==='Necromancia').id;
    const filtered=await request(`/api/spells?schoolId=${schoolId}`,{token});assert.equal(filtered.meta.total,31);
    for(const name of ['%','_',"' OR 1=1 --"]){assert.equal((await request('/api/spells?name='+encodeURIComponent(name),{token})).meta.total,0);}
    assert.equal((await request('/api/spells?limit=0',{token})).status,400);
    assert.equal((await request('/api/spells?sourceId=1',{token})).status,400);
  });
  await t.test('personagens separados por usuário e preparação idempotente',async()=>{
    const classId=classes.find(x=>x.name==='Clérigo').id;
    const made=await request('/api/characters',{method:'POST',token,body:{name:'Meu clérigo',classId,level:3}});
    assert.equal(made.status,201);c=made.data;
    assert.equal((await request(`/api/characters/${c.id}`,{token:beto.token})).status,404);
    assert.equal((await request(`/api/characters/${c.id}`,{method:'DELETE',token:beto.token})).status,404);
    assert.equal((await request('/api/characters',{token:beto.token})).data.length,0);
    assert.equal((await request('/api/characters',{method:'POST',token,body:{name:'Inválido',classId,userId:beto.user.id}})).status,400);
    const path=`/api/characters/${c.id}/prepared-spells/2`;
    assert.equal((await request(path,{method:'PUT',token})).status,200);
    assert.equal((await request(path,{method:'PUT',token})).status,200);
    assert.equal((await request(`/api/characters/${c.id}/prepared-spells`,{token})).data.length,1);
    assert.equal((await request(path,{method:'PUT',token:beto.token})).status,404);
    const wrong=(await db.prepare('SELECT spell_id AS id FROM class_spells WHERE class_id<>? AND spell_id NOT IN (SELECT spell_id FROM class_spells WHERE class_id=?) LIMIT 1').get(classId,classId)).id;
    assert.equal((await request(`/api/characters/${c.id}/prepared-spells/${wrong}`,{method:'PUT',token})).status,422);
    const annotated=await request(`/api/spells?name=moribundos&characterId=${c.id}`,{token});
    assert.equal(annotated.data[0].isPrepared,true);assert.equal(annotated.data[0].canPrepare,true);
    assert.equal((await request(`/api/spells?characterId=${c.id}`,{token:beto.token})).status,404);
  });
  await t.test('compêndio privado, nova classe e extensão de magia oficial',async()=>{
    privateSource=(await request('/api/sources',{method:'POST',token,body:{name:'Meu compêndio',kind:'compendium'}})).data;
    const added=await request('/api/classes',{method:'POST',token,body:{name:'Tecnomante',sourceId:privateSource.id}});
    assert.equal(added.status,201);newClass=added.data;
    assert.equal((await request('/api/classes',{token:beto.token})).data.some(x=>x.id===newClass.id),false);
    const link=await request(`/api/classes/${newClass.id}/spells`,{method:'POST',token,body:{spellId:2,sourceId:privateSource.id}});assert.equal(link.status,201);
    assert.equal((await request(`/api/classes/${newClass.id}/spells`,{method:'POST',token,body:{spellId:2,sourceId:privateSource.id}})).status,200);
    assert.equal((await request(`/api/spells?classId=${newClass.id}`,{token})).meta.total,1);
    assert.equal((await request(`/api/spells?classId=${newClass.id}`,{token:beto.token})).status,404);
    assert.equal((await request(`/api/spells/2`,{token:beto.token})).data.classes.some(x=>x.id===newClass.id),false);
    assert.equal((await request('/api/characters',{method:'POST',token:beto.token,body:{name:'Intruso',classId:newClass.id}})).status,404);
    assert.equal((await request(`/api/classes/${classes[0].id}/spells`,{method:'POST',token,body:{spellId:2,sourceId:1}})).status,403);
    assert.equal((await request('/api/sources',{method:'POST',token,body:{name:'Livro falso',kind:'book'}})).status,400);
    assert.equal((await request('/api/sources',{method:'POST',token,body:{name:'Ataque',kind:'homebrew',ownerUserId:beto.user.id}})).status,400);
  });
  await t.test('criação homebrew transacional, isolamento e edição preservando pontuação',async()=>{
    const body={name:'Minha Magia',level:1,schoolId:schools[0].id,components:'V, S, M (uma pena)',castingTime:'Ação',range:'9 metros',duration:'1 minuto',description:'Texto, com vírgulas.\nOutro parágrafo.  ',classIds:[newClass.id]};
    const created=await request('/api/spells',{method:'POST',token,body});assert.equal(created.status,201);newSpell=created.data;
    assert.equal(newSpell.sourceKind,'homebrew');assert.equal(newSpell.ownerUserId,ana.user.id);assert.equal(newSpell.description,body.description);
    assert.equal((await request(`/api/spells/${newSpell.id}`,{token:beto.token})).status,404);
    assert.equal((await request('/api/spells?name=minha',{token:beto.token})).data.some(x=>x.id===newSpell.id),false);
    assert.equal((await request(`/api/spells/${newSpell.id}`,{method:'PATCH',token:beto.token,body:{description:'Ataque'}})).status,404);
    assert.equal((await request('/api/spells/2',{method:'PATCH',token,body:{description:'Modificar livro'}})).status,403);
    const patched=await request(`/api/spells/${newSpell.id}`,{method:'PATCH',token,body:{name:'Magia de Névoa',description:'Descrição, nova.\nSem alteração automática.'}});
    assert.equal(patched.status,200);assert.equal(patched.data.description,'Descrição, nova.\nSem alteração automática.');
    assert.equal((await request('/api/spells?name=nevoa',{token})).data.some(x=>x.id===newSpell.id),true);
    const before=(await db.prepare('SELECT COUNT(*) AS n FROM spells').get()).n;
    assert.equal((await request('/api/spells',{method:'POST',token,body:{...body,name:'Falha',classIds:[99999]}})).status,404);
    assert.equal((await db.prepare('SELECT COUNT(*) AS n FROM spells').get()).n,before);
    assert.equal((await request('/api/spells',{method:'POST',token,body:{...body,level:10}})).status,400);
    assert.equal((await request('/api/spells',{method:'POST',token,body:{...body,imagePath:'javascript:alert(1)'}})).status,400);
    assert.equal((await request('/api/spells',{method:'POST',token,body:{...body,kind:'book'}})).status,400);
  });
  await t.test('troca de classe explícita e lista preparada própria',async()=>{
    const path=`/api/characters/${c.id}`;
    assert.equal((await request(path,{method:'PATCH',token,body:{classId:newClass.id}})).status,409);
    assert.equal((await request(path,{token})).data.classId,c.classId);
    assert.equal((await request(path,{method:'PATCH',token,body:{classId:newClass.id,clearPrepared:true}})).status,200);
    assert.equal((await request(path+'/prepared-spells',{token})).data.length,0);
    assert.equal((await request(path+`/prepared-spells/${newSpell.id}`,{method:'PUT',token})).status,200);
    const detail=(await request(path+'/prepared-spells',{token})).data[0];assert.equal(detail.name,'Magia de Névoa');assert.ok(detail.description);assert.ok(detail.preparedAt);
    assert.equal((await request(path+`/prepared-spells/${newSpell.id}`,{method:'DELETE',token})).status,204);
    assert.equal((await request(path+`/prepared-spells/${newSpell.id}`,{method:'DELETE',token})).status,204);
    assert.equal((await request(path+'/prepared-spells/2',{method:'PUT',token})).status,200);
    assert.equal((await request(path,{method:'DELETE',token})).status,204);
    assert.equal((await db.prepare('SELECT COUNT(*) AS n FROM prepared_spells WHERE character_id=?').get(c.id)).n,0);
  });
  await t.test('expiração e revogação de sessão',async()=>{
    const logout=await request('/api/auth/logout',{method:'POST',token});assert.equal(logout.status,204);
    assert.equal((await request('/api/auth/me',{token})).status,401);
    (await db.prepare('UPDATE sessions SET expires_at=0 WHERE user_id=?').run(beto.user.id));
    assert.equal((await request('/api/auth/me',{token:beto.token})).status,401);
    if (!process.env.TEST_POSTGRES) assert.equal((await db.prepare('PRAGMA integrity_check').get()).integrity_check,'ok');
    if (!process.env.TEST_POSTGRES) assert.deepEqual((await db.prepare('PRAGMA foreign_key_check').all()),[]);
  });
});

test('JSON, CORS, limites de corpo e métodos HTTP',async t=>{
  const f=await fixture();t.after(f.close);const auth=await f.register('teste');
  assert.equal((await f.request('/api/spells',{token:auth.token,headers:{Origin:'https://evil.example'}})).status,403);
  const cors=await fetch(f.base+'/api/spells',{method:'OPTIONS',headers:{Origin:'http://localhost:5173'}});
  assert.equal(cors.status,204);assert.equal(cors.headers.get('Access-Control-Allow-Origin'),'http://localhost:5173');
  assert.equal((await f.request('/api/spells',{method:'DELETE',token:auth.token})).status,405);
  const invalid=await fetch(f.base+'/api/auth/register',{method:'POST',headers:{'Content-Type':'application/json'},body:'{'});assert.equal(invalid.status,400);
  const wrong=await fetch(f.base+'/api/auth/register',{method:'POST',headers:{'Content-Type':'text/plain'},body:'{}'});assert.equal(wrong.status,415);
  const huge=await fetch(f.base+'/api/auth/register',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({description:'x'.repeat(270000)})});assert.equal(huge.status,413);
});

test('limite de tentativas de autenticação',async t=>{
  const f=await fixture({authLimit:1});t.after(f.close);
  assert.equal((await f.request('/api/auth/login',{method:'POST',body:{}})).status,400);
  assert.equal((await f.request('/api/auth/register',{method:'POST',body:{}})).status,429);
});

test('inicialização e reabertura não duplicam catálogo; sessões sobrevivem',async()=>{
  const dir=mkdtempSync(join(tmpdir(),'magias-api-')),path=join(dir,'test.sqlite');
  try{
    let db=openDatabase(path);
    assert.equal((await db.prepare('SELECT COUNT(*) AS n FROM spells').get()).n,392);
    (await db.prepare("INSERT INTO users(name,email,password_hash) VALUES('Persistente','p@example.test','hash')").run());
    (await db.prepare("INSERT INTO sessions(token_hash,user_id,expires_at,created_at) VALUES('hash-de-teste',1,?,?)").run(Date.now()+3600000,Date.now()));
    db.prepare("INSERT INTO characters(id,name,user_id,class_id) VALUES(1,'Persistente',1,2)").run();
    db.prepare('INSERT INTO character_spell_slots(character_id,level,total,used) VALUES(1,1,4,2)').run();db.close();
    db=openDatabase(path);assert.equal((await db.prepare('SELECT COUNT(*) AS n FROM spells').get()).n,392);
    assert.equal((await db.prepare('SELECT COUNT(*) AS n FROM class_spells').get()).n,1068);
    assert.equal((await db.prepare('SELECT COUNT(*) AS n FROM users').get()).n,1);
    assert.equal(db.prepare('SELECT used FROM character_spell_slots WHERE character_id=1 AND level=1').get().used,2);
    assert.equal((await db.prepare('SELECT COUNT(*) AS n FROM sessions').get()).n,1);assert.equal((await db.prepare('PRAGMA user_version').get()).user_version,15);db.close();
  }finally{rmSync(dir,{recursive:true,force:true});}
});

test('migração do catálogo existente da versão 1 preserva os dados',async()=>{
  const dir=mkdtempSync(join(tmpdir(),'magias-migration-')),path=join(dir,'catalog.sqlite');
  try {
    const {DatabaseSync}=await import('node:sqlite');let db=new DatabaseSync(path);
    db.exec(readFileSync(new URL('../database/001-catalog.sql',import.meta.url),'utf8'));
    db.exec(readFileSync(new URL('../database/seed.sql',import.meta.url),'utf8'));
    const original=(await db.prepare('SELECT description_text FROM spells WHERE id=2').get()).description_text;db.close();
    db=openDatabase(path);assert.equal((await db.prepare('PRAGMA user_version').get()).user_version,15);
    assert.equal((await db.prepare('SELECT description_text FROM spells WHERE id=2').get()).description_text,original);assert.equal((await db.prepare('SELECT COUNT(*) AS n FROM users').get()).n,0);db.close();
  }finally{rmSync(dir,{recursive:true,force:true});}
});


test('conjuração superior, concentração persistida e desfazer atômico e isolado',async t=>{
 const f=await fixture();t.after(f.close);const {request,register,db}=f;
 const ana=await register('casting-ana'),beto=await register('casting-beto'),token=ana.token;
 const id=(await request('/api/characters',{method:'POST',token,body:{name:'Mago',classId:2,level:5}})).data.id;
 const base=`/api/characters/${id}`,slots=Array.from({length:9},(_,i)=>({level:i+1,total:i<3?4:0}));
 await request(base+'/spell-slots',{method:'PUT',token,body:{slots}});
 const candidates=await db.prepare(`SELECT DISTINCT s.id,s.level,s.duration_text AS duration FROM spells s JOIN class_spells cs ON cs.spell_id=s.id WHERE cs.class_id=2 AND s.level=1 AND s.can_upcast=1`).all();
 const focus=candidates.filter(s=>/concentra[cç][aã]o/i.test(s.duration)).slice(0,2),plain=candidates.find(s=>!/concentra[cç][aã]o/i.test(s.duration));
 assert.equal(focus.length,2);assert.ok(plain);
 for(const sp of [...focus,plain])await request(base+`/prepared-spells/${sp.id}`,{method:'PUT',token});
 const cast=(sp,body={})=>request(base+`/prepared-spells/${sp.id}/use`,{method:'POST',token,body});
 const homebrew={name:'Teste de aprimoramento',level:1,schoolId:1,components:'V',castingTime:'Ação',range:'9 metros',duration:'Instantânea',description:'Texto preservado.',canUpcast:true};
 const created=await request('/api/spells',{method:'POST',token,body:homebrew});assert.equal(created.status,201);assert.equal(created.data.canUpcast,true);
 assert.equal((await request(`/api/spells/${created.data.id}`,{method:'PATCH',token,body:{level:0}})).status,400);
 assert.equal((await request('/api/spells',{method:'POST',token,body:{...homebrew,canUpcast:'true'}})).status,400);
 assert.equal((await request('/api/spells',{method:'POST',token,body:{...homebrew,level:0}})).status,400);
 assert.equal((await request(`/api/spells/${created.data.id}`,{method:'PATCH',token,body:{canUpcast:false,level:0}})).data.canUpcast,false);

 const blocked=await db.prepare('SELECT s.id FROM spells s JOIN class_spells cs ON cs.spell_id=s.id WHERE cs.class_id=2 AND s.level=1 AND s.can_upcast=0 LIMIT 1').get();
 await request(base+`/prepared-spells/${blocked.id}`,{method:'PUT',token});
 const denied=await cast(blocked,{slotLevel:2});assert.equal(denied.status,422);assert.equal(denied.error.code,'UPCAST_NOT_ALLOWED');
 assert.equal((await request(base+'/spell-slots',{token})).data[1].used,0);
 const listed=(await request(base+'/prepared-spells',{token})).data;
 assert.equal(listed.find(s=>s.id===blocked.id).canUpcast,false);assert.equal(listed.find(s=>s.id===plain.id).canUpcast,true);
 assert.equal((await cast(plain,{slotLevel:0})).status,400);
 assert.equal((await cast(plain,{slotLevel:10})).status,400);
 assert.equal((await cast(plain,{slotLevel:4})).status,409);
 const first=await cast(focus[0],{slotLevel:2});assert.equal(first.status,200);assert.equal(first.data.slot.level,2);assert.equal(first.data.slot.used,1);
 assert.equal(first.data.concentration.spellId,focus[0].id);
 assert.equal((await request(base+'/casting',{token})).data.concentration.spellId,focus[0].id);
 assert.equal((await cast(focus[1],{slotLevel:3})).status,409);
 assert.equal((await request(base+'/spell-slots',{token})).data[2].used,0);
 const second=await cast(focus[1],{slotLevel:3,replaceConcentration:true});assert.equal(second.status,200);assert.equal(second.data.concentration.spellId,focus[1].id);
 assert.equal((await request(base+'/casting/undo',{method:'POST',token:beto.token,body:{useId:second.data.lastUse.id}})).status,404);
 const undo=await request(base+'/casting/undo',{method:'POST',token,body:{useId:second.data.lastUse.id}});
 assert.equal(undo.status,200);assert.equal(undo.data.slot.used,0);assert.equal(undo.data.concentration.spellId,focus[0].id);
 assert.equal((await request(base+'/casting/undo',{method:'POST',token,body:{useId:second.data.lastUse.id}})).status,409);
 const regular=await cast(plain);assert.equal(regular.data.concentration.spellId,focus[0].id);
 await request(base+'/spell-slots/1',{method:'PATCH',token,body:{action:'recover'}});
 assert.equal((await request(base+'/casting/undo',{method:'POST',token,body:{useId:regular.data.lastUse.id}})).status,409);
 const concurrent=await Promise.all([cast(plain),cast(plain)]);assert.ok(concurrent.every(r=>r.status===200));
 const latest=(await request(base+'/casting',{token})).data.lastUse;
 const undos=await Promise.all([0,1].map(()=>request(base+'/casting/undo',{method:'POST',token,body:{useId:latest.id}})));
 assert.deepEqual(undos.map(r=>r.status).sort(),[200,409]);
 assert.equal((await request(base+'/concentration',{method:'DELETE',token:beto.token})).status,404);
 const ended=await request(base+'/concentration',{method:'DELETE',token});assert.equal(ended.data.concentration,null);assert.equal(ended.data.lastUse,null);
});


test('atributos de conjuração: cálculos, evolução, validação e isolamento',async t=>{
 const f=await fixture();t.after(f.close);const {request,register}=f;
 const ana=await register('magic-stats-ana'),beto=await register('magic-stats-beto'),token=ana.token;
 const created=await request('/api/characters',{method:'POST',token,body:{name:'Mago',classId:2,level:5,spellcastingAbility:'int',spellcastingScore:16}});
 assert.equal(created.status,201);const id=created.data.id,path=`/api/characters/${id}`;
 assert.equal(created.data.proficiencyBonus,3);assert.equal(created.data.spellcastingModifier,3);assert.equal(created.data.spellSaveDc,14);assert.equal(created.data.spellAttackBonus,6);
 const listed=(await request('/api/characters',{token})).data.find(c=>c.id===id);assert.equal(listed.spellSaveDc,14);
 const leveled=await request(path,{method:'PATCH',token,body:{level:9}});assert.equal(leveled.data.proficiencyBonus,4);assert.equal(leveled.data.spellSaveDc,15);
 const negative=await request(path,{method:'PATCH',token,body:{spellcastingScore:7}});assert.equal(negative.data.spellcastingModifier,-2);assert.equal(negative.data.spellAttackBonus,2);
 for(const body of [{spellcastingScore:0},{spellcastingScore:31},{spellcastingScore:16.5},{spellcastingAbility:'invalid'},{spellcastingScore:null},{spellcastingAbility:null}])assert.equal((await request(path,{method:'PATCH',token,body})).status,400);
 assert.equal((await request(path,{token:beto.token})).status,404);
 assert.equal((await request(path,{method:'PATCH',token:beto.token,body:{spellcastingScore:20}})).status,404);
 const clear=await request(path,{method:'PATCH',token,body:{spellcastingAbility:null,spellcastingScore:null}});assert.equal(clear.data.spellSaveDc,null);assert.equal(clear.data.spellAttackBonus,null);assert.equal(clear.data.proficiencyBonus,4);
 const existing=await request('/api/characters',{method:'POST',token,body:{name:'Sem atributo',classId:2}});assert.equal(existing.data.spellcastingAbility,null);assert.equal(existing.data.spellcastingModifier,null);
 for(const level of [1,4,5,8,9,12,13,16,17,20]){const r=await request(path,{method:'PATCH',token,body:{level,spellcastingAbility:'cha',spellcastingScore:20}});assert.equal(r.data.proficiencyBonus,2+Math.floor((level-1)/4));assert.equal(r.data.spellSaveDc,13+r.data.proficiencyBonus);}
});


test('48 subclasses oficiais: poderes por nível, magias automáticas, escolhas, terreno e isolamento',async t=>{
 const f=await fixture();t.after(f.close);const {request,register,db}=f;
 const ana=await register('subclass-ana'),beto=await register('subclass-beto'),token=ana.token;
 const classes=(await request('/api/classes',{token})).data;
 let count=0;
 for(const cl of classes.filter(c=>c.name!=='Artífice')){const r=await request(`/api/classes/${cl.id}/subclasses`,{token});assert.equal(r.status,200);assert.equal(r.data.length,4,cl.name);count+=r.data.length;}
 assert.equal(count,48);assert.equal((await db.prepare('SELECT COUNT(*) AS n FROM subclass_features WHERE subclass_id<=48').get()).n,241);
 assert.ok((await db.prepare("SELECT description FROM subclass_features WHERE subclass_id=32 AND level=3 AND name='Superioridade em Combate'").get()).description.includes('Opções de Manobra'));
 assert.ok((await db.prepare("SELECT description FROM subclass_features WHERE subclass_id=24 AND level=3 AND name='Surto de Magia Selvagem'").get()).description.includes('1d100 Efeito'));
 assert.ok((await db.prepare("SELECT description FROM subclass_features WHERE subclass_id=27 AND level=3 AND name='Companheiro Primal'").get()).description.includes('Fera da Terra\nFera Média'));

 assert.equal((await db.prepare("SELECT COUNT(*) AS n FROM sources WHERE kind='homebrew'").get()).n,0);
 const create=(name,classId,subclassId,level=3,extra={})=>request('/api/characters',{method:'POST',token,body:{name,classId,subclassId,level,...extra}});
 assert.equal((await create('Inválido',2,13,2)).status,422);assert.equal((await create('Classe errada',3,13)).status,422);
 const war=(await create('Guerra',2,13)).data;assert.equal(war.subclassName,'Domínio da Guerra');
 const base=`/api/characters/${war.id}`;
 let prepared=(await request(base+'/prepared-spells',{token})).data;assert.equal(prepared.length,4);assert.ok(prepared.every(s=>s.alwaysPrepared&&s.subclassGrant));
 assert.equal((await request('/api/characters',{token})).data.find(c=>c.id===war.id).preparedCount,4);
 assert.equal((await request(base+`/prepared-spells/${prepared[0].id}`,{method:'DELETE',token})).status,409);
 const features=(await request(base+'/subclass',{token})).data.features;assert.ok(features.some(f=>f.unlocked));assert.ok(features.some(f=>!f.unlocked));
 assert.equal((await request(base+'/subclass',{token:beto.token})).status,404);
 await request(base+'/spell-slots/1',{method:'PATCH',token,body:{total:2}});
 const first=prepared.find(s=>s.level===1);assert.equal((await request(base+`/prepared-spells/${first.id}/use`,{method:'POST',token})).status,200);
 await request(base,{method:'PATCH',token,body:{level:5}});prepared=(await request(base+'/prepared-spells',{token})).data;assert.equal(prepared.length,6);
 const granted=(await request(`/api/spells?characterId=${war.id}&classId=2&name=Manto%20do%20Cruzado`,{token})).data;assert.equal(granted.length,1);assert.equal(granted[0].alwaysPrepared,true);assert.equal(granted[0].isPrepared,true);
 await request(base,{method:'PATCH',token,body:{level:3}});assert.equal((await request(base+'/prepared-spells',{token})).data.length,4);
 assert.equal((await request(`/api/spells?characterId=${war.id}&classId=2&name=Manto%20do%20Cruzado`,{token})).data.length,0);
 const land=(await create('Terra',3,18,3,{subclassVariant:'polar'})).data;
 let landSpells=(await request(`/api/characters/${land.id}/prepared-spells`,{token})).data;assert.ok(landSpells.some(s=>s.name==='Raio de Gelo'));assert.ok(!landSpells.some(s=>s.name==='Raio de Fogo'));
 assert.equal((await request(`/api/characters/${land.id}`,{method:'PATCH',token,body:{subclassVariant:'inexistente'}})).status,400);
 await request(`/api/characters/${land.id}`,{method:'PATCH',token,body:{subclassVariant:'arido'}});landSpells=(await request(`/api/characters/${land.id}/prepared-spells`,{token})).data;assert.ok(landSpells.some(s=>s.name==='Raio de Fogo'));assert.ok(!landSpells.some(s=>s.name==='Raio de Gelo'));
 const fighterClass=classes.find(c=>c.name==='Guerreiro').id;const ek=(await create('Cavaleiro',fighterClass,30)).data;
 const choices=await db.prepare('SELECT ss.spell_id AS id FROM subclass_spells ss JOIN spells s ON s.id=ss.spell_id WHERE ss.subclass_id=30 AND s.level=1 LIMIT 4').all();
 const statuses=await Promise.all(choices.map(s=>request(`/api/characters/${ek.id}/prepared-spells/${s.id}`,{method:'PUT',token})));assert.deepEqual(statuses.map(r=>r.status).sort(),[200,200,200,409]);
 assert.equal((await request(`/api/characters/${ek.id}/prepared-spells`,{token})).data.length,3);
 const high=(await db.prepare('SELECT spell_id AS id FROM subclass_spells WHERE subclass_id=30 AND min_level=13 LIMIT 1').get()).id;
 assert.equal((await request(`/api/characters/${ek.id}/prepared-spells/${high}`,{method:'PUT',token})).status,422);
 assert.equal((await request(`/api/spells?characterId=${ek.id}&classId=${fighterClass}&limit=500`,{token})).data.some(s=>s.id===choices[0].id),true);
 await request(`/api/characters/${ek.id}`,{method:'PATCH',token,body:{subclassId:29}});assert.equal((await request(`/api/characters/${ek.id}/prepared-spells`,{token})).data.length,0);
 assert.equal((await db.prepare('SELECT COUNT(*) AS n FROM character_subclass_prepared WHERE character_id=?').get(ek.id)).n,0);
 assert.equal((await request(`/api/characters/${ek.id}/prepared-spells/${choices[0].id}/use`,{method:'POST',token})).status,422);
 const lore=(await create('Conhecimento',1,7,6)).data;
 const loreChoices=await db.prepare('SELECT ss.spell_id AS id FROM subclass_spells ss WHERE ss.subclass_id=7 AND ss.min_level<=6 AND NOT EXISTS(SELECT 1 FROM class_spells cs WHERE cs.class_id=1 AND cs.spell_id=ss.spell_id) LIMIT 3').all();
 const loreResults=await Promise.all(loreChoices.map(s=>request(`/api/characters/${lore.id}/prepared-spells/${s.id}`,{method:'PUT',token})));assert.deepEqual(loreResults.map(r=>r.status).sort(),[200,200,409]);
 const div=(await create('Adivinho',5,38,10,{subclassVariant:'invisivel'})).data;assert.ok((await request(`/api/characters/${div.id}/prepared-spells`,{token})).data.some(s=>s.name==='Ver o Invisível'));
 await request(`/api/characters/${div.id}`,{method:'PATCH',token,body:{subclassVariant:'escuro'}});assert.equal((await request(`/api/characters/${div.id}/prepared-spells`,{token})).data.length,0);
 const publicSub=await request('/api/subclasses/30',{token:beto.token});assert.equal(publicSub.status,200);assert.ok(publicSub.data.features.every(f=>f.description.length>0));
 assert.equal((await db.prepare("SELECT COUNT(*) AS n FROM sources WHERE kind='homebrew'").get()).n,0);
});


test('Artífice UA 2024: fonte de teste pública, classe, quatro subclasses, poderes e Servo Homúnculo',async t=>{
 const f=await fixture();t.after(f.close);const {request,register,db}=f;
 const ana=await register('artifice-ana'),beto=await register('artifice-beto'),token=ana.token;
 const art=(await request('/api/classes',{token})).data.find(c=>c.name==='Artífice');assert.ok(art);assert.equal(art.sourceKind,'compendium');assert.match(art.source,/material de teste/);
 const source=await db.prepare('SELECT owner_user_id AS owner FROM sources WHERE id=?').get(art.sourceId);assert.equal(source.owner,null);
 const subs=(await request(`/api/classes/${art.id}/subclasses`,{token})).data;assert.deepEqual(subs.map(s=>s.name).sort(),['Alquimista','Armeiro','Artilheiro','Ferreiro de Batalha'].sort());
 const powers=await request(`/api/classes/${art.id}/features`,{token});assert.equal(powers.data.length,16);assert.ok(powers.data.some(f=>f.name==='Replicar Item Mágico'));
 const list=await request(`/api/spells?classId=${art.id}&limit=500`,{token});assert.equal(list.data.length,81);
 assert.equal(list.data.find(s=>s.name==='Invisibilidade').level,2);assert.ok(!list.data.some(s=>s.name==='Invisibilidade Maior'));
 const servant=list.data.find(s=>s.name==='Servo Homúnculo');assert.ok(servant);assert.equal(servant.level,2);assert.equal(servant.canUpcast,true);
 const spell=(await request(`/api/spells/${servant.id}`,{token:beto.token})).data;assert.match(spell.source,/material de teste/);assert.match(spell.description,/Canalizar Magia/);assert.match(spell.description,/Usando um Espaço de Magia de Círculo Superior/);
 assert.equal((await db.prepare("SELECT COUNT(*) AS n FROM spells WHERE name='Servo Homúnculo'").get()).n,1);
 const create=(name,level,extra={})=>request('/api/characters',{method:'POST',token,body:{name,classId:art.id,level,...extra}});
 const novice=(await create('Aprendiz',1)).data;const novicePowers=(await request(`/api/characters/${novice.id}/subclass`,{token})).data;assert.equal(novicePowers.subclass,null);assert.ok(novicePowers.classFeatures.some(f=>f.name==='Conjuração'&&f.unlocked));assert.ok(novicePowers.classFeatures.some(f=>f.level===20&&!f.unlocked));
 const alchemist=(await create('Alquimista',3,{subclassId:49})).data;
 let prepared=(await request(`/api/characters/${alchemist.id}/prepared-spells`,{token})).data;assert.equal(prepared.length,2);assert.ok(prepared.some(s=>s.name==='Palavra Curativa'));
 await request(`/api/characters/${alchemist.id}`,{method:'PATCH',token,body:{level:15}});prepared=(await request(`/api/characters/${alchemist.id}/prepared-spells`,{token})).data;
 const cauldron=prepared.find(s=>s.name==='Caldeirão Borbulhante de Tasha');assert.ok(cauldron);assert.match(cauldron.grantNote,/sem preparar/i);
 const armorer=(await create('Armeiro',3,{subclassId:50,subclassVariant:'reforcado'})).data;assert.equal(armorer.subclassVariant,'reforcado');assert.equal((await request(`/api/characters/${armorer.id}/prepared-spells`,{token})).data.length,2);
 assert.equal((await request(`/api/characters/${armorer.id}/subclass`,{token:beto.token})).status,404);
 const owner=(await create('Conjurador',5)).data;const path=`/api/characters/${owner.id}`;
 assert.equal((await request(path+`/prepared-spells/${servant.id}`,{method:'PUT',token})).status,200);
 await request(path+'/spell-slots/2',{method:'PATCH',token,body:{total:2}});
 const cast=await request(path+`/prepared-spells/${servant.id}/use`,{method:'POST',token});assert.equal(cast.status,200);assert.equal(cast.data.slot.used,1);
 assert.equal((await request('/api/spells?name=Servo%20Homunculo',{token:beto.token})).meta.total,1);
 assert.equal((await db.prepare("SELECT COUNT(*) AS n FROM sources WHERE kind='homebrew'").get()).n,0);
});


test('75 talentos: catálogo, bônus sem duplicação, magias, limites de usos, desfazer e isolamento',async t=>{
 const f=await fixture();t.after(f.close);const {request,register}=f;const account=await register('talentos-ana'),other=await register('talentos-beto'),token=account.token;
 const first=await request('/api/feats?limit=1',{token});assert.equal(first.meta.total,75);assert.equal(first.data.length,1);
 const next=await request('/api/feats?limit=1&offset=1',{token});assert.notEqual(next.data[0].id,first.data[0].id);
 for(const [category,count] of [['origin',10],['general',43],['fighting',10],['epic',12]])assert.equal((await request('/api/feats?category='+category,{token})).meta.total,count);
 assert.equal((await request('/api/feats?name=Conjurador%20Belico',{token})).data[0].id,20);
 const c=(await request('/api/characters',{method:'POST',token,body:{name:'Conjurador',classId:2,level:5,spellcastingAbility:'int',spellcastingScore:17}})).data;const base=`/api/characters/${c.id}`;
 const add=body=>request(base+'/feats',{method:'POST',token,body});
 assert.equal((await add({featId:20,increases:[{ability:'int',amount:1}]})).status,422);
 const warBody={featId:20,increases:[{ability:'int',amount:1}],confirmPrerequisites:true};const war=await add(warBody);assert.equal(war.status,201);assert.equal(war.data.character.spellcastingScore,17);assert.equal(war.data.character.effectiveSpellcastingScore,18);assert.equal(war.data.character.spellSaveDc,15);assert.equal(war.data.character.concentrationAdvantage,true);
 assert.equal((await request('/api/characters',{token})).data.find(r=>r.id===c.id).spellSaveDc,15);
 assert.equal((await add(warBody)).status,409);
 const update=await request(base+`/feats/${war.data.id}`,{method:'PUT',token,body:warBody});assert.equal(update.status,200);assert.equal(update.data.character.effectiveSpellcastingScore,18);
 assert.equal((await request(base+'/feats',{token:other.token})).status,404);
 assert.equal((await request(base+`/feats/${war.data.id}`,{method:'DELETE',token:other.token})).status,404);
 assert.equal((await request(base+`/feats/${war.data.id}`,{method:'DELETE',token})).status,204);assert.equal((await request(base,{token})).data.spellSaveDc,14);
 assert.equal((await add({featId:48,increases:[{ability:'str',amount:1}]})).status,400);
 const opts=(await request('/api/feats/6/spell-options?classId=5',{token})).data;const cantrips=opts.groups.find(g=>g.id==='cantrips').spells.slice(0,2).map(s=>s.id);const spell=opts.groups.find(g=>g.id==='spell').spells.find(s=>s.name==='Escudo Arcano');assert.ok(spell);
 const initBody={featId:6,castingAbility:'int',classId:5,spellIds:[...cantrips,spell.id]};
 assert.equal((await add({...initBody,spellIds:[...cantrips,999999]})).status,400);
 const initiate=await add(initBody);assert.equal(initiate.status,201);const entryId=initiate.data.id;
 const featRecord=(await request('/api/feats/6',{token})).data;
 const ownedResponse=await request(base+'/feats',{token});assert.equal(ownedResponse.status,200,JSON.stringify(ownedResponse));const ownedDescription=ownedResponse.data.find(f=>f.id===entryId);
 assert.equal(ownedDescription.description,featRecord.description);assert.equal(ownedDescription.source,featRecord.source);assert.equal(ownedDescription.sourcePage,featRecord.sourcePage);
 assert.ok(ownedDescription.description.length>100);
 for(const grant of ownedDescription.spells){const spellRecord=(await request('/api/spells/'+grant.spellId,{token})).data;assert.equal(grant.spellDescription,spellRecord.description);assert.ok(grant.spellDescription.length>0);}
 let prepared=(await request(base+'/prepared-spells',{token})).data;assert.equal(prepared.length,3);assert.ok(prepared.every(s=>s.featGrant&&s.alwaysPrepared));assert.equal(prepared.find(s=>s.id===spell.id).featGrants[0].freeRemaining,1);
 assert.equal((await request(base+`/prepared-spells/${spell.id}`,{method:'DELETE',token})).error.code,'FEAT_ALWAYS_PREPARED');
 const filtered=await request(`/api/spells?classId=2&characterId=${c.id}&name=Escudo%20Arcano`,{token});assert.equal(filtered.data[0].featGrant,true);assert.equal(filtered.data[0].isPrepared,true);
 const use=()=>request(base+`/prepared-spells/${spell.id}/use`,{method:'POST',token,body:{useFeatFree:true,featGrantId:entryId}});
 const cast=await use();assert.equal(cast.status,200);assert.equal(cast.data.freeUse,true);assert.equal(cast.data.slot,null);assert.equal(cast.data.lastUse.freeUse,true);
 assert.equal((await use()).error.code,'FEAT_USES_EXHAUSTED');
 const undo=await request(base+'/casting/undo',{method:'POST',token,body:{useId:cast.data.lastUse.id}});assert.equal(undo.status,200);assert.equal(undo.data.featGrants.find(g=>g.spellId===spell.id).freeRemaining,1);assert.equal(undo.data.slot,null);
 const results=await Promise.all([use(),use()]);assert.deepEqual(results.map(r=>r.status).sort(),[200,409]);
 assert.ok((await request(base+'/spell-slots',{token})).data.every(s=>s.used===0));
 assert.equal((await add(initBody)).status,409);
 await request(base+'/feats/reset',{method:'POST',token});assert.equal((await use()).status,200);
 await request(base+`/feats/${entryId}`,{method:'DELETE',token});assert.equal((await request(base+'/prepared-spells',{token})).data.length,0);
 const feyOptions=(await request('/api/feats/51/spell-options',{token})).data;const selected=feyOptions.groups[0].spells[0].id;
 const fey=await add({featId:51,increases:[{ability:'int',amount:1}],spellIds:[selected]});assert.equal(fey.status,201);prepared=(await request(base+'/prepared-spells',{token})).data;assert.equal(prepared.length,2);assert.ok(prepared.some(s=>s.name==='Passo Nebuloso'));
 await request(base+`/feats/${fey.data.id}`,{method:'DELETE',token});
 const rituals=(await request('/api/feats/21/spell-options',{token})).data.groups[0].spells.slice(0,3).map(s=>s.id);
 const ritual=await add({featId:21,increases:[{ability:'int',amount:1}],spellIds:rituals,confirmPrerequisites:true});assert.equal(ritual.status,201);
 const free=await request(base+`/prepared-spells/${rituals[0]}/use`,{method:'POST',token,body:{useFeatFree:true,featGrantId:ritual.data.id}});assert.equal(free.status,200);assert.ok(free.data.featGrants.every(g=>g.freeRemaining===0));
 assert.equal((await request(base+`/prepared-spells/${rituals[1]}/use`,{method:'POST',token,body:{useFeatFree:true,featGrantId:ritual.data.id}})).status,409);
 await request(base+'/feats/reset',{method:'POST',token});
 const outside=(await request('/api/spells?name=Purificar%20Alimentos',{token})).data[0];assert.ok(!rituals.includes(outside.id));
 assert.equal((await request(base+`/prepared-spells/${outside.id}`,{method:'PUT',token})).status,200);
 const rapid=await request(base+`/prepared-spells/${outside.id}/use`,{method:'POST',token,body:{useFeatFree:true,featGrantId:ritual.data.id}});assert.equal(rapid.status,200);assert.equal(rapid.data.freeUse,true);

 await request(base,{method:'PATCH',token,body:{level:9}});assert.equal((await request(base+'/feats',{token})).data[0].missingSpellChoices,1);
 await request(base+`/feats/${ritual.data.id}`,{method:'DELETE',token});
 const asi=await add({featId:17,increases:[{ability:'int',amount:2}]});assert.equal(asi.status,201);assert.equal(asi.data.character.effectiveSpellcastingScore,19);
 const asi2=await add({featId:17,increases:[{ability:'int',amount:2}]});assert.equal(asi2.data.character.effectiveSpellcastingScore,20);assert.equal(asi2.data.character.spellcastingScore,17);
 assert.equal((await add({featId:67,increases:[{ability:'int',amount:1}],confirmPrerequisites:true})).status,422);
 await request(base,{method:'PATCH',token,body:{level:19}});const epic=await add({featId:67,increases:[{ability:'int',amount:1}],confirmPrerequisites:true});assert.equal(epic.status,201);assert.equal(epic.data.character.effectiveSpellcastingScore,21);
 await request(base,{method:'PATCH',token,body:{level:18}});assert.equal((await request(base,{token})).data.effectiveSpellcastingScore,20);
});


test('Dádiva da Recordação de Magia: 1d4, preservação do espaço e desfazer sem duplicar recursos',async t=>{
 const f=await fixture({rollD4:()=>4});t.after(f.close);const token=(await f.register('recordacao')).token;
 const c=(await f.request('/api/characters',{method:'POST',token,body:{name:'Mago épico',classId:5,level:19,spellcastingAbility:'int',spellcastingScore:19}})).data;const path=`/api/characters/${c.id}`;
 const feat=await f.request(path+'/feats',{method:'POST',token,body:{featId:67,increases:[{ability:'int',amount:1}],confirmPrerequisites:true}});assert.equal(feat.status,201);assert.equal(feat.data.character.spellRecall,true);
 const shield=(await f.request('/api/spells?name=Escudo%20Ardente',{token})).data[0];await f.request(path+`/prepared-spells/${shield.id}`,{method:'PUT',token});await f.request(path+'/spell-slots/4',{method:'PATCH',token,body:{total:1}});
 const cast=await f.request(path+`/prepared-spells/${shield.id}/use`,{method:'POST',token});assert.equal(cast.status,200);assert.deepEqual(cast.data.spellRecall,{roll:4,level:4,retained:true});assert.equal(cast.data.slot.used,0);assert.equal(cast.data.lastUse.slotSpent,false);
 const undo=await f.request(path+'/casting/undo',{method:'POST',token,body:{useId:cast.data.lastUse.id}});assert.equal(undo.status,200);assert.equal(undo.data.slot.used,0);
 const fire=(await f.request('/api/spells?name=Bola%20de%20Fogo',{token})).data[0];await f.request(path+`/prepared-spells/${fire.id}`,{method:'PUT',token});await f.request(path+'/spell-slots/3',{method:'PATCH',token,body:{total:1}});
 const spent=await f.request(path+`/prepared-spells/${fire.id}/use`,{method:'POST',token});assert.equal(spent.data.spellRecall.retained,false);assert.equal(spent.data.slot.used,1);
 assert.equal((await f.request(path+`/prepared-spells/${fire.id}/use`,{method:'POST',token})).status,409);
});

test('ficha integrada: seis atributos, perícias, espécies, poderes, conflitos e isolamento',async t=>{
 const f=await fixture();t.after(f.close);const {request,register}=f;const user=await register('ficha-ana'),other=await register('ficha-beto'),token=user.token;
 const classes=(await request('/api/classes',{token})).data;
 const fighter=classes.find(c=>c.name==='Guerreiro');const c=(await request('/api/characters',{method:'POST',token,body:{name:'Guerreiro',classId:fighter.id,level:5}})).data;
 const path=`/api/characters/${c.id}/sheet`;const initial=(await request(path,{token})).data;assert.equal(initial.abilities.length,6);assert.equal(initial.skills.length,18);assert.equal(initial.abilities[0].modifier,null);assert.deepEqual(initial.savingThrows,['str','con']);
 const species=(await request('/api/species',{token})).data;assert.equal(species.length,10);assert.ok(species.every(s=>s.description.length>500&&s.sourcePage>=186));
 const powers=(await request(`/api/characters/${c.id}/subclass`,{token})).data;assert.ok(powers.classFeatures.some(p=>p.name==='Ataque Extra'&&p.unlocked));assert.ok(powers.classFeatures.some(p=>p.name==='Dois Ataques Extras'&&!p.unlocked));
 for(const cls of classes){const p=(await request(`/api/classes/${cls.id}/features`,{token})).data;if(cls.ownerUserId===undefined)assert.ok(p.length>0,cls.name);}
 const body={revision:0,abilities:{str:18,dex:14,con:16,int:10,wis:12,cha:8},skills:{athletics:1,perception:2},savingThrows:['str','con'],speciesId:species.find(s=>s.name==='Golias').id,choices:{size:'Médio',variant:'Gigante do Gelo'},notes:'Ficha de teste.'};
 const save=await request(path,{method:'PUT',token,body});assert.equal(save.status,200);assert.equal(save.data.revision,1);assert.equal(save.data.speed,10.5);assert.equal(save.data.skills.find(s=>s.id==='athletics').bonus,7);assert.equal(save.data.skills.find(s=>s.id==='perception').bonus,7);assert.equal(save.data.passivePerception,17);
 assert.equal((await request(path,{method:'PUT',token,body})).status,409);assert.equal((await request(path,{token:other.token})).status,404);assert.equal((await request(path,{method:'PUT',token:other.token,body})).status,404);
 const bad=await request(path,{method:'PUT',token,body:{...body,revision:1,abilities:{...body.abilities,str:31}}});assert.equal(bad.status,400);assert.equal((await request(path,{token})).data.revision,1);
 assert.equal((await request(path,{method:'PUT',token,body:{...body,revision:1,choices:{size:'Médio',variant:'Inválida'}}})).status,400);
 const elf=species.find(s=>s.name==='Elfo');const elfBody={...body,revision:1,speciesId:elf.id,choices:{size:'Médio',variant:'Drow',castingAbility:'int'}};assert.equal((await request(path,{method:'PUT',token,body:elfBody})).data.darkvision,36);
 const mageClass=classes.find(c=>c.name==='Mago');const mage=(await request('/api/characters',{method:'POST',token,body:{name:'Mago',classId:mageClass.id,level:5,spellcastingAbility:'int',spellcastingScore:17}})).data;const magePath=`/api/characters/${mage.id}/sheet`;assert.equal((await request(magePath,{token})).data.abilities.find(a=>a.id==='int').base,17);
 await request(`/api/characters/${mage.id}/feats`,{method:'POST',token,body:{featId:20,increases:[{ability:'int',amount:1}],confirmPrerequisites:true}});
 const mageSheet=await request(magePath,{method:'PUT',token,body:{...body,abilities:{...body.abilities,int:18},speciesId:null,choices:{}}});assert.equal(mageSheet.status,200);assert.equal(mageSheet.data.abilities.find(a=>a.id==='int').effective,19);assert.equal((await request(`/api/characters/${mage.id}`,{token})).data.spellcastingScore,18);
 await request(`/api/characters/${mage.id}`,{method:'PATCH',token,body:{spellcastingScore:20}});assert.equal((await request(magePath,{token})).data.abilities.find(a=>a.id==='int').base,20);
 const concurrent=await Promise.all([0,1].map(()=>request(path,{method:'PUT',token,body:{...elfBody,revision:2}})));assert.deepEqual(concurrent.map(r=>r.status).sort(),[200,409]);
});

test('estado de jogo: vida, temporários, escudo, inspiração, morte e revisões independentes',async t=>{
 const f=await fixture();t.after(f.close);const {request,register}=f;const a=await register('vida-ana'),b=await register('vida-beto'),token=a.token;
 const c=(await request('/api/characters',{method:'POST',token,body:{name:'Arden',classId:2,level:5}})).data;const path=`/api/characters/${c.id}/combat`,sheetPath=`/api/characters/${c.id}/sheet`;
 assert.equal((await request(sheetPath,{token})).data.combat.currentHp,null);
 assert.equal((await request(path,{method:'PATCH',token,body:{revision:0,currentHp:0}})).status,400);
 const start=await request(path,{method:'PATCH',token,body:{revision:0,maxHp:30}});assert.equal(start.status,200);assert.equal(start.data.currentHp,30);assert.equal(start.data.revision,1);
 const state=await request(path,{method:'PATCH',token,body:{revision:1,currentHp:-2,temporaryHp:8,shield:true,inspiration:true}});assert.equal(state.data.currentHp,-2);assert.equal(state.data.temporaryHp,8);assert.equal(state.data.shield,true);assert.equal(state.data.inspiration,true);
 assert.equal((await request(path,{method:'PATCH',token,body:{revision:1,shield:false}})).status,409);
 assert.equal((await request(path,{method:'PATCH',token,body:{revision:2,deathSuccesses:2,deathFailures:1}})).status,200);
 assert.equal((await request(path,{method:'PATCH',token,body:{revision:3,deathSuccesses:3,deathFailures:3}})).status,400);
 const heal=await request(path,{method:'PATCH',token,body:{revision:3,currentHp:5}});assert.equal(heal.data.deathSuccesses,0);assert.equal(heal.data.deathFailures,0);assert.equal(heal.data.temporaryHp,8);
 assert.equal((await request(path,{method:'PATCH',token,body:{revision:4,deathSuccesses:1}})).status,400);
 for(const bad of [{currentHp:31},{temporaryHp:-1},{shield:1},{inspiration:'true'},{deathFailures:4},{maxHp:0}])assert.equal((await request(path,{method:'PATCH',token,body:{revision:4,...bad}})).status,400);
 assert.equal((await request(path,{method:'PATCH',token:b.token,body:{revision:4,currentHp:0}})).status,404);
 const concurrent=await Promise.all([0,1].map(()=>request(path,{method:'PATCH',token,body:{revision:4,inspiration:false}})));assert.deepEqual(concurrent.map(r=>r.status).sort(),[200,409]);
 const before=(await request(sheetPath,{token})).data;assert.equal(before.revision,0);const body={revision:0,maxHp:4,abilities:{},skills:{},savingThrows:[],speciesId:null,choices:{},notes:''};
 const save=await request(sheetPath,{method:'PUT',token,body});assert.equal(save.status,200);assert.equal(save.data.combat.maxHp,4);assert.equal(save.data.combat.currentHp,4);assert.equal(save.data.combat.temporaryHp,8);assert.equal(save.data.combat.shield,true);
 const row=(await request(sheetPath,{token})).data;assert.equal(row.combat.currentHp,4);assert.equal(row.revision,1);
 const failed=await request(sheetPath,{method:'PUT',token,body:{...body,revision:1,maxHp:0,notes:'Não salvar'}});assert.equal(failed.status,400);assert.equal((await request(sheetPath,{token})).data.revision,1);
});

test('características de espécie: dez espécies, linhagem, nível, magias e isolamento',async t=>{
 const f=await fixture();t.after(f.close);const {request,register}=f;const a=await register('especie-ana'),b=await register('especie-beto'),token=a.token;
 const c=(await request('/api/characters',{method:'POST',token,body:{name:'Heranças',classId:2,level:1}})).data,base=`/api/characters/${c.id}`;
 assert.equal((await request(base+'/species',{token})).data.species,null);assert.equal((await request(base+'/species',{token:b.token})).status,404);
 const species=(await request('/api/species',{token})).data;const gnomo=species.find(s=>s.name==='Gnomo');assert.deepEqual(gnomo.rules.variants,['Gnomo do Bosque','Gnomo das Rochas']);
 let revision=0;
 async function choose(s,variant=''){const r=await request(base+'/sheet',{method:'PUT',token,body:{revision,abilities:{},skills:{},savingThrows:[],speciesId:s.id,choices:{size:s.rules.sizeOptions[0],variant},notes:''}});assert.equal(r.status,200);revision=r.data.revision;return (await request(base+'/species',{token})).data;}
 for(const s of species)for(const variant of (s.rules.variants.length?s.rules.variants:[''])){const result=await choose(s,variant);assert.ok(result.features.length>1,s.name);assert.ok(result.features.every(f=>!f.variant||f.variant===variant));for(const feature of result.features){assert.equal(feature.unlocked,feature.minLevel<=1);for(const spell of feature.spells)assert.ok(spell.spellId,spell.name);}}
 const elf=species.find(s=>s.name==='Elfo');let result=await choose(elf,'Drow');assert.ok(result.features.some(f=>f.name==='Drow — Herança'&&f.unlocked));assert.ok(!result.features.some(f=>f.variant==='Alto Elfo'));assert.ok(result.features.some(f=>f.minLevel===3&&!f.unlocked&&f.spells[0].name==='Fogo das Fadas'));assert.ok(result.features.some(f=>f.minLevel===5&&!f.unlocked&&f.spells[0].name==='Escuridão'));
 await request(base,{method:'PATCH',token,body:{level:5}});revision=(await request(base+'/sheet',{token})).data.revision;result=(await request(base+'/species',{token})).data;assert.ok(result.features.every(f=>f.unlocked));
 result=await choose(species.find(s=>s.name==='Draconato'),'Ouro');assert.ok(result.features.some(f=>f.name==='Voo Dracônico'&&f.unlocked));
 result=await choose(gnomo,'Gnomo do Bosque');assert.ok(result.features.some(f=>f.name==='Gnomo do Bosque'&&f.spells.some(s=>s.name==='Falar com Animais')));assert.ok(!result.features.some(f=>f.name==='Gnomo das Rochas'));
 assert.equal((await request('/api/characters',{token:b.token})).data.length,0);
});

test('vida em lote: hpDelta atômico, limites, revisão e rejeição de campos conflitantes',async t=>{
 const f=await fixture();t.after(f.close);const {request,register}=f;const {token}=await register('vida-lote');const c=(await request('/api/characters',{method:'POST',token,body:{name:'Fila',classId:2,level:5}})).data,path=`/api/characters/${c.id}/combat`;
 assert.equal((await request(path,{method:'PATCH',token,body:{revision:0,hpDelta:-1}})).status,400);
 assert.equal((await request(path,{method:'PATCH',token,body:{revision:0,maxHp:40,currentHp:20}})).status,200);
 const step=await request(path,{method:'PATCH',token,body:{revision:1,hpDelta:-6}});assert.equal(step.status,200);assert.equal(step.data.currentHp,14);assert.equal((await request(path,{method:'PATCH',token,body:{revision:1,hpDelta:-6}})).status,409);
 for(const body of [{hpDelta:0.5},{hpDelta:20000},{hpDelta:1,currentHp:20}])assert.equal((await request(path,{method:'PATCH',token,body:{revision:2,...body}})).status,400);
 assert.equal((await request(path,{method:'PATCH',token,body:{revision:2,hpDelta:-14}})).data.currentHp,0);
 await request(path,{method:'PATCH',token,body:{revision:3,deathSuccesses:1}});const heal=await request(path,{method:'PATCH',token,body:{revision:4,hpDelta:5}});assert.equal(heal.data.currentHp,5);assert.equal(heal.data.deathSuccesses,0);
 assert.equal((await request(path,{method:'PATCH',token,body:{revision:5,hpDelta:100}})).data.currentHp,40);assert.equal((await request(path,{method:'PATCH',token,body:{revision:6,hpDelta:-19998}})).data.currentHp,-9999);
});

test('CA manual: escudo comum, mágico, validação e preservação',async t=>{
 const f=await fixture();t.after(f.close);const {request,register}=f;const {token}=await register('armadura');
 const c=(await request('/api/characters',{method:'POST',token,body:{name:'Defesa',classId:2,level:5}})).data,base=`/api/characters/${c.id}`;
 const read=async()=>(await request(base+'/sheet',{token})).data;
 assert.equal((await read()).armorClass,null);
 async function save(fields){const s=await read();return request(base+'/sheet',{method:'PUT',token,body:{revision:s.revision,abilities:{},skills:{},savingThrows:[],speciesId:null,choices:{},notes:'',...fields}});}
 async function shield(value){const s=await read();assert.equal((await request(base+'/combat',{method:'PATCH',token,body:{revision:s.combat.revision,shield:value}})).status,200);}
 assert.equal((await save({baseArmorClass:16,shieldMagicBonus:1})).data.armorClass,16);
 await shield(true);assert.equal((await read()).armorClass,19);
 await shield(false);assert.equal((await read()).armorClass,16);
 await save({shieldMagicBonus:0});await shield(true);assert.equal((await read()).armorClass,18);
 assert.equal((await save({shieldMagicBonus:2})).data.armorClass,20);
 assert.equal((await save({})).data.armorClass,20);
 for(const fields of [{baseArmorClass:0},{baseArmorClass:100},{baseArmorClass:1.5},{shieldMagicBonus:-1},{shieldMagicBonus:100},{shieldMagicBonus:0.5}]){const s=await read();assert.equal((await save(fields)).status,400);assert.equal((await read()).revision,s.revision);}
 assert.equal((await save({baseArmorClass:null})).data.armorClass,null);
 assert.equal((await read()).shieldMagicBonus,2);
});

test('dano no modal: temporários primeiro, restante nos PV e sem repetição',async t=>{
 const f=await fixture();t.after(f.close);const {request,register}=f;const {token}=await register('dano-modal');const c=(await request('/api/characters',{method:'POST',token,body:{name:'Alvo',classId:2,level:5}})).data,path=`/api/characters/${c.id}/combat`;
 assert.equal((await request(path,{method:'PATCH',token,body:{revision:0,damage:5}})).status,400);
 await request(path,{method:'PATCH',token,body:{revision:0,maxHp:40,currentHp:20,temporaryHp:5}});
 const hit=await request(path,{method:'PATCH',token,body:{revision:1,damage:8}});assert.equal(hit.status,200);assert.equal(hit.data.currentHp,17);assert.equal(hit.data.temporaryHp,0);assert.equal((await request(path,{method:'PATCH',token,body:{revision:1,damage:8}})).status,409);
 await request(path,{method:'PATCH',token,body:{revision:2,temporaryHp:10}});const absorbed=await request(path,{method:'PATCH',token,body:{revision:3,damage:4}});assert.equal(absorbed.data.currentHp,17);assert.equal(absorbed.data.temporaryHp,6);
 const zero=await request(path,{method:'PATCH',token,body:{revision:4,damage:23}});assert.equal(zero.data.currentHp,0);assert.equal(zero.data.temporaryHp,0);
 for(const body of [{damage:0},{damage:-1},{damage:1.5},{damage:10000},{damage:1,currentHp:5},{damage:1,hpDelta:-1},{damage:1,temporaryHp:0}])assert.equal((await request(path,{method:'PATCH',token,body:{revision:5,...body}})).status,400);
 assert.equal((await request(path,{method:'PATCH',token,body:{revision:5,damage:9999}})).data.currentHp,-9999);
});
