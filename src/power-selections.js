import {skills} from './character-sheet.js';
import {choiceRules} from './power-choice-rules.js';
const key=item=>item.kind+':'+item.id;
export function powerSelectionService({get,all,run,fail,object,integer,featureData}){
 async function items(c,preview={}){
  const sheet=await get('SELECT species_id AS speciesId,choices_json AS choicesJson,skills_json AS skillsJson,saves_json AS savesJson FROM character_sheets WHERE character_id=?',c.id);
  const speciesId=preview.speciesId===undefined?sheet?.speciesId:preview.speciesId,variant=preview.variant??(sheet?JSON.parse(sheet.choicesJson).variant??'':'');
  const classItems=await all(`SELECT f.id,f.name,f.description,f.level,src.name AS source,f.source_page AS sourcePage FROM class_features f JOIN sources src ON src.id=f.source_id WHERE f.class_id=? AND f.level<=? AND (src.owner_user_id IS NULL OR src.owner_user_id=?) ORDER BY f.level,f.id`,c.classId,c.level,c.userId);
  const subItems=c.subclassId?await all(`SELECT f.id,f.name,f.description,f.level,src.name AS source,f.source_page AS sourcePage FROM subclass_features f JOIN subclasses sub ON sub.id=f.subclass_id JOIN sources src ON src.id=sub.source_id WHERE sub.id=? AND f.level<=? AND (src.owner_user_id IS NULL OR src.owner_user_id=?) ORDER BY f.level,f.id`,c.subclassId,c.level,c.userId):[];
  const speciesItems=speciesId?await all(`SELECT f.id,f.name,f.description,f.min_level AS level,src.name AS source,f.source_page AS sourcePage FROM species_features f JOIN species s ON s.id=f.species_id JOIN sources src ON src.id=s.source_id WHERE s.id=? AND f.min_level<=? AND (f.variant='' OR f.variant=?) AND (src.owner_user_id IS NULL OR src.owner_user_id=?) ORDER BY f.min_level,f.id`,speciesId,c.level,variant,c.userId):[];
  const featItems=await all(`SELECT cf.id,f.id AS featId,f.name,f.description,cf.acquired_level AS level,src.name AS source,f.source_page AS sourcePage,f.rules_json AS rulesJson,cf.choices_json AS featChoicesJson FROM character_feats cf JOIN feats f ON f.id=cf.feat_id JOIN sources src ON src.id=f.source_id WHERE cf.character_id=? AND cf.acquired_level<=? AND f.min_level<=? ORDER BY cf.id`,c.id,c.level,c.level);
  const data=[{id:1000000+c.classId,kind:'class',name:'Traços básicos da classe',description:'Registre as escolhas dos traços básicos de sua classe e os idiomas adicionais do personagem. Os valores manuais da ficha são preservados.',level:1,source:classItems[0]?.source||c.class,sourcePage:classItems[0]?.sourcePage||null},...classItems.map(f=>({...f,kind:'class'})),...subItems.map(f=>({...f,kind:'subclass'})),...speciesItems.map(f=>({...f,kind:'species'})),...featItems.map(({rulesJson,featChoicesJson,...f})=>({...f,kind:'feat',rules:JSON.parse(rulesJson),featChoices:JSON.parse(featChoicesJson)}))];
  for(const f of data)if(['Estilo de Luta','Estilo de Luta Adicional','Superioridade em Combate'].includes(f.name))f.legacyChoice=await featureData.read(c,f.kind,f.id);
  return {data,sheet};
 }
 async function manifest(c,preview={},full=true){
  const {data,sheet}=await items(c,preview),stored=await all('SELECT item_kind AS kind,item_id AS id,values_json AS json,revision FROM character_power_selections WHERE character_id=?',c.id);
  let spellCatalog;
  const result=[];
  for(const item of data){const rule=choiceRules(item,c);if(!rule.groups.length&&!rule.managed)continue;
   if(full)for(const group of rule.groups){
    if(group.type==='spells'){
     spellCatalog??=await all(`SELECT s.id,s.name,s.level,s.casting_time_text AS castingTime,sc.name AS school,s.description_text AS description FROM spells s JOIN schools sc ON sc.id=s.school_id JOIN sources src ON src.id=s.source_id WHERE src.owner_user_id IS NULL ORDER BY s.search_name`);
     const lists=Array.isArray(group.list)?group.list:[group.list],links=group.list===null?spellCatalog:await all(`SELECT DISTINCT cs.spell_id AS id FROM class_spells cs JOIN classes cl ON cl.id=cs.class_id JOIN sources src ON src.id=cs.source_id WHERE cl.name IN (${lists.map(()=>'?').join(',')}) AND src.owner_user_id IS NULL`,...lists);
     const ids=new Set(links.map(s=>s.id));group.options=spellCatalog.filter(s=>ids.has(s.id)&&(group.level===null?s.level>=(group.minLevel??0)&&s.level<=(group.maxLevel??9):s.level===group.level)&&(!group.school||s.school===group.school)&&(!group.action||/^Ação(?:\s|$)/i.test(s.castingTime))&&(!group.ritual||/ritual/i.test(s.castingTime))).map(s=>({...s,id:String(s.id)}));
    }
    if(group.options)group.options=group.options.map(o=>({...o,eligible:(o.minLevel??1)<=c.level}));
   }
   if(!full)for(const group of rule.groups)if(group.options)group.options=group.options.map(o=>({...o,eligible:(o.minLevel??1)<=c.level}));
   if(full)for(const group of rule.groups)if(group.options){const labels=group.options.filter(o=>!o.description).map(o=>({option:o,at:item.description?.indexOf(o.name+'. ')})).filter(v=>v.at>=0).sort((a,b)=>a.at-b.at);for(let i=0;i<labels.length;i++){const start=labels[i].at+labels[i].option.name.length+2,end=labels[i+1]?.at??item.description.length;labels[i].option.description=item.description.slice(start,end).trim();}}
   const row=stored.find(s=>key(s)===key(item));result.push({...item,...rule,values:row?JSON.parse(row.json):{},revision:row?.revision??0});
  }
  return {items:result,skillRanks:sheet?JSON.parse(sheet.skillsJson):{},savingThrows:sheet?JSON.parse(sheet.savesJson):[]};
 }
 function active(group,values){return !group.when||(Array.isArray(values[group.when.group])&&values[group.when.group].some(v=>(typeof v==='object'?v?.id:v)===group.when.includes));}
 function selectionIds(group,value){return !Array.isArray(value)?[]:group.type==='repeat'?value.map(v=>v?.id):value;}
 function validate(item,values,c,ranks){object(values,item.groups.map(g=>g.id));if(!Object.keys(values).length)return;
  for(const group of item.groups){const value=values[group.id];if(!active(group,values)){if(value!==undefined&&value!==''&&(!Array.isArray(value)||value.length))fail(400,'VALIDATION_ERROR','Uma opção dependente não está disponível.');continue;}
   if(group.type==='text'){if(value!==undefined&&(typeof value!=='string'||value.length>group.maxLength))fail(400,'VALIDATION_ERROR','Texto da escolha inválido.');continue;}
   if(value===undefined){if(group.optional)continue;fail(400,'VALIDATION_ERROR',`Complete a escolha de ${group.label}.`);}if(group.optional&&Array.isArray(value)&&!value.length)continue;
   if(!Array.isArray(value)||value.length>(group.max??group.count??30)||value.length<(group.min??group.count??0))fail(400,'VALIDATION_ERROR',`Confira a quantidade de escolhas de ${group.label}.`);
   if(group.type==='text-list'){if(new Set(value.map(v=>typeof v==='string'?v.trim().toLowerCase():v)).size!==value.length||value.some(v=>typeof v!=='string'||!v.trim()||v.length>group.maxLength))fail(400,'VALIDATION_ERROR','Informe escolhas distintas, com texto válido.');continue;}
   if(group.type==='repeat'&&value.some(v=>!v||typeof v!=='object'||Array.isArray(v)))fail(400,'VALIDATION_ERROR','Registro de invocação inválido.');
   const ids=selectionIds(group,value),seen=new Set();for(const [index,id] of ids.entries()){
    const option=group.options.find(o=>o.id===id);if(!option||option.eligible===false)fail(400,'VALIDATION_ERROR',`Opção inválida ou ainda indisponível em ${group.label}.`);
    if(group.type==='repeat'){const entry=value[index];object(entry,['id','detail']);if(typeof entry.detail!=='string'||entry.detail.length>1000)fail(400,'VALIDATION_ERROR','Detalhes da invocação inválidos.');const unique=option.repeat?id+':'+entry.detail.trim().toLowerCase():id;if(seen.has(unique))fail(400,'VALIDATION_ERROR','Não repita a mesma escolha.');seen.add(unique);if(option.requires?.some(required=>!ids.includes(required)))fail(422,'CHOICE_PREREQUISITE','Uma invocação exige outra invocação ainda não selecionada.');}
    else {if(seen.has(id))fail(400,'VALIDATION_ERROR','Não repita a mesma escolha.');seen.add(id);}
    if(group.requiresProficiency&&(!ranks[id]||ranks[id]>=2))fail(422,'CHOICE_PREREQUISITE','Escolha uma perícia proficiente que ainda não tenha Especialização.');
   }
  }
 }
 function skillEffects(items,initial){const ranks={...initial};for(const item of items){if(item.kind==='feat'&&item.name==='Dádiva da Proficiência em Perícia')for(const {id} of skills)ranks[id]=Math.max(ranks[id]||0,1);for(const g of item.groups){if(!active(g,item.values)||g.type==='text'||g.type==='text-list')continue;for(const id of selectionIds(g,item.values[g.id]||[])){const o=g.options?.find(o=>o.id===id);if(!o||o.eligible===false||(g.count&&selectionIds(g,item.values[g.id]||[]).length>g.count))continue;const effect=o?.effect||g.effect,mode=o?.mode||g.mode;if(effect==='skill'&&mode!=='expertise')ranks[id]=mode==='improve'?Math.min(2,(ranks[id]||0)+1):Math.max(ranks[id]||0,1);}}}return ranks;}
 async function saveMany(c,entries){if(!Array.isArray(entries)||entries.length>150)fail(400,'VALIDATION_ERROR','Lista de escolhas inválida.');if(!entries.length)return;
  const data=await manifest(c),seen=new Set();
  for(const entry of entries){object(entry,['kind','itemId','revision','values']);integer(entry.itemId,'itemId');integer(entry.revision,'revision',0,2147483646);const item=data.items.find(i=>i.kind===entry.kind&&i.id===entry.itemId);if(!item||!item.groups.length)fail(404,'NOT_FOUND','Escolhas deste poder não estão disponíveis para o personagem.');if(seen.has(key(item)))fail(400,'VALIDATION_ERROR','Poder repetido na requisição.');seen.add(key(item));if(item.revision!==entry.revision)fail(409,'POWER_SELECTIONS_CHANGED','As escolhas mudaram em outra aba. Recarregue antes de salvar.');object(entry.values,item.groups.map(g=>g.id));item.values=entry.values;}
  const ranks=skillEffects(data.items,data.skillRanks);
  for(const entry of entries){const item=data.items.find(i=>i.kind===entry.kind&&i.id===entry.itemId);validate(item,entry.values,c,ranks);await run(`INSERT INTO character_power_selections(character_id,item_kind,item_id,values_json,revision) VALUES(?,?,?,?,1) ON CONFLICT(character_id,item_kind,item_id) DO UPDATE SET values_json=excluded.values_json,revision=character_power_selections.revision+1`,c.id,item.kind,item.id,JSON.stringify(entry.values));}
 }
 async function effects(c,initial){if((c.hasPowerSelections===0||c.hasPowerSelections===false)&&!c.hasFeats)return {ranks:{...initial},choiceRanks:{},items:[]};const data=await manifest(c,{},false),ranks=skillEffects(data.items,initial);for(const item of data.items)for(const g of item.groups)if(g.mode==='expertise'&&active(g,item.values))for(const id of item.values[g.id]||[])if(ranks[id]&&g.options.some(o=>o.id===id&&o.eligible!==false)&&(item.values[g.id]||[]).length<=g.count)ranks[id]=2;const zero=skillEffects(data.items,{}),choiceRanks={};for(const {id} of skills)choiceRanks[id]=Math.max(zero[id]||0,(ranks[id]||0)>(initial[id]||0)?ranks[id]:0);return {ranks,choiceRanks,items:data.items};}
 async function grants(c){if(c.hasPowerSelections===0||c.hasPowerSelections===false)return [];const data=await manifest(c);const result=[];for(const item of data.items)for(const g of item.groups)if(g.grant&&g.level===0&&active(g,item.values))for(const id of item.values[g.id]||[])if((item.values[g.id]||[]).length<=g.count&&g.options.some(o=>o.id===id&&o.eligible!==false))result.push({spellId:Number(id),alwaysPrepared:1,selected:1,featureGrant:true,note:item.name});return result;}
 return {manifest,saveMany,effects,grants};
}
