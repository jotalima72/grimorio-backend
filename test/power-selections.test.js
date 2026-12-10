import test from 'node:test';
import assert from 'node:assert/strict';
import {inProcessApi} from './helpers/in-process-api.js';
import {postgresFixture} from './postgres-fixture.js';
const body=(revision,extra={})=>({revision,abilities:{wis:16,int:14,dex:12},skills:{},savingThrows:[],speciesId:null,choices:{},notes:'Preservar',...extra});
const selection=(item,values)=>({kind:item.kind,itemId:item.id,revision:item.revision,values});
for(const engine of ['sqlite','postgres'])test(engine+': seleções de poderes, espécie, talentos, efeitos e transação',async t=>{
 const f=inProcessApi(t,engine==='postgres'?(await postgresFixture()).adapter:undefined);await f.authenticate('selections-'+engine);const api=f.request;
 const classes=(await api('/api/classes')).data;const cleric=classes.find(c=>c.name==='Clérigo');
 const c=(await api('/api/characters','POST',{name:'Escolhas',classId:cleric.id,level:5})).data,path='/api/characters/'+c.id;
 const preview=await api(path+'/choices?speciesId=7');assert.equal(preview.status,200,JSON.stringify(preview));const human=preview.data.items.find(i=>i.kind==='species'&&i.name==='Hábil'),order=preview.data.items.find(i=>i.name==='Ordem Divina');assert.ok(human);assert.equal(order.groups[0].options.length,2);
 const cantrip=order.groups[1].options[0].id;
 let result=await api(path+'/sheet','PUT',body(0,{speciesId:7,choices:{size:'Médio'},powerSelections:[selection(human,{skill:['perception']}),selection(order,{order:['Taumaturgo'],'extra-cantrip':[cantrip]})]}));assert.equal(result.status,200,JSON.stringify(result));assert.equal(result.data.skills.find(s=>s.id==='perception').rank,1);assert.equal(result.data.skills.find(s=>s.id==='perception').baseRank,0);assert.equal(result.data.skills.find(s=>s.id==='perception').choiceRank,1);
 assert.ok((await api(path+'/prepared-spells')).data.some(s=>s.id===Number(cantrip)&&s.alwaysPrepared));
 const stale=await api(path+'/sheet','PUT',body(1,{speciesId:7,choices:{size:'Médio'},notes:'Não gravar',powerSelections:[selection(human,{skill:['arcana']})]}));assert.equal(stale.status,409);assert.equal((await api(path+'/sheet')).data.notes,'Preservar');assert.equal((await api(path+'/sheet')).data.revision,1);
 const other=(await f.register('selections-other-'+engine)).token;assert.equal((await api(path+'/choices','GET',undefined,other)).status,404);
 const feat=await api(path+'/feats','POST',{featId:5,increases:[],confirmPrerequisites:true});assert.equal(feat.status,201,JSON.stringify(feat));
 let manifest=(await api(path+'/choices')).data;const skilled=manifest.items.find(i=>i.kind==='feat'&&i.name==='Habilidoso');assert.ok(skilled);
 const current=(await api(path+'/sheet')).data;result=await api(path+'/sheet','PUT',body(current.revision,{speciesId:7,choices:{size:'Médio'},powerSelections:[selection(skilled,{proficiencies:['acrobatics','athletics','history']})]}));assert.equal(result.status,200,JSON.stringify(result));assert.equal(result.data.skills.find(s=>s.id==='athletics').rank,1);
 manifest=(await api(path+'/choices')).data;const existing=manifest.items.find(i=>i.id===skilled.id&&i.kind==='feat');for(const bad of [{proficiencies:['athletics','athletics','history']},{proficiencies:['athletics','history','unknown']},null]){const before=(await api(path+'/sheet')).data;const r=await api(path+'/sheet','PUT',body(before.revision,{speciesId:7,choices:{size:'Médio'},powerSelections:[selection(existing,bad)]}));assert.equal(r.status,400,JSON.stringify(r));assert.equal((await api(path+'/sheet')).data.revision,before.revision);}
 const before=(await api(path+'/sheet')).data;result=await api(path+'/sheet','PUT',body(before.revision,{speciesId:4,choices:{size:'Médio',variant:'Drow',castingAbility:'int'}}));assert.equal(result.status,200,JSON.stringify(result));assert.equal(result.data.skills.find(s=>s.id==='perception').rank,0);assert.equal(result.data.skills.find(s=>s.id==='athletics').rank,1);
 assert.equal((await api(path+'/feats/'+skilled.id,'DELETE')).status,204);assert.equal((await api(path+'/sheet')).data.skills.find(s=>s.id==='athletics').rank,0);
 await api(path+'/feats','POST',{featId:5,increases:[],confirmPrerequisites:true});const reacquired=(await api(path+'/choices')).data.items.find(i=>i.kind==='feat'&&i.name==='Habilidoso');assert.deepEqual(reacquired.values,{});assert.equal(reacquired.revision,0);
});
test('catálogo de escolhas cobre 13 classes, 52 subclasses e espécies sem exigir configuração anterior',async t=>{
 const f=inProcessApi(t);await f.authenticate('all-choices');const api=f.request,classes=(await api('/api/classes')).data;assert.equal(classes.length,13);
 for(const cl of classes){const c=(await api('/api/characters','POST',{name:cl.name,classId:cl.id,level:20})).data,path='/api/characters/'+c.id;let result=await api(path+'/choices');assert.equal(result.status,200,cl.name+JSON.stringify(result));assert.ok(result.data.items.some(i=>i.name==='Traços básicos da classe'));
  const species=(await api('/api/species')).data;for(const sp of species)for(const variant of sp.rules.variants.length?sp.rules.variants:['']){const preview=await api(path+'/choices?speciesId='+sp.id+'&variant='+encodeURIComponent(variant));assert.equal(preview.status,200,sp.name+JSON.stringify(preview));}
  const subs=(await api('/api/classes/'+cl.id+'/subclasses')).data;for(const sub of subs){const variant=sub.variants.find(v=>(v.minLevel||3)<=20)?.id||'';result=await api(path+'/choices?subclassId='+sub.id+'&subclassVariant='+encodeURIComponent(variant));assert.equal(result.status,200,sub.name+JSON.stringify(result));}
 }
});
test('invocações e metamagias: limites por nível e pré-requisitos',async t=>{
 const f=inProcessApi(t);await f.authenticate('arcane-options');const api=f.request,classes=(await api('/api/classes')).data;
 const warlock=(await api('/api/characters','POST',{name:'Invocações',classId:classes.find(c=>c.name==='Bruxo').id,level:1})).data,path='/api/characters/'+warlock.id;
 const inv=(await api(path+'/choices')).data.items.find(i=>i.name==='Invocações Místicas');assert.equal(inv.groups[0].count,1);assert.equal(inv.groups[0].options.length,28);
 let result=await api(path+'/sheet','PUT',body(0,{powerSelections:[selection(inv,{invocations:[{id:'mente-mistica',detail:''}]})]}));assert.equal(result.status,200,JSON.stringify(result));
 const fresh=(await api(path+'/choices')).data.items.find(i=>i.name==='Invocações Místicas');for(const value of [[{id:'lamina-sedenta',detail:''}],[null]]){result=await api(path+'/sheet','PUT',body(1,{powerSelections:[selection(fresh,{invocations:value})]}));assert.equal(result.status,400,JSON.stringify(result));}
 const sorc=(await api('/api/characters','POST',{name:'Metamagias',classId:classes.find(c=>c.name==='Feiticeiro').id,level:2})).data;const meta=(await api('/api/characters/'+sorc.id+'/choices')).data.items.find(i=>i.name==='Metamagia');assert.equal(meta.groups[0].count,2);assert.equal(meta.groups[0].options.length,10);
 result=await api('/api/characters/'+sorc.id+'/sheet','PUT',body(0,{powerSelections:[selection(meta,{metamagic:['magia-sutil','magia-acelerada']})]}));assert.equal(result.status,200,JSON.stringify(result));
});

test('Pacto do Tomo seleciona três truques e dois rituais e mantém as escolhas dependentes',async t=>{
 const f=inProcessApi(t);await f.authenticate('tome-choices');const api=f.request,classes=(await api('/api/classes')).data;const c=(await api('/api/characters','POST',{name:'Tomo',classId:classes.find(c=>c.name==='Bruxo').id,level:1})).data,path='/api/characters/'+c.id;
 const inv=(await api(path+'/choices')).data.items.find(i=>i.name==='Invocações Místicas'),cantrips=inv.groups.find(g=>g.id==='tome-cantrips'),rituals=inv.groups.find(g=>g.id==='tome-rituals');assert.ok(cantrips.options.length>=3);assert.ok(rituals.options.length>=2);
 const values={invocations:[{id:'pacto-do-tomo',detail:''}],'tome-cantrips':cantrips.options.slice(0,3).map(s=>s.id),'tome-rituals':rituals.options.slice(0,2).map(s=>s.id)};
 let r=await api(path+'/sheet','PUT',body(0,{powerSelections:[selection(inv,values)]}));assert.equal(r.status,200,JSON.stringify(r));assert.equal((await api(path+'/prepared-spells')).data.length,3);
 const fresh=(await api(path+'/choices')).data.items.find(i=>i.id===inv.id&&i.kind==='class');assert.deepEqual(fresh.values,values);
 r=await api(path+'/sheet','PUT',body(1,{powerSelections:[selection(fresh,{...values,invocations:[{id:'mente-mistica',detail:''}]})]}));assert.equal(r.status,400);assert.equal((await api(path+'/sheet')).data.revision,1);
});

test('talentos de todas as categorias expõem suas escolhas e preservam os editores existentes',async t=>{
 const f=inProcessApi(t);await f.authenticate('all-feat-choices');const api=f.request;const c=(await api('/api/characters','POST',{name:'Talentos',classId:2,level:20})).data;
 f.db.prepare("INSERT INTO character_feats(character_id,feat_id,choices_json,choice_key,acquired_level,notes) SELECT ?,id,'{\"increases\":[],\"spellIds\":[]}', '',19,'' FROM feats").run(c.id);
 const r=await api('/api/characters/'+c.id+'/choices');assert.equal(r.status,200,JSON.stringify(r));assert.equal(r.data.items.filter(i=>i.kind==='feat').length,75);assert.ok(r.data.items.find(i=>i.name==='Músico').groups.some(g=>g.count===3));assert.ok(r.data.items.find(i=>i.name==='Especialista em Perícia').groups.some(g=>g.mode==='expertise'));
});
