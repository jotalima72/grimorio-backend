BEGIN;
CREATE TABLE class_features (
 id INTEGER PRIMARY KEY,
 class_id INTEGER NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
 source_id INTEGER NOT NULL REFERENCES sources(id) ON DELETE RESTRICT,
 level INTEGER NOT NULL CHECK(level BETWEEN 1 AND 20),
 name TEXT NOT NULL,
 description TEXT NOT NULL,
 note TEXT NOT NULL DEFAULT '',
 source_page INTEGER NOT NULL
);
CREATE INDEX idx_class_features_level ON class_features(class_id,level);
INSERT INTO sources(name,kind,reference) SELECT 'Unearthed Arcana 2024 — Artífice (material de teste)','compendium','5.5-Unearthed-Arcana-Artifice.pdf' WHERE NOT EXISTS(SELECT 1 FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL);
INSERT INTO classes(name,search_name,source_id) VALUES('Artífice','artifice',(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(1,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),1,'Conjuração','Você aprendeu a canalizar energia mágica por meio
de objetos. Veja o Livro do Jogador para as regras de
conjuração. As informações abaixo detalham como
você utiliza essas regras com magias de Artífice, que
aparecem na lista de magias de Artífice mais adiante na
descrição desta Classe.
Ferramentas Necessárias. Você produz os efeitos de
suas magias de Artífice através de ferramentas. Você
pode usar Ferramentas de Ladrão, Ferramentas de
Funileiro ou outro tipo de Ferramentas de Artesão com
o qual tenha proficiência como Foco de Conjuração.
Você deve ter um desses focos em mãos ao conjurar
uma magia de Artífice (o que significa que a magia tem
um componente “M” quando você a conjura).
Truques. Você conhece dois truques de Artífice à
sua escolha. Bolha Ácida e Prestidigitação Arcana são
recomendados.
Ao completar um Descanso Longo, você pode subs-
tituir um dos truques desta característica por outro
truque de Artífice à sua escolha.
Ao alcançar os níveis 10 e 14 de Artífice, você apren-
de mais um truque de Artífice à sua escolha, conforme
detalhado na coluna Truques da tabela Características
de Artífice.
Espaços de Magia. A tabela Características de Artífi-
ce apresenta quantos espaços de magia você tem para
conjurar suas magias de 1º círculo. Você restaura todos
os espaços gastos ao completar um Descanso Longo.
Magias Preparadas de 1º Círculo ou Superior. Você
prepara a lista de magias de 1º círculo ou superior
que estão disponíveis para você conjurar com esta
característica. Para começar, escolha duas magias de
Artífice de 1º círculo. Curar Ferimentos e Graxa são
recomendadas.
O número de magias em sua lista aumenta à medida
que você alcança níveis de Artífice, conforme detalha-
do na coluna Magias Preparadas da tabela Caracterís-
ticas de Artífice. Sempre que esse número aumentar,
escolha magias adicionais da lista de magias de Artífice
até que o número de magias em sua lista corresponda
ao número da tabela. As magias escolhidas devem ser
de um círculo para o qual você possua espaços de ma-
gia. Por exemplo, se você é um Artífice de nível 3, sua
lista de magias preparadas, escolhidas do seu livro de
magias, pode incluir seis magias de 1º ou 2º círculo, em
qualquer combinação.
Se outra característica de Artífice lhe conceder ma-
gias que você sempre tem preparadas, essas magias não
contam para o número de magias que você pode prepa-
rar com esta característica, mas essas magias, de outra
forma, contam como magias de Artífice para você.
Mudando Suas Magias Preparadas. Ao completar um
Descanso Longo, você pode mudar sua lista de magias
preparadas, substituindo qualquer uma das magias
por outras magias de Artífice para as quais você tem
espaços de magia.
Atributo de Conjuração. Inteligência é seu atributo de
conjuração para suas magias de Artífice.','Conferência com o UA original em inglês: o exemplo usa um Artífice de nível 5, com 6 magias de 1º ou 2º círculo. No nível 3 são 4 magias preparadas de 1º círculo, conforme a tabela de progressão.',3);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(2,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),1,'Funilaria Mágica','Como uma ação Usar Magia, enquanto segura suas
Ferramentas de Funileiro, você pode fabricar um item
em um espaço desocupado a até 1,5 metro de você,
escolhendo o item da lista a seguir:
Algibeira Óleo
Balde Pá
Baliza Papel
Caixa para Fogo Pé de Cabra
Cesta Pergaminho
Cobertor Pote
Corda Rede
Cordão Roldana e Polias
Esferas de Metal Saca
Estrepes Saco de Dormir
Frasco Sino
Jarro Tocha
Lanterna Vela
Veja as regras para o item no Livro do Jogador. O item
desaparece após 1 hora.
Você pode usar essa característica um número de
vezes igual ao seu modificador de Inteligência (mínimo
uma vez) e restaura todos os usos gastos ao completar
um Descanso Longo.','',5);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(3,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),2,'Replicar Item Mágico','Você aprendeu diagramas arcanos que utiliza para
fabricar itens mágicos.
Diagramas Conhecidos. Ao adquirir esta caracterís-
tica, escolha quatro diagramas para aprender a partir
da tabela Diagramas de Itens Mágicos (Artífice Nível
2 ou superior) (veja o Livro do Mestre para a descrição
dos itens). Bolsa Cabe Tudo, Pedras Mensageiras, Varinha
do Mago de Guerra +1 e Touca de Respirar na Água são
recomendados. Ao alcançar um nível de Artífice, você
pode substituir um dos diagramas conhecidos por um
novo diagrama para o qual você se qualifique.
Você aprende outro diagrama à sua escolha ao
alcançar determinados níveis de Artífice, conforme
mostrado na coluna Diagramas Conhecidos da tabela
Características de Artífice.
Fabricando um Item. Ao completar um Descanso
Longo, você pode fabricar um ou dois itens mágicos
diferentes se tiver Ferramentas de Funileiro em mãos.
Cada item é baseado em um dos diagramas que você
conhece desta característica.
Se o item fabricado requer Sintonização, você pode
se sintonizar a ele no instante em que o fabrica. Caso
decida se sintonizar ao item mais tarde, você utiliza o
processo normal de Sintonização.
Ao alcançar certos níveis de Artífice detalhados na
coluna Itens Mágicos da tabela Características de Artí-
fice, o número de itens mágicos que você pode fabricar
ao final de um Descanso Longo aumenta. Cada item
fabricado deve ser baseado em um diagrama diferente
que você conhece.
Se você tentar exceder o número máximo de itens
mágicos desta característica, o item mais antigo desa-
parece e o novo item aparece.
Duração. Um item mágico fabricado por esta carac-
terística funciona exatamente como o item mágico
normal, exceto que sua magia não é permanente. Caso
você morra, o item mágico desaparece após 1d4 dias.
Se um item que você fabricou com esta caracterís-
tica for um recipiente, como um Bolsa Cabe Tudo, e ele
desaparecer, seu conteúdo aparece de forma inofensiva
no espaço ao redor do item.
Diagramas de Itens Mágicos
(Artífice Nível 2 ou superior)
Diagrama de Item Mágico Sintonização
Arma +1 Não
Bolsa Cabe Tudo Não
Corda de Escalada Não
Escudo +1 Não
Item Mágico Comum que não seja uma Variável
Poção, um Pergaminho ou amaldiçoado
(você pode aprender esta opção múltiplas
vezes e deve selecionar um item diferente a
cada vez; cada item selecionado conta como
um diagrama distinto)
Jarro Alquímico Não
Olhos Noturnos Não
Pedras Mensageiras Não
Touca de Respirar na Água Não
Varinha do Mago de Guerra +1 Sim
Varinha dos Segredos Não
Varinha Farejadora de Magias Não
Diagramas de Itens Mágicos
(Artífice Nível 6 ou superior)
Diagrama de Itens Mágicos Sintonização
Armadura +1 Não
Armadura, Arma Incomum ou Varinha que Variável
não seja amaldiçoada (você pode aprender
esta opção múltiplas vezes e deve selecionar
um item diferente a cada vez; cada item
selecionado conta como um diagrama
distinto).
Botas Élficas Não
Capa do Povo Élfico Sim
Flauta Atormentadora Não
Lanterna Reveladora Não
Luvas da Ladinagem Não
Manto da Arraia Não
Olhos de Enfeitiçar Sim
Diagramas de Itens Mágicos
(Artífice Nível 10 ou superior)
Diagrama de Item Mágico Sintonização
Anel ou Item Maravilhoso Incomum que Variável
não seja amaldiçoado (você pode
aprender esta opção múltiplas vezes e
deve selecionar um item diferente a
cada vez; cada item selecionado conta
como um diagrama distinto).
Diagramas de Itens Mágicos
(Artífice Nível 14 ou superior)
Diagrama de Item Mágico Sintonização
Anel, Armadura, Arma, Varinha ou Item Variável
Maravilhoso Raro que não seja amaldiçoado
(você pode aprender esta opção múltiplas
vezes e deve selecionar um item diferente a
cada vez; cada item selecionado conta como
um diagrama distinto)','',5);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(4,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),3,'Ferramenta Certa para o Trabalho','A lista de itens que você pode fabricar com o Funilaria
Mágica agora inclui as Ferramentas do Artesão, descri-
tas no Livro do Jogador.','',6);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(5,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),3,'Subclasse de Artífice','Você adquire uma subclasse de Artífice à sua esco-
lha. As subclasses Alquimista, Armeiro, Artilheiro e
Ferreiro de Batalha são detalhadas após a descrição
desta classe. Uma subclasse é uma especialização que
concede a você características em determinados níveis
de Artífice. Durante toda sua jornada, você adquire
cada uma das características de sua subclasse de seu
nível de Artífice ou menor.','',6);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(6,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),4,'Aumento no Valor de Atributo','Você adquire o talento Aumento no Valor de Atributo
ou outro talento à sua escolha para o qual atenda os
pré-requisitos. Você adquire essa característica nova-
mente nos níveis 8, 12 e 16 de Artífice.','',6);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(7,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),6,'Manipulação de Item Mágico','Sua característica Replicar Item Mágico melhora da
seguinte forma:
Extrair Item Mágico. Como uma Ação Bônus, você
pode tocar um item mágico a até 1,5 metro de você que
tenha sido fabricado com Replicar Item Mágico e fazer
com que o item desapareça, convertendo sua energia
mágica em um espaço de magia. O espaço é de 1º círcu-
lo se o item for Comum ou de 2º círculo se o item for
Incomum ou Raro. Você pode usar esta característica
novamente ao completar um Descanso Longo. Qual-
quer espaço de magia criado com esta característica
desaparece ao final de um Descanso Longo.
Replicação Expandida. Ao aprender um diagrama
para sua característica Replicar Item Mágico, você ago-
ra também pode escolher a partir da tabela Diagramas
de Itens Mágicos (Artífice Nível 6 ou superior).','',6);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(8,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),7,'Lampejo de Genialidade','Quando você ou uma criatura à sua vista a até 9 me-
tros de você falhar em um teste de atributo ou salva-
guarda, você pode executar uma Reação para adicionar
um bônus à jogada, fazendo potencialmente com que
ela seja bem-sucedida. O bônus é igual ao seu modifica-
dor de Inteligência.
Você pode usar esta reação um número de vezes
igual ao seu modificador de Inteligência (mínimo uma
vez) e restaura todos os usos gastos ao completar um
Descanso Longo.','',6);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(9,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),10,'Adepto de Item Mágico','Você alcançou uma compreensão profunda de como
usar e fabricar itens mágicos, concedendo os seguintes
benefícios:
Replicação Expandida. Ao aprender um diagrama
para sua característica Replicar Item Mágico, você ago-
ra também pode escolher a partir da tabela Diagramas
de Itens Mágicos (Artífice Nível 10 ou superior).
Sintonização Adicional. Você pode se sintonizar
com até quatro itens mágicos ao mesmo tempo, em vez
de três.','',6);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(10,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),11,'Item Armazenador de Magia','Ao completar um Descanso Longo, você pode tocar
em uma arma Simples ou Marcial ou um item que você
possa usar como Foco de Conjuração, e armazenar
uma magia nele, escolhendo uma magia de Artífice
de 1º, 2º ou 3º círculo que você tenha com tempo de
conjuração de uma Ação (você não precisa ter a magia
preparada).
Enquanto estiver segurando o objeto, uma criatura
pode usar uma ação para produzir o efeito da magia
armazenada nele, utilizando o seu modificador de
atributo de conjuração. Se a magia exigir Concentra-
ção, a criatura deve se concentrar. A magia permanece
no objeto até ser usada um número de vezes igual ao
dobro do seu modificador de Inteligência (mínimo de
duas vezes) ou até que você use esta característica
novamente para armazenar uma magia em um objeto.','',6);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(11,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),14,'Erudito do Item Mágico','Sua habilidade com itens mágicos se aprofunda, conce-
dendo os seguintes benefícios:
Replicação Expandida. Ao aprender um diagrama
para sua característica Replicar Item Mágico, você
agora também pode escolher a partir da tabela Diagra-
mas de Itens Mágicos (Artífice Nível 14 ou superior).
Você não pode ter mais de três itens Raros criados por
Replicar Item Mágico ao mesmo tempo.
Sintonização Adicional. Você pode se sintonizar
com até cinco itens mágicos ao mesmo tempo, em vez
de três.','',6);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(12,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),18,'Mestre do Item Mágico','Você pode se sintonizar com até seis itens mágicos ao
mesmo tempo, em vez de três.','',7);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(13,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),19,'Dádiva Épica','Você adquire o talento Dádiva Épica ou outro talento
à sua escolha para o qual se qualifica. O talento Dádiva
da Resistência à Energia é recomendado.','',7);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(14,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),20,'Alma de Artífice','Você desenvolveu uma conexão mística com seus itens
mágicos, da qual pode extrair auxílio. Você adquire os
seguintes benefícios:
Burlar a Morte. Ao ser reduzido a 0 Pontos de Vida,
mas não morto instantaneamente, pode desintegrar um
item mágico Incomum ou Raro criado por sua caracte-
rística Replicar Item Mágico, mudando seus Pontos de
Vida para 20 em vez de 0.
Orientação Mágica. Enquanto tiver Sintonização a
pelo menos um item mágico, você pode adicionar 1d6
a qualquer teste de atributo que realizar. Você decide
adicionar o dado após jogar o d20, e pode usar este
benefício apenas uma vez por turno.','',7);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(15,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),2,'Referência: Itens Mágicos do UA','Itens Mágicos
Os itens mágicos são apresentados em ordem
alfabética.
Amolador Mental
Anel, Incomum (Requer Sintonização)
Este item possui 4 cargas. Ao falhar em uma salvaguar-
da de Constituição para manter a Concentração, você
pode executar uma Reação e gastar 1 carga do item
para ter um sucesso. O item recupera 1d4 cargas gastas
diariamente ao amanhecer.
Anel de Reabastecimento de Magia
Anel, Incomum (Requer Sintonização por um Conjurador)
Enquanto estiver usando este anel, você pode restaurar
um espaço de magia gasto como uma Ação Bônus. O
espaço restaurado pode ser de 3º círculo ou inferior.
Uma vez usado, o anel não pode ser usado novamente
até o próximo amanhecer.
Arma de Retorno
Arma (Qualquer Simples ou Marcial com Propriedade de
Arremesso, Incomum)
Esta arma mágica concede um bônus de +1 às jogadas
de ataque e dano realizadas com ela, e retorna à sua
mão imediatamente após ser usada para realizar uma
jogada de ataque à distância.
Arma Radiante
Arma (Qualquer Simples ou Marcial), Raro (Requer Sintoni-
zação por um Conjurador)
Esta arma mágica concede um bônus de +1 às joga-
das de ataque e dano realizadas com ela. Enquanto a
empunha, você pode usar uma Ação Bônus para fazer
com que ela emita Luz Plena em um raio de 9 metros e
Meia-luz por mais 9 metros. Você pode extinguir a luz
como uma Ação Bônus.
A arma possui 4 cargas. Você pode executar uma
Reação imediatamente após ser atingido por uma
jogada de ataque para gastar 1 carga da arma e forçar
o atacante a realizar uma salvaguarda de Constituição
CD 15. Se falhar, o atacante tem a condição Cego até
o final do próximo turno dele. A arma recupera 1d4
cargas gastas diariamente ao amanhecer.
Botas do Caminho Sinuoso
Item Maravilhoso, Incomum (Requer Sintonização)
Enquanto estiver usando essas botas, você pode execu-
tar uma Ação Bônus para se teleportar até 4,5 metros
para um espaço desocupado à sua vista Você deve ter
ocupado esse espaço em algum momento durante o
turno atual.
Elmo da Consciência
Item Maravilhoso, Incomum (Requer Sintonização)
Enquanto estiver vestindo este elmo, você tem Vanta-
gem nas jogadas de Iniciativa.
Escudo de Repulsão
Armadura (Escudo), Incomum
Você recebe um bônus de +1 na Classe de Armadura
enquanto estiver empunhando este escudo.
O escudo possui 4 cargas. Enquanto o empunha,
você pode executar uma Reação imediatamente após
ser atingido por uma jogada de ataque corpo a corpo
para gastar 1 carga do escudo e empurrar o atacante
até 4,5 metros para longe de você. O escudo recupera
1d4 cargas gastas diariamente ao amanhecer.
Tiro Repetitivo
Arma (Qualquer Simples ou Marcial com a Propriedade de
Munição), Incomum (Requer Sintonização)
Esta arma mágica concede um bônus de +1 às jogadas
de ataque e dano realizadas com ela realizados com
ataques à distância, e ignora a propriedade de Recarga,
se tiver.
Se a arma não tiver munição, ela cria automatica-
mente uma peça de munição mágica quando o porta-
dor realiza um ataque à distância com ela. A munição
criada pela arma desaparece imediatamente após
atingir ou errar um alvo.','',17);
INSERT INTO class_features(id,class_id,source_id,level,name,description,note,source_page) VALUES(16,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),1,'Referência: Progressão de Conjuração','Conforme a tabela Características do Artífice. Os espaços são apresentados em ordem, do 1º ao 5º círculo.

Nível 1: 2 truques, 2 magias preparadas; espaços: 2
Nível 2: 2 truques, 3 magias preparadas; espaços: 2
Nível 3: 2 truques, 4 magias preparadas; espaços: 3
Nível 4: 2 truques, 5 magias preparadas; espaços: 3
Nível 5: 2 truques, 6 magias preparadas; espaços: 4 / 2
Nível 6: 2 truques, 6 magias preparadas; espaços: 4 / 2
Nível 7: 2 truques, 7 magias preparadas; espaços: 4 / 3
Nível 8: 2 truques, 7 magias preparadas; espaços: 4 / 3
Nível 9: 2 truques, 9 magias preparadas; espaços: 4 / 3 / 2
Nível 10: 3 truques, 9 magias preparadas; espaços: 4 / 3 / 2
Nível 11: 3 truques, 10 magias preparadas; espaços: 4 / 3 / 3
Nível 12: 3 truques, 10 magias preparadas; espaços: 4 / 3 / 3
Nível 13: 3 truques, 11 magias preparadas; espaços: 4 / 3 / 3 / 1
Nível 14: 4 truques, 11 magias preparadas; espaços: 4 / 3 / 3 / 1
Nível 15: 4 truques, 12 magias preparadas; espaços: 4 / 3 / 3 / 2
Nível 16: 4 truques, 12 magias preparadas; espaços: 4 / 3 / 3 / 2
Nível 17: 4 truques, 14 magias preparadas; espaços: 4 / 3 / 3 / 3 / 1
Nível 18: 4 truques, 14 magias preparadas; espaços: 4 / 3 / 3 / 3 / 1
Nível 19: 4 truques, 15 magias preparadas; espaços: 4 / 3 / 3 / 3 / 2
Nível 20: 4 truques, 15 magias preparadas; espaços: 4 / 3 / 3 / 3 / 2','',4);
INSERT INTO spells(name,search_name,level,school_id,source_id,components_text,casting_time_text,range_text,duration_text,description_text,source_page,can_upcast) VALUES('Servo Homúnculo','servo homunculo',2,(SELECT id FROM schools WHERE name='Invocação'),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'V, S, M (uma joia ou cristal no valor de 100 ou
mais PO, que a magia consome)','1 hora ou Ritual','3 metros','Instantânea','Você invoca um homúnculo especial em um espaço
desocupado no alcance da magia. Essa criatura usa o
bloco de estatísticas do Servo Homúnculo. Se você
já tiver um homúnculo criado por esta magia, o novo
substitui o anterior.
Você determina a aparência do homúnculo, como
um pássaro de aparência mecânica, frascos alados ou
caldeirões animados em miniatura.
Combate. O Homúnculo é um aliado seu e de seus
aliados. Em combate, ele compartilha sua contagem
de Iniciativa, mas o turno dele é imediatamente após o
seu. Ele obedece aos seus comandos verbais (nenhuma
ação é necessária). Se você não emitir nenhum, ele
executa a ação Esquivar e usa o movimento dele para
evitar o perigo.
Usando um Espaço de Magia de Círculo Superior. Use
o círculo do espaço de magia para o círculo da magia
no bloco de estatísticas.

Servo Homúnculo
Constructo Minúsculo, Neutro
CA 13
PV 5 + 5 por círculo de magia (o homúnculo tem um número
de Dados de Vida [d4s] igual ao círculo da magia)
Deslocamento 6 m, Voo 9 m
For 4 –3 –3 Des 15 +2 +2 Con 12 +1 +1
Int 10 +0 +0 Sab 10 +0 +0 Car 7 –2 –2
Imunidades Venenoso; Envenenado, Exaustão
Sentidos Visão no Escuro 18 m, Percepção Passiva 10
Idiomas Telepatia 1,5 km (funciona apenas com você)
ND Nenhum (XP 0; BP é igual ao seu Bônus de Proficiência)
Traços
Evasão. Se o homúnculo é submetido a um efeito que lhe
permita realizar uma salvaguarda de Destreza para sofrer
apenas metade do dano, o homúnculo não sofre dano se
for bem-sucedido na salvaguarda e sofre apenas metade do
dano se falhar. Ele não pode usar essa característica se tiver a
condição Incapacitado.
Vínculo Mágico. Adicione o nível de magia a qualquer teste de
atributo ou salvaguarda que o homúnculo fizer.
Ações
Força de Golpe. Jogada de Ataque à Distância: Bônus é igual ao
seu modificador de ataque mágico, alcance 1,5 m ou alcance
9 m. Dano: 1d6 mais o círculo da magia pontos de dano
Energético.
Reações
Canalizar Magia. Gatilho: Você conjura uma magia que tem
um alcance de toque enquanto o homúnculo está a 36 metros
de você. Resposta: O homúnculo libera a magia através de seu
toque.',16,1);
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),2,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),40,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),55,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),131,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),173,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),219,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),221,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),227,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),232,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),262,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),293,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),307,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),308,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),315,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),325,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),328,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),372,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),378,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),3,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),99,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),119,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),124,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),163,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),176,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),179,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),279,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),303,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),304,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),334,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),338,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),339,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),388,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),6,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),13,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),18,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),25,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),31,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),37,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),53,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),84,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),138,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),150,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),188,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),210,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),301,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),333,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM spells WHERE name='Servo Homúnculo' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),354,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),361,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),375,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),380,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),381,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),383,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),387,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),16,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),46,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),52,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),92,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),125,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),171,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),284,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),298,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),329,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),336,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),389,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),15,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),48,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),146,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),154,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),195,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),239,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),243,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),257,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),281,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),340,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),11,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),58,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),90,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),225,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),248,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO class_spells(class_id,spell_id,source_id) VALUES((SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),332,(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1));
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(49,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Alquimista','Fabrique Elixires e Poções Mágicas
Um Alquimista é um especialista em combinar reagen-
tes para produzir efeitos mágicos. Alquimistas utilizam
suas criações tanto para conceder vida quanto para
drená-la.',8,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(242,49,3,'Elixir Experimental','Ao completar um Descanso Longo enquanto estiver
segurando os Suprimentos de Alquimista, você pode
usar essa ferramenta para produzir magicamente dois
elixires. Para cada elixir, jogue na tabela Elixir Experi-
mental para determinar o efeito, que é ativado quando
alguém bebe o elixir. O elixir aparece em um frasco,
que desaparece quando o elixir é bebido ou derramado.
Se algum elixir não for usado até o final de um Descan-
so Longo, o elixir e seu frasco desaparecem.
Beber um Elixir. Como uma Ação Bônus, uma criatu-
ra pode beber o elixir ou administrá-lo a outra criatura
a até 1,5 metro dela.
Criando Elixires Adicionais. Como uma ação Usar
Magia, enquanto estiver segurando Suprimentos de
Alquimista, você pode gastar um espaço de magia para
fabricar outro elixir. Ao fazer isso, você escolhe o efeito
na tabela Elixir Experimental em vez de jogar o dado.
Ao alcançar determinados níveis de Artífice, você pode
fabricar um elixir adicional ao final de cada Descanso
Longo: um total de três elixires no nível 5, quatro no
nível 9 e cinco no nível 15.
Elixir Experimental
D6 Efeito
1 Cura. Quem beber recupera uma quantidade de
Pontos de Vida igual a 2d8 mais seu modificador de
Inteligência.
2 Rapidez. O Deslocamento de quem beber aumenta
em 3 metros por 1 hora.
3 Resiliência. Quem beber recebe um bônus de +1 na
CA por 10 minutos.
4 Ousadia. Quem beber pode jogar um 1d4 e adicionar
o resultado a cada jogada de ataque e salvaguarda
que realizar pelo próximo minuto.
5 Voo. Quem beber recebe um Deslocamento de Voo de
3 metros por 10 minutos.
6 Você determina o efeito do elixir escolhendo uma das
outras linhas desta tabela.',8);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(243,49,3,'Magias de Alquimista','Ao atingir um nível de Artífice detalhado na tabela Ma-
gias de Alquimista, você tem as magias listadas sempre
preparadas.
Magias de Alquimista
Nível de ArtíficeMagias
3 Palavra Curativa, Raio Nauseante
5 Esfera Flamejante, Flecha Ácida de Melf
9 Forma Gasosa, Palavra Curativa em Massa
13 Esfera Vitriólica, Proteção Contra a Morte
17 Névoa Mortal, Reviver os Mortos',9);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(244,49,3,'Proficiência com Ferramentas','Você adquire proficiência com Suprimentos de Alqui-
mista. Se você já tem essa proficiência, você adquire
proficiência com outro tipo de Ferramentas de Artesão
à sua escolha.
Além disso, quando você preparar uma poção
utilizando as regras de fabricação no Livro do Mestre,
o tempo necessário para fabricá-la é reduzido pela
metade.',9);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(245,49,5,'Sábio Alquímico','Ao conjurar uma magia usando os Suprimentos de
Alquimista como Foco de Conjuração, você recebe
um bônus em uma jogada da magia. Essa jogada deve
restaurar Pontos de Vida ou ser uma jogada de dano
que cause dano Ácido, Ígneo, Necrótico ou Venenoso.
O bônus é igual ao seu modificador de Inteligência
(bônus mínimo de +1).',9);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(246,49,9,'Reagentes Restauradores','Você pode incorporar reagentes restaurativos em
algumas de suas criações, concedendo os seguintes
benefícios:
Fortalecer. Sempre que uma criatura beber um elixir
fabricado com a característica Elixir Experimental,
ela recebe Pontos de Vida Temporários iguais ao
seu modificador de Inteligência mais seu nível de
Artífice.
Restaurar. Você pode conjurar Restauração Menor sem
gastar um espaço de magia e sem precisar preparar a
magia, desde que use os Suprimentos de Alquimista
como Foco de Conjuração. Você pode fazer isso um
número de vezes igual ao seu modificador de Inte-
ligência (mínimo de uma vez) e recupera todos os
usos gastos ao completar um Descanso Longo.',9);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(247,49,15,'Maestria Química','Você adquire os seguintes benefícios:
Caldeirão Conjurado. Você pode conjurar Caldeirão
Borbulhante de Tasha sem gastar um espaço de magia,
sem precisar preparar a magia e sem usar componentes
materiais, desde que utilize os Suprimentos de Alqui-
mista como Foco de Conjuração. Você pode usar esta
característica novamente após completar um Descanso
Longo.
Erupção Alquímica. Ao conjurar uma magia de
Artífice que cause dano Ácido, Ígneo, Necrótico ou
Venenoso a um alvo, você pode também causar 2d8
pontos de dano Energético a esse alvo. Você pode
usar este benefício apenas uma vez em cada um dos
seus turnos.
Resistência Química. Você adquire Resistência a dano
Ácido e a dano Venenoso.',10);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(883,49,264,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(884,49,313,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(885,49,145,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(886,49,161,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(887,49,168,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(888,49,265,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(889,49,333,9,1,'','Reagentes Restauradores: sem preparar ou gastar espaço, usando Suprimentos de Alquimista; usos limitados pelo modificador de Inteligência.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(890,49,147,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(891,49,297,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(892,49,44,15,1,'','Maestria Química: sem preparar, gastar espaço ou componentes materiais, usando Suprimentos de Alquimista. Uma vez por Descanso Longo.');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(893,49,252,17,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(894,49,335,17,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(50,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Armeiro','Fabrique Armaduras Mágicas para Aprimorar Suas
Habilidades
Um Artífice que se especializa como Armeiro modifica
armaduras para funcionarem quase como uma segun-
da pele. A armadura é aprimorada para refinar a magia
do Artífice, liberar ataques potentes e gerar uma defesa
formidável.',10,'[{"id": "infiltrador", "name": "Infiltrador"}, {"id": "protetor", "name": "Protetor"}, {"id": "reforcado", "name": "Reforçado"}]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(248,50,3,'Armadura Arcana','Como uma ação Usar Magia, enquanto estiver com
Ferramentas de Ferreiro em mãos, você pode transfor-
mar uma armadura que esteja vestindo em uma Arma-
dura Arcana. A armadura continua sendo Armadura
Arcana até que você vista outra armadura ou morra.
Você adquire os seguintes benefícios enquanto esti-
ver usando sua Armadura Arcana:
Sem Necessitar Força. Se a armadura normalmente
tiver um requisito de Força, a Armadura Arcana não
possui esse requisito para você.
Vestir e Remover Rapidamente. Você pode vestir ou
remover a armadura como uma ação Usar Objeto.
Segunda Pele. A armadura se prende a você e não
pode ser removida contra sua vontade. Ela também
se expande para cobrir todo o seu corpo, embora
você possa retrair ou ativar o capacete como uma
Ação Bônus. A armadura substitui membros perdi-
dos, funcionando de forma idêntica ao membro que
substitui.
Foco de Conjuração. Você pode usar a Armadura
Arcana como Foco de Conjuração para suas magias
de Artífice.',10);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(249,50,3,'Ferramentas do Ofício','Você adquire treinamento com armadura Pesada. Você
também adquire proficiência com Ferramentas de
Ferreiro. Se você já tem essa proficiência, você adquire
proficiência com outro tipo de Ferramentas de Artesão
à sua escolha.
Além disso, quando você fabricar armaduras mágicas
ou não mágicas, o tempo necessário para fabricá-las é
reduzido pela metade.',10);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(250,50,3,'Magias de Armeiro','Ao atingir um nível de Artífice detalhado na tabela
Magias de Armeiro, você tem as magias listadas sempre
preparadas.
Magias de Armeiro
Nível de Artífice Magias
3 Mísseis Mágicos, Onda Trovejante
5 Despedaçar, Reflexos
9 Padrão Hipnótico, Relâmpago
13 Escudo Ardente, Invisibilidade Maior
17 Criar Passagem, Muralha de Energia',10);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(251,50,3,'Modelo de Armadura','Você pode personalizar sua Armadura Arcana. Ao
fazer isso, escolha um dos seguintes modelos de ar-
madura: Infiltrador, Protetor ou Reforçado. O modelo
escolhido concede benefícios especiais enquanto você
está usando a armadura.
Cada modelo inclui uma arma especial. Quando você
ataca com essa arma, pode adicionar seu modificador
de Inteligência, em vez dos modificadores de Força ou
Destreza, às jogadas de ataque e de dano.
Você pode mudar o modelo da armadura ao com-
pletar um Descanso Curto ou Longo, desde que tenha
Ferramentas de Ferreiro em mãos.
Infiltrador. Você personaliza sua armadura para mis-
sões sutis. Ela possui as seguintes características:
Campo de Amortecimento. Você tem Vantagem em
testes de Destreza (Furtividade). Se a armadura
normalmente impõe Desvantagem nesses testes,
a Vantagem e a Desvantagem se anulam, como de
costume.
Descarga Elétrica. Uma vez em cada um dos seus
turnos, ao atingir uma criatura com seu Lançador de
Relâmpago, você causa 1d6 pontos de dano Elétrico
adicional ao alvo.
Lançador de Relâmpago. Um nó semelhante a uma
gema aparece em uma das manoplas ou no peito da
armadura (à sua escolha). Ele possui as seguintes
características:
Categoria de Arma: Simples à Distância
Dano ao Atingir: 1d6 pontos de dano Elétrico mais o seu
modificador de atributo usado na jogada de ataque
Propriedades: Arremesso (Alcance 27/90 metros)
Passos Poderosos. Seu Deslocamento aumenta em 1,5
metro.
Protetor. Você projeta sua armadura para estar na
linha de frente do conflito. Ela possui as seguintes
características:
Campo Defensivo. Ao estar Sangrando, você pode
usar uma Ação Bônus para receber Pontos de Vida Tem-
porários iguais ao seu nível de Artífice. Você perde esses
Pontos de Vida Temporários se remover a armadura.
Manoplas do Trovão. Cada uma das manoplas da
armadura possui as seguintes características:
Categoria de Arma: Simples Corpo a Corpo
Dano ao Atingir: 1d8 pontos de dano Psíquico mais o
modificador de atributo usado na jogada de ataque
Pulso Distrativo. Uma criatura atingida pela manopla
recebe Desvantagem em jogadas de ataque contra
alvos que não sejam você até o início do seu próximo
turno.
Reforçado. Você projeta sua armadura para se tornar
um colosso imponente em batalha. Ela possui as se-
guintes características:
Bola Demolidora. Ao atingir uma criatura que é pelo
menos uma categoria de tamanho menor que você
com o mangual, você pode empurrar a criatura até
3 metros diretamente para longe de você ou puxá-la
até 3 metros em sua direção.
Estatura Gigante. Como uma Ação Bônus, você trans-
forma e aumenta sua armadura por 1 minuto. Pela
duração, seu alcance aumenta em 1,5 metro e, se você
é menor que Grande, torna-se Grande, com tudo que
está vestindo. Se não houver espaço suficiente para
aumentar de tamanho, seu tamanho não muda. Você
pode usar essa Ação Bônus um número de vezes
igual ao seu modificador de Inteligência (mínimo
de uma vez). Você recupera todos os usos gastos ao
final de um Descanso Longo.
Mangual da Armadura. Uma bola de ferro em uma
corrente surge em uma das suas manoplas e possui
as seguintes características:
Categoria de Arma: Simples Corpo a Corpo
Dano ao Atingir: 1d10 pontos de dano Contundente mais o
modificador de atributo usado na jogada de ataque
Propriedades: Extensão',10);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(252,50,5,'Ataque Extra','Você pode atacar duas vezes, em vez de uma, sempre
que executar a ação Atacar no seu turno.',12);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(253,50,9,'Replicação de Armadura','Você aprende um diagrama adicional para sua caracte-
rística Replicar Item Mágico, que deve ser de categoria
Armadura. Se você precisar substituir esse diagrama,
deve fazê-lo por outro diagrama de Armadura.
Além disso, você pode fabricar um item adicional
com essa característica, e o item também deve perten-
cer à categoria Armadura.',12);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(254,50,15,'Armadura Aperfeiçoada','Sua Armadura Arcana recebe benefícios adicionais
baseados em seu modelo, conforme detalhado abaixo.
Infiltrador. O dado de dano do Lançador de Relâm-
pago aumenta para 2d6 pontos de dano Elétrico. Além
disso, qualquer criatura que receber dano Elétrico do
Lançador fica reluzindo com luz mágica até o início
do seu próximo turno. A criatura reluzente emite
Meia-luz em um raio de 1,5 metro e sofre Desvantagem
em jogadas de ataque contra você, pois a luz a sacode
eletricamente ao tentar atacar.
Protetor. O dado de dano das suas Manoplas do Tro-
vão aumenta para 1d10 pontos de dano Trovejante.
Além disso, quando uma criatura Enorme ou menor
que à sua vista terminar o turno a até 9 metros de
você, você pode executar uma Reação para forçar
magicamente a criatura a realizar uma salvaguarda
de Força contra a CD para evitar sua magia. Se falhar,
você puxa a criatura até 7,5 metros diretamente para
um espaço desocupado. Se você puxar o alvo para um
espaço a até 1,5 metro de você, pode realizar um ataque
com arma corpo a corpo contra ele como parte dessa
Reação.
Você pode usar essa Reação um número de vezes
igual ao seu modificador de Inteligência (mínimo de
uma vez), e você restaura todos os usos gastos ao com-
pletar um Descanso Longo.
Reforçado. O dado de dano do Mangual da Armadura
aumenta para 2d6 pontos de dano Contundente.
Além disso, quando você usa Estatura Gigante, seu
alcance aumenta em 3 metros, seu tamanho pode au-
mentar para Grande ou Enorme (à sua escolha), e você
adquire um Deslocamento de Voo igual ao seu Desloca-
mento normal.',12);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(895,50,237,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(896,50,259,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(897,50,108,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(898,50,319,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(899,50,263,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(900,50,322,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(901,50,141,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(902,50,189,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(903,50,95,17,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(904,50,244,17,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(51,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Artilheiro','Manipule Poder Destrutivo à Distância
Um Artilheiro se especializa em usar magia para lançar
energia, projéteis e explosões no campo de batalha.',12,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(255,51,3,'Canhão Místico','Usando Ferramentas de Entalhador ou Ferramentas
de Ferreiro, você pode usar uma ação Usar Magia para
fabricar um Canhão Místico Minúsculo ou Pequenos
em um espaço desocupado em uma superfície horizon-
tal a até 1,5 metro de você. As estatísticas de jogo do
canhão aparecem abaixo. Você determina sua aparên-
cia, que pode incluir pernas ou rodas, à sua escolha. Ele
desaparece se for reduzido a 0 Pontos de Vida ou após
1 hora. Você pode dispensá-lo mais cedo usando uma
ação Usar Magia.
Após fabricar um canhão, você não pode fazer isso
novamente até completar um Descanso Longo ou gas-
tar um espaço de magia para fabricar outro. Você pode
ter apenas um canhão ativo por vez e não pode fabricar
outro enquanto o atual estiver presente.
Canhão Místico
Objeto Pequeno ou Minúsculo
Classe de Armadura: 18 Pontos de Vida: 5 × seu nível de
Artífice (conjurar Reparar no canhão restaura 2d6 Pontos
de Vida)
Imunidades: Psíquico, Venenoso
Ativar Canhão (Requer que você esteja a até 18 metros do
canhão). Como uma Ação Bônus, você ordena ao canhão
que use uma das opções Balista de Força, Lança-Chamas
ou Protetor abaixo. Você pode direcionar o canhão para
se mover até 4,5 metros antes ou depois de usar a opção
escolhida:
Lança-chamas. O canhão exala fogo em um Cone de 4,5
metros. Cada criatura na área realiza uma salvaguarda de
Destreza contra a CD para evitar sua magia. Se falhar, a
criatura sofre 2d8 ponto de dano Ígneo, ou metade desse
dano em um sucesso. Objetos inflamáveis na área que
não estejam sendo usados ou carregados entram em
combustão.
Balista de Força. Realize um ataque mágico à distância a
originando no canhão contra uma criatura ou objeto a
até 36 metros dele. Em caso de acerto, o alvo sofre 2d8
pontos de dano Energético e, se for uma criatura, é em-
purrado até 1,5 metro para longe do canhão.
Protetor. O canhão emite uma rajada de energia positiva
que concede a si mesmo e a cada criatura à sua escolha
a até 3 metros dele um número de Pontos de Vida Tem-
porários igual a 1d8 mais seu modificador de Inteligência
(mínimo de 1).',12);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(256,51,3,'Magias de Artilheiro','Ao atingir um nível de Artífice detalhado na tabela
Magias de Artilheiro, você tem as magias listadas
sempre preparadas.
Magias de Artilheiro
Nível de Artífice Magias
3 Escudo Arcano, Onda Trovejante
5 Despedaçar, Raio Ardente
9 Bola de Fogo, Muralha de Vento
13 Muralha de Fogo, Tempestade Glacial
17 Cone de Frio, Muralha de Energia',13);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(257,51,3,'Proficiência com Ferramentas','Você adquire proficiência com Ferra-
mentas de Entalhador. Se você já tem
essa proficiência, você adquire profici-
ência com outro tipo de Ferramentas de
Artesão à sua escolha.
Além disso, quando você fabricar uma Va-
rinha mágica, o tempo necessário para fabricá-
-las é reduzido pela metade.',13);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(258,51,5,'Arma de Fogo Arcana','Ao completar um Descanso Longo, você pode usar
Ferramentas de Entalhador para entalhar sigilos
especiais em um Cetro, Cajado ou Varinha, transfor-
mando-a em sua Arma de Fogo Arcana. Os sigilos
desaparecem do objeto se você posteriormente os
entalhar em outro item. Caso contrário, os sigilos
duram indefinidamente.
Você pode usar sua Arma de Fogo Arcana como
Foco de Conjuração para suas magias de Artífice. Ao
conjurar uma magia de Artífice através dessa arma,
jogue 1d8 e adicione o número jogado a uma das
jogadas de dano da magia.',13);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(259,51,9,'Canhão Explosivo','Cada Canhão Místico que você cria agora é mais
destrutivo. Você adquire os seguintes benefícios:
Detonar. Quando seu canhão é reduzido a 0
Pontos de Vida, você pode executar uma Reação
para comandar o canhão a detonar se estiver a até 18
metros dele. Fazer isso destrói o canhão e força cada
criatura a até 6 metros dele a realizar uma salva-
guarda de Destreza contra a CD para evitar sua magia,
sofrendo 3d10 pontos de dano Energético em caso de
falha ou metade desse dano em caso de sucesso.
Poder de Fogo. As jogadas de dano do canhão au-
mentam em 1d8.',13);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(260,51,15,'Posição Fortificada','Você se torna um mestre em formar posições bem-de-
fendidas usando seu Canhão Místico. Você adquire os
seguintes benefícios:
Poder de Fogo Duplo. Agora você pode ter dois
canhões ao mesmo tempo. Você pode fabricar os dois
com a mesma ação Usar Magia (mas não com o mesmo
espaço de magia) e pode ativar ambos com a mesma
Ação Bônus, ordenando que eles usem a mesma opção
de ativação ou opções diferentes. Você não pode fabri-
car um terceiro canhão enquanto já possui dois.
Projeção de Campo Cintilante. Você e seus aliados
recebem Meia Cobertura enquanto estiverem a até 3
metros do seu Canhão Místico.',14);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(905,51,140,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(906,51,259,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(907,51,108,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(908,51,305,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(909,51,38,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(910,51,249,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(911,51,246,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(912,51,367,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(913,51,69,17,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(914,51,244,17,1,'','');
INSERT INTO subclasses(id,class_id,source_id,name,description,source_page,variants_json) VALUES(52,(SELECT id FROM classes WHERE name='Artífice' AND source_id=(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1)),(SELECT id FROM sources WHERE reference='5.5-Unearthed-Arcana-Artifice.pdf' AND owner_user_id IS NULL ORDER BY id LIMIT 1),'Ferreiro de Batalha','Comandar um Constructos Protetores
Um Ferreiro de Batalha combina as funções de pro-
tetor e médico, sendo um especialista em defender os
outros e reparar tanto equipamentos quanto aliados.
Para auxiliar em seu trabalho, os Ferreiros de Batalha
são acompanhados por um Defensor de Aço, um com-
panheiro protetivo criado por eles mesmos.',14,'[]');
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(261,52,3,'Defensor de Aço','Suas habilidades com funilaria deram origem a um
companheiro para você, um Defensor de Aço (veja o
bloco de estatísticas). Você determina a aparência do
defensor e se ele possui duas ou quatro patas; suas
escolhas não afetam as estatísticas do defensor no jogo.
O Defensor de Aço é Amigável a você e aos seus
aliados e obedece às suas ordens. Ele desaparece se
você morrer.
O Defensor em Combate. Em combate, o defensor
age durante o seu turno. Ele pode se mover e executar
a própria Reação por conta própria, mas a única ação
que executa é a ação Esquivar, a menos que você use
uma Ação Bônus para ordenar que ele realize outra
ação. Se você tem a condição Incapacitado, o defen-
sor age por conta própria e não fica restrito à ação
Esquivar.
Restaurar ou Substituir o Defensor. Se a fera morreu
na última hora, você pode executar uma ação Usar
Magia para tocá-la e gastar um espaço de magia. A fera
retorna à vida após 1 minuto com todos os Pontos de
Vida restaurados.
Ao completar um Descanso Longo, você pode fabri-
car um novo Defensor de Aço se tiver Ferramentas de
Ferreiro em mãos. Se você já tem um defensor dessa
característica, o primeiro desaparece.

Defensora de Aço
Constructo Médio
CA 15
PV 5 + cinco vezes o seu nível de Artífice (o defensor
tem um número de Dados de Vida [d8s] igual ao seu
nível de Artífice)
Deslocamento 12 m
For 14 +2 +2 Des 12 +1 +1 Con 14 +2 +2
Int 4 –3 –3 Sab 10 +0 +0 Car 6 –2 –2
Imunidades Venenoso; Envenenado, Exaustão
Sentidos Visão no Escuro 18 m, Percepção Passiva 10
Idiomas Compreende os idiomas que você fala
ND Nenhum (XP 0; BP é igual ao seu Bônus de
Proficiência)
Traços
Vínculo de Aço. Adicione seu Bônus de Proficiência a
qualquer teste de atributo ou salvaguarda que o Defensor
de Aço realizar.
Ações
Despedaçamento Movido à Energia. Jogada de Ataque Corpo
a Corpo: Bônus igual ao seu modificador de ataque mágico,
alcance 1,5 m. Dano: 1d8 + 2 mais seu modificador de
Inteligência pontos de dano Energético.
Consertar (3/Dia). O defensor, ou um Construto ou objeto
que ele possa ver a até 1,5 metro dele, recupera um número
de Pontos de Vida igual a 2d8 mais seu modificador de
Inteligência.
Reações
Defletir Ataques. Gatilho: Uma criatura que o defensor pode
ver a até 1,5 metro dela faz uma jogada de ataque visando
uma criatura diferente. Resposta: A criatura desencadeadora
realiza a jogada de ataque com Desvantagem.
Você pode usar essa energia um número de vezes
igual ao seu modificador de Inteligência (mínimo de
uma vez), mas não pode usá-la mais de uma vez por
turno. Você recupera todos os usos gastos ao com-
pletar um Descanso Longo.',14);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(262,52,3,'Magias do Ferreiro de Batalha','Ao atingir um nível de Artífice detalhado na tabela Ma-
gias de Ferreiro de Batalha, você tem as magias listadas
sempre preparadas.
Magias de Ferreiro de Batalha
Nível de Artífice Magias
3 Escudo Arcano, Heroísmo
5 Destruição Radiante, Vínculo de Proteção
9 Aura de Vitalidade, Invocar Barragem
13 Aura de Pureza, Escudo Ardente
17 Destruição Banidora, Curar Ferimentos em
Massa',14);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(263,52,3,'Proficiência com Ferramentas','Você adquire proficiência com Ferramentas de Fer-
reiro. Se você já tem essa proficiência, você adquire
proficiência com outro tipo de Ferramentas de Artesão
à sua escolha.
Além disso, quando você fabrica uma arma comum
ou mágica, o tempo necessário para fabricá-la é reduzi-
do pela metade.',14);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(264,52,3,'Prontidão em Batalha','Seu treinamento em combate e seus experimentos com
mágica foram recompensados de duas maneiras:
Conhecimento de Armas. Você adquire proficiência
com armas Marciais.
Empoderamento Arcano. Ao atacar com uma arma
mágica, pode usar seu modificador de Inteligência,
em vez do modificador de Força ou Destreza, para as
jogadas de ataque e dano.',14);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(265,52,5,'Ataque Extra','Você pode atacar duas vezes, em vez de uma, sempre
que executar a ação Atacar no seu turno.',14);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(266,52,9,'Solavanco Arcano','Ao atingir um alvo com uma jogada de ataque usando
uma arma mágica ou quando o seu Defensor de Aço
atinge um alvo, você pode canalizar energia mágica
através do golpe para fabricar um dos seguintes efeitos:
Energia Destrutiva. O alvo sofre 2d6 de dano Ener-
gético adicional.
Energia Restauradora. Escolha uma criatura ou ob-
jeto à sua vista a até 9 metros do alvo. Energia de cura
flui até o escolhido, restaurando 2d6 Pontos de Vida.',14);
INSERT INTO subclass_features(id,subclass_id,level,name,description,source_page) VALUES(267,52,15,'Defensor Aprimorado','Seu Defensor de Aço e Solavanco Arcano e se
tornaram mais poderosos, concedendo estes
benefícios:
Defensor Fortificado. Seu Defensor de Aço
recebe um bônus de +2 na Classe de Armadura.
Desvio Aprimorado. Sempre que o seu Defen-
sor de Aço usar Defletir Ataques, o atacante sofre
dano Energético igual a 1d4 mais seu modificador de
Inteligência.
Solavanco Aprimorado. O dano e cura adi-
cional do seu Solavanco Arcano aumentam para
4d6.',15);
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(915,52,140,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(916,52,178,3,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(917,52,118,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(918,52,384,5,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(919,52,28,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(920,52,193,9,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(921,52,26,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(922,52,141,13,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(923,52,112,17,1,'','');
INSERT INTO subclass_spells(id,subclass_id,spell_id,min_level,always_prepared,variant,note) VALUES(924,52,100,17,1,'','');
PRAGMA user_version=8;
COMMIT;
