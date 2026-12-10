import {readFileSync} from 'node:fs';
const maneuvers=JSON.parse(readFileSync(new URL('../database/maneuvers-2024.json',import.meta.url),'utf8')).options;
export function featureChoiceService({get,all,run,fail,integer,object}){
 async function config(c,kind,id){
  const f=kind==='class'?await get(`SELECT f.*,src.reference AS reference FROM class_features f JOIN sources src ON src.id=f.source_id WHERE f.id=? AND f.class_id=? AND src.owner_user_id IS NULL`,id,c.classId):kind==='subclass'?await get(`SELECT f.*,src.reference AS reference FROM subclass_features f JOIN subclasses s ON s.id=f.subclass_id JOIN sources src ON src.id=s.source_id WHERE f.id=? AND f.subclass_id=? AND src.owner_user_id IS NULL`,id,c.subclassId??0):null;
  if(!f||f.reference!=='5.5-Livro do Jogador.pdf')return null;
  if(['Estilo de Luta','Estilo de Luta Adicional'].includes(f.name)){
   const styles=await all(`SELECT f.id,f.name,f.description,f.source_page AS sourcePage FROM feats f JOIN sources src ON src.id=f.source_id WHERE f.category='fighting' AND src.reference='5.5-Livro do Jogador.pdf' AND src.owner_user_id IS NULL ORDER BY f.name`);
   const options=styles.map(f=>({...f,id:'feat-'+f.id,featId:f.id}));
   const alternative=c.class==='Guardião'?{id:'druidic',name:'Combatente Druídico',list:'Druida',ability:'wis'}:c.class==='Paladino'?{id:'blessed',name:'Combatente Abençoado',list:'Clérigo',ability:'cha'}:null;
   if(alternative&&kind==='class'){
    const marker=alternative.name+'. ';const at=f.description.indexOf(marker);if(at>=0){const spells=await all(`SELECT DISTINCT s.id,s.name FROM spells s JOIN class_spells cs ON cs.spell_id=s.id JOIN classes cl ON cl.id=cs.class_id JOIN sources src ON src.id=cs.source_id JOIN sources ss ON ss.id=s.source_id WHERE cl.name=? AND src.owner_user_id IS NULL AND ss.owner_user_id IS NULL AND s.level=0 ORDER BY s.name`,alternative.list);options.push({...alternative,description:f.description.slice(at+marker.length),spellCount:2,spells});}
   }
   return {type:'fighting-style',limit:1,minLevel:f.level,options};
  }
  if(kind==='subclass'&&f.name==='Superioridade em Combate')return {type:'maneuvers',minLevel:f.level,limit:3+[7,10,15].filter(level=>c.level>=level).length*2,options:maneuvers};
  return null;
 }
 async function read(c,kind,id){const rule=await config(c,kind,id);if(!rule)return null;const row=c.id?await get('SELECT choices_json AS json,revision FROM character_feature_choices WHERE character_id=? AND feature_kind=? AND feature_id=?',c.id,kind,id):null;const selected=row?JSON.parse(row.json):{optionIds:[],spellIds:[]};return {...rule,...selected,revision:row?.revision??0,unlocked:c.level>=rule.minLevel,missing:Math.max(0,rule.limit-selected.optionIds.length),overLimit:selected.optionIds.length>rule.limit};}
 async function save(c,id,body){object(body,['kind','revision','optionIds','spellIds']);if(!['class','subclass'].includes(body.kind))fail(400,'VALIDATION_ERROR','Origem do poder inválida.');integer(body.revision,'revision',0,2147483646);const current=await read(c,body.kind,id);if(!current)fail(404,'NOT_FOUND','Este poder não possui escolhas disponíveis.');if(!current.unlocked)fail(422,'FEATURE_LEVEL','Este poder ainda não foi liberado pelo nível.');if(body.revision!==current.revision)fail(409,'FEATURE_CHOICES_CHANGED','As escolhas mudaram em outra aba. Recarregue antes de salvar.');
  const selected=body.optionIds??[],spellIds=body.spellIds??[];
  if(!Array.isArray(selected)||selected.length!==current.limit||new Set(selected).size!==selected.length||selected.some(id=>!current.options.some(o=>o.id===id)))fail(400,'VALIDATION_ERROR',`Escolha exatamente ${current.limit} opções válidas, sem repetir.`);
  const option=current.options.find(o=>o.id===selected[0]);const expected=option?.spellCount??0;if(!Array.isArray(spellIds)||spellIds.length!==expected||new Set(spellIds).size!==spellIds.length||spellIds.some(id=>!option?.spells?.some(s=>s.id===id)))fail(400,'VALIDATION_ERROR',`Escolha ${expected} magias válidas, sem repetir.`);
  if(current.type==='fighting-style'){
   const entries=await all('SELECT feature_kind AS kind,feature_id AS id,choices_json AS json FROM character_feature_choices WHERE character_id=?',c.id);
   for(const entry of entries){if(entry.kind===body.kind&&entry.id===id)continue;const rule=await config(c,entry.kind,entry.id);if(rule?.type==='fighting-style'&&rule.minLevel<=c.level&&JSON.parse(entry.json).optionIds.some(value=>selected.includes(value)))fail(409,'FEATURE_CHOICE_DUPLICATE','Este estilo já foi escolhido em outra característica.');}
   if(option.featId&&await get('SELECT id FROM character_feats WHERE character_id=? AND feat_id=?',c.id,option.featId))fail(409,'FEATURE_CHOICE_DUPLICATE','Este estilo já está nos talentos do personagem.');
  }
  const json=JSON.stringify({optionIds:selected,spellIds});
  await run(`INSERT INTO character_feature_choices(character_id,feature_kind,feature_id,choices_json,revision) VALUES(?,?,?,?,1) ON CONFLICT(character_id,feature_kind,feature_id) DO UPDATE SET choices_json=excluded.choices_json,revision=character_feature_choices.revision+1`,c.id,body.kind,id,json);
  return read(c,body.kind,id);
 }
 async function grants(c){if(c.hasFeatureChoices===0||c.hasFeatureChoices===false)return [];const rows=await all("SELECT feature_id AS id,choices_json AS json FROM character_feature_choices WHERE character_id=? AND feature_kind='class'",c.id),result=[];for(const row of rows){const rule=await read(c,'class',row.id);if(!rule?.unlocked)continue;const choice=rule.options.find(o=>rule.optionIds.includes(o.id));if(!choice?.spellCount)continue;for(const spellId of rule.spellIds){if(choice.spells.some(s=>s.id===spellId))result.push({spellId,alwaysPrepared:1,selected:1,featureGrant:true,note:`${choice.name}: atributo de conjuração ${choice.ability}.`});}}return result;}
 async function hasStyle(c,featId){const rows=await all('SELECT feature_kind AS kind,feature_id AS id,choices_json AS json FROM character_feature_choices WHERE character_id=?',c.id);for(const row of rows){if(!JSON.parse(row.json).optionIds.includes('feat-'+featId))continue;const rule=await config(c,row.kind,row.id);if(rule?.type==='fighting-style'&&rule.minLevel<=c.level)return true;}return false;}
 return {read,save,grants,hasStyle};
}
