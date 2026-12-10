import { featScore } from './feats.js';
export const abilities=[{id:'str',name:'Força'},{id:'dex',name:'Destreza'},{id:'con',name:'Constituição'},{id:'int',name:'Inteligência'},{id:'wis',name:'Sabedoria'},{id:'cha',name:'Carisma'}];
export const skills=[['acrobatics','Acrobacia','dex'],['animalHandling','Lidar com Animais','wis'],['arcana','Arcanismo','int'],['athletics','Atletismo','str'],['deception','Enganação','cha'],['history','História','int'],['insight','Intuição','wis'],['intimidation','Intimidação','cha'],['investigation','Investigação','int'],['medicine','Medicina','wis'],['nature','Natureza','int'],['perception','Percepção','wis'],['performance','Atuação','cha'],['persuasion','Persuasão','cha'],['religion','Religião','int'],['sleightOfHand','Prestidigitação','dex'],['stealth','Furtividade','dex'],['survival','Sobrevivência','wis']].map(([id,name,ability])=>({id,name,ability}));
const saves={'Bárbaro':['str','con'],Bardo:['dex','cha'],Bruxo:['wis','cha'],'Clérigo':['wis','cha'],Druida:['int','wis'],Feiticeiro:['con','cha'],'Guardião':['str','dex'],Guerreiro:['str','con'],Ladino:['dex','int'],Mago:['int','wis'],Monge:['str','dex'],Paladino:['wis','cha'],'Artífice':['con','int']};
export function sheetService({get,all,run,fail,object,integer,normalize,powerData}){
 const speciesSelect='SELECT s.id,s.name,s.description,s.source_page AS sourcePage,s.rules_json AS rulesJson,src.name AS source FROM species s JOIN sources src ON src.id=s.source_id';
 const speciesView=({rulesJson,...s})=>({...s,rules:JSON.parse(rulesJson)});
 async function speciesList(){return (await all(speciesSelect+' ORDER BY s.id')).map(speciesView);}
 async function speciesFeatures(c){
  const row=await get('SELECT species_id AS speciesId,choices_json AS choicesJson FROM character_sheets WHERE character_id=?',c.id);
  if(!row?.speciesId)return {species:null,features:[]};
  const species=speciesView(await get(speciesSelect+' WHERE s.id=?',row.speciesId));
  const choices=JSON.parse(row.choicesJson);const variant=choices.variant==='Gnomo da Floresta'?'Gnomo do Bosque':choices.variant||'';
  const data=await all("SELECT id,name,description,min_level AS minLevel,variant,source_page AS sourcePage,spells_json AS spellsJson FROM species_features WHERE species_id=? AND (variant='' OR variant=?) ORDER BY min_level,id",species.id,variant);
  const names=[...new Set(data.flatMap(f=>JSON.parse(f.spellsJson)))];const alias=name=>name==='Passos Sem Rastro'?'Passo Sem Rastro':name;
  const spells=names.length?await all(`SELECT s.id,s.name,s.search_name AS searchName FROM spells s JOIN sources src ON src.id=s.source_id WHERE src.owner_user_id IS NULL AND s.search_name IN (${names.map(()=>'?').join(',')}) ORDER BY s.id`,...names.map(n=>normalize(alias(n)))):[];
  return {species,variant,size:choices.size||null,castingAbility:choices.castingAbility||null,features:data.map(({spellsJson,...f})=>({...f,unlocked:f.minLevel<=c.level,spells:JSON.parse(spellsJson).map(name=>({name,spellId:spells.find(s=>s.searchName===normalize(alias(name)))?.id??null}))}))};
 }
 async function combat(c){const row=await get('SELECT max_hp AS maxHp,current_hp AS currentHp,temporary_hp AS temporaryHp,shield,inspiration,death_successes AS deathSuccesses,death_failures AS deathFailures,revision FROM character_combat WHERE character_id=?',c.id);return row?{...row,shield:!!row.shield,inspiration:!!row.inspiration}:{maxHp:null,currentHp:null,temporaryHp:0,shield:false,inspiration:false,deathSuccesses:0,deathFailures:0,revision:0};}
 async function updateCombat(c,body){
  object(body,['revision','maxHp','currentHp','hpDelta','damage','temporaryHp','shield','inspiration','deathSuccesses','deathFailures']);integer(body.revision,'revision',0,2147483646);
  if(Object.keys(body).length<2)fail(400,'VALIDATION_ERROR','Informe uma alteração do estado de jogo.');
  const before=await combat(c);if(before.revision!==body.revision)fail(409,'COMBAT_CHANGED','O estado de jogo mudou em outra aba. Recarregue antes de tentar novamente.');
  const next={...before};
  if(body.maxHp!==undefined){next.maxHp=integer(body.maxHp,'maxHp',1,9999);next.currentHp=before.currentHp===null?next.maxHp:Math.min(before.currentHp,next.maxHp);}
  if(body.currentHp!==undefined){if(next.maxHp===null)fail(400,'VALIDATION_ERROR','Configure a vida total antes de alterar a vida restante.');next.currentHp=integer(body.currentHp,'currentHp',-9999,next.maxHp);}
  if(body.hpDelta!==undefined){if(body.currentHp!==undefined)fail(400,'VALIDATION_ERROR','Informe currentHp ou hpDelta, não ambos.');if(next.maxHp===null)fail(400,'VALIDATION_ERROR','Configure a vida total antes de alterar a vida restante.');const delta=integer(body.hpDelta,'hpDelta',-19998,19998);next.currentHp=Math.max(-9999,Math.min(next.maxHp,next.currentHp+delta));}
  if(body.damage!==undefined){if(['currentHp','hpDelta','temporaryHp','maxHp'].some(k=>body[k]!==undefined))fail(400,'VALIDATION_ERROR','Informe apenas o dano para alterar os pontos de vida.');if(next.maxHp===null)fail(400,'VALIDATION_ERROR','Configure a vida total antes de aplicar dano.');const damage=integer(body.damage,'damage',1,9999),remaining=Math.max(0,damage-next.temporaryHp);next.temporaryHp=Math.max(0,next.temporaryHp-damage);next.currentHp=Math.max(-9999,next.currentHp-remaining);}
  if(body.temporaryHp!==undefined)next.temporaryHp=integer(body.temporaryHp,'temporaryHp',0,9999);
  for(const k of ['shield','inspiration'])if(body[k]!==undefined){if(typeof body[k]!=='boolean')fail(400,'VALIDATION_ERROR',k+' deve ser booleano.');next[k]=body[k];}
  for(const k of ['deathSuccesses','deathFailures'])if(body[k]!==undefined){if(next.currentHp===null||next.currentHp>0)fail(400,'VALIDATION_ERROR','Marque salvaguardas contra a morte somente com vida em zero ou menos.');next[k]=integer(body[k],k,0,3);}
  if(next.currentHp>0){next.deathSuccesses=0;next.deathFailures=0;}
  if(next.deathSuccesses===3&&next.deathFailures===3)fail(400,'VALIDATION_ERROR','Os dois contadores não podem chegar a três ao mesmo tempo.');
  await run('INSERT INTO character_combat(character_id,max_hp,current_hp,temporary_hp,shield,inspiration,death_successes,death_failures,revision) VALUES(?,?,?,?,?,?,?,?,?) ON CONFLICT(character_id) DO UPDATE SET max_hp=excluded.max_hp,current_hp=excluded.current_hp,temporary_hp=excluded.temporary_hp,shield=excluded.shield,inspiration=excluded.inspiration,death_successes=excluded.death_successes,death_failures=excluded.death_failures,revision=excluded.revision',c.id,next.maxHp,next.currentHp,next.temporaryHp,Number(next.shield),Number(next.inspiration),next.deathSuccesses,next.deathFailures,before.revision+1);
  return combat(c);
 }
 async function read(c){
  const row=await get('SELECT * FROM character_sheets WHERE character_id=?',c.id);
  const scores=row?JSON.parse(row.abilities_json):{};
  if(c.spellcastingAbility)scores[c.spellcastingAbility]=c.spellcastingScore;
  const proficiencies=row?JSON.parse(row.skills_json):{};
  const savingThrows=row?JSON.parse(row.saves_json):(saves[c.class]||[]);
  const derived=abilities.map(a=>{const base=scores[a.id]??null,effective=featScore(base,a.id,c.featBonuses,c.level);return {...a,base,effective,modifier:effective===null?null:Math.floor((effective-10)/2),proficient:savingThrows.includes(a.id)};});
  const selectionEffects=powerData?await powerData.effects(c,proficiencies):{ranks:proficiencies};
  const derivedSkills=skills.map(s=>{const rank=selectionEffects.ranks[s.id]??0,mod=derived.find(a=>a.id===s.ability).modifier;return {...s,rank,baseRank:proficiencies[s.id]??0,choiceRank:selectionEffects.choiceRanks?.[s.id]??0,bonus:mod===null?null:mod+rank*c.proficiencyBonus};});
  const species=row?.species_id?speciesView(await get(speciesSelect+' WHERE s.id=?',row.species_id)):null;
  const choices=row?JSON.parse(row.choices_json):{};
  const speed=species?(species.name==='Elfo'&&choices.variant==='Elfo Silvestre'?10.5:species.rules.speed):null;
  const darkvision=species?(species.name==='Elfo'&&choices.variant==='Drow'?36:species.rules.darkvision):null;
  const combatState=await combat(c),baseArmorClass=row?.armor_class_base??null,shieldMagicBonus=row?.shield_magic_bonus??0;
  return {baseArmorClass,shieldMagicBonus,shieldArmorBonus:2+shieldMagicBonus,armorClass:baseArmorClass===null?null:baseArmorClass+(combatState.shield?2+shieldMagicBonus:0),combat:combatState,character:c,revision:row?.revision??0,abilities:derived,skills:derivedSkills,savingThrows,species,choices,notes:row?.notes??'',speed,darkvision,initiative:derived.find(a=>a.id==='dex').modifier,passivePerception:derivedSkills.find(s=>s.id==='perception').bonus===null?null:10+derivedSkills.find(s=>s.id==='perception').bonus};
 }
 async function save(c,body){
  object(body,['revision','abilities','skills','savingThrows','speciesId','choices','notes','maxHp','baseArmorClass','shieldMagicBonus']);integer(body.revision,'revision',0,2147483647);
  object(body.abilities,abilities.map(a=>a.id));object(body.skills,skills.map(s=>s.id));object(body.choices,['size','variant','castingAbility']);
  const baseArmorClass=body.baseArmorClass===undefined?undefined:body.baseArmorClass===null?null:integer(body.baseArmorClass,'baseArmorClass',1,99);
  const shieldMagicBonus=body.shieldMagicBonus===undefined?undefined:integer(body.shieldMagicBonus,'shieldMagicBonus',0,99);
  const scores={};for(const a of abilities){const n=body.abilities[a.id]??null;scores[a.id]=n===null?null:integer(n,a.name,1,30);}
  if(c.spellcastingAbility&&scores[c.spellcastingAbility]===null)fail(400,'VALIDATION_ERROR','Informe o atributo de conjuração já configurado no Grimório.');
  const ranks={};for(const s of skills)ranks[s.id]=integer(body.skills[s.id]??0,s.name,0,2);
  if(!Array.isArray(body.savingThrows)||new Set(body.savingThrows).size!==body.savingThrows.length||body.savingThrows.some(a=>!abilities.some(v=>v.id===a)))fail(400,'VALIDATION_ERROR','Salvaguardas inválidas.');
  const speciesId=body.speciesId===null?null:integer(body.speciesId,'speciesId');
  const species=speciesId?(await speciesList()).find(s=>s.id===speciesId):null;if(speciesId&&!species)fail(400,'VALIDATION_ERROR','Espécie não encontrada.');
  const choices=body.choices;
  if(species){if(!species.rules.sizeOptions.includes(choices.size))fail(400,'VALIDATION_ERROR','Escolha um tamanho válido para a espécie.');if(species.rules.variants.length&&!species.rules.variants.includes(choices.variant))fail(400,'VALIDATION_ERROR','Escolha uma linhagem válida.');if(!species.rules.variants.length&&choices.variant)fail(400,'VALIDATION_ERROR','Esta espécie não possui essa linhagem.');}
  else if(Object.values(choices).some(Boolean))fail(400,'VALIDATION_ERROR','Selecione uma espécie antes das escolhas.');
  if(choices.castingAbility&&!['int','wis','cha'].includes(choices.castingAbility))fail(400,'VALIDATION_ERROR','Atributo racial inválido.');
  if(typeof body.notes!=='string'||body.notes.length>10000)fail(400,'VALIDATION_ERROR','Anotações devem ter até 10000 caracteres.');
  const previous=await get('SELECT revision FROM character_sheets WHERE character_id=?',c.id);if((previous?.revision??0)!==body.revision)fail(409,'SHEET_CHANGED','A ficha foi alterada em outra aba. Recarregue antes de salvar.');
  await run('INSERT INTO character_sheets(character_id,abilities_json,skills_json,saves_json,species_id,choices_json,notes,revision) VALUES(?,?,?,?,?,?,?,?) ON CONFLICT(character_id) DO UPDATE SET abilities_json=excluded.abilities_json,skills_json=excluded.skills_json,saves_json=excluded.saves_json,species_id=excluded.species_id,choices_json=excluded.choices_json,notes=excluded.notes,revision=excluded.revision',c.id,JSON.stringify(scores),JSON.stringify(ranks),JSON.stringify(body.savingThrows),speciesId,JSON.stringify(choices),body.notes,body.revision+1);
  if(baseArmorClass!==undefined)await run('UPDATE character_sheets SET armor_class_base=? WHERE character_id=?',baseArmorClass,c.id);
  if(shieldMagicBonus!==undefined)await run('UPDATE character_sheets SET shield_magic_bonus=? WHERE character_id=?',shieldMagicBonus,c.id);
  if(c.spellcastingAbility)await run('UPDATE characters SET spellcasting_score=? WHERE id=?',scores[c.spellcastingAbility],c.id);
  if(body.maxHp!==undefined&&body.maxHp!==(await combat(c)).maxHp)await updateCombat(c,{revision:(await combat(c)).revision,maxHp:body.maxHp});
 }
 async function sync(c,magic){const row=await get('SELECT abilities_json FROM character_sheets WHERE character_id=?',c.id);if(!row)return;const values=JSON.parse(row.abilities_json);if(c.spellcastingAbility)values[c.spellcastingAbility]=c.spellcastingScore;if(magic.ability)values[magic.ability]=magic.score;await run('UPDATE character_sheets SET abilities_json=?,revision=revision+1 WHERE character_id=?',JSON.stringify(values),c.id);}
 return {read,save,speciesList,sync,combat,updateCombat,speciesFeatures};
}
