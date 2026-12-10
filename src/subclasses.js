// Todos os vínculos são conteúdo oficial da subclasse, sem cópias homebrew.
export function subclassService({get,all,fail,featureData,powerData}) {
 async function record(id,userId){
  const row=await get(`SELECT s.id,s.class_id AS classId,s.name,s.description,s.source_page AS sourcePage,s.min_level AS minLevel,s.variants_json AS variantsJson,src.name AS source
    FROM subclasses s JOIN sources src ON src.id=s.source_id WHERE s.id=? AND (src.owner_user_id IS NULL OR src.owner_user_id=?)`,id,userId);
  if(!row)fail(404,'NOT_FOUND','Subclasse não encontrada.');
  const {variantsJson,...data}=row;return {...data,variants:JSON.parse(variantsJson)};
 }
 async function validate(body,c,userId){
  const id=body.subclassId===undefined?(c.subclassId??null):body.subclassId;
  const variant=body.subclassVariant===undefined?(c.subclassVariant??null):body.subclassVariant;
  if(id===null){if(variant!==null)fail(400,'VALIDATION_ERROR','Selecione uma subclasse antes da opção.');return {id:null,variant:null};}
  if(!Number.isSafeInteger(id)||id<1)fail(400,'VALIDATION_ERROR','subclassId inválido.');
  const sub=await record(id,userId);
  if(sub.classId!==c.classId)fail(422,'SUBCLASS_CLASS_MISMATCH','Esta subclasse pertence a outra classe.');
  if(c.level<sub.minLevel)fail(422,'SUBCLASS_LEVEL','A subclasse exige nível '+sub.minLevel+'.');
  if(variant!==null&&!sub.variants.some(v=>v.id===variant&&(v.minLevel??3)<=c.level))fail(400,'VALIDATION_ERROR','Opção de subclasse inválida.');
  return {id,variant};
 }
 async function spells(c){
  const featureGrants=[...await featureData.grants(c),...await powerData.grants(c)];
  if(!c.subclassId)return featureGrants;
  return [...featureGrants,...await all(`SELECT ss.id AS linkId,ss.spell_id AS spellId,ss.always_prepared AS alwaysPrepared,ss.note,
   CASE WHEN p.character_id IS NULL THEN 0 ELSE 1 END AS selected
   FROM subclass_spells ss LEFT JOIN character_subclass_prepared p ON p.subclass_spell_id=ss.id AND p.character_id=?
   WHERE ss.subclass_id=? AND ss.min_level<=? AND (ss.variant='' OR ss.variant=?)`,c.id,c.subclassId,c.level,c.subclassVariant??'')];
 }
 async function classFeatures(classId,userId,level=20){
  const rows=await all(`SELECT f.id,f.level,f.name,f.description,f.note,f.source_page AS sourcePage,src.name AS source FROM class_features f JOIN sources src ON src.id=f.source_id WHERE f.class_id=? AND (src.owner_user_id IS NULL OR src.owner_user_id=?) ORDER BY f.level,f.id`,classId,userId);
  return rows.map(f=>({...f,unlocked:f.level<=level}));
 }
 async function detail(c){
  const base=await classFeatures(c.classId,c.userId,c.level);
  for(const feature of base)if(feature.name==='Estilo de Luta')feature.choice=await featureData.read(c,'class',feature.id);
  if(!c.subclassId)return {subclass:null,features:[],spells:[],classFeatures:base};
  const sub=await record(c.subclassId,c.userId);
  const features=await all('SELECT id,level,name,description,source_page AS sourcePage FROM subclass_features WHERE subclass_id=? ORDER BY level,id',c.subclassId);
  for(const feature of features)if(['Superioridade em Combate','Estilo de Luta Adicional'].includes(feature.name))feature.choice=await featureData.read(c,'subclass',feature.id);
  const grants=await all(`SELECT ss.id,s.id AS spellId,s.name,s.level,ss.min_level AS minLevel,ss.variant,ss.always_prepared AS alwaysPrepared,ss.note FROM subclass_spells ss JOIN spells s ON s.id=ss.spell_id WHERE ss.subclass_id=? ORDER BY ss.min_level,s.level,s.search_name`,c.subclassId);
  return {subclass:sub,classFeatures:base,features:features.map(f=>({...f,unlocked:f.level<=c.level})),spells:grants.map(s=>({...s,alwaysPrepared:!!s.alwaysPrepared,unlocked:s.minLevel<=c.level&&(!s.variant||s.variant===c.subclassVariant)}))};
 }
 return {record,validate,spells,detail,classFeatures};
}
