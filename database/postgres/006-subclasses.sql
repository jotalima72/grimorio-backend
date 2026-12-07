CREATE TABLE subclasses (
 id INTEGER PRIMARY KEY,
 class_id INTEGER NOT NULL REFERENCES classes(id) ON DELETE RESTRICT,
 source_id INTEGER NOT NULL REFERENCES sources(id) ON DELETE RESTRICT,
 name TEXT NOT NULL,
 description TEXT NOT NULL,
 source_page INTEGER NOT NULL,
 min_level INTEGER NOT NULL DEFAULT 3 CHECK(min_level BETWEEN 1 AND 20),
 variants_json TEXT NOT NULL DEFAULT '[]',
 UNIQUE(class_id,name,source_id)
);
CREATE TABLE subclass_features (
 id INTEGER PRIMARY KEY,
 subclass_id INTEGER NOT NULL REFERENCES subclasses(id) ON DELETE CASCADE,
 level INTEGER NOT NULL CHECK(level BETWEEN 1 AND 20),
 name TEXT NOT NULL,
 description TEXT NOT NULL,
 source_page INTEGER NOT NULL
);
CREATE TABLE subclass_spells (
 id INTEGER PRIMARY KEY,
 subclass_id INTEGER NOT NULL REFERENCES subclasses(id) ON DELETE CASCADE,
 spell_id INTEGER NOT NULL REFERENCES spells(id) ON DELETE RESTRICT,
 min_level INTEGER NOT NULL CHECK(min_level BETWEEN 1 AND 20),
 always_prepared INTEGER NOT NULL DEFAULT 1 CHECK(always_prepared IN (0,1)),
 variant TEXT NOT NULL DEFAULT '',
 note TEXT NOT NULL DEFAULT '',
 UNIQUE(subclass_id,spell_id,variant)
);
ALTER TABLE characters ADD COLUMN subclass_id INTEGER REFERENCES subclasses(id) ON DELETE RESTRICT;
ALTER TABLE characters ADD COLUMN subclass_variant TEXT;
CREATE TABLE character_subclass_prepared (
 character_id INTEGER NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
 subclass_spell_id INTEGER NOT NULL REFERENCES subclass_spells(id) ON DELETE CASCADE,
 PRIMARY KEY(character_id,subclass_spell_id)
);
CREATE INDEX idx_subclass_class ON subclasses(class_id);
CREATE INDEX idx_subclass_spell ON subclass_spells(subclass_id,min_level);
CREATE INDEX idx_subclass_features ON subclass_features(subclass_id,level);
INSERT INTO sources(name,kind,reference) SELECT 'Livro do Jogador 5.5','book','5.5-Livro do Jogador.pdf' WHERE NOT EXISTS(SELECT 1 FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL);
INSERT INTO classes(name,search_name,source_id) SELECT 'Bárbaro','barbaro',(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1) WHERE NOT EXISTS(SELECT 1 FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bárbaro' AND src.kind='book' AND src.owner_user_id IS NULL);
INSERT INTO classes(name,search_name,source_id) SELECT 'Guerreiro','guerreiro',(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1) WHERE NOT EXISTS(SELECT 1 FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Guerreiro' AND src.kind='book' AND src.owner_user_id IS NULL);
INSERT INTO classes(name,search_name,source_id) SELECT 'Ladino','ladino',(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1) WHERE NOT EXISTS(SELECT 1 FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Ladino' AND src.kind='book' AND src.owner_user_id IS NULL);
INSERT INTO classes(name,search_name,source_id) SELECT 'Monge','monge',(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1) WHERE NOT EXISTS(SELECT 1 FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Monge' AND src.kind='book' AND src.owner_user_id IS NULL);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(1,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bárbaro' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Trilha da Árvore do Mundo','Entrelace as Raízes e Ramos do Multiverso
Bárbaros que seguem a Trilha da Árvore do Mundo
conectam-se à árvore cósmica Yggdrasil por meio de
sua Fúria. Essa árvore cresce entre os Planos Externos,
ligando-os entre si e ao Plano Material. Esses Bárba-
ros extraem a magia da árvore para obter vitalidade e
viajar entre dimensões.',54,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(1,1,3,'Vitalidade da Árvore','Sua Fúria se conecta à força vital da Árvore do Mundo.
Você adquire os seguintes benefícios.
Força Revigorante. No início de cada um dos seus
turnos enquanto sua Fúria estiver ativa, você pode
escolher outra criatura a até 3 metros de você para
receber Pontos de Vida Temporários. Para determinar
a quantidade de Pontos de Vida Temporários, jogue um
número de d6s igual ao seu bônus de Dano da Fúria e
some os valores. Se qualquer um desses Pontos de Vida
Temporários ainda estiverem ativos quando sua Fúria
terminar, eles desaparecem.
Surto de Vitalidade. Ao ativar sua Fúria, você recebe
um número de Pontos de Vida Temporários igual ao
seu nível de Bárbaro.',54);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(2,1,6,'Ramos da Árvore','Sempre que uma criatura que você pode ver começar
o turno a até 9 metros de você enquanto sua Fúria
estiver ativa, você pode executar uma Reação para con-
vocar ramos espectrais da Árvore do Mundo ao redor
dela. O alvo deve ser bem-sucedido em uma salvaguar-
da de Força (CD 8 mais seu modificador de Força e
seu Bônus de Proficiência) ou é teleportado para um
espaço desocupado à sua vista a até 1,5 metro de você
ou no espaço desocupado mais próximo à sua vista.
Depois que o alvo se teleportar, você pode reduzir o
Deslocamento dele a 0 até o final do turno atual.',54);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(3,1,10,'Raízes Devastadoras','Durante o seu turno, seu alcance é 3 metros maior com
qualquer arma corpo a corpo que tenha a propriedade
Pesada ou Versátil, à medida que as raízes da Árvo-
re do Mundo se estendem a partir de você. Quando
você atinge com tal arma no seu turno, pode ativar a
propriedade de maestria Derrubar ou Empurrar, além
de outra propriedade de maestria que você estiver
utilizando com a arma.',54);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(4,1,14,'Percorrer a Árvore','Ao ativar sua Fúria e, como uma Ação Bônus enquanto
ela estiver ativa, você pode se teleportar a até 18 me-
tros para um espaço desocupado à sua vista.
Além disso, uma vez por Fúria, você pode aumentar
o alcance desse teleporte para 45 metros. Ao fazer isso,
você também pode levar até seis criaturas voluntárias
que estejam a até 3 metros de você. Cada criatura se
teleporta para um espaço desocupado à sua escolha a
até 3 metros do seu destino.',55);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(2,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bárbaro' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Trilha do Berserker','Canalize sua Fúria em um Frenesi Violento
Bárbaros que seguem a Trilha do Berserker direcionam
sua Fúria principalmente para a violência. Essa trilha
é de um frenesi desenfreado, e eles se deleitam no
caos da batalha ao permitir que sua Fúria os domine e
fortaleça.',55,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(5,2,3,'Frenesi','Se você usar Ataque Imprudente enquanto sua Fúria
estiver ativa, você causa dano adicional ao primeiro
alvo atingido no seu turno com um ataque baseado
em Força. Para determinar o dano adicional, jogue um
número de d6s igual ao seu bônus de Dano da Fúria e
some os resultados. O dano tem o mesmo tipo da arma
ou do Ataque Desarmado utilizado para o ataque.',55);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(6,2,6,'Fúria Irracional','Você tem Imunidade às condições Amedrontado e
Enfeitiçado enquanto sua Fúria estiver ativa. Se você
estiver sob efeito de uma dessas condições ao entrar
em Fúria, a condição encerra.',55);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(7,2,10,'Retaliação','Quando você sofrer dano de uma criatura que esteja a
até 1,5 metro de você, pode executar uma Reação para
realizar um ataque corpo a corpo contra essa criatura,
usando uma arma ou um Ataque Desarmado.',55);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(8,2,14,'Presença Intimidante','Como uma Ação Bônus, você pode causar terror em
outros com sua presença ameaçadora e poder primiti-
vo. Quando fizer isso, cada criatura à sua escolha em
uma Emanação de 9 metros originada de você deve
realizar uma salvaguarda de Sabedoria (CD 8 + seu
modificador de Força + seu Bônus de Proficiência). Se
falhar, a criatura tem a condição Amedrontado por 1
minuto. No final de cada turno da criatura Amedronta-
da, ela repete a salvaguarda, e encerra o efeito em caso
de sucesso.
Uma vez que você usa essa característica, não pode
usá-la novamente até completar um Descanso Longo, a
menos que gaste um uso de sua Fúria (nenhuma ação é
necessária) para restaurar o uso.',55);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(3,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bárbaro' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Trilha do Coração Selvagem','Ande em Comunhão com o Mundo Animal
Bárbaros que seguem a Trilha do Coração Selvagem
se consideram parentes dos animais. Esses Bárbaros
aprendem meios mágicos de se comunicar com os
animais, e sua Fúria intensifica essa conexão com eles,
preenchendo-os com poder sobrenatural.',56,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(9,3,3,'Arauto da Fauna','Você pode conjurar as magias Falar com Animais e
Sentido Feral, mas apenas como Rituais. Sabedoria é seu
atributo de conjuração para elas.',56);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(10,3,3,'Fúria dos Selvagens','Sua Fúria se conecta ao poder primitivo dos animais.
Sempre que você ativar sua Fúria, adquire uma das
seguintes opções à sua escolha.
Águia. Ao ativar sua Fúria, você pode executar as
ações Correr e Desengajar como parte dessa Ação
Bônus. Enquanto sua Fúria estiver ativa, você pode
executar uma Ação Bônus para realizar ambas as
ações.
Lobo. Enquanto sua Fúria estiver ativa, seus aliados
têm Vantagem em jogadas de ataque contra qualquer
inimigo seu a até 1,5 metro de você.
Urso. Enquanto em Fúria, você tem Resistência a
todos os tipos de dano, exceto Energético, Necrótico,
Psíquico e Radiante.',56);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(11,3,6,'Aspecto dos Selvagens','Você recebe uma das seguintes opções à sua escolha.
Sempre que completar um Descanso Longo, você pode
alterar sua escolha.
Coruja. Você tem Visão no Escuro com um alcance
de 18 metros. Se você já tem Visão no Escuro, seu
alcance aumenta em 18 metros.
Pantera. Você tem um Deslocamento de Escalada
igual ao seu Deslocamento.
Salmão. Você tem um Deslocamento de Natação
igual ao seu Deslocamento.',56);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(12,3,10,'Arauto da Natureza','Você pode conjurar a magia Comunhão com a Natureza,
mas apenas como um Ritual. Sabedoria é seu atributo
de conjuração para isso.',56);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(13,3,14,'Poder dos Selvagens','Sempre que você ativar sua Fúria, recebe uma das
seguintes opções à sua escolha.
Carneiro. Enquanto sua Fúria estiver ativa, você pode
impor a condição Caído em uma criatura Grande ou
menor quando você a atinge com um ataque corpo a
corpo.
Falcão. Enquanto sua Fúria estiver ativa, você tem
um Deslocamento de Voo igual ao seu Deslocamento
se não estiver usando nenhuma armadura.
Leão. Enquanto sua Fúria estiver ativa, qualquer um
de seus inimigos a até 1,5 metro de você tem Desvanta-
gem em jogadas de ataque contra alvos que não sejam
você ou outro Bárbaro que tenha essa opção ativa.',56);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(1,3,157,3,1,'','Somente como Ritual. Sabedoria é o atributo de conjuração.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(2,3,343,3,1,'','Somente como Ritual. Sabedoria é o atributo de conjuração.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(3,3,68,10,1,'','Somente como Ritual. Sabedoria é o atributo de conjuração.');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(4,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bárbaro' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Trilha do Fanático','Fúria em Êxtase com um Deus
Bárbaros que seguem a Trilha do Fanático recebem
bênçãos de um deus ou panteão. Esses Bárbaros ex-
perimentam sua Fúria como um episódio extático de
união divina que os infunde com poder. Frequentemen-
te, são aliados de sacerdotes e outros seguidores de sua
divindade ou panteão.',57,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(14,4,3,'Campeão dos Deuses','Uma entidade divina assegura que você possa conti-
nuar lutando. Você tem uma reserva de quatro d12s
que pode gastar para se curar. Como uma Ação Bônus,
você pode gastar dados da reserva, jogá-los e recuperar
uma quantidade de Pontos de Vida igual ao total do
resultado.
Sua reserva restaura todos os dados gastos quando
você completa um Descanso Longo.
O número máximo de dados na reserva aumenta
em um quando você atinge os níveis de Bárbaro 6 (5
dados), 12 (6 dados) e 17 (7 dados).',57);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(15,4,3,'Fúria Divina','Você pode canalizar poder divino em seus golpes. Em
cada um dos seus turnos, enquanto sua Fúria estiver
ativa, a primeira criatura que você atingir com uma
arma ou com um Ataque Desarmado sofre dano adi-
cional igual a 1d6 pontos mais metade do seu nível de
Bárbaro (arredondado para baixo). O dano adicional é
do tipo Necrótico ou Radiante, à sua escolha, cada vez
que causar dano.',57);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(16,4,6,'Concentração Fanática','Uma vez por Fúria ativa, se você falhar em uma salva-
guarda, pode jogá-la novamente com um bônus igual
ao seu bônus de Dano da Fúria, e deve usar o novo
resultado.',57);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(17,4,10,'Presença Zelosa','Como uma Ação Bônus, você libera um grito de
batalha infundido com energia divina. Até dez outras
criaturas à sua escolha a até 18 metros de você obtêm
Vantagem em jogadas de ataque e salvaguardas até o
início do seu próximo turno.
Uma vez que você usa essa característica, não pode
usá-la novamente até completar um Descanso Longo, a
menos que gaste um uso de sua Fúria (nenhuma ação é
necessária) para restaurar o uso.',57);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(18,4,14,'Fúria dos Deuses','Quando você ativa sua Fúria, pode assumir a forma de
um combatente divino. Essa forma dura 1 minuto ou
até você atingir 0 Pontos de Vida. Uma vez que você
use essa característica, não pode fazê-lo novamente até
completar um Descanso Longo.
Enquanto estiver nesta forma, você adquire os bene-
fícios a seguir.
Resistência. Você tem Resistência a dano Necrótico,
Psíquico e Radiante.
Revivificação. Quando uma criatura a até 9 metros
de você atingir 0 Pontos de Vida, você pode executar
uma Reação para gastar um uso da sua Fúria e, em vez
disso, mudar os Pontos de Vida do alvo para um núme-
ro igual ao seu nível de Bárbaro.
Voo. Você tem um Deslocamento de Voo igual ao seu
Deslocamento e pode pairar.',57);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(5,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bardo' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Colégio da Bravura','Cante os Feitos dos Heróis Antigos
Os Bardos do Colégio da Bravura são narradores ousa-
dos cujas histórias preservam a memória dos grandes
heróis do passado. Eles cantam os feitos dos podero-
sos em salões suntuosos ou para multidões reunidas
em torno de grandes fogueiras. Esses Bardos viajam
para testemunhar grandes eventos em primeira mão e
garantir que a lembrança desses acontecimentos não
desapareça. Com suas canções, eles inspiram novas
gerações a alcançar os mesmos feitos grandiosos dos
heróis de outrora.',64,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(19,5,3,'Inspiração em Combate','Você pode usar sua astúcia para virar o rumo da bata-
lha. Uma criatura que possui um dado de Inspiração
de Bardo seu pode utilizá-lo para um dos seguintes
efeitos.
Defensivo. Quando a criatura é atingida por uma
jogada de ataque, pode executar a própria Reação
para jogar o dado da Inspiração de Bardo e adicionar
o resultado jogado à própria CA contra aquele ataque,
potencialmente fazendo com que o ataque erre.
Ofensivo. Imediatamente após a criatura atingir um
alvo com uma jogada de ataque, ela pode jogar o dado
da Inspiração de Bardo e adicionar o resultado jogado
ao dano do ataque contra o alvo.',64);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(20,5,3,'Treinamento Marcial','Você adquire proficiência com armas Marciais, arma-
duras Médias e treinamento com Escudos.
Além disso, você pode usar uma arma Simples ou
Marcial como Foco de Conjuração para conjurar ma-
gias da sua lista de magias de Bardo.',64);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(21,5,6,'Ataque Extra','Você pode atacar duas vezes, em vez de uma, sempre
que executar a ação Atacar no seu turno.
Além disso, você pode conjurar um de seus truques
que tenha um tempo de conjuração de uma ação no
lugar de um desses ataques.',64);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(22,5,14,'Magia de Batalha','Após conjurar uma magia que tenha um tempo de
conjuração de uma ação, você pode realizar um ataque
com uma arma como uma Ação Bônus.',64);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(6,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bardo' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Colégio da Dança','Mova-se em Harmonia com o Cosmos
Bardos do Colégio da Dança entendem que as Pala-
vras de Criação transcendem a fala e a canção; elas se
manifestam nos movimentos dos corpos celestes e nos
gestos das menores criaturas. Esses Bardos buscam
uma harmonia com o turbilhão do cosmos, enfatizando
agilidade, velocidade e graça.',65,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(23,6,3,'Ginga Fascinante','Enquanto você não estiver vestindo armadura ou em-
punhando um Escudo, adquire os seguintes benefícios.
Dança Virtuosa. Você tem Vantagem em qual-
quer teste de Carisma (Atuação) que envolva você
dançando.
Dano de Bardo. Você pode usar Destreza em vez de
Força para as jogadas de ataque de seus Ataques De-
sarmados. Quando você causar dano com um Ataque
Desarmado, pode causar dano Contundente igual ao
resultado do dado da sua Inspiração de Bardo mais seu
modificador de Destreza, em vez do dano normal do
ataque. Esse uso não gasta o dado.
Defesa sem Armadura. Sua Classe de Armadura base
é igual a 10 mais seus modificadores de Destreza e
Carisma.
Golpes Ágeis. Quando você gastar um uso da sua Ins-
piração de Bardo como parte de uma ação, Ação Bônus
ou Reação, pode realizar um Ataque Desarmado como
parte dessa ação, Ação Bônus ou Reação.',65);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(24,6,6,'Gingado Coordenado','Ao jogar Iniciativa, você pode gastar um uso da sua
Inspiração de Bardo se não estiver com a condição
Incapacitado. Ao realizar isso, jogue o dado da sua
Inspiração de Bardo; você e cada aliado a até 9 metros
de você que puder ver ou ouvir você adquire um bônus
na Iniciativa igual ao número jogado.',65);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(25,6,6,'Movimento Inspirador','Quando um inimigo à sua vista encerra o turno dele a
até 1,5 metro de você, você pode executar uma Reação
e gastar um uso da sua Inspiração de Bardo para se
mover até metade do seu Deslocamento. Em seguida,
um aliado à sua escolha a até 9 metros de você também
pode se mover até metade do Deslocamento dele usan-
do a própria Reação.
Nenhum movimento dessa característica provoca
Ataques de Oportunidade.',65);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(26,6,14,'Evasão Liderada','Se você for alvo de um efeito que permita uma salva-
guarda de Destreza para receber apenas metade do
dano, você não recebe dano algum se for bem-sucedido
e apenas metade se falhar. Se criaturas até 1,5 metro
de você também realizarem a salvaguarda, você pode
compartilhar esse benefício com elas.
Você não pode usar esta característica se estiver com
a condição Incapacitado.',65);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(7,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bardo' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Colégio do Conhecimento','Explore as Profundezas do Conhecimento Mágico
Bardos do Colégio do Conhecimento colecionam ma-
gias e segredos de fontes diversas, como tomos acadê-
micos, ritos místicos e contos populares. Os membros
do colégio reúnem-se em bibliotecas e universidades
para compartilhar seu conhecimento uns com os
outros. Eles também participam de festivais ou eventos
de estado, onde podem expor corrupção, desvendar
mentiras e satirizar figuras de autoridade que se acham
importantes.',66,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(27,7,3,'Palavras de Interrupção','Você aprende a usar sua sagacidade para distrair,
confundir e diminuir sobrenaturalmente a confiança
e a competência dos outros. Quando uma criatura à
sua vista a até 18 metros de você realizar uma jogada
de dano, ou for bem-sucedida em um teste de atributo
ou jogada de ataque, você pode executar uma Reação
para gastar um uso da sua Inspiração de Bardo. Jogue
o dado de Inspiração de Bardo e subtraia o número
jogado do resultado da criatura, reduzindo o dano ou
transformando potencialmente o sucesso em fracasso.',66);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(28,7,3,'Proficiências Bônus','Você adquire proficiência em três perícias à sua
escolha.',66);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(29,7,6,'Descobertas Mágicas','Você aprende duas magias à sua escolha. Essas magias
podem vir da lista de magias de Clérigo, Druida ou
Mago, ou uma combinação dessas listas (veja a seção
da classe para a respectiva lista de magias). A magia es-
colhida deve ser um truque ou uma magia para a qual
você tenha espaços de magia disponíveis, conforme
mostrado na tabela Características de Bardo.
Você sempre tem as magias escolhidas preparadas
e, sempre que adquirir um novo nível de Bardo, pode
substituir uma das magias por outra que atenda a esses
requisitos.',66);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(30,7,14,'Perícia Inigualável','Quando você realizar um teste de atributo ou uma
jogada de ataque e falhar, pode gastar um uso da Ins-
piração de Bardo; jogue o dado da Inspiração de Bardo
e adicione o resultado jogado ao d20, transformando
potencialmente a falha em sucesso. Se falhar, o uso da
Inspiração de Bardo não é gasto.',66);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(8,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bardo' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Colégio do Glamour','Teça Magia Feérica Fascinante
O Colégio do Glamour remonta à magia encantadora
de Faéria. Bardos que estudam essa magia entrelaçam
fios de beleza e terror em suas canções e histórias, e os
mais poderosos entre eles podem se envolver em uma
majestade sobrenatural. Suas apresentações despertam
um anseio nostálgico por uma inocência esquecida,
evocam memórias inconscientes de medos antigos e
tocam as emoções até dos ouvintes mais insensíveis.',66,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(31,8,3,'Magia Fascinante','Você sempre está com as magias Enfeitiçar Pessoa e
Reflexos preparadas.
Além disso, imediatamente após você conjurar uma
magia de Encantamento ou Ilusão usando um espaço
de magia, pode fazer com que uma criatura à sua vista
a até 18 metros de você realize uma salvaguarda de
Sabedoria contra a CD para evitar sua magia. Se falhar,
o alvo tem a condição Amedrontado ou Enfeitiçado (à
sua escolha) por 1 minuto. O alvo repete a salvaguarda
no final de cada um dos próprios turnos, e encerra o
efeito em caso de sucesso.
Depois de usar este benefício, você não pode utili-
zá-lo novamente até completar um Descanso Longo.
Você também pode restaurar um uso gastando uma
Inspiração de Bardo (nenhuma ação é necessária).',66);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(32,8,3,'Manto de Inspiração','Você pode canalizar magia feérica em uma canção ou
dança, revigorando os outros. Como um Ação Bônus,
você pode usar uma das suas Inspirações de Bardo,
jogando um dado de Inspiração de Bardo. Escolha um
número de criaturas a até 18 metros de você igual ao
seu modificador de Carisma (no mínimo uma criatura).
Cada uma dessas criaturas recebe um número de Pon-
tos de Vida Temporários igual a duas vezes o número
jogado no dado de Inspiração de Bardo e, então, cada
uma pode executar uma Reação para se mover até o
máximo do Deslocamento sem provocar Ataques de
Oportunidade.',67);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(33,8,6,'Manto de Majestade','Você tem sempre a magia Comando preparada.
Como uma Ação Bônus, você pode conjurar Comando
sem gastar um espaço de magia e assumir uma aparên-
cia sobrenatural por 1 minuto ou até que sua Con-
centração se quebre. Durante esse tempo, você pode
conjurar Comando como uma Ação Bônus sem gastar
um espaço de magia.
Qualquer criatura que está com a condição Enfeiti-
çado por você falha automaticamente em uma salva-
guarda contra o Comando que você conjurar com esta
característica.
Após usar esta característica, você não pode utilizá-la
novamente até completar um Descanso Longo. Você
também pode restaurar seu uso gastando um espaço
de magia de 3º círculo ou superior (nenhuma ação é
necessária).',67);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(34,8,14,'Majestade Inquebrável','Como uma Ação Bônus, você pode assumir uma pre-
sença majestosamente mágica por 1 minuto ou até que
tenha a condição Incapacitado. Por essa duração, sem-
pre que qualquer criatura o atinge com uma jogada de
ataque pela primeira vez em um turno, o atacante deve
ser bem-sucedido em uma salvaguarda de Carisma con-
tra a CD para evitar sua magia, ou o ataque falha, pois
a criatura retrai diante de sua majestade.
Uma vez que você assume essa presença majestosa,
não pode fazê-lo novamente até completar um Descan-
so Curto ou Longo.',67);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(4,8,137,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(5,8,319,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(6,8,64,6,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(9,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bruxo' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Patrono Arquifada','Faça Acordos com Feéricos Excêntricos
Seu pacto é fundamentado no poder de Faéria. Ao es-
colher essa subclasse, você pode realizar um pacto com
uma Arquifada, como o Príncipe do Gelo, a Rainha do
Ar e das Trevas, Titânia da Corte de Verão ou uma me-
gera antiga. Outra opção é invocar um espectro Feéri-
co, criando uma rede de favores e dívidas. Em qualquer
caso, seu patrono tende a ser enigmático e excêntrico.',75,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(35,9,3,'Magias de Pacto da Arquifada','A magia do seu patrono assegura que você sempre
tenha algumas magias disponíveis; ao atingir um nível
de Bruxo indicado na tabela Magias da Arquifada, você
sempre tem essas magias preparadas.
Magias da Arquifada
Nível de Bruxo Magias
3 Acalmar Emoções, Fogo das Fadas, Força
Espectral, Passo Nebuloso, Sono
5 Crescimento de Plantas, Piscar
7 Dominar Fera, Invisibilidade Maior
9 Dominar Pessoa, Similaridade',75);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(36,9,3,'Passos Feéricos','Seu patrono lhe confere a habilidade de transitar entre
os planos. Você pode conjurar Passo Nebuloso sem
gastar um espaço de magia um número de vezes igual
ao seu modificador de Carisma (mínimo de uma vez) e
restaura todos os usos gastos ao completar um Descan-
so Longo.
Além disso, ao conjurar essa magia, você pode esco-
lher um dos seguintes efeitos adicionais.
Passo Provocante. Criaturas a até 1,5 metro do
espaço que você deixou devem ser bem-sucedidas em
uma salvaguarda de Sabedoria contra a CD para evitar
sua magia ou têm Desvantagem em jogadas de ataque
contra criaturas diferentes de você até o início do seu
próximo turno.
Passo Revigorante. Imediatamente após você se tele-
portar, você ou uma criatura à sua vista a até 3 metros
de você, adquire 1d10 Pontos de Vida Temporários.',75);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(37,9,6,'Fuga em Névoa','Você pode conjurar Passo Nebuloso como uma Reação
ao sofrer dano.
Além disso, os seguintes efeitos agora estão entre
suas opções de Passos Feéricos.
Passo Desvanecedor. Você tem a condição Invisível
até o início do seu próximo turno ou até imediatamen-
te após realizar uma jogada de ataque, causar dano ou
conjurar uma magia.
Passo Terrível. Criaturas a até 1,5 metro do espaço
que você deixou ou do espaço em que você aparece (à
sua escolha) devem ser bem-sucedidas em uma salva-
guarda de Sabedoria contra a CD para evitar sua magia
ou sofrem 2d10 pontos de dano Psíquico.',75);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(38,9,10,'Defesas Sedutoras','Seu patrono ensina como proteger sua mente e corpo.
Você é imune à condição Enfeitiçado.
Além disso, imediatamente após uma criatura à sua
vista acertar você com uma jogada de ataque, você
pode executar uma Reação para reduzir o dano sofrido
pela metade (arredondado para baixo) e pode forçar
quem o atacou a realizar uma salvaguarda de Sabe-
doria contra a CD para evitar sua magia. Se falhar, o
atacante sofre dano Psíquico igual ao dano que você
sofreu. Após executar esta Reação, você não pode
usá-la novamente até completar um Descanso Longo, a
menos que gaste um espaço de Magia de Pacto (nenhu-
ma ação é necessária) para restaurar seu uso.',75);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(39,9,14,'Magia Sedutora','Seu patrono concede a você a capacidade de tecer sua
magia com teleporte. Imediatamente após conjurar
uma magia de Encantamento ou Ilusão usando uma
ação e um espaço de magia, você pode conjurar Passo
Nebuloso como parte da mesma ação e sem gastar um
espaço de magia.',76);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(7,9,1,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(8,9,163,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(9,9,166,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(10,9,277,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(11,9,353,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(12,9,89,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(13,9,284,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(14,9,127,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(15,9,189,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(16,9,129,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(17,9,348,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(10,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bruxo' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Patrono Celestial','Invoque o Poder dos Céus
Seu pacto é fundamentado nos Planos Superiores,
os reinos da felicidade eterna. Você pode firmar um
acordo com um empiriano, um couatl, uma esfinge, um
unicórnio ou outra entidade celestial, ou invocar vários
desses seres enquanto persegue objetivos que se ali-
nham aos deles. O pacto permite que você experimente
uma fração da luz sagrada que ilumina o multiverso.',76,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(40,10,3,'Luz Medicinal','Você adquire a habilidade de canalizar energia celestial
para curar feridas. Você tem uma reserva de d6s que
podem ser gastos nessa cura. O número de dados na
reserva é igual a 1 mais seu nível de Bruxo.
Como uma Ação Bônus, você pode curar a si ou uma
criatura à sua vista a até 18 metros de você, gastando
dados da reserva. O número máximo de dados que
você pode gastar de uma só vez é igual ao seu modi-
ficador de Carisma (mínimo de um dado). Jogue os
dados que deseja e restaure um número de Pontos de
Vida igual ao resultado. Sua reserva recupera todos os
dados gastos ao completar um Descanso Longo.',76);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(41,10,3,'Magia de Pacto do Celestial','A magia do seu patrono assegura que você sempre
tenha algumas magias disponíveis; ao atingir um nível
de Bruxo indicado na tabela Magias do Celestial, você
sempre tem essas magias preparadas.
Magias do Celestial
Nível de Bruxo Magias
3 Auxílio, Chama Sagrada, Curar Ferimentos,
Luz, Raio Guia, Restauração Menor
5 Luz do Dia, Revivificar
7 Defensor da Fé, Muralha de Fogo
9 Convocar Celestial, Restauração Maior',76);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(42,10,6,'Alma Radiante','Seu vínculo com seu patrono permite que você sirva
como condutor de energia radiante. Você tem Resis-
tência a Dano Radiante. Uma vez por turno, quando
conjurar uma magia que cause dano Ígneo ou Radian-
te, você pode adicionar seu modificador de Carisma ao
dano dessa magia contra um dos alvos da magia.',76);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(43,10,10,'Resiliência Celestial','Você recebe Pontos de Vida Temporários sempre que
usar sua característica Astúcia Mágica ou completar
um Descanso Curto ou Longo. Esses Pontos de Vida
Temporários são iguais ao seu nível de Bruxo mais seu
modificador de Carisma. Além disso, escolha até cinco
criaturas à sua vista quando receber os pontos. Cada
uma dessas criaturas recebe Pontos de Vida Tempo-
rários iguais à metade do seu nível de Bruxo mais seu
modificador de Carisma.',77);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(44,10,14,'Vingança Calcinante','Quando você ou um aliado a até 18 metros de você es-
tiver prestes a realizar uma Salvaguarda Contra Morte,
você pode liberar energia radiante para salvar a criatu-
ra. A criatura restaura Pontos de Vida iguais à metade
de seus Pontos de Vida máximos e pode encerrar a
condição Caído em si. Cada criatura à sua escolha que
esteja a até 9 metros da criatura sofre dano Radiante
igual a 2d8 mais seu modificador de Carisma e cada
uma tem a condição Cego até o final do turno atual.
Você pode usar esta característica novamente após
completar um Descanso Longo.',77);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(18,10,31,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(19,10,54,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(20,10,99,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(21,10,219,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(22,10,310,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(23,10,333,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(24,10,220,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(25,10,336,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(26,10,105,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(27,10,246,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(28,10,78,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(29,10,332,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(11,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bruxo' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Patrono O Grande Antigo','Descubra o Conhecimento Proibido de Seres Inefáveis
Ao escolher esta subclasse, você pode se conectar a
uma entidade indescritível do Reino Distante ou a um
deus ancestral, como Tharizdun, o Deus Acorrentado;
Zargon, o Retornador; Hadar, a Fome Sombria; ou
Grande Cthulhu. Ou você pode invocar várias entida-
des sem se prender a uma. As motivações desses seres
são incompreensíveis, e o Grande Antigo pode ser in-
diferente à sua existência. No entanto, os segredos que
você aprendeu permitem que aproveite sua estranha
magia.',77,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(45,11,3,'Magias de Pacto do Grande Antigo','A magia do seu patrono assegura que você sempre
tenha algumas magias disponíveis; ao atingir um nível
de Bruxo indicado na tabela Magias do Grande Antigo,
você sempre tem essas magias preparadas.
Magias do Grande Antigo
Nível de Bruxo Magias
3 Detectar Pensamentos, Força Espectral,
Gargalhada Nefasta de Tasha, Sussurros
Dissonantes
5 Clarividência, Fome de Hadar
7 Confusão, Invocar Aberração
9 Modificar Memória, Telecinese',77);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(46,11,3,'Magias Psíquicas','Ao conjurar uma magia de Bruxo que cause dano,
você pode mudar seu tipo de dano para Psíquico. Além
disso, você pode conjurar uma magia de Bruxo que seja
Encantamento ou Ilusão sem componentes Verbais ou
Somáticos.',78);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(47,11,3,'Mente Desperta','Você pode estabelecer uma conexão telepática com
outra criatura. Como uma Ação Bônus, escolha uma
criatura à sua vista a até 9 metros de você. Vocês
podem se comunicar telepaticamente a uma distância
máxima de 1,5 quilômetros vezes o seu modificador de
Carisma (mínimo de 1,5 quilômetro). Para que a comu-
nicação funcione, ambos devem usar mentalmente um
idioma comum.
A conexão telepática dura um número de minutos
igual ao seu nível de Bruxo. Ela encerra mais cedo se
você usar esta característica para se conectar com uma
criatura diferente.',78);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(48,11,6,'Combatente Clarividente','Ao formar uma ligação telepática com uma criatura
usando Mente Desperta, você pode forçar essa criatura
a realizar uma salvaguarda de Sabedoria contra a CD
para evitar sua magia. Se falhar, a criatura tem Desvan-
tagem em jogadas de ataque contra você e você tem
Vantagem em jogadas de ataque contra essa criatura
pela duração da ligação.
Você pode usar esta característica novamente após
completar um Descanso Curto ou Longo ou gastar um
espaço de magia de Pacto (nenhuma ação é necessária)
para restaurar seu uso.',78);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(49,11,10,'Danação Mística','Seu patrono alienígena lhe concede uma maldição
poderosa. Você sempre tem a magia Danação prepa-
rada. Ao conjurar Danação e escolher um atributo, o
alvo também tem Desvantagem nas salvaguardas do
atributo escolhido pela duração da magia.',78);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(50,11,10,'Escudo Mental','Seus pensamentos não podem ser lidos por telepatia ou
outros meios, a menos que você permita. Você também
tem Resistência a Dano Psíquico e sempre que uma
criatura causar Dano Psíquico a você, essa criatura
sofre a mesma quantidade de dano que você.',78);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(51,11,14,'Criar Servo','Ao conjurar Invocar Aberração, você pode modificá-la
para não exigir Concentração. Ao fazer isso, a duração
da magia se torna 1 minuto para essa conjuração e,
quando invocada, a Aberração tem um número de Pon-
tos de Vida Temporários igual ao seu nível de Bruxo
mais seu modificador de Carisma.
Além disso, na primeira vez de cada turno que a
Aberração atinge uma criatura sob o efeito da sua Da-
nação, a Aberração causa um dano Psíquico adicional
ao alvo igual ao dano bônus dessa magia.',78);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(30,11,121,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(31,11,166,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(32,11,170,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(33,11,358,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(34,11,61,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(35,11,164,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(36,11,70,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(37,11,191,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(38,11,238,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(39,11,362,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(12,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Bruxo' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Patrono Ínfero','Realize um Pacto com os Planos Inferiores
Seu pacto se fundamenta nos Planos Inferiores, reinos
de perdição. Você pode negociar com um lorde demô-
nio como Demogorgon ou Orcus; um arquidiabo como
Asmodeus; ou um Diabo do Fosso, balor, yugoloth ou
uma poderosa megera da noite. Os objetivos desse pa-
trono são malignos — visam à corrupção ou destruição
de tudo, inclusive você — e seu caminho é determinado
pelo seu esforço em se opor a esses objetivos.',78,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(52,12,3,'Bênção do Tenebroso','Ao reduzir um inimigo a 0 Pontos de Vida, você adqui-
re Pontos de Vida Temporários iguais ao seu modifica-
dor de Carisma mais seu nível de Bruxo (mínimo de 1
Ponto de Vida Temporário). Você também recebe esse
benefício se outra pessoa reduzir um inimigo a até 3
metros de você a 0 Pontos de Vida.',79);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(53,12,3,'Magias de Pacto do Ínfero','A magia do seu patrono assegura que você sempre
tenha algumas magias disponíveis; ao atingir um nível
de Bruxo indicado na tabela Magias do Ínfero, você
sempre tem essas magias preparadas.
Magias do Ínfero
Nível de Bruxo Magias
3 Comando, Mãos Flamejantes, Raio Ardente,
Sugestão
5 Bola de Fogo, Nuvem Fétida
7 Escudo Ardente, Muralha de Fogo
9 Missão, Praga de Insetos',79);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(54,12,6,'A Sorte do Próprio Tenebroso','Você pode chamar seu patrono Ínfero para alterar o
destino a seu favor. Ao realizar um teste de atributo
ou uma salvaguarda, você pode usar essa característi-
ca para adicionar 1d10 à sua jogada. Você pode fazer
isso após ver a jogada, mas antes que qualquer um dos
efeitos da jogada ocorra.
Você pode usar essa característica um número de
vezes igual ao seu modificador de Carisma (mínimo de
uma vez), no máximo uma vez por jogada, e restaura
todos os usos gastos ao completar um Descanso Longo.',79);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(55,12,10,'Resistência Ínfera','Ao completar um Descanso Curto ou Longo, escolha
um tipo de dano, exceto Energético. Você tem Resis-
tência a esse tipo de dano até escolher um tipo de dano
diferente com esta característica.',79);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(56,12,14,'Lançar no Inferno','Uma vez por turno, ao atingir uma criatura com uma
jogada de ataque, você pode tentar transportar instan-
taneamente o alvo para os Planos Inferiores. O alvo
deve ser bem-sucedido em uma salvaguarda de Caris-
ma contra a CD para evitar sua magia, ou ele desapare-
ce e atravessa uma paisagem de pesadelo. O alvo sofre
8d10 pontos de dano Psíquico se não for um Ínfero e t
em a condição Incapacitado até o final do seu próximo
turno, quando retorna ao espaço que ocupava ante-
riormente ou ao espaço desocupado mais próximo.
Você pode usar esta característica novamente após
completar um Descanso Longo, a menos que gaste um
espaço de Magia de Pacto (nenhuma ação é necessária)
para restaurar seu uso.',79);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(40,12,64,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(41,12,226,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(42,12,305,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(43,12,355,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(44,12,38,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(45,12,255,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(46,12,141,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(47,12,246,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(48,12,236,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(49,12,290,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(13,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Clérigo' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Domínio da Guerra','Inspire Bravura e Derrote Inimigos
A guerra se manifesta de diversas formas, capaz de
transformar pessoas comuns em heróis. Pode ser
aterrorizante, com crueldades e covardias ofuscando
atos de bravura e coragem. Os Clérigos do Domínio
da Guerra se destacam em batalhas, inspirando outros
a lutar pelo bem ou convertendo atos de violência em
orações.
Os Deuses do Domínio da Guerra observam e
recompensam os guerreiros por suas conquistas. Eles
incluem deuses de honra e cavalheirismo, assim como
de destruição e pilhagem. Outros deuses da guerra
adotam uma postura neutra, apoiando a belicosidade
em todas as suas formas e incentivando os combaten-
tes em todas as situações.',85,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(57,13,3,'Magias de Domínio da Guerra','Sua conexão com este domínio divino garante que
você sempre tenha certas magias preparadas. Ao atin-
gir um nível de Clérigo especificado na tabela Magias
de Domínio da Guerra, você sempre tem as magias
listadas preparadas.
Magias de Domínio da Guerra
Nível de Clérigo Magias Preparadas
3 Arma Espiritual, Arma Mágica, Escudo
da Fé, Raio Guia
5 Guardiões Espirituais, Manto do Cruzado
7 Escudo Ardente, Movimentação Livre
9 Golpe de Arço, Paralisar Monstro',85);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(58,13,3,'Ataque Direcionado','Quando você ou uma criatura a até 9 metros de você
erra uma jogada de ataque, você pode gastar um uso
de seu Canalizar Divindade e dar a essa jogada um
bônus de +10, potencialmente fazendo-o acertar. Você
usa sua Reação para conceder esse bônus a uma joga-
da de ataque a outra criatura.',85);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(59,13,3,'Sacerdote da Guerra','Como uma Ação Bônus, você pode realizar um ataque
com uma arma ou um Ataque Desarmado. Você pode
usar essa Ação Bônus um número de vezes igual ao
seu modificador de Sabedoria (mínimo de uma vez).
Você restaura todos os usos gastos ao completar um
Descanso Curto ou Longo.',86);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(60,13,6,'Bênção do Deus da Guerra','Você pode gastar um uso de seu Canalizar Divindade
para conjurar Arma Espiritual ou Escudo da Fé em vez
de gastar um espaço de magia. Uma magia conjura-
da dessa maneira não requer Concentração. Em vez
disso, a magia permanece por 1 minuto, mas encerra
se você conjurá-la novamente, ter a condição Incapa-
citado ou morrer.',86);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(61,13,17,'Avatar da Guerra','Você adquire Resistência a dano Contundente, Cor-
tante e Perfurante.',86);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(50,13,17,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(51,13,18,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(52,13,142,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(53,13,310,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(54,13,177,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(55,13,224,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(56,13,141,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(57,13,243,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(58,13,175,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(59,13,273,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(14,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Clérigo' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Domínio da Luz','Traga a Luz para Banir a Escuridão
O Domínio da Luz destaca o poder divino de gerar
labaredas e revelação. Seus Clérigos, almas ilumina-
das, possuem a visão clara de suas divindades, encar-
regados de afastar mentiras e dissipar as trevas.
Este domínio está ligado a deuses da verdade, vigi-
lância, beleza, percepção e renovação. Alguns desses
deuses são identificados com o sol ou como condu-
tores de carruagens que guiam o sol pelo céu. Outros
atuam como sentinelas contra o engano, enquanto
algumas divindades da beleza e da arte ensinam que a
arte é um caminho para o aprimoramento da alma.',86,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(62,14,3,'Brilho do Amanhecer','Como uma ação Usar Magia, você ergue seu Símbolo
Sagrado e gasta o uso de seu Canalizar Divindade
para emitir um feixe de luz em uma Emanação de 9
metros originada em você. Qualquer Escuridão má-
gica, como a criada pela magia Escuridão, nessa área
é dissipada. Além disso, cada criatura à sua escolha
nessa área deve realizar uma salvaguarda de Consti-
tuição, sofrendo dano Radiante igual a 2d10 mais seu
nível de Clérigo se falhar ou metade desse dano em
caso de sucesso.',86);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(63,14,3,'Labareda Protetora','Quando uma criatura à sua vista a até 9 metros de
você realiza uma jogada de ataque, você pode execu-
tar uma Reação para impor Desvantagem na jogada
de ataque, fazendo com que a luz brilhe antes de acer-
tar ou errar.
Você pode usar essa característica um número de
vezes igual ao seu modificador de Sabedoria (mínimo
de uma vez) e restaura todos os usos gastos ao com-
pletar um Descanso Longo.',86);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(64,14,3,'Magias de Domínio da Luz','Sua conexão com este domínio divino garante que
você sempre tenha certas magias preparadas. Ao
atingir um nível de Clérigo especificado na tabela Ma-
gias de Domínio da Luz, você sempre tem as magias
listadas preparadas.
Magias de Domínio da Luz
Nível de Clérigo Magias Preparadas
3 Fogo das Fadas, Mãos Ardentes, Raio
Ardente, Ver o Invisível
5 Bola de Fogo, Luz do Dia
7 Muralha de Fogo, Olho Arcano
9 Coluna de Chamas, Vidência',87);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(65,14,6,'Labareda Protetora Aprimorada','Você restaura todos os usos gastos da sua Labare-
da Protetora ao completar um Descanso Curto ou
Longo.
Além disso, sempre que usar Labareda Protetora,
você pode conceder ao alvo do ataque desencadeado
um número de Pontos de Vida Temporários igual a
2d6 mais seu modificador de Sabedoria.',87);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(66,14,17,'Coroa de Luz','Como uma ação Usar Magia, você emite uma aura de
luz solar que dura 1 minuto ou até que você a encerre
(nenhuma ação é necessária). Você emite Luz Ple-
na em um raio de 18 metros e Meia-luz por mais 9
metros. Seus inimigos na Luz Plena têm Desvantagem
em salvaguardas contra seu Brilho do Amanhecer e
qualquer magia que cause dano Ígneo ou Radiante.
Você pode usar esta característica um número de
vezes igual ao seu modificador de Sabedoria (mínimo
de uma vez) e restaura todos os usos gastos ao com-
pletar um Descanso Longo.',87);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(60,14,163,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(61,14,226,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(62,14,305,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(63,14,381,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(64,14,38,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(65,14,220,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(66,14,246,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(67,14,257,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(68,14,63,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(69,14,382,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(15,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Clérigo' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Domínio da Trapaça','Pregue Peças e Desafie as Autoridades
O Domínio da Trapaça fornece magias de enganação,
ilusão e furtividade. Os Clérigos que usam essa magia
são uma força disruptiva no mundo, perfurando o
orgulho, zombando de tiranos, libertando cativos e
desprezando tradições vazias. Eles preferem estrata-
gemas e brincadeiras ao confronto direto.
Os deuses da trapaça são instigadores e trapaceiros
que desafiam a ordem entre deuses e mortais. Eles
personificam a mudança e a agitação social, sendo
patronos de ladrões, vigaristas, apostadores, rebeldes
e libertadores. Ordens religiosas secretas, especial-
mente as que buscam minar governos ou hierarquias
opressivas, também se apoiam no poder do Domínio
da Trapaça.',87,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(67,15,3,'Magias de Domínio da Trapaça','Sua conexão com este domínio divino garante que
você sempre tenha certas magias preparadas. Ao atin-
gir um nível de Clérigo especificado na tabela Magias
de Domínio da Trapaça, você sempre tem as magias
listadas preparadas.
Magias de Domínio da Trapaça
Nível de Clérigo Magias Preparadas
3 Disfarçar-se, Enfeitiçar Pessoa,
Invisibilidade, Passo Sem Rastro
5 Indetectável, Padrão Hipnótico
7 Confusão, Porta Dimensional
9 Dominar Pessoa, Modificar Memória',88);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(68,15,3,'Bênção do Trapaceiro','Com uma ação Usar Magia, você pode escolher a si ou
a uma criatura voluntária a até 9 metros de você para
ter Vantagem em testes de Destreza (Furtividade).
Essa bênção permanece até você completar um Des-
canso Longo ou usar esta característica novamente.',88);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(69,15,3,'Invocar Duplicidade','Como uma Ação Bônus, você pode gastar um uso de
seu Canalizar Divindade para criar uma ilusão visual
perfeita de si em um espaço desocupado à sua vista a
até 9 metros de si. A ilusão é intangível e não ocupa
seu espaço. Ela permanece por 1 minuto e acaba se
você tiver a condição Incapacitado ou a encerrar (ne-
nhuma ação é necessária). A ilusão é animada e imita
suas expressões e gestos. Enquanto ela persistir, você
adquire os seguintes benefícios.
Conjurar Magias. Você pode conjurar magias como
se estivesse no espaço da ilusão, mas deve usar seus
próprios sentidos.
Distração. Quando você e sua ilusão estão a até 1,5
metro de uma criatura que pode ver a ilusão, você
tem Vantagem em jogadas de ataque contra essa
criatura, considerando quão perturbadora a ilusão é
para o alvo.
Mover. Como uma Ação Bônus, você pode
mover a ilusão até 9 metros para um espaço
desocupado que esteja a até 36 metros de
você.',88);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(70,15,6,'Transposição do Trapaceiro','Ao executar a Ação Bônus para criar ou mo-
ver a ilusão de seu Invocar Duplicidade, você
pode se teleportar, trocando de lugar com a
ilusão.',88);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(71,15,17,'Duplicidade Aprimorada','A ilusão de seu Invocar Duplicidade ficou mais pode-
rosa das seguintes maneiras.
Distração Compartilhada. Quando você e seus alia-
dos realizam jogadas de ataque contra uma criatura
a até 1,5 metro da ilusão, as jogadas de ataque têm
Vantagem.
Ilusão de Cura. Quando a ilusão termina, você ou
uma criatura à sua escolha a até 1,5 metro dela recu-
pera um número de Pontos de Vida igual ao seu nível
de Clérigo.',88);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(70,15,124,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(71,15,137,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(72,15,188,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(73,15,278,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(74,15,184,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(75,15,263,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(76,15,70,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(77,15,287,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(78,15,129,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(79,15,238,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(16,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Clérigo' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Domínio da Vida','Alivie as Feridas do Mundo
O Domínio da Vida se concentra na energia positi-
va que ajuda a sustentar toda a vida no multiverso.
Os clérigos que acessam este domínio são mestres
da cura, usando essa força vital para curar muitas
feridas.
A existência deste domínio repousa na energia
positiva que o envolve, atraindo Clérigos de várias
tradições religiosas. Está especialmente conectado
a divindades agrícolas, deuses da cura e resistência,
além de entidades do lar e da comunidade. Ordens re-
ligiosas voltadas para a cura também buscam a magia
deste domínio.',89,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(72,16,3,'Magias de Domínio da Vida','Sua conexão com este domínio divino garante que
você sempre tenha certas magias preparadas. Ao
atingir um nível de Clérigo especificado na tabela Ma-
gias de Domínio da Vida, você sempre tem as magias
listadas preparadas.
Magias de Domínio da Vida
Nível de Clérigo Magias Preparadas
3 Auxílio, Bênção, Curar Ferimentos,
Restauração Menor
5 Palavra Curativa em Massa, Revivificar
7 Aura de Vida, Proteção
Contra a Morte
9 Curar Ferimentos em Massa,
Restauração Maior',89);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(73,16,3,'Discípulo da Vida','Ao conjurar uma magia com um espaço de magia que
restaura Pontos de Vida em uma criatura, essa cria-
tura recupera Pontos de Vida adicionais no turno da
conjuração. Os Pontos de Vida adicionais são iguais a
2 mais o nível do espaço de magia.',89);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(74,16,3,'Preservar a Vida','Com uma ação Usar Magia, você exibe seu Símbolo
Sagrado e usa seu Canalizar Divindade para evocar
uma energia de cura que pode restaurar um número
de Pontos de Vida igual a cinco vezes seu nível de
Clérigo. Escolha criaturas Sangrando a até 9 metros
de você (que pode incluir você) e divida esses Pontos
de Vida entre elas. Esta característica pode restaurar
uma criatura a não mais que a metade dos Pontos de
Vida máximo dela.',89);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(75,16,6,'Curandeiro Abençoado','Magias de cura que você conjurar nos outros também
o curam. Imediatamente após conjurar uma magia
com um espaço de magia que restaure Pontos de Vida
em uma criatura que não seja você, você recupera
Pontos de Vida iguais a 2 mais o círculo do espaço de
magia.',89);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(76,16,17,'Cura Suprema','Ao usar uma magia ou Canalizar Divindade para
restaurar Pontos de Vida em uma criatura, não jogue
os dados normalmente; em vez disso, utilize o maior
resultado de cada dado. Por exemplo, ao restaurar
2d6 Pontos de Vida, você restaura 12.',89);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(80,16,31,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(81,16,36,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(82,16,99,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(83,16,333,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(84,16,265,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(85,16,336,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(86,16,27,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(87,16,297,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(88,16,100,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(89,16,332,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(17,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Druida' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Círculo da Lua','Assuma Formas Animais para Proteger a Vida Selvagem
Druidas do Círculo da Lua canalizam a magia lunar
para se transformarem. A ordem se reúne sob a lua
para compartilhar informações e realizar rituais.
Assim como a lua é mutável, um Druida desse círculo
pode espreitar como um grande felino em uma noite,
sobrevoar as copas das árvores como uma águia no
dia seguinte e, depois, atravessar a vegetação como um
urso para afastar um monstro invasor. A vida selvagem
corre no sangue do Druida.',96,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(77,17,3,'Formas Animais dos Círculos Druídicos','Você pode canalizar a magia lunar ao assumir uma
Forma Selvagem, obtendo os seguintes benefícios.
Nível de Desafio. O Nível de Desafio máximo para
a forma é igual ao seu nível de Druida dividido por 3
(arredondado para baixo).
Classe de Armadura. Até sair da forma, sua CA passa
a ser 13 + seu modificador de Sabedoria, se esse valor
for maior que a CA da Fera.
Pontos de Vida Temporários. Você adquire um núme-
ro de Pontos de Vida Temporários igual a três vezes o
seu nível de Druida.',96);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(78,17,3,'Magias do Círculo da Lua','Ao atingir um nível de Druida detalhado na tabela
Magias do Círculo da Lua, você tem a as magias da lista
sempre preparadas.
Além disso, você pode conjurar as magias dessa ca-
racterística enquanto estiver em uma Forma Selvagem.
Magias do Círculo da Lua
Nível de Druida Magias de Círculo Druídico
3 Curar Ferimentos, Fagulha Estelar,
Raio Lunar
5 Invocar Animais
7 Fonte do Luar
9 Curar Ferimentos em Massa',96);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(79,17,6,'Formas Animais dos Círculos Druídicos Aprimorada','Enquanto estiver em uma Forma Selvagem, você ad-
quire os seguintes benefícios.
Radiância Lunar. Cada um de seus ataques na Forma
Selvagem pode causar seu tipo de dano normal ou
dano Radiante. Você escolhe cada vez que acerta com
esses ataques.
Vigor Aumentado. Você pode adicionar seu modifica-
dor de Sabedoria às suas salvaguardas de Constituição.',96);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(80,17,10,'Passo Lunar','Você se transporta magicamente, reaparecendo em
meio a uma explosão de luar. Como uma Ação Bônus,
você se teleporta até 9 metros para um espaço desocu-
pado à sua vista e tem Vantagem na próxima jogada de
ataque que realizar antes do final deste turno.
Você pode usar essa característica um número de
vezes igual ao seu modificador de Sabedoria (mínimo
de uma vez) e restaura todos os usos gastos ao comple-
tar um Descanso Longo. Você também pode recuperar
usos gastando um espaço de magia de 2º círculo ou
superior para cada uso que deseja recuperar (nenhuma
ação é necessária).',97);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(81,17,14,'Forma Lunar','O poder da lua permeia você, concedendo os seguintes
benefícios.
Radiância Lunar Aprimorada. Uma vez por turno,
você pode causar 2d10 pontos de dano Radiante
adicional a um alvo que você acerta com o ataque da
Forma Selvagem.
Luar Compartilhado. Sempre que usar Passo Lunar,
você também pode teleportar uma criatura voluntária.
Essa criatura deve estar a até 3 metros de você, e você
a teleporta para um espaço desocupado à sua vista a
até 3 metros do seu destino.',97);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(90,17,99,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(91,17,156,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(92,17,311,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(93,17,192,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(94,17,165,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(95,17,100,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(18,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Druida' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Círculo da Terra','Celebre a Conexão com o Mundo Natural
O Círculo da Terra é composto por místicos e sábios
que preservam conhecimentos e rituais ancestrais.
Esses Druidas se reúnem em círculos sagrados de
árvores ou pedras para sussurrar segredos primordiais
em druídico. Os membros mais sábios do círculo atuam
como sumos sacerdotes de suas comunidades.',97,'[{"id": "arido", "name": "Árido"}, {"id": "polar", "name": "Polar"}, {"id": "temperado", "name": "Temperado"}, {"id": "tropical", "name": "Tropical"}]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(82,18,3,'Auxílio da Terra','Como uma ação Usar Magia, você pode gastar um
uso de sua Forma Selvagem e escolher um ponto a até
18 metros de você. Flores que concedem vitalidade e
espinhos drenadores de vida surgem momentaneamen-
te em uma Esfera de 3 metros de raio, centrada nesse
ponto. Cada criatura à sua escolha na Esfera deve
realizar uma salvaguarda de Constituição contra a CD
para evitar sua magia, sofrendo 2d6 pontos de dano
Necrótico se falhar ou metade desse dano em caso de
sucesso. Uma criatura à sua escolha na área restaura
2d6 Pontos de Vida.
O dano e cura aumentam em 1d6 quando você atinge
o nível 10 (3d6) e 14 (4d6) de Druida.',97);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(83,18,3,'Magias do Círculo da Terra','Sempre que completar um Descanso Longo, escolha
um tipo de terreno: árido, polar, temperado ou tropi-
cal. Consulte a tabela abaixo correspondente ao tipo
escolhido; você tem a lista de magias preparadas de seu
nível de Druida e inferior.
Terreno Árido
Nível do Druida Magias de Círculo Druídico
3 Mãos Flamejantes, Raio de Fogo, Turvar
5 Bola de Fogo
7 Malogro
9 Muralha de Pedra
Terreno Polar
Nível do Druida Magias de Círculo Druídico
3 Névoa Obscurecente, Paralisar Pessoa,
Raio de Gelo
5 Nevasca
7 Tempestade Glacial
9 Cone de Frio
Terreno Temperado
Nível do Druida Magias de Círculo Druídico
3 Passo Nebuloso, Sono, Toque Chocante
5 Relâmpago
7 Movimentação Livre
9 Passo Arbóreo
Terreno Tropical
Nível do Druida Magias de Círculo Druídico
3 Bolha Ácida, Raio Nauseante, Teia
5 Nuvem Fétida
7 Polimorfia
9 Praga de Insetos',97);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(84,18,6,'Recuperação Natural','Você pode conjurar uma das magias de 1º círculo ou
superior que preparou de sua característica Magias
de Círculo Druídico sem gastar um espaço de magia, e
deve completar um Descanso Longo antes de fazê-lo
novamente.
Além disso, ao completar um Descanso Curto, pode
escolher recuperar espaços de magia gastos. A soma-
tória dos círculos desses espaços deve ser menor ou
igual à metade do seu nível como Druida (arredonda-
do para cima), e nenhum deles pode ser de 6º círculo
ou superior. Por exemplo, se você for um Druida de
nível 6, pode recuperar até três círculos de espaços de
magia. Você pode recuperar um espaço de magia de 3º
círculo, ou um de 2º círculo e um de 1º círculo, ou três
de 1º círculo. Após recuperar espaços de magia com
esta característica, você não pode fazê-lo novamente
até completar um Descanso Longo.',98);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(85,18,10,'Proteção Natural','Você é imune à condição Envenenado e tem Resistên-
cia a um tipo de dano associado à sua escolha atual de
terreno na característica Magias de Círculo Druídico,
conforme mostrado na tabela Proteção Natural.
Proteção Natural
Tipo de Tipo de
Terreno Resistência Terreno Resistência
Árido Ígneo Temperado Elétrico
Polar Gélido Tropical Venenoso',98);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(86,18,14,'Santuário Natural','Como uma ação Usar Magia, você pode gastar um uso
de sua Forma Selvagem e produzir árvores e vinhas
espectrais que aparecem em um Cubo de 4,5 metros de
lados no chão a até 36 metros de você. Elas permane-
cem por 1 minuto ou até você morrer, ou ter a condi-
ção Incapacitado. Você e seus aliados têm Cobertura
Parcial enquanto estiverem nessa área, e seus aliados
adquirem a Resistência atual da sua Proteção Natural
enquanto estão lá.
Como uma Ação Bônus, você pode mover o Cubo até
18 metros para o chão a até 36 metros de você.',98);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(96,18,226,3,1,'arido','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(97,18,307,3,1,'arido','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(98,18,380,3,1,'arido','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(99,18,38,5,1,'arido','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(100,18,222,7,1,'arido','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(101,18,248,9,1,'arido','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(102,18,253,3,1,'polar','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(103,18,274,3,1,'polar','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(104,18,308,3,1,'polar','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(105,18,251,5,1,'polar','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(106,18,367,7,1,'polar','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(107,18,69,9,1,'polar','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(108,18,277,3,1,'temperado','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(109,18,353,3,1,'temperado','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(110,18,372,3,1,'temperado','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(111,18,322,5,1,'temperado','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(112,18,243,7,1,'temperado','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(113,18,276,9,1,'temperado','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(114,18,40,3,1,'tropical','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(115,18,313,3,1,'tropical','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(116,18,361,3,1,'tropical','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(117,18,255,5,1,'tropical','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(118,18,285,7,1,'tropical','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(119,18,290,9,1,'tropical','Magias do terreno escolhido ao completar um Descanso Longo.');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(19,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Druida' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Círculo das Estrelas','Domine os Segredos Ocultos nas Constelações
O Círculo das Estrelas segue os padrões celestiais des-
de tempos imemoriais, descobrindo segredos ocultos
entre as constelações. Ao compreender esses segredos,
os druidas deste círculo buscam dominar os poderes do
cosmos.',98,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(87,19,3,'Forma Estrelada','Como uma Ação Bônus, você pode gastar um uso de
sua característica Forma Selvagem para assumir uma
forma estrelada em vez de multimorfar.
Enquanto em sua forma estrelada, você mantém suas
estatísticas de jogo, mas seu corpo se torna luminoso,
com articulações que brilham como estrelas e linhas
brilhantes conectando-as, como em um mapa estelar.
Essa forma emite Luz Plena em um raio de 3 metros e
Meia-luz por mais 3 metros. A forma dura 10 minutos
e encerra se você a dispensar (nenhuma ação é neces-
sária), ter a condição Incapacitado ou se você usar essa
característica novamente.
Sempre que você assumir sua forma estrelada, esco-
lha qual das constelações a seguir brilha em seu corpo;
sua escolha concede certos benefícios enquanto estiver
na forma.
Arqueiro. Uma constelação de um arqueiro aparece
em você. Ao ativar e nos turnos subsequentes como
uma Ação Bônus, você pode realizar um ataque mágico
à distância, disparando uma flecha luminosa que atinge
uma criatura a até 18 metros. Em caso de acerto, o
ataque causa 1d8 pontos de dano Radiante + seu modi-
ficador de Sabedoria.
Dragão. Uma constelação de um dragão sábio apare-
ce em você. Quando realizar um teste de Inteligência
ou Sabedoria, ou uma salvaguarda de Constituição
para manter a Concentração, você trata um resultado
9 ou menor no d20 como um 10.
Taça. Uma constelação de um cálice vivificante apa-
rece em você. Sempre que você conjurar uma magia,
usando um espaço de que restaure Pontos de Vida em
uma criatura, você ou outra criatura a até 9 metros de
você pode restaurar Pontos de Vida iguais a 1d8 + seu
modificador de Sabedoria.',98);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(88,19,3,'Mapa Estelar','Você cria um mapa estelar como parte de seus estu-
dos celestiais. Ele é um objeto Minúsculo, e você pode
usá-lo como Foco de Conjuração para suas magias de
Druida. Você determina sua forma jogando na tabela
Mapa Estelar ou escolhendo uma.
Enquanto estiver segurando o mapa, você tem as ma-
gias Orientação e Raio Guia preparadas, e pode conjurar
Raio Guia sem gastar um espaço de magia. Você pode
conjurá-la dessa forma um número de vezes igual ao
seu modificador de Sabedoria (mínimo de uma vez), e
restaura todos os usos gastos ao completar um Descan-
so Longo.
Se você perder o mapa, pode realizar uma cerimônia
de 1 hora para criar magicamente um substituto. Essa
cerimônia pode ser realizada durante um Descanso
Curto ou Longo e destrói o mapa anterior.
Mapa Estelar
1d6 Formato do Mapa
1 Um pergaminho com representações das constelações
2 Uma tabuleta de pedra com pequenos buracos
perfurados nela
3 Uma pele de urso-coruja trabalhada com símbolos
estelares
4 Uma coleção de mapas encadernados em uma
capa de ébano
5 Um cristal incrustado com padrões estrelados
6 Um disco de vidro retratando constelações',99);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(89,19,6,'Presságio Cósmico','Sempre que você completar um Descanso Longo, pode
consultar seu Mapa Estelar em busca de presságios
e jogar um dado. Até completar o próximo Descanso
Longo, você tem acesso a uma Reação especial com
base no número que obteve:
Prosperidade (par). Sempre que uma criatura à
sua vista a até 9 metros de você realizar um Teste de
D20, você pode executar uma Reação para jogar 1d6 e
adicionar o resultado jogado ao total.
Infortúnio (ímpar). Sempre que uma criatura à sua
vista a até 9 metros de você realizar um Teste de D20,
você pode executar uma Reação para jogar 1d6 e sub-
trair o resultado jogado do total.
Você pode usar essa Reação um número de vezes
igual ao seu modificador de Sabedoria (mínimo de uma
vez) e restaura todos os usos gastos ao completar um
Descanso Longo.',100);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(90,19,10,'Constelações Cintilantes','As constelações da sua Forma Estrelada melhoram. O
1d8 do Arqueiro e da Taça torna-se 2d8, e enquanto o
Dragão estiver ativo, você adquire um Deslocamento
de Voo de 6 metros e pode pairar.
Além disso, no início de cada um dos seus turnos
enquanto estiver na sua Forma Estrelada, você pode
alterar qual constelação brilha em seu corpo.',100);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(91,19,14,'Repleto de Estrelas','Enquanto estiver em sua Forma Estrelada, você se
torna parcialmente incorpóreo e tem Resistência a
dano Contundente, Cortante e Perfurante.',100);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(120,19,262,3,1,'','Exige segurar o Mapa Estelar. Consulte os usos de Raio Guia na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(121,19,310,3,1,'','Exige segurar o Mapa Estelar. Consulte os usos de Raio Guia na característica.');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(20,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Druida' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Círculo do Mar','Torne-se Um com as Marés e Tempestades
Druidas do Círculo do Mar canalizam as forças
tempestuosas dos oceanos e das tormentas. Alguns se
veem como encarnações da ira da natureza, buscando
vingança contra aqueles que destroem o meio am-
biente. Outros procuram uma unidade mística com a
natureza ao sintonizarem-se com o fluxo e refluxo das
marés, seguindo a correnteza e as ondas, ouvindo os
sussurros e rugidos indecifráveis dos ventos.',100,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(92,20,3,'Ira do Mar','Como uma Ação Bônus, você pode gastar um uso da
sua Forma Selvagem para manifestar uma Emanação
de 1,5 metro, que toma a forma de respingos de água
do oceano ao seu redor por 10 minutos. Ela se encerra
caso você a disperse (nenhuma ação é necessária), ma-
nifeste-a novamente ou tenha a condição Incapacitado.
Ao manifestar a Emanação e como uma Ação Bônus
em seus turnos subsequentes, você pode escolher outra
criatura à sua vista na Emanação. O alvo deve ser bem-
-sucedido em uma salvaguarda de Constituição contra
a sua CD para evitar magia ou sofre dano Gélido e, se
a criatura for Grande ou menor, é empurrada até 4,5
metros para longe de você. Para determinar esse dano,
jogue um número de d6s igual ao seu modificador de
Sabedoria (mínimo de um dado).',101);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(93,20,3,'Magias do Círculo do Mar','Ao atingir um nível de Druida detalhado na tabela Ma-
gias do Círculo do Mar, você tem a as magias da lista
sempre preparadas.
Magias do Círculo do Mar
Nível de Druida Magias de Círculo Druídico
3 Despedaçar, Lufada de Vento, Névoa
Obscurecente, Onda Trovejante, Raio
de Gelo
5 Relâmpago, Respirar na Água
7 Controlar Água, Tempestade Glacial
9 Invocar Elemental, Paralisar Monstro',101);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(94,20,6,'Afinidade Aquática','O tamanho da Emanação criada pela sua Ira do Mar
aumenta para 3 metros.
Além disso, você adquire um Deslocamento de Nata-
ção igual ao seu Deslocamento.',101);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(95,20,10,'Filho da Tempestade','Sua Ira do Mar confere dois benefícios adicionais en-
quanto estiver ativa, conforme detalhado abaixo.
Voo. Você adquire um Deslocamento de Voo igual ao
seu Deslocamento.
Resistência. Você tem Resistência a dano Elétrico,
Gélido e Trovejante.',101);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(96,20,14,'Manifestação Oceânica','Em vez de manifestar a Emanação da Ira do Mar ao
seu redor, você pode manifestá-la ao redor de uma
criatura voluntária a até 18 metros de você. Essa
criatura adquire todos os benefícios da Emanação,
usando sua CD para evitar magia e seu modificador de
Sabedoria.
Além disso, você pode manifestar a Emanação ao re-
dor de si mesmo e da outra criatura ao gastar dois usos
da sua Forma Selvagem, em vez de um, ao manifestá-la.',101);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(122,20,108,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(123,20,218,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(124,20,253,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(125,20,259,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(126,20,308,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(127,20,322,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(128,20,329,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(129,20,76,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(130,20,367,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(131,20,198,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(132,20,273,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(21,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Feiticeiro' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Feitiçaria Aberrante','Exerça o Sobrenatural Poder Psiônico
Uma influência alienígena envolveu sua mente, con-
cedendo-lhe poder psiônico. Agora, você pode tocar
outras mentes e moldar o mundo ao seu redor. Esse
poder brilhará em você como um farol de esperança
para os outros? Ou você será um terror para aqueles
que sentirem o impacto de sua mente?
Talvez um vento psíquico do Plano Astral tenha car-
regado energia psiônica para você, ou você tenha sido
exposto à influência deformadora do Reino Distante.
Também é possível que um devorador de mentes girino
tenha sido implantado em você, mas sua transformação
em um devorador de mentes nunca ocorreu; agora o
poder psiônico do girino é seu. Independente de como
você adquiriu esse poder, sua mente está em chamas
com ele.',109,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(97,21,3,'Fala Telepática','Você pode estabelecer comunicação telepática com
outras criaturas. Como uma Ação Bônus, escolha
uma criatura que esteja à sua vista e a até 9 metros de
você. Você e a criatura escolhida podem se comunicar
telepaticamente um com o outro enquanto vocês dois
estão a um número de quilômetros um do outro igual
1,5 vezes o seu modificador de Carisma (mínimo de 1,5
quilômetro). Para se entender reciprocamente, cada
um deve usar mentalmente um idioma que o outro
conheça.
A conexão telepática dura um número de minutos
igual ao seu nível de Feiticeiro. Ele encerra mais cedo
se você usar essa habilidade para se conectar com uma
criatura diferente.',109);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(98,21,3,'Magias Psiônicas','Ao atingir um nível de Feiticeiro detalhado na tabela
Magias Psiônicas, você tem as magias listadas sempre
preparadas.
Magias Psiônicas
Nível de Feiticeiro Magias
3 Acalmar Emoções, Braços de Hadar,
Detectar Pensamentos, Sussurros
Dissonantes, Talho Mental
5 Fome de Hadar, Remeter
7 Invocar Aberração, Tentáculos Negros
de Evard
9 Ligação Telepática de Rary, Telecinese',109);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(99,21,6,'Defesas Psíquicas','Você tem Resistência a dano Psíquico e Vantagem
em salvaguardas para evitar ou encerrar as condições
Amedrontado ou Enfeitiçado.',110);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(100,21,6,'Feitiçaria Psiônica','Ao conjurar qualquer magia de 1º círculo ou superior
com sua característica Magias Psiônicas, você pode
conjurá-la gastando um espaço de magia normal ou
gastando um número de Pontos de Feitiçaria igual
ao círculo da magia. Se você conjurar a magia usan-
do Pontos de Feitiçaria, ela não requer componentes
Verbais ou Somáticos e não requer componentes
Materiais, a menos que sejam consumidos pela magia
ou tenham um custo detalhado nela.',110);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(101,21,14,'Revelação em Carne','Você pode revelar a verdade oculta dentro de você.
Como uma Ação Bônus, você pode gastar 1 Ponto de
Feitiçaria ou mais para alterar magicamente seu corpo
por 10 minutos. Para cada Ponto de Feitiçaria gasto,
você adquire um dos seguintes benefícios à sua esco-
lha, cujos efeitos duram até que a alteração termine.
Adaptação Aquática. Você adquire Deslocamento de
Natação igual ao dobro do seu Deslocamento e pode
respirar debaixo d’água. Guelras crescem do seu pesco-
ço ou se alargam atrás das orelhas e seus dedos ficam
palmados ou você desenvolve cílios contorcidos.
Movimento Vermiforme. Seu corpo, com qualquer
equipamento que você esteja usando ou carregando,
se torna viscoso e flexível. Você pode se mover por
qualquer espaço tão estreito quanto 2,5 centímetros e
pode gastar 1,5 metro de movimento para escapar de
restrições não mágicas ou da condição Imobilizado.
Ver o Invisível. Você pode ver qualquer criatura
Invisível a até 18 metros de você que não esteja atrás
de Cobertura Total. Seus olhos também se tornam
negros ou se transformam em filamentos sensoriais
contorcidos.
Voo Reluzente. Você adquire um Deslocamento de
Voo igual ao seu Deslocamento e pode pairar. Durante
o voo, sua pele brilha com muco ou luz sobrenatural.',110);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(102,21,18,'Implosão de Distorção','Você pode liberar uma anomalia de deformação es-
pacial. Como uma ação Usar Magia, você se teleporta
para um espaço desocupado à sua vista a até 36 metros
de distância de si. Imediatamente após desaparecer,
cada criatura a até 9 metros do espaço abandonado
deve realizar uma salvaguarda de Força contra a CD
para evitar sua magia. Se falhar, a criatura sofre 3d10
pontos de dano Energético e é puxada para o espaço
que você deixou, terminando no espaço desocupado
mais próximo. Em caso de sucesso, a criatura sofre
apenas metade do dano.
Você pode usar esta característica novamente após
completar um Descanso Longo ou gastando 5 Pontos
de Feitiçaria (nenhuma ação é necessária).',110);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(133,21,1,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(134,21,43,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(135,21,121,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(136,21,358,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(137,21,359,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(138,21,164,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(139,21,323,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(140,21,191,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(141,21,369,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(142,21,211,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(143,21,362,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(22,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Feiticeiro' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Feitiçaria Dracônica','Respire a Magia dos Dragões
Sua magia inata provém da dádiva de um dragão.
Talvez um dragão antigo, que estava à beira da morte,
tenha legado parte de seu poder mágico a você ou a um
de seus antepassados. Você pode ter absorvido a magia
de um local impregnado com o poder dos dragões. Ou
talvez tenha manuseado um tesouro retirado do covil
de um dragão, repleto de poder dracônico. Ou quem
sabe você tenha um dragão como ancestral.',110,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(103,22,3,'Magias Dracônicas','Ao atingir um nível de Feiticeiro detalhado na tabela
Magias Dracônicas, você tem as magias listadas sempre
preparadas.
Magias Dracônicas
Nível de Feiticeiro Magias
3 Alterar-se, Comando, Orbe Cromático,
Sopro de Dragão
5 Medo, Voo
7 Enfeitiçar Monstro, Olho Arcano
9 Invocar Dragão, Lendas e Histórias',110);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(104,22,3,'Resiliência Dracônica','A magia em seu corpo manifesta traços físicos da bên-
ção dracônica. Seus Pontos de Vida máximos aumen-
tam em 3, e aumentam em 1 sempre que você atinge
outro nível de Feiticeiro.
Partes da sua pele são cobertas por finas escamas re-
luzentes, semelhantes às de um dragão. Enquanto não
estiver vestindo armadura, sua Classe de Armadura
base é igual a 10 mais seus modificadores de Destreza
e Carisma.',110);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(105,22,6,'Afinidade Elemental','Sua magia dracônica tem relação com um tipo de dano
associado a dragões. Escolha um desses tipos: Ácido,
Elétrico, Gélido, Ígneo ou Venenoso.
Você tem Resistência a esse tipo de dano e ao conju-
rar uma magia que cause dano do tipo associado com a
sua ancestralidade dracônica, pode adicionar seu modi-
ficador de Carisma a uma jogada de dano dessa magia.',110);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(106,22,14,'Asas de Dragão','Como uma Ação Bônus, você pode fazer com que asas
dracônicas apareçam em suas costas. As asas duram 1
hora ou até você encerrar este efeito (nenhuma ação é
necessária). Pela duração, você tem um Deslocamento
de Voo de 18 metros.
Você pode usar esta característica novamente após
completar um Descanso Longo ou gastando 3 Pontos
de Feitiçaria (nenhuma ação é necessária) para restau-
rar seu uso.',110);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(107,22,18,'Companheiro Dracônico','Você pode conjurar Invocar Dragão sem um componen-
te Material. Além disso, pode conjurá-la uma vez sem
gastar um espaço de magia, recuperando a capacidade
de conjurá-la deste modo ao completar um Descanso
Longo.
Ao começar a conjurar a magia, você pode modificá-
-la para não exigir Concentração e a duração da magia
se torna 1 minuto para esta conjuração.',111);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(144,22,6,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(145,22,64,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(146,22,261,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(147,22,354,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(148,22,230,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(149,22,389,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(150,22,136,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(151,22,257,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(152,22,196,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(153,22,207,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(23,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Feiticeiro' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Feitiçaria Mecânica','Canalize as Forças Cósmicas da Ordem
A força cósmica da ordem o envolveu em magia. Esse
poder provém de Mecanos ou de um reino semelhante
— um plano de existência moldado inteiramente pela efi-
ciência de um relógio. Você ou alguém de sua linhagem
pode ter se envolvido nas maquinações dos modrons, os
seres ordenados que habitam Mecanos. Talvez seu an-
tepassado tenha até participado da Grande Marcha dos
Modrons. Seja qual for sua origem, o poder da ordem
pode parecer estranho para os outros, mas, para você,
ele é parte de um sistema vasto e glorioso.',111,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(108,23,3,'Magias Mecânicas','Ao atingir um nível de Feiticeiro detalhado na tabela
Magias Mecânicas, você tem as magias listadas sempre
preparadas.
Magias Mecânicas
Nível de Feiticeiro Magias
3 Alarme, Auxílio, Proteção Contra o Bem e o
Mal, Restauração Menor
5 Dissipar Magia, Proteção contra Energia
7 Invocar Constructo, Movimentação Livre
9 Muralha de Energia, Restauração Maior
Além disso, consulte a tabela Manifestações da Ordem
e escolha ou determine aleatoriamente a maneira como
sua conexão com a ordem se manifesta enquanto você
conjura suas magias de Feiticeiro.
Manifestações da Ordem
1d6 Manifestação
1 Engrenagens espectrais pairam atrás de você.
2 Os ponteiros de um relógio giram em seus olhos.
3 Sua pele brilha com um reflexo acobreado.
4 Equações flutuantes e objetos geométricos se
sobrepõem ao seu corpo.
5 Seu Foco de Conjuração assume temporariamente a
forma de um mecanismo de relógio Minúsculo.
6 O tique-taque das engrenagens ou o toque de um
relógio podem ser ouvidos por você e por aqueles
afetados por sua magia.',111);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(109,23,3,'Restaurar Equilíbrio','Sua conexão com o plano de ordem absoluta permite
equalizar momentos caóticos. Quando uma criatura
à sua vista a até 18 metros de você estiver prestes a
jogar um d20 com Vantagem ou Desvantagem, você
pode executar uma Reação para evitar que o teste seja
afetado por Vantagem e Desvantagem.
Você pode usar essa característica um número de
vezes igual ao seu modificador de Carisma (mínimo de
uma vez) e restaura todos os usos gastos ao completar
um Descanso Longo.',112);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(110,23,6,'Bastião da Lei','Você pode acessar a grande equação da existência para
imbuir uma criatura com um escudo cintilante de or-
dem. Como uma ação Usar Magia, você pode gastar de
1 a 5 Pontos de Feitiçaria para criar uma proteção má-
gica ao seu redor ou de outra criatura à sua vista a até
9 metros de você. A proteção é representada por um
número de d8s igual ao número de Pontos de Feitiçaria
gastos para criá-la. Quando a criatura protegida sofre
dano, ela pode gastar um número desses dados, jogá-los
e reduzir o dano sofrido pelo resultado desses dados.
A proteção dura até você completar um Descanso
Longo ou até usar esta característica novamente.',112);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(111,23,14,'Transe da Ordem','Você adquire a capacidade de alinhar sua consciência
com os infinitos cálculos de Mecânos. Como uma Ação
Bônus, você pode entrar neste estado por 1 minuto.
Pela duração, as jogadas de ataque contra você não
podem se beneficiar de Vantagem e sempre que você
realizar um Teste de D20, você pode tratar um resulta-
do de 9 ou menor no d20 como um 10.
Você pode usar esta característica novamente após
completar um Descanso Longo ou gastando 5 Pontos
de Feitiçaria (nenhuma ação é necessária) para restau-
rar seu uso.',112);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(112,23,18,'Cavalgada Mecânica','Você invoca momentaneamente espíritos de ordem
para eliminar a desordem ao seu redor. Como uma
ação Usar Magia, você convoca os espíritos em um
Cubo de 9 metros de lado originado em você. Os espí-
ritos se parecem com modrons ou outros Construtos à
sua escolha. Os espíritos são intangíveis e invulneráveis
e criam os efeitos a seguir no Cubo antes de desapare-
cerem. Você pode executar esta ação novamente após
completar um Descanso Longo ou gastando 7 Pontos
de Feitiçaria (nenhuma ação é necessária) para restau-
rar seu uso.
Cura. Os espíritos restauram até 100 Pontos de Vida,
divididos conforme você escolher entre qualquer nú-
mero de criaturas à sua escolha no Cubo.
Dissipar. Cada magia de 6º círculo ou inferior encer-
ra em criaturas e objetos à sua escolha no Cubo.
Reparar. Quaisquer objetos danificados inteiramente
no Cubo são reparados instantaneamente.',112);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(154,23,3,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(155,23,31,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(156,23,300,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(157,23,333,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(158,23,125,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(159,23,298,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(160,23,195,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(161,23,243,7,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(162,23,244,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(163,23,332,9,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(24,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Feiticeiro' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Feitiçaria Selvagem','Liberte a Magia Caótica
Sua magia inata provém das forças do caos que
sustentam a ordem da criação. Você ou um ante-
passado pode ter sido exposto à magia bruta, talvez
através de um portal planar que levava ao Limbo ou
aos Planos Elementais. Pode ser que você tenha sido
abençoado por um ser feérico ou marcado por um
demônio. Ou sua magia pode ser um acaso sem causa
aparente. Seja qual for a origem, essa magia se agita
dentro de você, aguardando uma oportunidade de se
manifestar.',113,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(113,24,3,'Marés do Caos','Você pode manipular o caos para garantir Van-
tagem em um Teste de D20 à sua escolha antes de
jogá-lo. Após utilizar esta característica, você deve
conjurar uma magia de Feiticeiro com um espaço
de magia ou concluir um Descanso Longo para
recuperá-la.
Além disso, ao conjurar uma magia de Feiticeiro
utilizando um espaço de magia antes de concluir um
Descanso Longo, ocorre automaticamente um Surto
de Magia Selvagem, e sua capacidade de usar esta
característica é recarregada.',113);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(114,24,3,'Surto de Magia Selvagem','Sua conjuração pode desencadear surtos de magia
incontrolável. Uma vez por turno, você pode jogar
1d20 imediatamente após conjurar uma magia de Fei-
ticeiro com um espaço de magia. Se o resultado for
20, jogue na tabela Surto de Magia Selvagem para
criar um efeito mágico.
Se o efeito mágico for uma magia, ele é selvagem
demais para ser afetado por sua Metamagia.

Surto de Magia Selvagem
1d100 Efeito
01-04 Jogue nesta tabela no início de cada um dos seus
turnos pelo próximo minuto, ignorando este
resultado nas jogadas subsequentes.
05-08 Uma criatura Amigável aparece em um espaço
desocupado aleatório a até 18 metros de você. A
criatura está sob o controle do Mestre e desaparece
depois de 1 minuto. Jogue 1d4 para determinar a
criatura: em um 1, aparece um Modron Duodrone;
em um 2, aparece um Flunf; em um 3, aparece
um Modron Monodrone; em um 4, aparece um
Unicórnio. Veja o Livro dos Monstros para o bloco de
estatísticas da criatura.
09-12 Pelo próximo minuto, você recupera 5 Pontos de Vida
no início de cada um dos seus turnos.
13-16 Criaturas têm Desvantagem em salvaguardas contra
a próxima magia que você conjurar no minuto
seguinte, que envolva uma salvaguarda.
17-20 Você está sujeito a um efeito que dura 1 minuto, a
menos que a descrição diga o contrário. Jogue 1d8
para determinar o efeito: em um 1, você é cercado
por uma música fraca e etérea que apenas você e
criaturas a até 1,5 metro de você podem ouvir; em
um 2, seu tamanho aumenta em uma categoria
de tamanho; em um 3, cresce em você uma longa
barba de plumas que permanecem até você espirrar,
momento em que as plumas explodem do seu rosto
e desaparecem; em um 4, você deve gritar quando
fala; em um 5, borboletas ilusórias tremulam no ar
a até 3 metros de você; em um 6, um olho aparece
em sua testa, concedendo-lhe Vantagem em testes
de Sabedoria (Percepção); em um 7, bolhas rosas
flutuam da sua boca sempre que você fala; em um
8, sua pele adquire um tom vibrante de azul por 24
horas ou até que o efeito seja encerrado por uma
magia Remover Maldição.
21-24 Pelo próximo minuto, todas as suas magias com um
tempo de conjuração de uma ação têm um tempo de
conjuração de uma Ação Bônus.
1d100 Efeito
25-28 Você é transportado para o Plano Astral até o final
do seu próximo turno. Em seguida, você retorna ao
espaço que ocupava anteriormente ou ao espaço
desocupado mais próximo, se esse espaço estiver
ocupado.
29-32 Na próxima vez que você conjurar uma magia que
cause dano no minuto seguinte, não jogue os dados
de dano da magia para o dano. Em vez disso, use o
número mais alto possível para cada dado de dano.
33-36 Você tem Resistência a todos os tipos de dano pelo
próximo minuto.
37-40 Você se transforma em um vaso de plantas até
o início do seu próximo turno. Enquanto é uma
planta, você tem a condição Incapacitado e tem
Vulnerabilidade a todos os tipos de dano. Se você
atingir 0 Pontos de Vida, o seu vaso quebra e você
reverte à sua forma original.
41-44 Pelo próximo minuto, você pode se teleportar a até 6
metros como uma Ação Bônus em cada um dos seus
turnos.
45-48 Você e até três criaturas à sua escolha a até 9 metros
de você têm a condição Invisível por 1 minuto.
Essa invisibilidade se encerra em uma criatura
imediatamente após ela realizar uma jogada de
ataque, causar dano ou conjurar uma magia.
49-52 Um escudo espectral paira perto de você pelo
próximo minuto, concedendo um bônus de +2 na CA
e imunidade a Mísseis Mágicos.
53-56 Você pode executar uma ação adicional neste turno.
57-60 Você conjura uma magia aleatória. Se a magia
normalmente requer Concentração, ela não requer
Concentração neste caso; a magia se mantém pela
duração total. Jogue 1d10 para determinar a magia:
em um 1, Confusão; em um 2, Bola de Fogo; em um
3, Névoa Obscurecente; em um 4, Voo (conjurado
em uma criatura aleatória a até 18 metros de você);
em um 5, Graxa; em um 6, Levitação (conjurado em
si); em um 7, Mísseis Mágicos (conjurado como uma
magia de 5º círculo); em um 8, Reflexos; em um 9,
Polimorfia (conjurado em si), e se você falhar na
salvaguarda, você se transforma em uma Cabra (veja
o apêndice B); em um 10, Ver o Invisível.
61-64 Pelo próximo minuto, qualquer objeto inflamável e
não mágico que você toque que não esteja sendo
usado ou carregado por outra criatura irrompe em
chamas, sofre 1d4 pontos de dano Ígneo e está em
combustão.
1d100 Efeito
65-68 Se você morrer na próxima hora, você imediatamente
revive como se estivesse usando a magia Reencarnar.
69-72 Você tem a condição Amedrontado até o final do
seu próximo turno. O Mestre determina a fonte do
seu medo.
73-76 Você se teleporta até 18 metros para um espaço
desocupado à sua vista.
77-80 Uma criatura aleatória a até 18 metros de você tem a
condição Envenenado por 1d4 horas.
81-84 Você irradia Luz Plena em um raio de 9 metros pelo
próximo minuto. Qualquer criatura que termine o
turno a até 1,5 metro de você tem a condição Cego
até o final do próximo turno dela.
85-88 Até três criaturas à sua escolha, à sua vista e a até
9 metros de você, sofrem 1d10 pontos de dano
Necrótico. Você recupera Pontos de Vida iguais à
soma do dano Necrótico causado.
1d100 Efeito
89-92 Até três criaturas à sua escolha, à sua vista e a até
9 metros de você, sofrem 4d10 pontos de dano
Elétrico.
93-96 Você e todas as criaturas a até 9 metros de você têm
Vulnerabilidade a Dano Perfurante pelo próximo
minuto.
97-00 Jogue 1d6. Em um 1, você recupera 2d10 Pontos
de Vida; em um 2, um aliado à sua escolha a até 90
metros de você recupera 2d10 Pontos de Vida; em
um 3, você recupera seu espaço de magia gasto de
menor círculo; em um 4, um aliado à sua escolha a
até 90 metros de você recupera o espaço de magia
gasto de menor círculo; em um 5, você restaura todos
os seus Pontos de Feitiçaria gastos; em um 6, todos
os efeitos da linha 17–20 o afetam simultaneamente.',113);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(115,24,6,'Distorcer a Sorte','Você consegue distorcer o destino usando sua magia
selvagem. Imediatamente após outra criatura à sua
vista jogar o d20 para um Teste de D20, você pode
executar uma Reação e gastar 1 Ponto de Feitiçaria
para jogar 1d4 e aplicar o resultado jogado como
bônus ou penalidade (à sua escolha) no teste de
d20.',113);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(116,24,14,'Caos Controlado','Você adquire um pequeno controle sobre seus sur-
tos de magia selvagem. Ao jogar na tabela Surto de
Magia Selvagem, você pode jogar duas vezes e usar
qualquer um dos resultados.',113);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(117,24,18,'Surto Controlado','Imediatamente após conjurar uma magia Feiticeiro
com um espaço de magia, você pode criar um efeito à
sua escolha da tabela Surto de Magia Selvagem em vez
de jogar na tabela. Você pode escolher qualquer efeito
na tabela, exceto a linha final e se o efeito escolhido
envolver uma jogada, você deve realizá-la.
Você pode usar esta característica novamente após
completar um Descanso Longo.',114);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(25,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Guardião' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Andarilho Feérico','Empunhe o Deleite e a Fúria Feérica
Uma mística feérica o envolve, graças à bênção de uma
arquifada ou a um local em Faéria que o transformou.
Agora, como um Andarilho Feérico, você possui magia
feérica. Sua risada alegre ilumina os corações dos opri-
midos, enquanto suas habilidades marciais infundem
terror em seus inimigos, pois a alegria dos feéricos é
imensa e sua fúria, temível.',120,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(118,25,3,'Glamour Transcendental','Sempre que você realiza um teste de Carisma, recebe
um bônus no teste igual ao seu modificador de Sabedo-
ria (mínimo de +1).
Você também adquire proficiência em uma des-
sas perícias à sua escolha: Atuação, Enganação ou
Persuasão.',120);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(119,25,3,'Golpes Terríveis','Você pode potencializar seus golpes com arma com
a magia traumatizante tirada dos cantos sombrios de
Faéria. Uma vez por turno, ao atingir uma criatura com
uma arma, você pode causar 1d4 pontos de dano Psí-
quico adicional ao alvo. O dano adicional aumenta para
1d6 quando você atinge o nível 11 de Guardião.',120);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(120,25,3,'Magias do Andarilho Feérico','Ao atingir um nível de Guardião detalhado na tabela
Magias do Andarilho Feérico, você tem a lista de ma-
gias sempre preparadas.
Magias do Andarilho Feérico
Nível de Guardião Magias
3 Enfeitiçar Pessoa
5 Passo Nebuloso
9 Convocar Feérico
13 Porta Dimensional
17 Despistar
Você também possui uma bênção feérica. Escolha-a
na tabela de Dádivas de Faéria ou determine-a
aleatoriamente.
Dádivas de Faéria
1d6 Dádiva
1 Borboletas ilusórias flutuam ao seu redor enquanto
você realiza um Descanso Curto ou Longo.
2 Flores desabrocham do seu cabelo a cada amanhecer.
3 Você cheira levemente a canela, lavanda, noz-moscada
ou outra erva ou fragrância natural.
4 Sua sombra dança enquanto ninguém está olhando
diretamente para ela.
5 Chifres ou galhadas brotam da sua cabeça.
6 Sua pele e cabelo mudam de cor a cada amanhecer.',120);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(121,25,7,'Detalhe Sedutor','A magia de Faéria protege sua mente. Você tem
Vantagem nas salvaguardas para evitar ou encerrar a
condição Amedrontado ou Enfeitiçado.
Além disso, sempre que você ou uma criatura à sua
vista a até 36 metros de você for bem-sucedido em
uma salvaguarda para evitar ou encerrar a condição
Amedrontado ou Enfeitiçado, você pode executar uma
Reação para forçar uma criatura diferente à sua vista
a até 36 metros de você realizar uma salvaguarda de
Sabedoria contra a CD para evitar sua magia. Se falhar,
o alvo tem a condição Amedrontado ou Enfeitiçado (à
sua escolha) por 1 minuto. O alvo repete a salvaguar-
da no final de cada um dos turnos dele, encerrando o
efeito em si em caso de sucesso.',121);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(122,25,11,'Reforços Feéricos','Você pode conjurar a magia Convocar Feérico sem um
componente Material. Você também pode conjurá-la
uma vez sem um espaço de magia, e restaura a ca-
pacidade de conjurá-la deste modo ao completar um
Descanso Longo.
Ao começar a conjurar a magia, você pode modificá-
-la para não exigir Concentração e a duração da magia
se torna 1 minuto para esta conjuração.',121);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(123,25,15,'Andarilho Nebuloso','Você pode conjurar Passo Nebuloso sem gastar um espa-
ço de magia. Você pode fazer isso um número de vezes
igual ao seu modificador de Sabedoria (mínimo de uma
vez) e restaura todos os usos gastos ao completar um
Descanso Longo.
Além disso, sempre que você conjurar Passo Nebuloso,
pode levar junto uma criatura voluntária à sua vista a
até 1,5 metro de você. Essa criatura se teleporta para
um espaço desocupado à sua escolha a até 1,5 metro do
seu destino.',121);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(164,25,137,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(165,25,277,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(166,25,81,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(167,25,287,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(168,25,110,17,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(26,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Guardião' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Caçador','Proteja a Natureza e as Pessoas da Destruição
Você persegue presas nos ermos e em outros lugares,
usando suas habilidades como Caçador para proteger
a natureza e as pessoas em todos os lugares de forças
que as destruiriam.',121,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(124,26,3,'Conhecimento do Caçador','Você pode recorrer às forças da natureza para revelar
certos pontos fortes e fracos de sua presa. Enquanto
uma criatura está marcada pela Marca do Predador,
você sabe se essa criatura tem Imunidades, Resis-
tências ou Vulnerabilidades, e se a criatura tiver
alguma, você sabe quais são.',122);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(125,26,3,'Presa do Caçador','Você recebe uma das seguintes opções de
características à sua escolha. Ao completar um
Descanso Curto ou Longo, você pode substi-
tuir a opção escolhida pela outra.
Assassino de Colossos. Sua tenacidade pode
derrubar até mesmo os inimigos mais pode-
rosos. Ao atingir com arma uma criatura com
os Pontos de Vida menor que o máximo, você
causa 1d8 pontos de dano adicional. Você pode
causar esse dano adicional apenas uma vez por
turno.
Destruidor de Hordas. Uma vez em cada um dos
seus turnos, ao realizar um ataque com uma arma,
você pode realizar outro ataque com a mesma arma
contra uma criatura diferente que está a 1,5 metro
do alvo original, que está dentro do alcance da arma e
que você não atacou neste turno.',122);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(126,26,7,'Táticas Defensivas','Você recebe uma das seguintes opções de caracte-
rísticas à sua escolha. Ao completar um Descanso
Curto ou Longo, você pode substituir a opção
escolhida pela outra.
Defesa Contra Ataques Múltiplos. Ao ser atingido por
uma criatura com uma jogada de ataque, essa criatura
tem Desvantagem em todas as outras jogadas de ata-
que contra você neste turno.
Escapar de Hordas. Ataques de Oportunidade têm
Desvantagem contra você.',122);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(127,26,11,'Presa do Caçador Superior','Uma vez por turno, ao causar dano a uma criatura
marcada pela Marca do Predador, você também
pode causar dano adicional dessa magia a uma
criatura diferente à sua vista e a até 9 metros da
primeira criatura.',122);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(128,26,15,'Defesa do Caçador Superior','Ao sofrer dano, você pode executar uma Reação
para conceder a si mesmo Resistência a esse dano e
a qualquer outro dano do mesmo tipo até o final do
turno atual.',122);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(27,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Guardião' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Senhor das Feras','Vincule-se a uma Fera Primal
Um Senhor das Feras forma um vínculo místico com
um animal especial, com base em magia primal e uma
profunda conexão com o mundo natural.',122,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(129,27,3,'Companheiro Primal','Você invoca magicamente uma fera primal, que extrai
força de seu vínculo com a natureza. Escolha o bloco
de estatísticas da fera: Fera da Terra, Fera do Céu
ou Fera do Mar. Você também determina o tipo de
animal, escolhendo um tipo apropriado para o bloco
de estatísticas. Seja qual for a fera que você escolher,
ela apresenta sinais primais que indicam a origem
sobrenatural dela.
A fera é Amigável a você e seus aliados e obedece
aos seus comandos. Ela desaparece se você morrer.
A Fera em Combate. Em combate, a fera age du-
rante seu turno. Ela pode se mover e usar a própria
Reação, embora a única ação padrão que ela executa
é Esquivar, a menos que você use uma Ação Bônus
para comandá-la a executar, execute uma ação do
bloco de estatísticas dela ou alguma outra ação.
Você também pode sacrificar um ataque ao
executar a ação Atacar para ordenar a fera ae rea-
lizar a ação Golpe da Fera. Se você tem a condição
Incapacitado, a fera age sozinha e não se restringe à
ação Esquivar.
Restaurar ou Substituir a Fera. Se a fera
morreu na última hora, você pode executar uma
ação Usar Magia para tocá-la e gastar um espa-
ço de magia. A fera retorna à vida após 1 minuto
com todos os Pontos de Vida restaurados.
Sempre que completar um Descanso Longo, você
pode invocar uma Fera primal diferente, que aparece
em um espaço desocupado a até 1,5 metro de você.
Você escolhe o bloco de estatísticas e aparência dela.
Se você já tem uma fera devido a esta característica, a
antiga desaparece quando a nova surge.
Fera do Céu
Fera Pequena, Neutra
CA 13 mais seu modificador de Sabedoria
Iniciativa +2 (12)
PV 4 mais cinco vezes o seu nível de Guardião (a fera tem
um número de Dados de Vida [d6s] igual ao seu nível de
Guardião)
Deslocamento 3 m, Voo 18 m
For 6 –2 –2 Des 16 +3 +3 Con 13 +1 +1
Int 8 –1 –1 Sab 14 +2 +2 Car 11 +0 +0
Sentidos Visão no Escuro 18 m, Percepção Passiva 12
Idiomas Compreende os idiomas que você fala
ND Nenhum (XP 0; BP é igual ao seu Bônus de Proficiência)
Traços
Sobrevoo. A fera não provoca Ataques de Oportunidade
quando voa para fora do alcance de um inimigo.
Vínculo Primal. Adicione seu Bônus de Proficiência a qualquer
teste de atributo ou salvaguarda que a fera realizar.
Ações
Golpe da Fera. Jogada de Ataque Corpo a Corpo: Bônus é igual
ao seu modificador de ataque mágico, alcance 1,5 m. Dano:
1d4 + 3 mais seu modificador de Sabedoria de pontos de dano
Cortante.
Fera do Mar
Fera Média, Neutra
CA 13 mais seu modificador de Sabedoria
Iniciativa +3 (13)
PV 5 mais cinco vezes o seu nível de Guardião (a fera tem
um número de Dados de Vida [d8s] igual ao seu nível de
Guardião)
Deslocamento 1,5 m, natação 18 m
Sentidos: Visão no Escuro 18 m, Percepção Passiva 12
For 14 +2 +2 Des 14 +2 +2 Con 15 +2 +2
Int 8 –1 –1 Sab 14 +2 +2 Car 11 +0 +0
Idiomas Compreende os idiomas que você fala
ND Nenhum (XP 0; BP é igual ao seu Bônus de Proficiência)
Traços
Anfíbio. A fera pode respirar ar e água.
Vínculo Primal. Adicione seu Bônus de Proficiência a qualquer
teste de atributo ou salvaguarda que a fera realizar.
Ações
Golpe da Fera. Jogada de Ataque Corpo a Corpo: Bônus é igual
ao seu modificador de ataque mágico, alcance 1,5 m. Dano:
1d6 + 2 mais seu modificador de Sabedoria de pontos de dano
Contundente ou Perfurante (à sua escolha quando invocar a
fera), e o alvo tem a condição Imobilizado (CD para escapar é
igual à CD para evitar sua magia).

Fera da Terra
Fera Média, Neutra
CA 13 mais seu modificador de Sabedoria
Iniciativa +2 (12)
PV 5 mais cinco vezes o seu nível de Guardião (a fera tem
um número de Dados de Vida [d8s] igual ao seu nível de
Guardião)
Deslocamento 12 m, Escalada 12 m
For 14 +2 +2 Des 14 +2 +2 Con 15 +2 +2
Int 8 –1 –1 Sab 14 +2 +2 Car 11 +0 +0
Sentidos Visão no Escuro 18 m, Percepção Passiva 12
Idiomas Compreende os idiomas que você fala
ND Nenhum (XP 0; BP é igual ao seu Bônus de Proficiência)
Traços
Vínculo Primal. Adicione seu Bônus de Proficiência a qualquer
teste de atributo ou salvaguarda que a fera realizar.
Ações
Golpe da Fera. Jogada de Ataque Corpo a Corpo: Bônus é igual
ao seu modificador de ataque mágico, alcance 1,5 m. Dano:
1d8 + 2 mais seu modificador de Sabedoria de pontos de dano
Contundente, Cortante ou Perfurante (à sua escolha quando
invocar a fera). Se a fera se moveu pelo menos 6 metros em
direção ao alvo antes do acerto, o alvo sofre 1d6 pontos de
dano adicional do mesmo tipo, e tem a condição Caído se for
uma criatura Grande ou menor.',122);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(130,27,7,'Treinamento Excepcional','Ao executar uma Ação Bônus para ordenar sua fera
Companheira Primal, você também pode ordená-la
executar a ação Ajudar, Correr, Desengajar ou Esquivar
usando a Ação Bônus dela.
Além disso, sempre que a fera acertar com uma joga-
da de ataque e causar dano, ela pode causar dano Ener-
gético ou o tipo de dano normal dela, à sua escolha.',124);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(131,27,11,'Fúria Bestial','Ao ordenar sua fera Companheira Primal a executar a
ação Golpe da Fera, ela pode usá-la duas vezes.
Além disso, na primeira vez em cada turno que ela
atinge uma criatura sob o efeito da magia Marca do
Predador, a fera causa dano Energético adicional igual
ao dano bônus dessa magia.',124);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(132,27,15,'Compartilhar Magias','Ao conjurar uma magia em si, você também pode afe-
tar sua fera Companheira Primal com a magia se a Fera
estiver a até 9 metros de você.',124);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(28,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Guardião' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Vigilante das Sombras','Aproveite a Magia das Sombras para Lutar contra Seus
Inimigos
Vigilantes das Sombras estão nos lugares mais som-
brios, empunhando magia extraída do Sombral para
combater inimigos que se escondem na escuridão.',124,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(133,28,3,'Emboscador das Sombras','Você dominou a arte de criar emboscadas temíveis,
concedendo-lhe os seguintes benefícios.
Bônus de Iniciativa. Ao jogar Iniciativa, pode adicio-
nar seu modificador de Sabedoria à jogada.
Golpe Terrível. Ao atacar e atingir uma criatura
com uma arma, você pode causar 2d6 pontos de dano
Psíquico adicional. Você pode usar este benefício uma
vez por turno e um número de vezes igual ao seu modi-
ficador de Sabedoria (mínimo de uma vez) e restaura
todos os usos gastos ao completar um Descanso Longo.
Impulso do Emboscador. No início do seu primeiro
turno de cada combate, seu Deslocamento aumenta em
3 metros até o final deste turno.',124);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(134,28,3,'Magias do Vigilante das Sombras','Ao atingir um nível de Guardião detalhado na tabela
Magias do Vigilante das Sombras, você tem a lista de
magias sempre preparadas.
Magias do Vigilante das Sombras
Nível de Guardião Magias
3 Disfarçar-se
5 Corda Extradimensional
9 Medo
13 Invisibilidade Maior
17 Similaridade',125);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(135,28,3,'Visão Umbrosa','Você adquire Visão no Escuro com um alcance de
18 metros. Se você já tem Visão no Escuro, o alcance
aumenta em 18 metros.
Você também se torna capaz de escapar de criaturas
que utilizem Visão no Escuro. Enquanto estiver intei-
ramente na Escuridão, você tem a condição Invisível
para qualquer criatura que dependa da Visão no Escu-
ro para vê-lo nessa Escuridão.',125);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(136,28,7,'Mente de Ferro','Você desenvolveu a capacidade de resistir a poderes
que alteram a mente. Você adquire proficiência em
salvaguardas de Sabedoria. Se você já tem essa profici-
ência, adquire proficiência em salvaguardas de Carisma
ou Inteligência (à sua escolha).',125);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(137,28,11,'Torrente do Vigilante','O dano psíquico do seu Golpe Terrível se torna 2d8.
Além disso, ao usar o efeito Golpe Terrível da sua
característica Emboscador das Sombras, você pode
causar um dos seguintes efeitos adicionais.
Golpe Repentino. Você pode realizar outro ataque
com a mesma arma contra uma criatura diferente que
esteja a até 1,5 metro do alvo original e que esteja den-
tro do alcance da arma.
Medo em Massa. O alvo e cada criatura a até 3
metros dele deve realizar uma salvaguarda de Sabedo-
ria contra a CD para evitar sua magia. Ao falhar, uma
criatura tem a condição Amedrontado até o início do
seu próximo turno.',125);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(138,28,15,'Esquiva Sombria','Quando uma criatura realiza uma jogada de ataque
contra você, você pode executar uma Reação para
impor Desvantagem nessa jogada. Se o ataque acertar
ou errar, você pode se teleportar até 9 metros para um
espaço desocupado à sua vista.',125);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(169,28,124,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(170,28,84,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(171,28,230,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(172,28,189,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(173,28,348,17,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(29,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Guerreiro' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Campeão','Busque a Excelência Física em Combate
Um Campeão foca no desenvolvimento de habilida-
des marciais em sua busca incessante pela vitória. Ele
combina treino rigoroso com excelência física para
suportar golpes devastadores, enfrentar perigos e
conquistar a glória. Seja em competições esportivas ou
batalhas sangrentas, os Campeões lutam pela coroa do
vencedor.',129,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(139,29,3,'Atleta Extraordinário','Graças ao seu atletismo, você tem Vantagem em joga-
das de Iniciativa e testes de Força (Atletismo).
Além disso, imediatamente após obter um Acerto
Crítico, você pode se mover até metade do seu Deslo-
camento sem provocar Ataques de Oportunidade.',129);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(140,29,3,'Crítico Aprimorado','Suas jogadas de ataque com armas e Ataques Desarma-
dos obtém Acerto Crítico em jogadas com resultados
19 ou 20 no d20.',129);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(141,29,7,'Estilo de Luta Adicional','Você adquire outro talento de Estilo de Luta à sua
escolha.',129);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(142,29,10,'Combatente Heroico','A emoção da batalha leva você à vitória. Durante o
combate, você pode se conceder Inspiração Heroica
sempre que começar seu turno sem ela.',129);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(143,29,15,'Crítico Superior','Suas jogadas de ataque com armas e Ataques Desar-
mados agora obtém Acerto Crítico em jogadas com
resultados 18 a 20 no d20.',129);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(144,29,18,'Sobrevivente','Você atinge o auge da resiliência em batalha, conce-
dendo-lhe os seguintes benefícios.
Desafie a Morte. Você tem Vantagem em Salvaguar-
das Contra Morte. Além disso, ao obter um 18–20 em
uma Salvaguarda Contra Morte, você obtém um 20
como resultado.
Regeneração Heroica. No início de cada um dos seus
turnos, você recupera Pontos de Vida iguais a 5 mais
seu modificador de Constituição se estiver Sangrando
e ter ao menos 1 Ponto de Vida.',129);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(30,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Guerreiro' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Cavaleiro Místico','Fortaleça suas Habilidades de Combate com Magia Arcana
Cavaleiros Místicos unem habilidades marciais de
Guerreiros a um estudo aprofundado da magia, que
não só complementa suas técnicas de combate como
também oferece proteção adicional à armadura e
permite enfrentar múltiplos inimigos simultaneamente
com magia explosiva.',130,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(145,30,3,'Conjuração','Você aprendeu a conjurar magias. Veja o capítulo 7
para as regras sobre conjuração de magias. As informa-
ções abaixo detalham como você usa essas regras como
um Cavaleiro Místico.
Truques. Você conhece dois truques à sua escolha da
lista de magias de Mago (veja a seção desta classe para
a lista de magias). Raio de Gelo e Toque Chocante são
recomendados. Sempre que você atinge um nível de
Guerreiro, pode substituir um desses truques por outro
truque à sua escolha da lista de magias de Mago.
Ao atingir o nível 10 de Guerreiro, você aprende mais
um truque de Mago à sua escolha.
Espaços de Magia. A tabela Conjuração de Cavaleiro
Místico apresenta quantos espaços de magia você tem
para conjurar suas magias de 1º círculo ou superior.
Você restaura todos os espaços gastos ao completar
um Descanso Longo.
Conjuração de Cavaleiro Místico
Nível de Magias Espaços de Magia por Círculo de Magia
Guerreiro Preparadas 1 2 3 4
3 3 2 — — —
4 4 3 — — —
5 4 3 — — —
6 4 3 — — —
7 5 4 2 — —
8 6 4 2 — —
9 6 4 2 — —
10 7 4 3 — —
11 8 4 3 — —
12 8 4 3 — —
13 9 4 3 2 —
14 10 4 3 2 —
15 10 4 3 2 —
16 11 4 3 3 —
17 11 4 3 3 —
18 11 4 3 3 —
19 12 4 3 3 1
20 13 4 3 3 1
Magias Preparadas de 1º Círculo ou Superior. Você
prepara a lista de magias de 1º círculo ou superior
que estão disponíveis para você ao conjurar com essa
característica. Para começar, escolha três magias de
1º círculo da lista de magias de Mago. Escudo Arcano,
Mãos Flamejantes e Salto são recomendadas.
O número de magias em sua lista aumenta à medida
que você atinge níveis de Guerreiro, conforme mos-
trado na coluna Magias Preparadas da tabela Conju-
ração de Cavaleiro Místico. Sempre que esse número
aumentar, escolha magias adicionais da lista de magias
de Mago até que o número de magias em sua lista
corresponda ao número da tabela. As magias escolhi-
das devem ser de um círculo para o qual você possui
espaços de magia. Por exemplo, se você é um Guerreiro
de nível 7, sua lista de magias preparadas pode incluir
cinco magias de Mago de 1º ou 2º círculo em qualquer
combinação.
Mudando Suas Magias Preparadas. Sempre que você
atinge um nível de Guerreiro, pode substituir uma ma-
gia em sua lista por outra magia de Mago para a qual
você tem espaços de magia.
Atributo de Conjuração. Inteligência é seu atributo de
conjuração para suas magias de Mago.
Foco de Conjuração. Você pode usar um Foco Arcano
como um Foco de Conjuração para suas magias de
Mago.',130);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(146,30,3,'Vínculo com Arma','Você aprende um ritual que cria um vínculo mágico
entre você e uma arma. Você realiza o ritual ao longo
de 1 hora, o que pode ser concluído durante um Des-
canso Curto. A arma deve estar ao seu alcance durante
todo o ritual e, ao concluí-lo, você toca a arma e esta-
belece o vínculo. O vínculo falha se outro Guerreiro
estiver ligado à arma ou se a arma for um item mágico
com o qual outra pessoa está sintonizada.
Após ter vinculado uma arma a si, ela não pode ser
desarmada de você, a menos que você tenha a condição
Incapacitado. Se ela estiver no mesmo plano de exis-
tência, você pode invocar essa arma como uma Ação
Bônus, teleportando-a instantaneamente para sua mão.
Você pode ter até dois vínculos com armas, mas pode
invocar apenas uma de cada vez com uma Ação Bônus.
Se você tentar se vincular com uma terceira arma, você
deve quebrar o vínculo com uma das outras duas.',131);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(147,30,7,'Magia de Guerra','Ao executar a ação Atacar no seu turno, você pode
substituir um dos ataques por uma conjuração de um
de seus truques de Mago que tenha um tempo de con-
juração de uma ação.',131);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(148,30,10,'Golpe Místico','Você aprende a usar seus ataques com armas para re-
duzir a resistência de uma criatura às suas magias. Ao
atingir uma criatura com um ataque usando uma arma,
essa criatura sofre Desvantagem na próxima salvaguar-
da que realizar contra uma magia que você conjurar
antes do final do seu próximo turno.',131);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(149,30,15,'Investida Mística','Ao usar seu Surto de Ação, você pode se teleportar até
9 metros para um espaço desocupado à sua vista. Você
pode se teleportar antes ou depois da ação adicional.',132);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(150,30,18,'Magia de Guerra Aprimorada','Ao executar a ação Atacar no seu turno, você pode
substituir dois ataques pela conjuração de uma das
suas magias de Mago de 1º ou 2º círculo que tenha um
tempo de conjuração de uma ação.',132);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(31,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Guerreiro' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Combatente Psíquico','Aprimore o Poder Físico com Poder Psiônico
Combatentes Psíquicos despertam o poder de suas
mentes para aprimorar suas habilidades físicas, infun-
dindo ataques com energia psiônica, usando telecinesia
e criando barreiras de força mental.',132,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(151,31,3,'Poder Psiônico','Você possui uma fonte de energia psiônica, representa-
da pelos seus Dados de Energia Psiônica, que alimenta
os poderes desta subclasse. A tabela Dados de Energia
do Combatente Psíquico indica o tipo e a quantidade
desses dados conforme você atinge certos níveis de
Guerreiro.
Dados de Energia do Combatente Psíquico
Nível de Guerreiro Tipo de Dado Quantidade
3 D6 4
5 D8 6
9 D8 8
11 D10 8
13 D10 10
17 D12 12
Qualquer característica desta subclasse que utilize
um Dado de Energia Psiônica emprega apenas os
dados dessa subclasse. Alguns poderes consomem esse
Dado, conforme detalhado na respectiva descrição, e
você não pode usar um poder se ele exigir um dado
e todos os seus Dados de Energia Psiônica estiverem
esgotados.
Você recupera um de seus Dados de Energia Psiônica
gastos ao completar um Descanso Curto, e restaura
todos ao completar um Descanso Longo.
Golpe Psiônico. Você pode impulsionar suas armas
com força psiônica. Uma vez em cada um dos seus tur-
nos, imediatamente após atingir um alvo a até 9 metros
de você com um ataque e causar dano a ele com uma
arma, você pode gastar um Dado de Energia Psiônica,
jogá-lo e causar dano Energético ao alvo igual ao resul-
tado obtido mais seu modificador de Inteligência.
Movimento Telecinético. Você pode mover um objeto
ou uma criatura com sua mente. Como uma ação Usar
Magia, escolha um alvo à sua vista a até 9 metros de
você; o alvo deve ser um objeto solto que seja Grande
ou menor, ou uma criatura voluntária que não seja
você. Você transporta o alvo até 9 metros para um
espaço desocupado à sua vista. Como alternativa, se o
alvo for um objeto Minúsculo, você pode transportá-lo
de ou para sua mão.
Após executar essa ação, você não pode fazer isso
novamente até completar um Descanso Curto ou Lon-
go, a menos que gaste um Dado de Energia Psiônica
(nenhuma ação é necessária) para recuperar o uso.
Vínculo Protetivo. Quando você ou outra criatura à
sua vista a até 9 metros de você sofrer dano, você pode
executar uma Reação para gastar um Dado de Energia
Psiônica, jogar o dado e reduzir o dano sofrido pelo re-
sultado mais seu modificador de Inteligência (redução
mínima de 1), enquanto cria um escudo momentâneo
de força telecinética.',132);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(152,31,7,'Adepto Telecinético','Você dominou novas maneiras de usar suas habilidades
telecinéticas, detalhadas abaixo.
Estocada Telecinética. Ao causar dano a um alvo com
seu Golpe Psiônico, você pode forçá-lo a realizar uma
salvaguarda de Força (CD 8 mais seu modificador de
Inteligência e seu Bônus de Proficiência). Se falhar,
você pode impor ao alvo a condição Caído ou transpor-
tá-lo horizontalmente até 3 metros.
Salto com Impulsão Psíquica. Como uma Ação Bônus,
você adquire um Deslocamento de Voo igual ao dobro
do seu Deslocamento até o final do turno atual. Após
executar essa Ação Bônus, você não pode fazer isso
novamente até completar um Descanso Curto ou Lon-
go, a menos que gaste um Dado de Energia Psiônica
(nenhuma ação é necessária) para recuperar o uso.',133);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(153,31,10,'Resguardo Mental','Você tem Resistência a Dano Psíquico. Além disso,
ao iniciar seu turno com a condição Amedrontado ou
Enfeitiçado, você pode gastar um Dado de Energia
Psiônica (nenhuma ação é necessária) e encerrar todos
os efeitos em você que lhe impõe essas condições.',133);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(154,31,15,'Baluarte de Energia','Você pode proteger a si e aos outros com força tele-
cinética. Como uma Ação Bônus, você pode escolher
criaturas, incluindo você mesmo, a até 9 metros, até
um número de criaturas igual ao seu modificador de
Inteligência (mínimo de uma criatura). Cada uma das
criaturas escolhidas tem Cobertura Parcial por 1 minu-
to ou até você ter a condição Incapacitado.
Após usar essa característica, você não pode fazer
isso novamente até completar um Descanso Longo, a
menos que gaste um Dado de Energia Psiônica (nenhu-
ma ação é necessária) para recuperar seu uso.',133);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(155,31,18,'Mestre Telecinético','Você sempre tem a magia Telecinese preparada. Com
esta característica, você pode conjurá-la sem um espa-
ço de magia ou componentes, e seu atributo de conju-
ração para ela é a Inteligência. Em cada um dos seus
turnos enquanto você mantém a Concentração nela,
incluindo o turno quando a conjura, você pode realizar
um ataque com arma como uma Ação Bônus.
Após conjurar a magia por meio dessa característica,
você não pode fazer isso deste modo até completar
um Descanso Longo, a menos que gaste um Dado de
Energia Psiônica (nenhuma ação é necessária) para
recuperar o uso.',133);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(174,31,362,18,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(32,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Guerreiro' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Mestre da Batalha','Domine Manobras de Batalha Sofisticadas
Os Mestres da Batalha são estudantes da arte do
combate, aprendendo técnicas marciais transmitidas
por gerações. Os mais bem-sucedidos equilibram suas
habilidades marciais cuidadosamente aprimoradas com
estudos acadêmicos em história, teoria e artes.',133,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(156,32,3,'Estudioso da Guerra','Você adquire proficiência com um tipo de Ferramen-
tas de Artesão à sua escolha e adquire proficiência em
uma perícia à sua escolha das perícias disponíveis para
Guerreiros no nível 1.',133);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(157,32,3,'Superioridade em Combate','Sua experiência em combate aprimorou suas técni-
cas de luta, permitindo que você aprenda manobras
com base em dados especiais chamados Dados de
Superioridade.
Manobras. Você aprende três manobras à sua escolha
na seção “Opções de Manobras” mais adiante na des-
crição desta subclasse. Muitas manobras aprimoram,
de alguma forma, um ataque. Você pode usar apenas
uma manobra por ataque.
Você aprende duas manobras adicionais à sua es-
colha quando atinge os níveis 7, 10 e 15 de Guerreiro.
Cada vez que aprende novas manobras, você também
pode substituir uma manobra que você conhece por
uma diferente.
Dados de Superioridade. Você tem quatro Dados de
Superioridade, os quais são d8s. Um Dado de Superio-
ridade é gasto ao usá-lo. Você restaura todos os Dados
de Superioridade gastos quando completa um Descan-
so Curto ou Longo.
Você adquire um Dado de Superioridade adicional
ao atingir os níveis 7 (cinco dados no total) e 15 (seis
dados no total) de Guerreiro.
Salvaguardas. Se uma manobra exigir uma salvaguar-
da, a CD é igual a 8 mais seu modificador de Força ou
Destreza (à sua escolha) e seu Bônus de Proficiência.

Opções de Manobra
As manobras são apresentadas em ordem alfabética.
Aparar. Ao receber dano de outra criatura em uma
jogada de ataque corpo a corpo, você pode executar
uma Reação e gastar um Dado de Superioridade para
reduzir o dano pelo número obtido no Dado de Supe-
rioridade mais seu modificador de Força ou Destreza
(à sua escolha).
Ataque Ameaçador. Ao atingir uma criatura com
uma jogada de ataque, você pode gastar um Dado de
Superioridade para tentar amedrontar o alvo. Adicio-
ne o resultado do Dado de Superioridade à jogada de
dano do ataque. O alvo deve ser bem-sucedido em uma
salvaguarda de Sabedoria ou tem a condição Amedron-
tado até o final do seu próximo turno.
Ataque de Varredura. Ao atingir uma criatura com
uma jogada de ataque corpo a corpo usando uma arma
ou um Ataque Desarmado, você pode gastar um Dado
de Superioridade para tentar causar dano a outra
criatura. Escolha outra criatura a até 1,5 metro do alvo
original e ao seu alcance. Se a jogada de ataque original
atingir a segunda criatura, ela sofre dano igual ao re-
sultado do Dado de Superioridade. O dano é do mesmo
tipo causado pelo ataque original.
Ataque Estendido. Como uma Ação Bônus, você pode
gastar um Dado de Superioridade e executar a ação
Correr. Se você se mover pelo menos 1,5 metro em
linha reta imediatamente antes de realizar um ataque
corpo a corpo como parte da ação Atacar neste turno,
pode adicionar o resultado do Dado de Superioridade à
jogada de dano do ataque.
Ataque para Distrair. Ao atingir uma criatura com
uma jogada de ataque, você pode gastar um Dado de
Superioridade para distrair o alvo. Adicione o resulta-
do do Dado de Superioridade à jogada de dano do ata-
que. A próxima jogada de ataque contra o alvo por um
atacante diferente de você tem Vantagem se o ataque
for realizado antes do início do seu próximo turno.
Ataque Preciso. Ao errar uma jogada de ataque, você
pode gastar um Dado de Superioridade e adicionar
resultado à jogada de ataque, fazendo potencialmente
o ataque acertar.
Ataque Provocante. Ao atingir uma criatura com
uma jogada de ataque, você pode gastar um Dado de
Superioridade para provocar o alvo a atacá-lo. Adicio-
ne o resultado do Dado de Superioridade à jogada de
dano do ataque. O alvo deve ser bem-sucedido em uma
salvaguarda de Sabedoria ou tem Desvantagem em
jogadas de ataque contra alvos diferentes de você até o
final do seu próximo turno.
Avaliação Tática. Ao realizar um teste de Inteligência
(História ou Investigação) ou um teste de Sabedoria
(Intuição), você pode gastar um Dado de Superioridade
e adicionar o resultado ao teste de atributo.
Contra-ataque. Quando uma criatura erra uma
jogada de ataque corpo a corpo contra você, você pode
executar uma Reação e gastar um Dado de Superiori-
dade para realizar uma jogada de ataque corpo a corpo
com uma arma ou um Ataque Desarmado contra a
criatura. Se você acertar, adicione o resultado do Dado
de Superioridade ao dano do ataque.
Desarme. Ao atingir uma criatura com uma jogada
de ataque, você pode gastar um Dado de Superioridade
para tentar desarmar o alvo. Adicione o resultado do
Dado de Superioridade à jogada de dano do ataque.
O alvo deve ser bem-sucedido em uma salvaguarda
de Força ou soltar um objeto à sua escolha que esteja
segurando, com o objeto caindo no espaço dele.
Emboscada. Ao realizar um teste de Destreza (Furti-
vidade) ou jogar Iniciativa, você pode gastar um Dado
de Superioridade e adicionar o resultado ao teste, a
menos que tenha a condição Incapacitado.
Encontrão. Ao atingir uma criatura com uma jogada
de ataque usando uma arma ou um Ataque Desarma-
do, você pode gastar um Dado de Superioridade para
tentar fazer o alvo recuar. Adicione o resultado do
Dado de Superioridade à jogada de dano do ataque. Se
o alvo for Grande ou menor, ele deve ser bem-sucedido
em uma salvaguarda de Força ou é empurrado até 4,5
metros para longe de você.
Finta. Como uma Ação Bônus, você pode gastar um
Dado de Superioridade para fintar, escolhendo uma
criatura a até 1,5 metro de você como seu alvo. Você
tem Vantagem em sua próxima jogada de ataque con-
tra esse alvo neste turno. Se o ataque acertar, adicione
o resultado do Dado de Superioridade à jogada de dano
do ataque.
Gato Por Lebre. Ao estar a até 1,5 metro de uma
criatura no seu turno, você pode gastar um Dado de
Superioridade e trocar de lugar com essa criatura, des-
de que você gaste pelo menos 1,5 metro de movimento
e a criatura seja voluntária e não tenha a condição
Incapacitado. Este movimento não provoca Ataques de
Oportunidade.
Jogue o Dado de Superioridade. Até o início do seu
próximo turno, você ou a outra criatura (à sua escolha)
adquire um bônus de CA igual ao número do resultado.
Golpe do Comandante. Ao executar a ação Atacar
no seu turno, você pode substituir um de seus ataques
para instruir um de seus companheiros a atacar. Ao
fazer isso, escolha uma criatura voluntária que possa
vê-lo ou ouvi-lo e gaste um Dado de Superioridade.
Essa criatura pode usar imediatamente a Reação dela
para realizar um ataque com uma arma ou um Ata-
que Desarmado, adicionando o resultado do Dado de
Superioridade à jogada de dano do ataque em caso de
acerto.
Manobrar. Ao atingir uma criatura com uma jogada
de ataque, você pode gastar um Dado de Superioridade
para manobrar um de seus companheiros para outra
posição. Adicione o resultado do Dado de Superiorida-
de à jogada de dano do ataque e escolha uma criatura
voluntária que possa vê-lo ou ouvi-lo. Essa criatura
pode usar a Reação dela para se mover até metade do
Deslocamento sem provocar Ataques de Oportunidade
do alvo de seu ataque.
Movimentação Evasiva. Como uma Ação Bônus, você
pode gastar um Dado de Superioridade e executar a
ação Desengajar. Você também joga o dado e adiciona
o número obtido à sua CA até o início do seu próximo
turno.
Presença de Autoridade. Ao realizar um teste de
Carisma (Atuação, Intimidação ou Persuasão), você
pode gastar um Dado de Superioridade e adicionar o
resultado ao teste.
Prostrar. Ao atingir uma criatura com uma jogada de
ataque usando uma arma ou um Ataque Desarmado,
você pode gastar um Dado de Superioridade e adicio-
nar o resultado à jogada de dano do ataque. Se o alvo
for Grande ou menor, ele deve ser bem-sucedido em
uma salvaguarda de Força ou tem a condição Caído.
Recuperar Energia. Como uma Ação Bônus, você
pode gastar um Dado de Superioridade para encorajar
a determinação de um companheiro. Escolha um aliado
seu a até 9 metros de você que possa vê-lo ou ouvi-lo.
Essa criatura adquire Pontos de Vida Temporários igual
ao resultado do Dado de Superioridade mais metade do
seu nível de Guerreiro (arredondado para baixo).',133);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(158,32,7,'Conheça Seu Inimigo','Como uma Ação Bônus, você pode examinar certos
pontos fortes e fracos de uma criatura à sua vista a até
9 metros de você; você sabe se essa criatura tem Imuni-
dades, Resistências ou Vulnerabilidades, e se a criatura
tiver alguma, você sabe quais são.
Após usar essa característica, você não pode fazer
isso novamente até completar um Descanso Longo.
Você também pode recuperar um uso da característica
gastando um Dado de Superioridade (nenhuma ação é
necessária).',133);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(159,32,10,'Superioridade em Combate Aprimorada','Seu Dado de Superioridade se torna um d10.',134);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(160,32,15,'Implacável','Uma vez por turno, ao usar uma manobra, você pode
jogar 1d8 e usar o resultado em vez de gastar um Dado
de Superioridade.',134);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(161,32,18,'Superioridade em Combate Suprema','Seu Dado de Superioridade se torna um d12.',134);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(33,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Ladino' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Adaga Espiritual','Ataque Inimigos com Lâminas Psiônicas
Um Adaga Espiritual ataca mentalmente, rompendo
barreiras físicas e psíquicas. Esses Ladinos descobrem
poder psiônico em si próprios e o canalizam para rea-
lizar atos ardilosos. Desde a infância, suas habilidades
psiônicas podem ter se manifestado, revelando todo
o seu potencial sob estresse em aventuras. Ou então,
você pode ter buscado uma ordem de adeptos psíqui-
cos, dedicando anos a aprender a manifestar seu poder.',139,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(162,33,3,'Lâminas Psíquicas','Você pode manifestar lâminas cintilantes de energia
psíquica. Ao executar a ação Atacar ou realizar um
Ataque de Oportunidade, você pode manifestar uma
Lâmina Psíquica em sua mão livre e atacar com essa lâ-
mina. A lâmina mágica tem as seguintes características:
Categoria de Arma: Simples Corpo a Corpo
Dano em Caso de Acerto: 1d6 Psíquico mais o modificador
de atributo usado na jogada de ataque
Propriedades: Acuidade, Arremesso (alcance 18/36 metros)
Maestria: Afligir (você pode usar esta propriedade, e ela
não conta para o número de propriedades que você pode
usar com Maestria em Armas)
A lâmina desaparece imediatamente após atingir ou
errar o alvo, e não deixa marca se causar dano.
Após atacar com a lâmina no seu turno, você pode
realizar um ataque corpo a corpo ou à distância com
uma segunda lâmina psíquica como uma Ação Bônus
no mesmo turno, se sua outra mão estiver livre para
criá-la. O dado de dano deste ataque bônus é 1d4 em
vez de 1d6.',140);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(163,33,3,'Poder Psiônico','Você possui uma fonte de energia psiônica, representa-
da pelos seus Dados de Energia Psiônica, que alimenta
certos poderes desta subclasse. A tabela Dados de
Energia do Adaga Espiritual indica o tipo e a quantida-
de desses dados conforme você atinge certos níveis de
Ladino.
Dados de Energia do Adaga Espiritual
Nível de Ladino Tipo de Dado Quantidade
3 D6 4
5 D8 6
9 D8 8
11 D10 8
13 D10 10
17 D12 12
Qualquer característica desta subclasse que utilize
um Dado de Energia Psiônica emprega apenas os
dados dessa subclasse. Alguns poderes consomem esse
Dado, conforme detalhado na respectiva descrição, e
você não pode usar um poder se ele exigir um dado
e todos os seus Dados de Energia Psiônica estiverem
esgotados.
Você recupera um de seus Dados de Energia Psiônica
gastos ao completar um Descanso Curto, e restaura
todos ao completar um Descanso Longo.
Aptidão Reforçada Psiquicamente. Ao falhar em um
teste de atributo usando uma perícia ou ferramenta
com a qual você tem proficiência, você pode jogar um
Dado de Energia Psiônica e adicionar o resultado do
teste, transformando potencialmente a falha em suces-
so. O dado é gasto apenas se o teste for bem-sucedido.
Sussurros Psíquicos. Você pode estabelecer comu-
nicação telepática com outras criaturas. Como uma
ação Usar Magia, escolha até um número de criaturas
igual ao seu Bônus de Proficiência que estejam à vista
e jogue um Dado de Energia Psiônica. Por um núme-
ro de horas igual ao resultado, essas criaturas podem
se comunicar telepaticamente com você e vice-versa.
Para enviar ou receber mensagens (nenhuma ação é
necessária), você e a outra criatura devem estar a até
1,5 km de distância. Qualquer criatura pode encerrar
a conexão telepática a qualquer momento (nenhuma
ação é necessária).
Na primeira vez que você usa este poder após um
Descanso Longo, não gasta o Dado de Energia Psiôni-
ca; nas demais vezes, você o gasta.',140);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(164,33,9,'Lâminas da Alma','Agora você pode usar os seguintes poderes com suas
Lâminas Psíquicas.
Golpes Teleguiados. Ao realizar uma jogada de ataque
com sua Lâmina Psíquica e errar o alvo, você pode
jogar um Dado de Energia Psiônica e adicionar o resul-
tado jogado à jogada de ataque. Caso o ataque atinja
devido a este bônus, o dado é gasto.
Teleporte Psíquico. Como uma Ação Bônus, você ma-
nifesta uma Lâmina Psíquica, gasta um dado de Ener-
gia Psíquica e o joga, então arremessa a lâmina em um
espaço desocupado à sua vista e a até uma distância em
metros igual a 3 vezes o resultado do dado. Você então
se teleporta para esse espaço, e a lâmina desaparece.',141);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(165,33,13,'Véu Psíquico','Você pode tecer um véu de estática psíquica para
se mascarar. Como uma ação Usar Magia, você tem
a condição Invisível por 1 hora ou até encerrar este
efeito (nenhuma ação é necessária). Essa invisibilidade
encerra se você causar dano a uma criatura ou forçar
uma criatura a realizar uma salvaguarda.
Você pode usar esta característica novamente gas-
tando um Dado de Energia Psiônica (nenhuma ação é
necessária) ou após completar um Descanso Longo.',141);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(166,33,17,'Rasgar Mente','Você pode passar suas Lâminas Psíquicas diretamente
pela mente de uma criatura. Ao causar dano de Ataque
Furtivo com uma das suas Lâminas Psíquicas a uma
criatura, você pode forçá-la a realizar uma salvaguar-
da de Sabedoria (CD 8 + seu modificador de Destreza
+ seu Bônus de Proficiência). O alvo tem a condição
Atordoado por 1 minuto se falhar, e repete a salvaguar-
da no final de cada um dos turnos dele, encerrando o
efeito sobre si em caso de sucesso.
Você pode usar esta característica novamente gas-
tando três Dados de Energia Psiônica (nenhuma ação é
necessária) ou após completar um Descanso Longo.',141);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(34,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Ladino' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Assassino','Pratique a Arte Sombria da Morte
O treinamento de um Assassino se concentra em usar
furtividade, veneno e disfarce para eliminar inimigos
com eficiência mortal. Enquanto alguns Ladinos que
seguem este caminho são assassinos contratados, espi-
ões ou caçadores de recompensas, as capacidades desta
subclasse são igualmente úteis para aventureiros que
enfrentam uma variedade de inimigos monstruosos.',141,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(167,34,3,'Assassinar','Você é adepto de emboscar um alvo, concedendo-lhe
os seguintes benefícios.
Iniciativa. Você tem Vantagem nas jogadas de
Iniciativa.
Golpe Surpreendente. Durante a primeira rodada de
cada combate, você tem Vantagem em jogadas de ata-
que contra qualquer criatura que não tenha realizado
o turno. Caso seu Ataque Furtivo atinja qualquer alvo
na rodada, o alvo sofre dano adicional do tipo da arma
igual ao seu nível de Ladino.',142);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(168,34,3,'Ferramentas de Assassino','Você adquire um Kit de Disfarce e um Kit de Veneno, e
tem proficiência com eles.',142);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(169,34,9,'Especialista em Infiltração','Você é especialista nas seguintes técnicas que auxiliam
suas infiltrações.
Mimetismo Magistral. Você pode imitar perfeitamen-
te a fala, a caligrafia ou ambos de outra pessoa se tiver
passado pelo menos 1 hora estudando-os.
Mira Móvel. Ao usar Mira Firme, seu Deslocamento
não é reduzido a 0.',142);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(170,34,13,'Armas Venenosas','Ao usar a opção Envenenar do seu Golpe Astuto, o
alvo também sofre 2d6 pontos de dano Venenoso
sempre que falhar na salvaguarda. Este dano ignora
Resistência a dano Venenoso.',142);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(171,34,17,'Golpe Mortal','Ao acertar com seu Ataque Furtivo na primeira rodada
de um combate, o alvo deve ser bem-sucedido em uma
salvaguarda de Constituição (CD 8 mais seu modifica-
dor de Destreza e seu Bônus de Proficiência) ou o dano
do ataque é dobrado contra o alvo.',142);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(35,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Ladino' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Ladrão','Cace Tesouros como um Clássico Aventureiro
Uma mistura de ladrão, caçador de tesouros e ex-
plorador, você é o resumo de um aventureiro. Além de
melhorar sua agilidade e furtividade, você obtém habi-
lidades úteis para adentrar em ruínas e obter o máximo
benefício dos itens mágicos que encontrar lá.',142,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(172,35,3,'Andarilho de Telhados','Você treinou para entrar em lugares especialmente
difíceis de alcançar, concedendo-lhe esses benefícios.
Escalador. Você adquire um Deslocamento de Escala-
da igual ao seu Deslocamento.
Saltador. Você pode determinar sua distância de salto
usando sua Destreza em vez de sua Força.',142);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(173,35,3,'Mão Leve','Como uma Ação Bônus, você pode executar uma das
seguintes coisas.
Prestidigitação. Realize um teste de Destreza (Presti-
digitação) para abrir uma fechadura ou desarmar uma
armadilha com Ferramentas de Ladrão, ou para roubar
um bolso.
Usar Objeto. Execute a ação Usar Objeto ou a ação
Usar Magia para utilizar um item mágico que exija essa
ação.',142);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(174,35,9,'Furtividade Suprema','Você adquire a seguinte opção de Golpe Astuto.
Ataque Escondido (Custo: 1d6). Se você tem a con-
dição Invisível da ação Esconder, este ataque não
encerra essa condição se você encerrar seu turno atrás
da Cobertura de Três Quartos ou Cobertura Total.',143);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(175,35,13,'Usar Dispositivo Mágico','Você aprendeu a maximizar o uso de itens mágicos,
concedendo-lhe os seguintes benefícios.
Sintonização. Você pode sintonizar até quatro itens
mágicos ao mesmo tempo.
Cargas. Sempre que você usar uma propriedade de
item mágico que gaste cargas, jogue 1d6. Em um resul-
tado de 6, você usa a propriedade sem gastar as cargas.
Pergaminhos. Você pode usar qualquer Pergaminho
Mágico usando Inteligência como seu atributo de
conjuração para a magia. Se a magia for um truque ou
uma magia de 1º círculo, você pode conjurá-la de for-
ma confiável. Se o pergaminho possuir uma magia de
círculo superior, você deve primeiro ser bem-sucedido
em um teste de Inteligência (Arcanismo) (CD 10 mais
o círculo da magia). Em caso de sucesso, você conjura
a magia do pergaminho. Se falhar, o pergaminho se
desintegra.',143);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(176,35,17,'Reflexos de Ladrão','Você é habilidoso em emboscadas e rápida fuga do pe-
rigo. Em combate, você realiza dois turnos na primeira
rodada: o primeiro conforme sua Iniciativa normal e o
segundo em sua Iniciativa menos 10.',143);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(36,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Ladino' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Trapaceiro Arcano','Aprimore a Furtividade com Magias Arcanas
Alguns Ladinos aprimoram suas habilidades de furtivi-
dade e agilidade com magia, aprendendo truques que
os auxiliam em seu ofício. Alguns Trapaceiros Arcanos
utilizam seus talentos para furtos ou assaltos, enquan-
to outros se dedicam a travessuras.',143,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(177,36,3,'Conjuração','Você aprendeu a conjurar magias. Veja o capítulo 7
para as regras sobre conjuração de magias. As informa-
ções abaixo detalham como você usa essas regras como
um Trapaceiro Arcano.
Truques. Você conhece três truques: Mãos Mágicas e
dois outros truques à sua escolha da lista de magias de
Mago (veja a seção desta classe para sua lista). Ilusão
Menor e Talho Mental são recomendadas.
Ao alcançar um nível de Ladino, você pode substituir
um dos seus truques, exceto Mãos Mágicas, por outro
truque de Mago à sua escolha.
Ao atingir o nível 10 de Ladino, você aprende mais
um truque de Mago à sua escolha.
Espaços de Magia. A tabela Conjuração de Trapaceiro
Arcano apresenta quantos espaços de magia você tem
para conjurar suas magias de 1º círculo ou superior.
Você restaura todos os espaços gastos ao completar
um Descanso Longo.
Magias Preparadas de 1º Círculo ou Superior. Você
prepara a lista de magias de 1º Círculo ou superior que
estão disponíveis para você conjurar com esta caracte-
rística. Para começar, escolha três magias de Mago de
1º círculo. Disfarçar-se, Enfeitiçar Pessoa e Névoa Obscure-
cente são recomendadas.
O número de magias em sua lista aumenta à medida
que você atinge níveis de Ladino, conforme mostrado
na coluna Magias Preparadas da tabela Conjuração de
Trapaceiro Arcano. Sempre que esse número aumen-
tar, escolha magias adicionais da lista de magias de
Mago até que o número de magias em sua lista corres-
ponda ao número da tabela do Trapaceiro Arcano. As
magias escolhidas devem ser de um círculo para o qual
você possui espaços de magia. Por exemplo, se você é
um Ladino de nível 7, sua lista de magias preparadas
pode incluir cinco magias de Mago de 1º ou 2º círculo
em qualquer combinação.
Mudando Suas Magias Preparadas. Sempre que você
atinge um nível de Ladino, pode substituir uma magia
em sua lista por outra magia de Mago para a qual você
tem espaços de magia.
Atributo de Conjuração. Inteligência é seu atributo de
conjuração para suas magias de Mago.
Foco de Conjuração. Você pode usar um Foco Arcano
como um Foco de Conjuração para suas magias de
Mago.
Conjuração de Trapaceiro Arcano
Magias Espaços de Magia por Círculo de Magia
Nível Preparadas 1 2 3 4
3 3 2 — — —
4 4 3 — — —
5 4 3 — — —
6 4 3 — — —
7 5 4 2 — —
8 6 4 2 — —
9 6 4 2 — —
10 7 4 3 — —
11 8 4 3 — —
12 8 4 3 — —
13 9 4 3 2 —
14 10 4 3 2 —
15 10 4 3 2 —
16 11 4 3 3 —
17 11 4 3 3 —
18 11 4 3 3 —
19 12 4 3 3 1
20 13 4 3 3 1',143);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(178,36,3,'Mãos Mágicas Ligeiras','Ao conjurar Mãos Mágicas, você pode conjurá-la
como uma Ação Bônus e pode tornar a mão espec-
tral Invisível. Você pode controlar a mão como uma
Ação Bônus e, através dela, pode realizar testes de
Destreza (Prestidigitação).',145);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(179,36,9,'Emboscada Mágica','Se você tem a condição de Invisível quando conjura
uma magia em uma criatura, ela tem Desvantagem
em qualquer salvaguarda que fizer contra a magia no
mesmo turno.',145);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(180,36,13,'Trapaceiro Versátil','Você adquire a capacidade de distrair os alvos com
suas Mãos Mágicas. Ao usar a opção Golpe Astuto em
seu Ataque em uma criatura, você também pode usar
essa opção em outra criatura a até 1,5 metro da mão
espectral.',145);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(181,36,17,'Ladrão de Magias','Você adquire a capacidade de roubar magicamente
o conhecimento de como conjurar uma magia de
outro conjurador.
Imediatamente após uma criatura conjurar
uma magia que tenha como alvo você ou a inclua
em sua área de efeito, você pode executar uma
Reação para forçá-la a realizar uma salvaguarda
de Inteligência, com CD equivalente à sua CD para
evitar sua magia. Se a criatura falhar, você nega o
efeito da magia contra si e rouba seu conhecimento
se a magia for de 1º círculo ou de um círculo que
você possa conjurar (não precisa ser uma magia
de Mago). Por 8 horas, você a terá preparada,
e a criatura não poderá conjurá-la durante esse
período.
Após roubar uma magia com essa característica,
você não pode usar esta característica novamente até
completar um Descanso Longo.',145);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(175,36,227,3,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(37,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Mago' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Abjurador','Proteja seus Companheiros e Bana Inimigos
Seu estudo da magia concentra-se em magias de
bloqueio, banimento e proteção, eliminando efeitos
nocivos, repelindo influências malignas e defendendo
os fracos. Abjuradores são chamados para exorcizar
espíritos malignos, proteger locais contra espionagem
mágica e fechar portais para outros planos de existên-
cia. Grupos de aventureiros valorizam os Abjurado-
res por sua proteção contra diversas magias hostis e
ataques.',154,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(182,37,3,'Proteção Arcana','Você pode tecer magia ao seu redor para se proteger.
Ao conjurar uma magia de Abjuração com um espaço
de magia, você pode usar simultaneamente um fio da
magia para criar uma proteção mágica em si que dura
até você completar um Descanso Longo. A proteção
tem Pontos de Vida máximos iguais ao dobro do seu
nível de Mago mais seu modificador de Inteligência.
Ao sofrer dano, a proteção o absorve em vez de você.
Aplique qualquer Resistência ou Vulnerabilidade antes
de reduzir os Pontos de Vida da proteção. Se o dano
reduzir a proteção a 0 Pontos de Vida, você sofre o
dano restante. Com 0 Pontos de Vida, a proteção não
pode mais absorver dano, mas sua magia permanece.
Ao conjurar uma magia Abjuração com um espaço
de magia, a proteção restaura um número de Pontos
de Vida igual ao dobro do nível do espaço de magia.
Você também pode, como uma Ação Bônus, gastar um
espaço de magia, e a proteção recupera um número de
Pontos de Vida igual ao dobro do nível do espaço de
magia gasto.
Após conjurar a proteção, você não pode conjurá-la
novamente até completar um Descanso Longo.',154);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(183,37,3,'Versado em Abjuração','Escolha duas magias de Mago da escola de Abjuração,
cada uma deve ser de 2º círculo ou inferior e adicione-
-as gratuitamente ao seu livro de magias.
Além disso, ao adquirir acesso a um novo círculo de
espaços de magia nesta classe, você pode adicionar gra-
tuitamente uma magia de Mago da escola de Abjuração
ao seu livro de magias. A magia escolhida deve ser de
um círculo para o qual você tenha espaços de magia.',154);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(184,37,6,'Proteção Projetada','Quando uma criatura à sua vista a até 9 metros de
você sofrer dano, você pode executar uma Reação para
que sua Proteção Arcana absorva esse dano. Caso isto
reduza a proteção a 0 Pontos de Vida, a criatura pro-
tegida sofre qualquer dano restante. Se essa criatura
tiver alguma Resistência ou Vulnerabilidade, aplique-as
antes de reduzir os Pontos de Vida da proteção.',154);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(185,37,10,'Rompe-Magia','Você sempre tem as magias Contramagia e Dissipar Ma-
gia preparadas. Além disso, você pode conjurar Dissipar
Magia como uma Ação Bônus e pode adicionar seu
Bônus de Proficiência ao seu teste de atributo.
Ao conjurar uma das magias com um espaço de
magia, esse espaço não é gasto se a magia falhar em
interromper uma magia.',155);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(186,37,14,'Resistência à Magia','Você tem Vantagem em salvaguardas contra magias e
Resistência ao dano proveniente de magias.',155);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(176,37,75,10,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(177,37,125,10,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(38,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Mago' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Adivinhador','Conheça os Segredos do Multiverso
A orientação de um Adivinhador é buscada por quem
deseja entender melhor o passado, presente e futuro.
Como Adivinhador, você se empenha em desvendar
os véus do espaço, tempo e consciência, dominando
magias de discernimento, visão remota, conhecimento
sobrenatural e previsão.',155,'[{"id": "compreensao", "name": "Compreensão Superior", "minLevel": 10}, {"id": "invisivel", "name": "Ver o Invisível", "minLevel": 10}, {"id": "escuro", "name": "Visão no Escuro", "minLevel": 10}]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(187,38,3,'Prodígio','Vislumbres do futuro começam a pressionar sua per-
cepção. Ao completar um Descanso Longo, jogue dois
d20s e registre os números obtidos. Você pode substi-
tuir qualquer Teste de D20 realizado por você ou por
uma criatura à sua vista com uma dessas jogadas de
previsão. Você deve escolher fazer isso antes da jogada
do Teste de D20 e pode substituir uma jogada deste
modo apenas uma vez por turno.
Cada jogada de previsão pode ser usada apenas uma
vez. Ao completar um Descanso Longo você perde
quaisquer jogadas de previsão não utilizadas.',155);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(188,38,3,'Versado em Adivinhação','Escolha duas magias de Mago da escola de Adivinha-
ção, cada uma deve ser de 2º círculo ou inferior, e
adicione-as gratuitamente ao seu livro de magias.
Além disso, ao adquirir acesso a um novo círculo de
espaços de magia nesta classe, você pode adicionar gra-
tuitamente uma magia de Mago da escola de Adivinha-
ção ao seu livro de magias. A magia escolhida deve ser
de um círculo para o qual você tenha espaços de magia.',155);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(189,38,6,'Perito em Adivinhação','Conjurar magias de Adivinhação é tão fácil para você
que gasta apenas uma fração de seus esforços de con-
juração. Ao conjurar uma magia de Adivinhação usan-
do um espaço de magia de 2º círculo ou superior, você
recupera um espaço de magia gasto. O espaço que você
recupera deve ser de um círculo inferior ao espaço que
você conjurou e não pode ser superior ao 5º círculo.',155);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(190,38,10,'O Terceiro Olho','Você pode ampliar seus poderes de percepção. Como
uma Ação Bônus, escolha um dos seguintes benefícios,
que dura até você iniciar um Descanso Curto ou Lon-
go. Você não pode usar essa característica novamente
até completar um Descanso Curto ou Longo.
Compreensão Superior. Você pode ler qualquer idioma.
Ver o Invisível. Você pode conjurar Ver o Invisível sem
gastar um espaço de magia.
Visão no Escuro. Você adquire Visão no Escuro com
um alcance de 36 metros.',155);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(191,38,14,'Prodígio Maior','As visões em seus sonhos se intensificam e formam
uma imagem mais precisa em sua mente do que está
por vir. Jogue três d20s para sua característica Prodí-
gio em vez de dois.',155);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(178,38,381,10,1,'invisivel','Disponível ao escolher o benefício Ver o Invisível de O Terceiro Olho. Consulte a característica.');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(39,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Mago' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Evocador','Crie Efeitos Elementais Explosivos
Seus estudos se concentram em magia que cria pode-
rosos efeitos elementais, como frio intenso, chamas
abrasadoras, trovões ensurdecedores, relâmpagos
crepitantes e ácido corrosivo. Alguns Evocadores
atuam em forças militares, servindo como artilharia
para atacar exércitos à distância. Outros utilizam seus
poderes para proteção, enquanto alguns buscam bene-
fício pessoal.',156,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(192,39,3,'Truque Potente','Seus truques que causam dano afetam até criaturas
que evitam os efeitos deles. Ao conjurar um truque em
uma criatura e errar o ataque ou o alvo ser bem-suce-
dido na salvaguarda contra o truque, ele sofre metade
do dano (se houver), mas não sofre efeitos adicionais
do truque.',156);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(193,39,3,'Versado em Evocação','Escolha duas magias de Mago da escola de Evocação,
cada uma deve ser de 2º círculo ou inferior, e adicione-
-as gratuitamente ao seu livro de magias.
Além disso, ao adquirir acesso a um novo círculo de
espaços de magia nesta classe, você pode adicionar gra-
tuitamente uma magia de Mago da escola de Evocação
ao seu livro de magias. A magia escolhida deve ser de
um círculo para o qual você tenha espaços de magia.',156);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(194,39,6,'Esculpir Magias','Você pode criar zonas de segurança nos efeitos das
suas evocações. Ao conjurar uma magia de Evocação
que afeta criaturas à sua vista, você pode escolher um
número delas igual a 1 mais o círculo da magia. Criatu-
ras escolhidas são bem-sucedidas automaticamente em
suas salvaguardas e não sofrem dano se normalmente
sofreriam metade do dano em caso de sucesso.',156);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(195,39,10,'Evocação Potencializada','Ao conjurar uma magia de Mago da escola de Evoca-
ção, você pode adicionar seu modificador de Inteligên-
cia a uma jogada de dano dessa magia.',156);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(196,39,14,'Sobrecarga','Você pode aumentar o poder de suas magias. Ao conju-
rar uma magia de Mago que cause dano com um espa-
ço de magia de 1º a 5º círculo, você pode causar dano
máximo com essa magia no turno no qual a conjurar.
Ao fazer isso pela primeira vez, você não sofre
nenhum efeito adverso. Se usar esta característica no-
vamente antes de completar um Descanso Longo, você
sofre 2d12 pontos de dano Necrótico para cada círculo
do espaço de magia imediatamente após conjurá-la.
Esse dano ignora Resistência e Imunidade.
Toda vez que você usa esta característica novamente
antes de completar um Descanso Longo, o dano Necró-
tico por círculo de magia aumenta em 1d12.',156);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(40,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Mago' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Ilusionista','Teça Magias Sutis de Enganação
Você se especializa em magia que deslumbra os senti-
dos e engana a mente, e as ilusões que você cria fazem
o impossível parecer real.',157,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(197,40,3,'Ilusões Aprimoradas','Você pode conjurar magias de Ilusão sem fornecer
componentes Verbais e se uma magia de Ilusão que
você conjurar tiver um alcance de 3 metros ou mais, o
alcance aumenta em 18 metros.
Você também conhece o truque Ilusão Menor. Se já o
conhece, você aprende um truque de Mago diferente
à sua escolha. O truque não conta para o seu número
de truques conhecidos. Você pode criar um som e uma
imagem com uma única conjuração de Ilusão Menor e
pode conjurá-la como uma Ação Bônus.',157);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(198,40,3,'Versado em Ilusão','Escolha duas magias de Mago da escola de Ilusão, cada
uma deve ser de 2º círculo ou inferior e adicione-as
gratuitamente ao seu livro de magias.
Além disso, ao adquirir acesso a um novo círculo de
espaços de magia nesta classe, você pode adicionar gra-
tuitamente uma magia de Mago da escola de Ilusão ao
seu livro de magias. A magia escolhida deve ser de um
círculo para o qual você tenha espaços de magia.',157);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(199,40,6,'Criaturas Espectrais','Você sempre tem as magias Convocar Feérico e Invocar
Fera preparadas. Ao conjurar qualquer uma das magias,
você pode mudar sua escola para Ilusão, o que faz com
que a criatura invocada pareça espectral. Você pode
conjurar a versão Ilusão de cada magia sem gastar um
espaço de magia, mas conjurá-la sem um espaço de ma-
gia reduz pela metade os Pontos de Vida da criatura.
Após conjurar qualquer uma das magias sem um espa-
ço de magia, você deve completar um Descanso Longo
antes de conjurar novamente a magia desta forma.',157);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(200,40,10,'Autoimagem Ilusória','Ao ser atingido pela jogada de ataque de uma criatura,
você pode usar uma Reação para criar uma duplicata
ilusória de si entre você e o atacante. O ataque erra
automaticamente e a ilusão se dissipa.
Após usar esta característica, você não pode utilizá-
-la novamente até completar um Descanso Curto ou
Longo. Você também pode restaurar seu uso gastando
um espaço de magia de 2º círculo ou superior (nenhu-
ma ação é necessária).',157);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(201,40,14,'Realidade Ilusória','Você aprendeu a tecer magia sombria em suas ilusões
para dar a elas uma semi-realidade. Ao conjurar uma
magia Ilusão com um espaço de magia, você pode esco-
lher um objeto inanimado e não mágico que faça parte
da ilusão e tornar esse objeto real. Você pode executar
isso no seu turno como uma Ação Bônus, enquanto a
magia estiver em andamento. O objeto permanece real
por 1 minuto, durante o qual não pode causar dano ou
conferir quaisquer condições. Por exemplo, você pode
criar uma ilusão de uma ponte sobre um abismo e, em
seguida, torná-la real e atravessá-la.',157);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(179,40,180,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(180,40,81,6,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(181,40,200,6,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(41,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Monge' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Combatente da Mão Espalmada','Domine as Técnicas de Combate Desarmado
Os Combatentes da Mão Espalmada são mestres do
combate desarmado. Eles aprendem técnicas para
empurrar e derrubar seus oponentes e manipular sua
própria energia para se proteger de danos.',162,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(202,41,3,'Técnica da Mão Espalmada','Ao atingir uma criatura com um ataque concedido
por sua Torrente de Golpes, você pode impor um dos
seguintes efeitos ao alvo.
Derrubar. O alvo deve ser bem-sucedido em uma
salvaguarda de Destreza ou tem a condição Caído.
Desorientar. O alvo não pode realizar Ataques de
Oportunidade até o início do próximo turno dele.
Empurrar. O alvo deve ser bem-sucedido em uma
salvaguarda de Força ou é empurrado até 4,5 metros
para longe de você.',162);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(203,41,6,'Integridade Corporal','Você adquire a capacidade de se curar. Como uma
Ação Bônus, você pode jogar seu dado de Artes Mar-
ciais. Você recupera um número de Pontos de Vida
igual ao resultado mais seu modificador de Sabedoria
(mínimo de 1 Ponto de Vida recuperado).
Você pode usar essa característica um número de
vezes igual ao seu modificador de Sabedoria (mínimo
de uma vez) e restaura todos os usos gastos ao com-
pletar um Descanso Longo.',162);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(204,41,11,'Passo Veloz','Ao executar uma Ação Bônus diferente de Passo do
Vento, você também pode usar Passo do Vento imedia-
tamente após essa Ação Bônus.',162);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(205,41,17,'Palma Vibrante','Você obtém a habilidade de infligir vibrações letais no
corpo de outra pessoa. Ao acertar uma criatura com
um Ataque Desarmado, você pode gastar 4 Pontos
de Foco para iniciar essas vibrações imperceptíveis,
que duram por um número de dias igual ao seu nível
de Monge. As vibrações são inofensivas, a menos que
você execute uma Ação para encerrá-las. Como alter-
nativa, ao executar a ação Atacar no seu turno, você
pode renunciar a um dos ataques para acabar com
as vibrações. Para encerrá-las, você e o alvo devem
estar no mesmo plano de existência. Ao fazer isso, o
alvo deve realizar uma salvaguarda de Constituição,
sofrendo 10d12 pontos de dano Energético se falhar
ou metade do dano em caso de sucesso.
Você pode ter apenas uma criatura sob o efeito des-
ta característica por vez. Você pode encerrar as vibra-
ções inofensivamente (nenhuma ação é necessária).',162);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(42,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Monge' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Combatente da Misericórdia','Manipule as Forças de Vida e da Morte
Os Combatentes da Misericórdia controlam a força
vital dos outros. Esses monges errantes atuam como
curandeiros, mas eliminam rapidamente seus inimigos.
Geralmente, usam máscaras, surgindo como portado-
res sem rosto da vida e da morte.',162,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(206,42,3,'Implementos de Misericórdia','Você adquire proficiência nas perícias Intuição e Me-
dicina e proficiência com o Kit de Herbalismo.',162);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(207,42,3,'Mão de Cura','Com uma ação Usar Magia, você pode gastar 1 Ponto
de Foco para tocar uma criatura e restaurar um núme-
ro de Pontos de Vida igual a uma jogada de seu dado
de Artes Marciais mais seu modificador de Sabedoria.
Ao usar sua Torrente de Golpes, você pode substituir
um dos Ataques Desarmados pelo uso dessa caracte-
rística sem gastar um Ponto de Foco para a cura.',163);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(208,42,3,'Mão de Dolo','Uma vez por turno, ao atingir uma criatura com um
Ataque Desarmado e causar dano, você pode gastar 1
Ponto de Foco para causar dano Necrótico adicional
igual a uma jogada de seu dado de Artes Marciais mais
seu modificador de Sabedoria.',163);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(209,42,6,'Toque de Médico','Sua Mão de Cura e Mão de Dolo melhoram, conforme
detalhado abaixo.
Mão de Cura. Ao usar Mão de Cura, você também
pode encerrar uma das seguintes condições na cria-
tura que você curar: Atordoado, Cego, Envenenado,
Paralisado ou Surdo.
Mão de Dolo. Ao usar Mão de Dolo em uma criatura,
você também pode impor a ela a condição Envenena-
do até o final do seu próximo turno.',163);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(210,42,11,'Torrente de Cura e Dolo','Ao usar Torrente de Golpes, você pode substituir cada
um dos Ataques Desarmados pelo uso da Mão de Cura
sem gastar Pontos de Foco para a cura.
Além disso, ao realizar um Ataque Desarmado com
Torrente de Golpes e causar dano, você pode usar Mão
de Dolo com esse ataque sem gastar um Ponto de Foco
para Mão de Dolo. Você ainda pode usar Mão de Dolo
apenas uma vez por turno.
Você pode usar esses benefícios um número de ve-
zes igual ao seu modificador de Sabedoria (mínimo de
uma vez) e restaura todos os usos gastos ao completar
um Descanso Longo.',163);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(211,42,17,'Mão da Misericórdia Final','Seu domínio da energia vital abre a porta para a
misericórdia final. Como uma ação Usar Magia, você
pode tocar o cadáver de uma criatura que morreu nas
últimas 24 horas e gastar 5 Pontos de Foco. A criatura
então retorna à vida com um número de Pontos de
Vida igual a 4d10 mais seu modificador de Sabedo-
ria. Se a criatura morreu com quaisquer condições a
seguir, a criatura revive com as condições removidas:
Atordoado, Cego, Envenenado, Paralisado e Surdo.
Após usar essa característica, você não pode usá-la
novamente até completar um Descanso Longo.',163);
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(43,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Monge' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Combatente das Sombras','Utilize o Poder das Sombras para Furtividade e Fuga
Combatentes das Sombras praticam furtividade e
subterfúgios, aproveitando o poder do Sombral. Eles
estão em casa na escuridão, capazes de atraí-la ao seu
redor para se esconder, pular de sombra em sombra e
assumir uma forma fantasmagórica.',163,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(212,43,3,'Artes das Sombras','Você aprendeu a aproveitar o poder do Sombral, ob-
tendo os seguintes benefícios.
Escuridão. Você pode gastar 1 Ponto de Foco para
conjurar a magia Escuridão sem componentes de ma-
gia. Você pode ver na área da magia ao conjurar com
esta característica. Enquanto a magia persistir, você
pode mover sua área de Escuridão para um espaço
a até 18 metros de si no início de cada um dos seus
turnos.
Ilusão Sombria. Você conhece a magia Ilusão Menor.
Sabedoria é seu atributo de conjuração para ela.
Visão no Escuro. Você adquire Visão no Escuro com
um alcance de 18 metros. Se você já tem Visão no
Escuro, seu alcance aumenta em 18 metros.',164);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(213,43,6,'Passo da Sombra','Enquanto estiver inteiramente em Meia-luz ou Escuri-
dão, você pode executar uma Ação Bônus para se tele-
portar até 18 metros para um espaço desocupado à sua
vista que também esteja sob Meia-luz ou Escuridão.
Você então tem Vantagem no próximo ataque corpo a
corpo que realizar antes do final do turno atual.',164);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(214,43,11,'Passo da Sombra Aprimorado','Você pode usar sua conexão com o Sombral para
melhorar seu teleporte. Ao usar Passo da Sombra,
você pode gastar 1 Ponto de Foco para remover o
requisito no qual você deve iniciar ou encerrar seu
turno em Meia-luz ou Escuridão para usar esta
característica. Como parte desta Ação Bônus, você
pode realizar um Ataque Desarmado imediatamente
após se teleportar.',164);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(215,43,17,'Manto da Sombra','Como uma ação Usar Magia enquanto estiver intei-
ramente em Meia-luz ou Escuridão, você pode gastar
3 Pontos de Foco para envolver-se em sombras por
1 minuto, até ter a condição Incapacitado ou até
encerrar seu turno em Luz Plena. Enquanto estiver
envolto por essas sombras, você adquire os seguintes
benefícios.
Invisibilidade. Você tem a condição Invisível.
Parcialmente Incorpóreo. Você pode se mover por
espaços ocupados como se fossem Terrenos Difíceis.
Se você encerrar seu turno em tal espaço, é deslocado
para o último espaço desocupado em que estava.
Torrente de Sombras. Você pode usar sua Torrente
de Golpes sem gastar nenhum Ponto de Foco.',164);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(182,43,143,3,1,'','Artes das Sombras: Escuridão exige 1 Ponto de Foco; Ilusão Menor usa Sabedoria.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(183,43,180,3,1,'','Artes das Sombras: Escuridão exige 1 Ponto de Foco; Ilusão Menor usa Sabedoria.');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(44,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Monge' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Combatente dos Elementos','Manipule Golpes e Explosões de Poder Elemental
Os Combatentes dos Elementos aproveitam o poder
dos Planos Elementais. Utilizando-se de seu foco
sobrenatural, eles dominam momentaneamente a
energia do Caos Elemental para se fortalecer dentro e
fora de batalha.',164,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(216,44,3,'Manipular Elementos','Você conhece a magia Elementalismo. Sabedoria é seu
atributo de conjuração para ela.',164);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(217,44,3,'Sintonia Elemental','No início do seu turno, você pode gastar 1 Ponto de
Foco para imbuir-se de energia elemental. A energia
dura 10 minutos ou até você ter a condição Incapaci-
tado. Você adquire os seguintes benefícios enquanto
esta característica estiver ativa.
Ataques Elementais. Ao acertar com seu Ataque
Desarmado, você pode causar com ele, à sua escolha,
dano Ácido, Elétrico, Gélido, Ígneo ou Trovejante, em
vez de seu tipo de dano normal. Ao causar um desses
tipos de dano, você também pode forçar o alvo a reali-
zar uma salvaguarda de Força. Se ele falhar, você pode
movê-lo até 3 metros em sua direção ou para longe de
você, enquanto a energia elemental gira em torno dele.
Extensão. Ao realizar um Ataque Desarmado, seu
alcance aumenta em 3 metros à medida que a energia
elemental se estende por você.',164);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(218,44,6,'Explosão Elemental','Como uma ação Usar Magia, você pode gastar 2 Pon-
tos de Foco para fazer com que energia elemental ex-
ploda em uma Esfera de 6 metros de raio centrada em
um ponto a até 36 metros de você. Escolha um tipo de
dano: Ácido, Elétrico, Gélido, Ígneo ou Trovejante.
Cada criatura na Esfera deve realizar uma salva-
guarda de Destreza. Se falhar, uma criatura sofre dano
do tipo escolhido igual a três jogadas de seus dados
de Artes Marciais. Em caso de sucesso, uma criatura
sofre metade do dano.',165);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(219,44,11,'Passo dos Elementos','Enquanto sua Sintonia Elemental estiver ativa, você
também tem um Deslocamento de Natação e de Voo
igual ao seu Deslocamento.',165);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(220,44,17,'Ápice Elemental','Enquanto sua Sintonia Elemental estiver ativa, você
também adquire os seguintes benefícios.
Golpes Potencializados. Uma vez em cada um dos
seus turnos, você pode causar dano adicional a um
alvo igual a uma jogada de seu dado de Artes Marciais
ao atingi-lo com um Ataque Desarmado. O dano adi-
cional é do mesmo tipo causado por esse ataque.
Passo Destrutivo. Ao usar seu Passo do Vento, seu
Deslocamento aumenta em 6 metros até o final do tur-
no. Pela duração, qualquer criatura à sua escolha sofre
dano igual a uma jogada de seu dado de Artes Mar-
ciais quando você entra em um espaço a até 1,5 metro
dela. O tipo de dano fica à sua escolha, entre Ácido,
Elétrico, Gélido, Ígneo ou Trovejante. Uma criatura
pode sofrer esse dano apenas uma vez por turno.
Resistência a Dano. Você adquire Resistência a um
dos seguintes tipos de dano à sua escolha: Ácido, Elé-
trico, Gélido, Ígneo ou Trovejante. No início de cada
um dos seus turnos, você pode alterar essa escolha.',165);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(184,44,131,3,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(45,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Paladino' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Juramento da Devoção','Defenda os Ideais da Justiça e da Ordem
O Juramento da Devoção conecta os Paladinos aos
ideais de justiça e ordem, representando o arquétipo do
cavaleiro de armadura brilhante. Eles seguem elevados
padrões de conduta e, para melhor ou pior, tentam
impor esses padrões ao restante do mundo.
Muitos que fazem esse juramento são devotos dos
deuses da ordem e do bem, usando seus princípios
como medida de devoção pessoal. Outros têm anjos
como ideais, incorporando imagens de asas em seus
capacetes ou brasões.
Esses Paladinos compartilham os seguintes
princípios:
• Deixe sua palavra ser sua garantia.
• Proteja os fracos e nunca tenha medo de agir.
• Deixe seus atos de honra serem um exemplo.',171,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(221,45,3,'Magias do Juramento da Devoção','A magia do seu juramento garante que você sempre
tenha certas magias prontas; ao atingir um nível de
Paladino detalhado na tabela Magias do Juramento
da Devoção, você sempre tem as magias apresentadas
preparadas.
Magias do Juramento da Devoção
Nível de Paladino Magias
3 Escudo da Fé, Proteção Contra
o Bem e o Mal
5 Auxílio, Zona da Verdade
9 Dissipar Magia, Sinal
de Esperança
13 Defensor da Fé,
Movimentação Livre
17 Coluna de Chamas, Comunhão',171);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(222,45,3,'Arma Sagrada','Ao executar a ação Atacar, você pode gastar um uso de
seu Canalizar Divindade para imbuir uma arma Corpo
a Corpo que você está empunhando com energia
positiva. Por 10 minutos ou até usar essa característica
novamente, você adiciona seu modificador de Caris-
ma às jogadas de ataque que realizar com essa arma
(bônus mínimo de +1) e, cada vez que atingir com ela,
você causa o tipo de dano normal da arma ou dano
Radiante.
Além disso, a arma também emite Luz Plena em um
raio de 6 metros e Meia-luz por mais 6 metros.
Você pode encerrar este efeito mais cedo (nenhuma
ação é necessária). Este efeito também encerra se você
não estiver carregando a arma.',171);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(223,45,7,'Aura de Devoção','Você e seus aliados têm Imunidade à condição Enfei-
tiçado enquanto estiverem em sua Aura de Proteção.
Se um aliado Enfeitiçado entrar na aura, essa condição
não tem efeito sobre esse aliado enquanto ele estiver
na aura.',172);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(224,45,15,'Destruição Protetora','Sua destruição mágica agora irradia energia protetora.
Ao conjurar Destruição Divina, você e seus aliados têm
Cobertura Parcial enquanto estiverem em sua Aura de
Proteção. A aura mantém este benefício até o início do
seu próximo turno.',172);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(225,45,20,'Resplendor Sagrado','Como uma Ação Bônus, você pode imbuir sua Aura de
Proteção com poder sagrado, concedendo os benefí-
cios abaixo por 10 minutos ou até a encerrar (nenhu-
ma ação é necessária). Após usar esta característica,
você não pode utilizá-la novamente até completar um
Descanso Longo. Você também pode recuperar seu uso
gastando um espaço de magia de 5º círculo (nenhuma
ação é necessária).
Dano Radiante. Sempre que um inimigo inicia o
turno na sua aura, essa criatura sofre dano Radiante
igual ao seu modificador de Carisma mais seu Bônus de
Proficiência.
Luz Solar. A aura é preenchida com Luz Plena que é
luz solar.
Vigília Consagrada. Você tem Vantagem em qualquer
salvaguarda que seja forçado a realizar por um Ínfero
ou um Morto-Vivo.',172);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(185,45,142,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(186,45,300,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(187,45,31,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(188,45,391,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(189,45,125,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(190,45,351,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(191,45,105,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(192,45,243,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(193,45,63,17,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(194,45,67,17,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(46,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Paladino' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Juramento da Glória','Aspire às Alturas do Heroísmo
Os paladinos que fazem o Juramento de Glória acredi-
tam que eles e seus companheiros estão destinados à
glória por meio de atos heroicos. Treinam com afinco
e encorajam seus companheiros, sempre prontos para
atender ao chamado do destino.
Esses Paladinos compartilham os seguintes
princípios:
• Esforce-se para ser conhecido por seus atos.
• Enfrente as dificuldades com coragem.
• Inspire os outros a buscar a glória.',172,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(226,46,3,'Atleta Inigualável','Como uma Ação Bônus, você pode gastar um uso do
seu Canalizar Divindade para aprimorar seu atletismo.
Por 1 hora, você tem Vantagem em testes de Força
(Atletismo) e Destreza (Acrobacia), e a distância de
seus Saltos Longos e Salto em Altura aumenta em
3 metros (essa distância adicional custa movimento
padrão).',173);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(227,46,3,'Destruição Inspiradora','Imediatamente após conjurar Destruição Divina, você
pode gastar um uso do seu Canalizar Divindade e
distribuir Pontos de Vida Temporários para criaturas
à sua escolha a até 9 metros de si, incluindo você. O
número total de Pontos de Vida Temporários é igual
a 2d8 mais o seu nível de Paladino, dividido entre as
criaturas escolhidas, como preferir.',173);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(228,46,3,'Magias do Juramento da Glória','A magia do seu juramento garante que você sempre
tenha certas magias prontas; ao atingir um nível de
Paladino detalhado na tabela Magias do Juramento
da Glória, você sempre tem as magias apresentadas
preparadas.
Magias de Juramento da Glória
Nível de Paladino Magias
3 Heroísmo, Raio Guia
5 Aprimorar Atributo, Arma Mágica
9 Celeridade, Proteção contra Energia
13 Compulsão, Movimentação Livre
17 Lendas e Histórias, Presença Régia de
Yolande',173);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(229,46,7,'Aura de Vivacidade','Seu Deslocamento aumenta em 3 metros.
Além disso, sempre que um aliado entra em sua Aura
de Proteção pela primeira vez em um turno ou inicia o
turno dele na aura, o Deslocamento do aliado aumenta
em 3 metros até o final do próximo turno dele.',173);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(230,46,15,'Defesa Gloriosa','Você pode transformar a defesa em um ataque re-
pentino. Quando você ou outra criatura à sua vista
a até 3 metros de você é atingida por uma jogada de
ataque, você pode executar uma Reação para conceder
um bônus à CA do alvo contra esse ataque, fazendo
potencialmente com que o ataque erre. O bônus é igual
ao seu modificador de Carisma (mínimo de +1). Se o
ataque falhar, você pode realizar um ataque com uma
arma contra o atacante como parte desta Reação se o
atacante estiver no alcance da sua arma.
Você pode usar essa característica um número de
vezes igual ao seu modificador de Carisma (mínimo de
uma vez) e restaura todos os usos gastos ao completar
um Descanso Longo.',173);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(231,46,20,'Lenda Viva','Você pode se fortalecer com as lendas — verdadeiras
ou exageradas — de seus grandes feitos. Como uma
Ação Bônus, você recebe os benefícios abaixo por
10 minutos. Após usar essa característica, você não
pode utilizá-la novamente até completar um Descanso
Longo. Você também pode recuperar seu uso gastando
um espaço de magia de 5º círculo (nenhuma ação é
necessária).
Carismático. Você é abençoado com uma presença
sobrenatural e tem Vantagem em todos os testes de
Carisma.
Golpe Infalível. Uma vez em cada um dos seus turnos,
ao realizar uma jogada de ataque com uma arma e
errar, você pode fazer com que esse ataque atinja.
Jogar Novamente a Salvaguarda. Se você falhar em
uma salvaguarda, pode usar sua Reação para jogá-la
novamente. Você deve usar o novo resultado.',173);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(195,46,178,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(196,46,310,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(197,46,13,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(198,46,18,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(199,46,52,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(200,46,298,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(201,46,66,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(202,46,243,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(203,46,207,17,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(204,46,291,17,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(47,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Paladino' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Juramento da Vingança','Puna os Malfeitores a Qualquer Custo
O Juramento de Vingança é um compromisso solene de
punir quem comete graves atos imorais. Paladinos le-
vantam-se para corrigir as injustiças em momentos de
massacres de aldeões indefesos por exércitos malignos,
tiranos que desafiam a vontade dos deuses, guildas de
ladrões que se tornam violentas demais ou a invasão de
dragões no campo.
Esses Paladinos compartilham os seguintes
princípios:
• Não mostre misericórdia aos ímpios.
• Combata a injustiça e suas causas.
• Ajude os vitimados pela injustiça.',173,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(232,47,3,'Magias do Juramento da Vingança','A magia do seu juramento garante que você sempre
tenha certas magias prontas; quando você atinge
um nível de Paladino detalhado na tabela Magias do
Juramento da Vingança, você sempre tem as magias
apresentadas preparadas.
Magias do Juramento da Vingança
Nível de Paladino Magias
3 Marca do Predador, Perdição
5 Paralisar Pessoa, Passo Nebuloso
9 Celeridade, Proteção contra Energia
13 Banimento, Porta Dimensional
17 Paralisar Monstro, Vidência',173);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(233,47,3,'Voto de Inimizade','Ao executar a ação Atacar, você pode gastar um uso de
seu Canalizar Divindade para proferir um voto de ini-
mizade contra uma criatura à sua vista a até 9 metros
de si. Você tem Vantagem em jogadas de ataque contra
a criatura por 1 minuto ou até usar essa característica
novamente.
Caso a criatura caia a 0 Pontos de Vida antes que
o voto termine, você pode transferir o voto para uma
criatura diferente a até 9 metros de você (nenhuma
ação é necessária).',173);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(234,47,7,'Vingador Implacável','Seu foco sobrenatural permite que você evite a reti-
rada de um inimigo. Ao atingir uma criatura com um
Ataque de Oportunidade, você pode reduzir o Deslo-
camento da criatura para 0 até o final do turno atual.
Você pode, então, se mover até metade de seu Desloca-
mento como parte da mesma Reação. Esse movimento
não provoca Ataques de Oportunidade.',174);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(235,47,15,'Alma Vingativa','Imediatamente após uma criatura sob o efeito do seu
Voto de Inimizade acertar ou errar com uma jogada de
ataque, você pode executar uma Reação para realizar
um ataque corpo a corpo contra essa criatura se ela
estiver ao seu alcance.',174);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(236,47,20,'Anjo Vingador','Como uma Ação Bônus, você adquire os benefícios
abaixo por 10 minutos ou até a encerrar (nenhuma
ação é necessária). Após usar esta característica, você
não pode utilizá-la novamente até completar um
Descanso Longo. Você também pode recuperar seu uso
gastando um espaço de magia de 5º círculo (nenhuma
ação é necessária).
Aura Amedrontadora. Sempre que um inimigo inicia
o turno dele em sua Aura de Proteção, ele deve ser
bem-sucedido em uma salvaguarda de Sabedoria ou
tem a condição Amedrontado por 1 minuto, ou até so-
frer qualquer dano. Jogadas de ataque contra a criatura
Amedrontada têm Vantagem.
Voo. Você cria asas espectrais nas costas e tem um
Deslocamento de Voo de 18 metros, além de poder
pairar.',174);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(205,47,228,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(206,47,283,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(207,47,274,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(208,47,277,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(209,47,52,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(210,47,298,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(211,47,33,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(212,47,287,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(213,47,273,17,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(214,47,382,17,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(48,(SELECT cl.id FROM classes cl JOIN sources src ON src.id=cl.source_id WHERE cl.name='Paladino' AND src.kind='book' AND src.owner_user_id IS NULL ORDER BY cl.id LIMIT 1),(SELECT id FROM sources WHERE reference='5.5-Livro do Jogador.pdf' AND kind='book' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Juramento dos Anciões','Preserve a Vida e a Luz no Mundo
O Juramento dos Anciões remonta aos primeiros elfos.
Os Paladinos que o assumem, valorizam a luz e as
belezas vivificantes do mundo mais do que princípios
de honra, coragem e justiça. Para refletir seu compro-
misso com a preservação da vida e da luz, costumam
adornar suas armaduras e roupas com imagens de ele-
mentos em crescimento, como folhas, chifres ou flores.
Esses Paladinos compartilham os seguintes
princípios:
• Acenda a luz da esperança.
• Proteja a vida.
• Encante-se com a arte e a alegria.',174,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(237,48,3,'A Ira da Natureza','Como uma ação Usar Magia, você pode gastar um uso
do seu Canalizar Divindade para conjurar videiras es-
pectrais em torno de criaturas próximas. Cada criatura
à sua escolha que você possa ver a até 4,5 metros de
você deve ser bem-sucedida em uma salvaguarda de
Força ou tem a condição Contido por 1 minuto. Uma
criatura Contida repete a salvaguarda no final de cada
um dos turnos dela, encerrando o efeito em caso de
sucesso.',174);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(238,48,3,'Magias do Juramento dos Anciões','A magia do seu juramento garante que você sempre
tenha certas magias prontas; quando você atinge
um nível de Paladino detalhado na tabela Magias do
Juramento dos Anciões, você sempre tem as magias
apresentadas preparadas.
Magias do Juramento dos Anciões
Nível de Paladino Magias
3 Falar com Animais, Golpe Constritor
5 Passo Nebuloso, Raio Lunar
9 Crescimento de Plantas, Proteção
contra Energia
13 Pele-Rocha, Tempestade Glacial
17 Comunhão com a Natureza, Passo
Arbóreo',175);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(239,48,7,'Aura de Resistência','Magia antiga repousa tão fortemente em você que
forma uma proteção mística, bloqueando a energia
que vem de fora do Plano Material; você e seus aliados
têm Resistência a dano Necrótico, Psíquico e Radiantes
enquanto estiverem em sua Aura de Proteção.',175);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(240,48,15,'Sentinela Imortal','Ao ser reduzido a 0 Pontos de Vida e não morto ime-
diatamente, você fica com 1 Ponto de Vida e recupera
um número de Pontos de Vida igual a três vezes o seu
nível de Paladino. Após usar essa característica, você
não pode utilizá-la novamente até completar um Des-
canso Longo.
Além disso, você não pode envelhecer magicamente e
sua aparência não envelhece.',175);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(241,48,20,'Campeão Ancestral','Como uma Ação Bônus, você pode imbuir sua Aura de
Proteção com poder sagrado, concedendo os benefícios
abaixo por 1 minuto ou até a encerrar (nenhuma ação
é necessária). Após usar esta característica, você não
pode utilizá-la novamente até completar um Descanso
Longo. Você também pode restaurar seu uso gastando
um espaço de magia de 5º círculo (nenhuma ação é
necessária).
Aliviar Desafio. Inimigos na sua aura têm Desvanta-
gem em salvaguardas contra suas magias e opções de
Canalizar Divindade.
Magias Ágeis. Sempre que conjurar uma magia que
tenha um tempo de conjuração de uma ação, você
pode conjurá-la usando uma Ação Bônus.
Regeneração. No início de cada um dos seus turnos,
você recupera 10 Pontos de Vida.',175);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(215,48,157,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(216,48,174,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(217,48,277,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(218,48,311,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(219,48,89,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(220,48,298,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(221,48,281,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(222,48,367,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(223,48,68,17,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(224,48,276,17,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(225,30,3,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(226,30,6,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(227,30,7,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(228,30,10,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(229,30,13,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(230,30,15,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(231,30,18,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(232,30,19,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(233,30,21,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(234,30,23,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(235,30,24,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(236,30,25,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(237,30,29,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(238,30,32,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(239,30,33,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(240,30,37,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(241,30,38,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(242,30,40,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(243,30,48,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(244,30,51,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(245,30,52,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(246,30,53,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(247,30,60,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(248,30,61,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(249,30,65,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(250,30,70,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(251,30,75,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(252,30,76,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(253,30,79,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(254,30,80,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(255,30,81,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(256,30,84,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(257,30,86,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(258,30,108,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(259,30,119,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(260,30,121,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(261,30,123,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(262,30,124,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(263,30,125,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(264,30,131,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(265,30,136,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(266,30,137,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(267,30,138,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(268,30,139,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(269,30,140,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(270,30,141,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(271,30,143,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(272,30,145,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(273,30,146,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(274,30,147,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(275,30,149,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(276,30,154,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(277,30,155,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(278,30,158,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(279,30,161,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(280,30,166,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(281,30,168,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(282,30,170,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(283,30,171,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(284,30,173,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(285,30,176,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(286,30,179,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(287,30,180,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(288,30,182,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(289,30,183,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(290,30,184,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(291,30,188,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(292,30,189,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(293,30,191,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(294,30,195,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(295,30,197,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(296,30,202,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(297,30,208,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(298,30,209,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(299,30,210,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(300,30,213,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(301,30,215,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(302,30,216,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(303,30,218,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(304,30,219,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(305,30,221,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(306,30,222,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(307,30,226,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(308,30,227,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(309,30,230,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(310,30,232,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(311,30,237,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(312,30,239,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(313,30,241,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(314,30,246,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(315,30,251,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(316,30,253,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(317,30,254,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(318,30,255,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(319,30,257,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(320,30,259,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(321,30,261,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(322,30,263,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(323,30,274,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(324,30,277,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(325,30,279,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(326,30,281,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(327,30,282,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(328,30,284,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(329,30,285,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(330,30,287,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(331,30,292,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(332,30,293,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(333,30,298,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(334,30,299,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(335,30,300,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(336,30,304,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(337,30,305,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(338,30,306,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(339,30,307,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(340,30,308,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(341,30,309,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(342,30,313,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(343,30,315,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(344,30,319,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(345,30,322,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(346,30,323,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(347,30,324,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(348,30,325,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(349,30,326,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(350,30,329,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(351,30,334,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(352,30,337,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(353,30,338,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(354,30,340,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(355,30,344,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(356,30,350,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(357,30,353,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(358,30,354,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(359,30,355,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(360,30,359,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(361,30,361,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(362,30,367,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(363,30,369,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(364,30,371,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(365,30,372,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(366,30,373,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(367,30,374,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(368,30,375,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(369,30,378,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(370,30,380,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(371,30,381,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(372,30,383,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(373,30,387,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(374,30,388,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(375,30,389,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(376,36,3,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(377,36,6,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(378,36,7,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(379,36,10,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(380,36,13,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(381,36,15,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(382,36,18,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(383,36,19,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(384,36,21,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(385,36,23,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(386,36,24,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(387,36,25,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(388,36,29,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(389,36,32,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(390,36,33,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(391,36,37,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(392,36,38,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(393,36,40,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(394,36,48,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(395,36,51,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(396,36,52,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(397,36,53,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(398,36,60,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(399,36,61,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(400,36,65,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(401,36,70,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(402,36,75,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(403,36,76,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(404,36,79,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(405,36,80,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(406,36,81,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(407,36,84,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(408,36,86,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(409,36,108,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(410,36,119,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(411,36,121,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(412,36,123,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(413,36,124,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(414,36,125,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(415,36,131,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(416,36,136,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(417,36,137,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(418,36,138,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(419,36,139,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(420,36,140,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(421,36,141,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(422,36,143,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(423,36,145,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(424,36,146,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(425,36,147,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(426,36,149,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(427,36,154,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(428,36,155,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(429,36,158,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(430,36,161,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(431,36,166,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(432,36,168,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(433,36,170,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(434,36,171,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(435,36,173,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(436,36,176,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(437,36,179,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(438,36,180,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(439,36,182,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(440,36,183,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(441,36,184,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(442,36,188,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(443,36,189,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(444,36,191,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(445,36,195,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(446,36,197,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(447,36,202,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(448,36,208,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(449,36,209,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(450,36,210,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(451,36,213,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(452,36,215,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(453,36,216,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(454,36,218,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(455,36,219,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(456,36,221,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(457,36,222,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(458,36,226,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(459,36,230,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(460,36,232,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(461,36,237,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(462,36,239,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(463,36,241,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(464,36,246,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(465,36,251,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(466,36,253,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(467,36,254,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(468,36,255,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(469,36,257,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(470,36,259,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(471,36,261,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(472,36,263,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(473,36,274,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(474,36,277,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(475,36,279,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(476,36,281,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(477,36,282,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(478,36,284,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(479,36,285,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(480,36,287,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(481,36,292,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(482,36,293,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(483,36,298,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(484,36,299,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(485,36,300,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(486,36,304,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(487,36,305,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(488,36,306,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(489,36,307,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(490,36,308,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(491,36,309,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(492,36,313,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(493,36,315,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(494,36,319,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(495,36,322,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(496,36,323,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(497,36,324,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(498,36,325,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(499,36,326,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(500,36,329,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(501,36,334,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(502,36,337,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(503,36,338,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(504,36,340,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(505,36,344,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(506,36,350,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(507,36,353,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(508,36,354,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(509,36,355,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(510,36,359,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(511,36,361,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(512,36,367,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(513,36,369,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(514,36,371,19,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(515,36,372,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(516,36,373,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(517,36,374,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(518,36,375,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(519,36,378,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(520,36,380,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(521,36,381,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(522,36,383,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(523,36,387,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(524,36,388,3,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(525,36,389,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(526,7,1,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(527,7,2,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(528,7,3,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(529,7,4,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(530,7,6,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(531,7,7,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(532,7,8,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(533,7,9,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(534,7,10,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(535,7,11,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(536,7,12,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(537,7,13,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(538,7,14,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(539,7,15,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(540,7,16,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(541,7,17,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(542,7,18,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(543,7,19,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(544,7,21,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(545,7,22,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(546,7,23,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(547,7,24,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(548,7,25,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(549,7,26,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(550,7,27,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(551,7,28,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(552,7,29,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(553,7,30,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(554,7,31,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(555,7,32,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(556,7,33,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(557,7,34,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(558,7,35,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(559,7,36,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(560,7,37,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(561,7,38,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(562,7,39,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(563,7,40,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(564,7,41,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(565,7,42,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(566,7,44,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(567,7,45,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(568,7,46,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(569,7,47,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(570,7,48,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(571,7,49,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(572,7,51,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(573,7,52,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(574,7,53,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(575,7,54,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(576,7,55,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(577,7,56,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(578,7,57,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(579,7,58,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(580,7,59,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(581,7,60,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(582,7,61,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(583,7,62,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(584,7,63,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(585,7,64,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(586,7,65,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(587,7,67,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(588,7,68,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(589,7,69,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(590,7,70,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(591,7,71,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(592,7,72,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(593,7,73,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(594,7,74,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(595,7,75,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(596,7,76,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(597,7,77,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(598,7,78,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(599,7,79,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(600,7,80,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(601,7,81,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(602,7,83,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(603,7,84,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(604,7,86,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(605,7,87,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(606,7,88,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(607,7,89,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(608,7,90,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(609,7,91,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(610,7,92,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(611,7,93,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(612,7,94,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(613,7,95,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(614,7,96,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(615,7,97,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(616,7,98,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(617,7,99,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(618,7,100,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(619,7,102,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(620,7,103,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(621,7,104,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(622,7,105,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(623,7,106,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(624,7,107,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(625,7,108,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(626,7,109,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(627,7,110,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(628,7,119,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(629,7,120,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(630,7,121,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(631,7,122,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(632,7,123,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(633,7,124,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(634,7,125,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(635,7,126,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(636,7,127,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(637,7,128,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(638,7,129,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(639,7,131,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(640,7,132,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(641,7,133,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(642,7,134,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(643,7,135,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(644,7,136,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(645,7,137,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(646,7,138,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(647,7,139,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(648,7,140,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(649,7,141,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(650,7,142,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(651,7,143,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(652,7,144,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(653,7,145,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(654,7,146,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(655,7,147,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(656,7,148,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(657,7,149,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(658,7,150,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(659,7,151,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(660,7,153,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(661,7,154,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(662,7,155,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(663,7,156,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(664,7,157,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(665,7,158,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(666,7,159,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(667,7,161,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(668,7,163,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(669,7,165,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(670,7,166,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(671,7,167,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(672,7,168,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(673,7,169,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(674,7,170,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(675,7,171,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(676,7,172,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(677,7,173,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(678,7,175,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(679,7,176,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(680,7,177,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(681,7,179,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(682,7,180,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(683,7,181,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(684,7,182,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(685,7,183,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(686,7,184,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(687,7,185,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(688,7,186,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(689,7,187,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(690,7,188,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(691,7,189,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(692,7,190,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(693,7,191,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(694,7,192,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(695,7,194,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(696,7,195,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(697,7,196,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(698,7,197,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(699,7,198,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(700,7,199,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(701,7,200,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(702,7,201,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(703,7,202,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(704,7,204,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(705,7,205,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(706,7,206,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(707,7,207,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(708,7,208,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(709,7,209,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(710,7,210,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(711,7,211,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(712,7,212,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(713,7,213,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(714,7,214,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(715,7,215,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(716,7,216,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(717,7,218,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(718,7,219,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(719,7,220,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(720,7,221,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(721,7,222,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(722,7,223,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(723,7,225,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(724,7,226,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(725,7,227,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(726,7,229,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(727,7,230,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(728,7,231,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(729,7,232,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(730,7,233,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(731,7,234,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(732,7,235,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(733,7,236,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(734,7,237,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(735,7,238,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(736,7,239,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(737,7,240,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(738,7,241,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(739,7,242,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(740,7,243,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(741,7,244,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(742,7,245,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(743,7,246,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(744,7,247,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(745,7,248,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(746,7,249,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(747,7,250,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(748,7,251,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(749,7,252,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(750,7,253,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(751,7,254,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(752,7,255,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(753,7,256,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(754,7,257,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(755,7,259,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(756,7,260,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(757,7,261,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(758,7,262,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(759,7,263,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(760,7,264,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(761,7,265,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(762,7,266,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(763,7,267,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(764,7,268,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(765,7,269,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(766,7,270,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(767,7,271,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(768,7,272,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(769,7,273,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(770,7,274,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(771,7,275,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(772,7,276,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(773,7,277,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(774,7,278,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(775,7,279,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(776,7,280,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(777,7,281,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(778,7,282,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(779,7,283,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(780,7,284,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(781,7,285,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(782,7,286,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(783,7,287,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(784,7,288,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(785,7,289,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(786,7,290,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(787,7,291,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(788,7,292,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(789,7,293,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(790,7,294,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(791,7,295,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(792,7,296,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(793,7,297,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(794,7,298,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(795,7,299,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(796,7,300,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(797,7,301,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(798,7,302,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(799,7,303,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(800,7,304,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(801,7,305,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(802,7,306,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(803,7,307,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(804,7,308,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(805,7,309,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(806,7,310,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(807,7,311,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(808,7,313,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(809,7,314,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(810,7,315,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(811,7,316,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(812,7,317,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(813,7,318,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(814,7,319,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(815,7,320,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(816,7,321,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(817,7,322,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(818,7,323,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(819,7,324,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(820,7,325,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(821,7,326,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(822,7,328,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(823,7,329,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(824,7,330,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(825,7,331,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(826,7,332,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(827,7,333,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(828,7,334,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(829,7,335,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(830,7,336,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(831,7,337,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(832,7,338,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(833,7,339,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(834,7,340,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(835,7,342,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(836,7,343,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(837,7,344,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(838,7,345,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(839,7,346,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(840,7,347,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(841,7,348,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(842,7,349,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(843,7,350,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(844,7,351,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(845,7,352,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(846,7,353,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(847,7,354,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(848,7,355,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(849,7,356,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(850,7,357,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(851,7,359,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(852,7,360,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(853,7,361,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(854,7,362,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(855,7,363,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(856,7,364,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(857,7,365,17,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(858,7,366,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(859,7,367,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(860,7,368,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(861,7,369,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(862,7,370,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(863,7,371,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(864,7,372,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(865,7,373,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(866,7,374,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(867,7,375,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(868,7,376,13,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(869,7,377,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(870,7,378,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(871,7,379,15,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(872,7,380,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(873,7,381,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(874,7,382,9,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(875,7,383,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(876,7,384,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(877,7,385,7,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(878,7,386,11,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(879,7,387,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(880,7,388,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(881,7,389,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,note) VALUES(882,7,391,6,0,'Escolha de magia concedida pela subclasse; consulte os limites na característica.');
CREATE FUNCTION validate_subclass_character() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN
IF NEW.subclass_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM subclasses sub WHERE sub.id=NEW.subclass_id AND sub.class_id=NEW.class_id AND NEW.level>=sub.min_level) THEN RAISE EXCEPTION 'Subclasse incompatível com classe ou nível'; END IF; RETURN NEW; END $$;
CREATE TRIGGER character_subclass_validate BEFORE INSERT OR UPDATE OF subclass_id,class_id,level ON characters FOR EACH ROW EXECUTE FUNCTION validate_subclass_character();
CREATE FUNCTION validate_subclass_choice() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN
PERFORM 1 FROM characters WHERE id=NEW.character_id FOR UPDATE;
IF NOT EXISTS(SELECT 1 FROM characters c JOIN subclass_spells ss ON ss.id=NEW.subclass_spell_id AND ss.subclass_id=c.subclass_id WHERE c.id=NEW.character_id AND ss.always_prepared=0 AND ss.min_level<=c.level AND (ss.variant='' OR ss.variant=c.subclass_variant)) THEN RAISE EXCEPTION 'Magia indisponível para a subclasse'; END IF; RETURN NEW; END $$;
CREATE TRIGGER subclass_choice_validate BEFORE INSERT ON character_subclass_prepared FOR EACH ROW EXECUTE FUNCTION validate_subclass_choice();
