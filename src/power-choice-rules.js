import {readFileSync} from 'node:fs';
import {skills} from './character-sheet.js';
export const optionCatalog=JSON.parse(readFileSync(new URL('../database/power-choice-options.json',import.meta.url),'utf8'));
const options=names=>names.map(name=>({id:name,name}));
const energy=['Ácido','Elétrico','Gélido','Ígneo','Necrótico','Psíquico','Radiante','Trovejante','Venenoso'];
const skillOptions=names=>skills.filter(s=>!names||names.includes(s.name)).map(s=>({id:s.id,name:s.name}));
const choose=(id,label,count,values,extra={})=>({id,label,type:'select',count,options:values,...extra});
const text=(id,label,extra={})=>({id,label,type:'text',maxLength:2000,optional:true,...extra});
const skill=(id,label,count,names,mode='proficient')=>choose(id,label,count,skillOptions(names),{effect:'skill',mode,requiresProficiency:mode==='expertise'});
const spell=(id,label,count,list,level,extra={})=>({id,label,type:'spells',count,list,level,...extra});
export function choiceRules(item,c){
 const n=item.name,body=item.description||'',isFeat=item.kind==='feat';let groups=[];
 if(n==='Traços básicos da classe'){
  const profiles={Bárbaro:[2,['Atletismo','Intimidação','Lidar com Animais','Natureza','Percepção','Sobrevivência']],Bardo:[3,null],Bruxo:[2,['Arcanismo','Enganação','História','Intimidação','Investigação','Natureza','Religião']],Clérigo:[2,['História','Intuição','Medicina','Persuasão','Religião']],Druida:[2,['Arcanismo','Intuição','Lidar com Animais','Medicina','Natureza','Percepção','Religião','Sobrevivência']],Feiticeiro:[2,['Arcanismo','Enganação','Intimidação','Intuição','Persuasão','Religião']],Guardião:[3,['Atletismo','Furtividade','Intuição','Investigação','Lidar com Animais','Natureza','Percepção','Sobrevivência']],Guerreiro:[2,['Acrobacia','Atletismo','História','Intimidação','Intuição','Percepção','Persuasão','Sobrevivência']],Ladino:[4,['Acrobacia','Atletismo','Atuação','Enganação','Furtividade','Intimidação','Intuição','Investigação','Percepção','Persuasão','Prestidigitação']],Mago:[2,['Arcanismo','História','Intuição','Investigação','Medicina','Religião']],Monge:[2,['Acrobacia','Atletismo','Furtividade','História','Intuição','Religião']],Paladino:[2,['Atletismo','Intimidação','Intuição','Medicina','Persuasão','Religião']],Artífice:[2,['Arcanismo','História','Investigação','Medicina','Natureza','Percepção','Prestidigitação']]};
  const profile=profiles[c.class];if(profile)groups.push(skill('class-skills','Perícias iniciais da classe',profile[0],profile[1]));
  if(c.class==='Bardo')groups.push(choose('class-instruments','Instrumentos Musicais da classe',3,optionCatalog.instruments));
  if(c.class==='Monge')groups.push(choose('class-tool','Ferramenta de Artesão ou Instrumento Musical',1,[...optionCatalog.tools,...optionCatalog.instruments]));
  if(c.class==='Artífice')groups.push(choose('class-tool','Ferramenta de Artesão',1,optionCatalog.tools));
  groups.push(choose('languages','Idiomas adicionais',2,optionCatalog.languages));return {groups};
 }

 if(item.kind==='class'&&n.startsWith('Opções de '))return {managed:'reference',groups};
 if(item.kind==='class'&&n.startsWith('Subclasse de '))return {managed:'subclass',groups};
 if(n==='Aumento no Valor de Atributo'||n==='Dádiva Épica'||(item.kind==='species'&&n==='Versátil'))return {managed:'feats',groups};
 if(item.kind==='species'&&['Herança Dracônica','Linhagem Élfica','Linhagem Gnômica','Ancestralidade Gigante','Legado Ínfero'].includes(n))return {managed:'species',groups};
 if(n==='Conjuração'||n==='Magia de Pacto'||n==='Segredos Mágicos')return {managed:'preparation',groups};
 if(['Estilo de Luta','Estilo de Luta Adicional','Superioridade em Combate'].includes(n)&&item.legacyChoice)return {managed:'legacy',groups};
 if(item.kind==='class'&&n==='Metamagia')groups=[choose('metamagic','Metamagias conhecidas',2+2*[10,17].filter(l=>c.level>=l).length,optionCatalog.metamagic)];
 else if(item.kind==='class'&&n==='Invocações Místicas')groups=[{...choose('invocations','Invocações conhecidas',[1,3,3,3,5,5,6,6,7,7,7,8,8,8,9,9,9,10,10,10][c.level-1],optionCatalog.invocations),type:'repeat',details:true},text('invocation-details','Outros vínculos e escolhas das invocações'),spell('tome-cantrips','Truques do Pacto do Tomo',3,null,0,{when:{group:'invocations',includes:'pacto-do-tomo'},grant:true}),spell('tome-rituals','Rituais do Pacto do Tomo',2,null,1,{when:{group:'invocations',includes:'pacto-do-tomo'},ritual:true,description:'Escolha rituais que ainda não tem preparados, conforme o texto da invocação.'})];
 else if(n==='Maestria em Arma'||n==='Mestre das Armas'){const count=isFeat?1:c.class==='Guerreiro'?3+[4,10,16].filter(l=>c.level>=l).length:c.class==='Bárbaro'?2+[4,10].filter(l=>c.level>=l).length:2;groups=[choose('weapons','Armas com maestria',count,optionCatalog.weapons.filter(w=>c.class!=='Bárbaro'||w.category.includes('Corpo a Corpo'))),text('weapon-training','Proficiências ou condições que permitem usar essas armas')];}
 else if(item.kind==='class'&&n==='Especialista')groups=[skill('expertise','Perícias com Especialização',c.class==='Bardo'?(c.level>=9?4:2):c.class==='Ladino'?(c.level>=6?4:2):2,null,'expertise')];
 else if(n==='Acadêmico')groups=[skill('expertise','Perícia com Especialização',1,['Arcanismo','História','Investigação','Medicina','Natureza','Religião'],'expertise')];
 else if(n==='Conhecimento Primordial')groups=[skill('skill','Perícia adicional de Bárbaro',1,['Atletismo','Intimidação','Lidar com Animais','Natureza','Percepção','Sobrevivência'])];
 else if(n==='Explorador Hábil')groups=[skill('expertise','Perícia com Especialização',1,null,'expertise'),choose('languages','Idiomas adicionais',2,optionCatalog.languages)];
 else if(n==='Gíria do Ladrão')groups=[choose('language','Idioma adicional',1,optionCatalog.languages),text('rare-language','Idioma raro autorizado pela mesa (se aplicável)')];
 else if(n==='Ordem Divina'||n==='Ordem Primal'){const extra=n==='Ordem Divina'?'Taumaturgo':'Xamã';groups=[choose('order','Ordem escolhida',1,options(['Protetor',extra])),spell('extra-cantrip','Truque adicional',1,c.class,0,{when:{group:'order',includes:extra},grant:true})];}
 else if(n==='Golpes Abençoados')groups=[choose('blessed-strikes','Benefício escolhido',1,options(['Conjuração Poderosa','Golpe Divino']))];
 else if(n==='Fúria Elemental')groups=[choose('elemental-fury','Benefício escolhido',1,options(['Ataque Primal','Conjuração Poderosa']))];
 else if(n==='Arcana Mística')groups=[11,13,15,17].filter(l=>c.level>=l).map((l,i)=>spell('arcanum-'+(i+6),'Arcanum de '+(i+6)+'º círculo',1,'Bruxo',i+6,{usage:'Uma vez por Descanso Longo, conforme o texto da característica.'}));
 else if(n==='Maestria de Magias')groups=[spell('mastery-1','Magia de 1º círculo',1,'Mago',1,{action:true,details:'Confirme que a magia está em seu livro.'}),spell('mastery-2','Magia de 2º círculo',1,'Mago',2,{action:true}),text('spellbook','Referência ao livro de magias')];
 else if(n==='Assinatura Mágica')groups=[spell('signatures','Assinaturas mágicas',2,'Mago',3),text('spellbook','Referência ao livro de magias')];
 else if(n==='Forma Selvagem')groups=[{id:'beasts',label:'Formas Animais conhecidas',type:'text-list',count:c.level>=8?8:c.level>=4?6:4,maxLength:300,description:'Informe os nomes e referências dos blocos de estatísticas. Confira ND, deslocamentos e demais limites no texto.'}];
 else if(n==='Aspecto dos Selvagens')groups=[choose('aspect','Aspecto escolhido',1,options(['Coruja','Pantera','Salmão']))];
 else if(n==='Afinidade Elemental')groups=[choose('damage','Afinidade dracônica',1,options(['Ácido','Elétrico','Gélido','Ígneo','Venenoso']))];
 else if(n==='Resistência Ínfera')groups=[choose('resistance','Resistência atual',1,options([...energy,'Contundente','Cortante','Perfurante']))];
 else if(n==='Presa do Caçador')groups=[choose('prey','Presa do Caçador',1,options(['Assassino de Colossos','Destruidor de Hordas']))];
 else if(n==='Táticas Defensivas')groups=[choose('defense','Tática defensiva',1,options(['Defesa Contra Ataques Múltiplos','Escapar de Hordas']))];
 else if(n==='Companheiro Primal')groups=[choose('beast','Fera primal',1,options(['Fera da Terra','Fera do Céu','Fera do Mar'])),text('appearance','Animal, aparência e escolhas do bloco de estatísticas')];
 else if(n==='Modelo de Armadura')groups=[choose('armor-model','Modelo de armadura',1,options(['Infiltrador','Protetor','Reforçado']))];
 else if(n==='Proficiências Bônus')groups=[skill('skills','Perícias adicionais',3)];
 else if(n==='Estudioso da Guerra')groups=[choose('tool','Ferramentas de Artesão',1,optionCatalog.tools),skill('skill','Perícia de Guerreiro',1,['Acrobacia','Atletismo','História','Intimidação','Intuição','Percepção','Persuasão','Sobrevivência'])];
 else if(n==='Glamour Transcendental')groups=[skill('skill','Perícia adicional',1,['Atuação','Enganação','Persuasão'])];
 else if(n==='Sentidos Aguçados'&&item.kind==='species')groups=[skill('keen-senses','Perícia de Sentidos Aguçados',1,['Intuição','Percepção','Sobrevivência'])];
 else if(n==='Hábil'&&item.kind==='species')groups=[skill('skill','Perícia da espécie',1)];
 else if(n==='Artifista')groups=[choose('tools','Ferramentas para Fabricação Rápida',3,optionCatalog.tools.filter(o=>['Ferramentas de Carpinteiro','Ferramentas de Coureiro','Ferramentas de Entalhador','Ferramentas de Ferreiro','Ferramentas de Funileiro','Ferramentas de Oleiro','Ferramentas de Pedreiro','Ferramentas de Tecelão'].includes(o.name)))];
 else if(n==='Habilidoso')groups=[choose('proficiencies','Perícias ou ferramentas',3,[...skillOptions().map(o=>({...o,effect:'skill',mode:'proficient'})),...optionCatalog.tools,...optionCatalog.instruments,...optionCatalog.otherTools])];
 else if(n==='Músico')groups=[choose('instruments','Instrumentos Musicais',3,optionCatalog.instruments)];
 else if(n==='Analítico')groups=[skill('observant','Perícia de Observador Atento',1,['Intuição','Investigação','Percepção'],'improve')];
 else if(n==='Mente Aguçada')groups=[skill('keen-mind','Perícia de Conhecimento Vasto',1,['Arcanismo','História','Investigação','Natureza','Religião'],'improve')];
 else if(n==='Especialista em Perícia')groups=[skill('proficient','Nova proficiência',1),skill('expertise','Perícia com Especialização',1,null,'expertise')];
 else if(n==='Dádiva da Proficiência em Perícia')groups=[skill('expertise','Perícia com Especialização',1,null,'expertise')];
 else if(n==='Dádiva da Resistência à Energia')groups=[choose('resistances','Resistências à Energia',2,options(energy))];
 else if(n==='Proficiência com Ferramentas'||n==='Ferramentas do Ofício')groups=[{...choose('replacement-tool','Ferramenta alternativa, se já possui a proficiência concedida',1,optionCatalog.tools),optional:true}];
 else if(n.startsWith('Versado em '))groups=[spell('school-spells','Magias adicionadas ao livro',2,'Mago',null,{minLevel:1,maxLevel:2,school:n.slice('Versado em '.length),description:'As duas escolhas iniciais devem ser de 2º círculo ou inferior; registre as aquisições seguintes no livro.'}),text('later-spells','Outras magias adquiridas ao subir de nível')];
 else if(n==='Descobertas Mágicas')groups=[spell('discoveries','Magias de Bardo, Clérigo, Druida ou Mago',2,['Bardo','Clérigo','Druida','Mago'],null,{minLevel:0,maxLevel:Math.ceil(c.level/2)})];
 else if(n==='Ilusões Aprimoradas')groups=[{...spell('replacement-cantrip','Truque alternativo, se já conhece Ilusão Menor',1,'Mago',0,{grant:true}),optional:true}];
 else if(n==='Replicar Item Mágico'||n==='Replicação de Armadura')groups=[{id:'plans',label:'Diagramas conhecidos',type:'text-list',min:1,max:30,maxLength:300,description:'Informe o nome, raridade e referência de cada diagrama permitido pela tabela do seu nível. Opções abertas do Livro do Mestre dependem da aprovação da mesa.'}];
 else if(n==='Item Armazenador de Magia')groups=[spell('stored-spell','Magia armazenada',1,'Artífice',null,{minLevel:1,maxLevel:3,action:true}),text('object','Objeto e usos restantes')];
 if(!groups.length&&/escolh|selecion|opç[ãõ]|você determina|você decide|uma das seguintes|um dos seguintes/iu.test(body)){
  const perUse=/cada vez|a cada vez|por turno|ao atingir|uma criatura|criaturas à|quando você atinge|Ao realizar um ataque/iu.test(body);
  groups=[text('details',perUse?'Preferências e escolhas de uso (opcional)':'Escolhas e detalhes deste poder',{description:perUse?'Decisões tomadas a cada uso continuam seguindo o texto da habilidade. Este campo é um lembrete, não fixa um alvo nem consome recursos.':'Registre as escolhas abertas e as referências conforme o texto deste poder.'})];
 }
 return {groups,...(isFeat?{managed:'feat-editor'}:{})};
}
