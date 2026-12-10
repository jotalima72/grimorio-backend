# API do preparador de magias

Backend Node.js com PostgreSQL (Postgres.js) em produção e SQLite opcional em desenvolvimento. Implementa o contrato do modelo do banco. O catálogo inicial contém 391 magias, oito escolas, oito classes e 987 vínculos. Usuários e personagens são criados pela API.

## Iniciar

Requisito: **Node.js 24 ou superior**. Execute `npm ci` para instalar as dependências. Veja [DEPLOY.md](DEPLOY.md) para publicação no Render com Supabase.

Na pasta deste backend:

```powershell
npm ci
Copy-Item .env.example .env
npm start
```

A API fica em `http://127.0.0.1:3001`. Verifique `GET /api/health`. Para desenvolvimento, use `npm run dev`; para os testes, `npm test`.

O primeiro início cria `data/magias.sqlite`, importa o catálogo e aplica a migração de sessões. Inícios seguintes preservam todos os registros. Não se executa o seed novamente. Caminhos de banco relativos são resolvidos a partir desta pasta, mesmo quando o comando é executado em outro diretório.

Para usar uma cópia do banco já entregue, coloque-a em `data/magias.sqlite` antes do primeiro início, ou configure `DATABASE_PATH` com seu caminho absoluto. O banco versão 1 recebe apenas a migração de sessões para a versão 2. Faça backup antes de apontar a API para um banco que já contenha seus personagens. O backend não modifica o arquivo original do catálogo fora de sua configuração.

## Configuração

| Variável | Padrão | Uso |
| --- | --- | --- |
| `PORT` | `3000` | Porta HTTP |
| `HOST` | `0.0.0.0` | Interface de rede |
| `DATABASE_URL` | vazio | URI PostgreSQL; obrigatória em produção |
| `DATABASE_SSL` | `require` | TLS no PostgreSQL; `disable` apenas para banco local |
| `DATABASE_POOL_MAX` | `5` | Máximo de conexões PostgreSQL |
| `DATABASE_PATH` | `data/magias.sqlite` | Banco local quando não há `DATABASE_URL` |
| `CORS_ORIGINS` | `http://localhost:5173,http://127.0.0.1:5173` | Origens exatas do frontend, separadas por vírgula |
| `SESSION_TTL_HOURS` | `168` | Validade da sessão, em horas |

Para React em outra porta, acrescente a origem correspondente ao CORS. O deploy no Render usa HTTPS no proxy da plataforma. O limite de tentativas usa o endereço da conexão e não confia em `X-Forwarded-For`; com proxy, o limite é compartilhado pelo endereço do proxy até configurar esse comportamento explicitamente.

## Convenções

### Logs de warnings e errors

Todas as rotas passam pelo mesmo registro de falhas. Respostas `4xx` geram um `warn`; respostas `5xx` geram um `error`. Conexões encerradas antes da resposta geram um warning com status de log `499`. Respostas bem-sucedidas não geram warnings ou errors.

Cada evento é uma linha JSON com `timestamp`, `level`, `event`, `requestId`, `method`, `route`, `status`, `code` e `durationMs`. Quando já autenticado, inclui `userId`; erros internos incluem o tipo e código do erro técnico. `route` é o modelo da rota, como `/api/characters/:id`; caminhos desconhecidos aparecem como `[unmatched]`. O identificador também é enviado no header `X-Request-Id`.

Os logs ficam na saída do processo, disponível na aba **Logs** do Render. Não registram corpo, query string, senhas, tokens, headers, email ou mensagens brutas de erros do banco. Exemplo:

```json
{"timestamp":"2026-10-06T15:00:00.000Z","level":"warn","event":"http_request_failed","requestId":"uuid-da-requisicao","method":"GET","route":"/api/spells","status":401,"code":"UNAUTHENTICATED","durationMs":2}
```

- JSON em UTF-8; requisições com corpo usam `Content-Type: application/json`.
- Respostas de sucesso: `{ "data": ... }`. Listas de magias também incluem `meta` com `total`, `limit` e `offset`.
- Respostas de erro: `{ "error": { "code": "...", "message": "..." } }`.
- Erros de validação retornam `400`; falta de sessão, `401`; edição proibida de conteúdo compartilhado, `403`; registro inexistente ou privado de outro usuário, `404`; conflito, `409`; magia inelegível para o personagem, `422`.
- Campos desconhecidos são rejeitados no corpo. IDs e nível usam números inteiros, não strings.
- Texto das magias não passa por trim nem reformatação: espaços, vírgulas e quebras de linha são preservados. Somente `search_name` é normalizado para busca.
- Rotas públicas: health, cadastro e login. Todas as outras exigem `Authorization: Bearer <token>`.
- O navegador usa cookie HttpOnly persistente por sete dias. A API também mantém suporte a Bearer para clientes existentes. Senhas usam scrypt com salt individual; o banco guarda apenas o hash do token da sessão. Sessões duram sete dias por padrão, sobrevivem ao reinício e são revogadas no logout.
- Limite conjunto de 30 chamadas de cadastro/login por endereço a cada 15 minutos. É um limite em memória, reiniciado junto com o processo; não é distribuído entre várias instâncias.
- Corpos de até 256 KiB. Descrições de até 120 mil caracteres. A API não recebe upload de imagem; `imagePath` é uma referência `https://...` ou `/images/...`, opcional.

## Autenticação

```http
POST /api/auth/register
Content-Type: application/json

{"name":"João","email":"joao@example.com","password":"Uma-senha-longa-e-unica-1"}
```

Cadastro retorna `201`. Login usa `POST /api/auth/login` com `email` e `password` e retorna `200`. Ambos devolvem:

```json
{
  "data": {
    "user": { "id": 1, "name": "João", "email": "joao@example.com" },
    "token": "token-opaco-da-sessao",
    "tokenType": "Bearer",
    "expiresAt": "data-em-UTC"
  }
}
```

Senhas devem ter entre 8 e 256 caracteres, incluindo pelo menos uma letra maiúscula, uma letra minúscula e um número. `GET /api/auth/me` retorna a conta autenticada. `POST /api/auth/logout` revoga a sessão usada na requisição e retorna `204` sem corpo.

## Personagens

| Método e rota | Resultado |
| --- | --- |
| `GET /api/characters` | Personagens do usuário, com `preparedCount` |
| `POST /api/characters` | Cria personagem, retorna `201` |
| `GET /api/characters/:id` | Dados do personagem próprio |
| `PATCH /api/characters/:id` | Edita nome, nível e/ou classe |
| `DELETE /api/characters/:id` | Exclui personagem e preparações; retorna `204` |

Criação: `{ "name": "Meu clérigo", "classId": 2, "level": 3 }`. `level` é opcional, padrão 1; aceita 1 a 20. IDs de classe devem vir de `GET /api/classes`, sem assumir valores fixos.

Edição aceita `name`, `level`, `classId` e `clearPrepared`. Trocar a classe com magias preparadas retorna `409 PREPARED_SPELLS_EXIST`. A confirmação explícita é:

```json
{ "classId": 3, "clearPrepared": true }
```

A limpeza e a troca são uma transação. Alterar apenas nome/nível não remove preparações. `clearPrepared` sozinho não é uma operação válida.

## Catálogo e cards

`GET /api/spells?name=&schoolId=&classId=&characterId=&level=&limit=&offset=`

Todos os filtros são opcionais e combináveis. `name` busca um trecho, ignorando acentos e maiúsculas. `%` e `_` são tratados como caracteres literais. `level` filtra o círculo de 0 a 9 (0 corresponde a truques); omita o parâmetro para todos os círculos. `schoolId` filtra a escola; `classId`, os vínculos acessíveis da classe. `limit` tem padrão 100 e máximo 500; `offset` começa em zero.

Com `characterId`, cada resultado também inclui `canPrepare` e `isPrepared`, calculados para o personagem autenticado. A classe selecionada como filtro não altera a elegibilidade do personagem.

A listagem retorna:

```json
{
  "data": [{
    "id": 2,
    "name": "Acudir os Moribundos",
    "level": 0,
    "schoolId": 2,
    "school": "Necromancia",
    "sourceId": 1,
    "source": "5.5-Livro de magias",
    "sourceKind": "book",
    "ownerUserId": null
  }],
  "meta": { "total": 391, "limit": 100, "offset": 0 }
}
```

`GET /api/spells/:id` fornece os campos acima mais `components`, `castingTime`, `range`, `duration`, `description`, `imagePath`, `sourcePage`, `createdAt`, `updatedAt` e `classes` (array com `id`, `name` e `sourceId`). Esse é o conteúdo do card. Dados JSON de auditoria da importação não são expostos.

## Adicionar e editar homebrews

`POST /api/spells` cria uma magia **sempre como homebrew do usuário autenticado**. O servidor escolhe a coleção homebrew, criando-a quando necessário. Não recebe `ownerUserId`, `sourceId` ou `kind` do cliente.

```json
{
  "name": "Chama Azul",
  "level": 1,
  "schoolId": 6,
  "components": "V, S",
  "castingTime": "Ação",
  "range": "18 metros",
  "duration": "Instantânea",
  "description": "Texto completo, com a redação desejada.",
  "imagePath": null,
  "classIds": [1, 5]
}
```

Os IDs do exemplo são ilustrativos: consulte as escolas e classes. `classIds` e `imagePath` são opcionais; os demais campos são obrigatórios. `level` aceita 0 a 9. A magia e todos os vínculos são criados juntos na mesma transação; todas as classes precisam estar acessíveis ao usuário.

`PATCH /api/spells/:id` aceita qualquer subconjunto dos campos de conteúdo acima, exceto `classIds`. Somente uma magia homebrew do próprio usuário pode ser editada. Para adicionar classes a uma magia existente, use a rota de vínculos abaixo.

## Escolas, origens e classes

| Método e rota | Uso |
| --- | --- |
| `GET /api/schools` | Oito escolas existentes |
| `GET /api/sources` | Origens compartilhadas e do próprio usuário |
| `POST /api/sources` | Cria origem privada |
| `GET /api/classes` | Classes compartilhadas e do próprio usuário |
| `POST /api/classes` | Cria classe em origem própria |
| `POST /api/classes/:id/spells` | Acrescenta magia existente à lista da classe |

Origem: `{ "name": "Meu compêndio", "kind": "compendium", "reference": "Referência opcional" }`. `kind` pode ser `compendium` ou `homebrew`; a autoria sempre vem da sessão. Uma origem criada pela API é privada. Importações compartilhadas ficam fora destas rotas de usuário.

Classe: `{ "name": "Tecnomante", "sourceId": 2 }`. Omitir `sourceId` usa a coleção homebrew do usuário. Uma origem compartilhada não pode ser usada para gravar novos registros pelas rotas de usuário.

Vínculo: `{ "spellId": 2, "sourceId": 2 }`. Omitir `sourceId` usa a coleção homebrew do usuário. A classe e a magia podem ser do livro, de um compêndio acessível ou do usuário; a origem do novo vínculo precisa ser do próprio usuário. Repetir o mesmo vínculo retorna o existente (`200`); criar retorna `201`.

Uma extensão homebrew de magia do livro é visível somente ao dono da extensão. O texto e a origem da magia do livro permanecem intactos.

## Preparar magias

| Método e rota | Uso |
| --- | --- |
| `GET /api/characters/:id/prepared-spells` | Lista as preparadas com conteúdo completo e `preparedAt` |
| `PUT /api/characters/:id/prepared-spells/:spellId` | Prepara, com corpo vazio ou `{}` |
| `DELETE /api/characters/:id/prepared-spells/:spellId` | Desprepara e retorna `204` |

`PUT` é idempotente: repetir a preparação não duplica a magia. O backend resolve um vínculo acessível com a classe do personagem e os triggers validam a operação novamente. `DELETE` também é idempotente.

As seleções são independentes por personagem. Não há regras automáticas de limite de magias preparadas, espaços de magia ou elegibilidade por nível nesta versão, como definido no modelo inicial.

## Organização e testes

- `src/server.js`: configuração, inicialização e encerramento do servidor.
- `src/app.js`: rotas, autorização, respostas HTTP e CORS.
- `src/database.js`: abertura do SQLite, migrações e transações.
- `src/auth.js`: senhas e sessões.
- `src/validation.js`: validação de entrada e erros.
- `database/`: schema inicial, carga e migração das sessões.
- `test/api.test.js`: testes reais via HTTP em bancos isolados, além de persistência em arquivos temporários.
- `requests.http`: exemplos de chamadas para clientes HTTP compatíveis.

Os testes cobrem cadastro/login/logout, expiração, isolamento entre usuários, preservação de texto, filtros, criação/edição homebrew, extensão de listas de classes, conflitos, preparação idempotente, troca de classe, exclusão, CORS, limites e migrações. Nenhum teste grava no banco de trabalho.

Referências usadas: [SQLite nativo no Node.js](https://nodejs.org/download/release/latest-v24.x/docs/api/sqlite.html), [scrypt e comparação de hashes](https://nodejs.org/api/crypto.html), [chaves estrangeiras no SQLite](https://www.sqlite.org/foreignkeys.html).

### Desempenho das buscas

`GET /api/spells` executa filtros e paginação no banco. A elegibilidade das magias é consultada em lote: uma busca com personagem e filtro de classe executa oito consultas, tanto para uma quanto para 40 magias (incluindo autenticação). Antes, 40 consultas de elegibilidade eram executadas sequencialmente por página.

Todas as respostas incluem `Server-Timing: api;dur=...`, com a duração de processamento da API em milissegundos. Esse tempo inclui esperas por conexão e consultas ao banco, mas não mede a transferência pela rede ou a espera anterior ao início do processo no Render. No DevTools, compare o header com o tempo total da requisição. Valores altos no header apontam para processamento/conexão ao banco; total alto com header baixo aponta para rede, proxy ou retomada do serviço. Confira também se Render e Supabase usam regiões próximas.
### Adicionar vínculos homebrew em lote

`GET /api/spells?excludeClassId=ID` retorna apenas magias acessíveis ao usuário que ainda não têm vínculo acessível com a classe. Combina com nome, escola, círculo e paginação.

`POST /api/classes/:id/spells/batch` recebe `{"spellIds":[1,2,3]}` (1 a 500 IDs únicos). A inclusão usa uma transação e um INSERT em lote. Novos vínculos são atribuídos à origem homebrew do usuário; vínculos já acessíveis são ignorados. Se qualquer magia não existir ou for privada de outra conta, nenhum vínculo é adicionado. O texto e a origem da magia são preservados.

Resposta: `{"data":{"classId":2,"sourceId":3,"added":3,"skipped":0}}`. Esta operação também permite estender a lista de uma classe oficial, com os novos vínculos visíveis apenas na conta de quem os criou.
### Espaços de magia por personagem

- `GET /api/characters/:id/spell-slots`: nove círculos com `level`, `total`, `used` e `remaining`.
- `PUT /api/characters/:id/spell-slots`: configuração atômica com `{ "slots": [{ "level": 1, "total": 4 }, ...] }`. Exige os nove círculos únicos, de 1 a 9, e totais de 0 a 20. Preserva os gastos. Rejeita toda a configuração se algum total ficar abaixo da quantidade gasta.
- `PATCH /api/characters/:id/spell-slots/:level`: `{ "action": "spend" }` ou `{ "action": "recover" }` altera um espaço atomicamente. Alternativamente `{ "total": 4 }` ajusta um único total.
- `POST /api/characters/:id/spell-slots/reset`: recupera todos os espaços, preservando os totais.

Apenas o dono do personagem pode ler ou alterar seus espaços. Limites retornam `409 SLOT_LIMIT`. O banco impede gastos negativos e acima do total, inclusive sob concorrência. A exclusão do personagem remove seus registros de espaços por cascata.

A inicialização aplica a migração SQLite 3 ou PostgreSQL 2 automaticamente. As migrações PostgreSQL anteriores e seus checksums foram preservados. Não é necessário recriar o banco nem executar o catálogo novamente.
A leitura de espaços retorna também meta.configured, que indica se já existe configuração persistida para o personagem, inclusive com todos os totais em zero.

### Usar uma magia preparada

`POST /api/characters/:id/prepared-spells/:spellId/use` aceita `{ "slotLevel": 3, "replaceConcentration": true }`. Os campos são opcionais: sem `slotLevel`, usa o círculo original. Exige magia preparada e círculo entre o original e 9; truques aceitam somente 0 e não gastam espaços. Sem espaços, retorna `409 SLOT_LIMIT`; magia não preparada retorna `422 SPELL_NOT_PREPARED`.

Magias cuja duração contém “Concentração” iniciam o controle de concentração. Se já houver uma ativa, exige `replaceConcentration: true` (`409 CONCENTRATION_ACTIVE` sem confirmação). Conjurar outras magias preserva a concentração. O texto original das magias permanece intacto. O controle não executa contagem regressiva nem testes de resistência automaticamente.

- `GET /api/characters/:id/casting`: concentração e último uso persistidos no banco, com `concentration` e `lastUse` (ou `null`).
- `DELETE /api/characters/:id/concentration`: encerra concentração e invalida o desfazer anterior.
- `POST /api/characters/:id/casting/undo`, com `{ "useId": "UUID do último uso" }`: devolve o espaço usado e restaura a concentração anterior, atomicamente. Só o último uso pode ser desfeito, uma única vez. Configurar, gastar, recuperar ou restaurar espaços manualmente invalida esse desfazer. Conflitos retornam `409 UNDO_UNAVAILABLE`.

A resposta de conjurar/desfazer inclui `slot` atualizado (ou `null`), `concentration` e `lastUse`. As rotas exigem propriedade do personagem e serializam alterações por personagem. A inicialização aplica automaticamente SQLite 4 / PostgreSQL 3, preservando os dados. Publique o backend antes do frontend.

### Cookie persistente

Cadastro e login emitem grimorio_session com HttpOnly, SameSite=Lax, Path=/api e validade absoluta de 168 horas; Secure é aplicado em produção. GET /api/auth/me aceita o cookie, informa meta.expiresAt e mantém a expiração original. Logout revoga a sessão e expira o cookie. Operações autenticadas por cookie exigem Origin permitido para evitar CSRF. O gateway da Vercel encaminha o Origin original. CORS usa origens explícitas e Access-Control-Allow-Credentials. Tokens Bearer existentes continuam válidos até expirar.


### Permissão para aprimoramento por círculo superior

O campo `canUpcast` é booleano no contrato de magias e fica desativado por padrão. No banco, `can_upcast` aceita somente 0/1; apenas magias dos círculos 1–8 podem habilitá-lo. Homebrews podem configurar essa opção no cadastro/edição. A API rejeita círculo superior sem a permissão com `422 UPCAST_NOT_ALLOWED`, antes de gastar qualquer espaço.

As migrações SQLite 5 / PostgreSQL 4 adicionam o campo e habilitam 134 magias oficiais identificadas pela seção “Usando um Espaço de Magia de Círculo Superior” do catálogo. Não modificam descrições, concentração ou magias homebrew. A interface oferece círculos superiores somente com `canUpcast: true`.

A carga já é automática na inicialização. Para reaplicar a marcação das magias oficiais, execute no backend `npm run db:backfill-upcast`. O script usa `DATABASE_URL` (PostgreSQL/Supabase) ou `DATABASE_PATH` (SQLite) do `.env`, aplica migrações pendentes e executa o UPDATE idempotente de `database/backfill-upcast.sql`. No SQL Editor do Supabase, após migrar, execute `SET search_path TO grimorio;` seguido do conteúdo desse arquivo. A carga apenas habilita os IDs oficiais identificados; não desativa permissões configuradas manualmente.


### Atributos de conjuração do personagem

POST/PATCH `/api/characters` / `/api/characters/:id` aceitam `spellcastingAbility` (`str`, `dex`, `con`, `int`, `wis`, `cha`) e `spellcastingScore` (inteiro de 1 a 30). São opcionais e devem estar ambos definidos ou ambos `null`. PATCH preserva campos omitidos. Para remover a configuração envie ambos `null`.

GET/listagem/criação/edição retornam também `proficiencyBonus` (2 a 6 conforme nível), `spellcastingModifier`, `spellSaveDc` e `spellAttackBonus`. O modificador é `floor((score-10)/2)`, CD é `8 + proficiência + modificador` e ataque é `proficiência + modificador`. Sem configuração, os três últimos são `null`. Não inclui bônus de itens ou outras características. Alterar o nível recalcula os valores. Personagens existentes permanecem sem atributo definido; as migrações SQLite 6 / PostgreSQL 5 preservam seus dados e listas.


### Subclasses oficiais do Livro do Jogador 5.5

A migração SQLite 7 / PostgreSQL 6 cadastra as 48 subclasses das 12 classes, 241 características e 224 vínculos fixos de magias, além de listas de escolha. Bárbaro, Guerreiro, Ladino e Monge são incluídos como classes oficiais; as oito classes anteriores, magias e vínculos existentes são preservados. A origem pública é `Livro do Jogador 5.5`, distinta do livro de magias. O catálogo de conferência é `database/subclasses-2024.json`, com página impressa e página do PDF (deslocamento +6). Tabelas de manobras, magia selvagem e companheiros ficam anexadas aos poderes de nível 3 que as utilizam.

- `GET /api/classes/:id/subclasses`: subclasses oficiais da classe, com `minLevel` e `variants`.
- `GET /api/subclasses/:id`: características e vínculos de magias para consulta do catálogo.
- `GET /api/characters/:id/subclass`: características e magias do personagem, com `unlocked` conforme nível e opção selecionada. Exige propriedade do personagem.
- POST/PATCH de personagens aceitam `subclassId` e `subclassVariant`, opcionais e anuláveis. A subclasse deve corresponder à classe e exige nível 3. PATCH preserva campos omitidos; ao mudar a classe sem informar subclasse, a seleção anterior é removida. Trocar subclasse ou opção limpa escolhas anteriores e a concentração/último uso associados à configuração anterior.

O Círculo da Terra oferece os terrenos `arido`, `polar`, `temperado` e `tropical`; somente a lista escolhida fica disponível. O Adivinhador permite configurar o benefício de O Terceiro Olho a partir do nível 10 (`compreensao`, `invisivel`, `escuro`); Ver o Invisível fica disponível apenas com o benefício correspondente.

Magias fixas são resolvidas pelo personagem em tempo de consulta: não criam cópias de magias, itens pessoais, origens homebrew ou vínculos globais de classe. Aparecem nas preparadas, nos filtros e na elegibilidade do catálogo; não podem ser removidas manualmente (`409 SUBCLASS_ALWAYS_PREPARED`). Os detalhes mostram observações para concessões condicionais, como rituais e Mapa Estelar. Recursos específicos (Foco, dados, Canalizar Divindade, usos gratuitos e escolhas narrativas) são descritos nos poderes para consulta; o botão Usar magia mantém o controle existente de espaços, não executa essas regras específicas automaticamente.

Cavaleiro Místico e Trapaceiro Arcano acessam escolhas da lista oficial de Mago, com círculos liberados nos níveis 3/7/13/19. Trapaceiro Arcano recebe Mãos Mágicas automaticamente. As escolhas têm limites de truques e magias preparados por nível, com gravações serializadas por personagem (`409 SUBCLASS_CHOICE_LIMIT`). Colégio do Conhecimento permite duas escolhas de Clérigo, Druida ou Mago a partir do nível 6, respeitando o círculo acessível. Magias já acessíveis pela classe mantêm o fluxo normal de preparação. A escolha de subclasse não altera os totais de espaços configurados pelo usuário.

A API também valida classe, nível e opção; o banco protege o vínculo classe/subclasse e as escolhas incompatíveis. As migrações anteriores permanecem inalteradas. Publique o backend antes do frontend. A carga é aplicada na inicialização, sem executar o seed original novamente nem recriar o banco.


### Artífice — Unearthed Arcana 2024 (5.5)

As migrações SQLite 8 / PostgreSQL 7 acrescentam a classe pública Artífice e as subclasses Alquimista, Armeiro, Artilheiro e Ferreiro de Batalha. A origem é `Unearthed Arcana 2024 — Artífice (material de teste)`, do tipo `compendium`, sem dono e visível para todas as contas. Não é conteúdo homebrew pessoal nem uma alegação de versão oficial final. Não incorpora alterações de outras edições do Artífice.

A fonte é `5.5-Unearthed-Arcana-Artifice.pdf`, conferida com `UA2024-Artificer.pdf`. O catálogo de auditoria é `database/artificer-ua-2024.json`. São 81 vínculos da lista de magias, 26 características de subclasse, 42 concessões de magias e 14 características de classe com duas referências (progressão e itens mágicos do próprio UA). A nova magia pública `Servo Homúnculo` é de 2º círculo, Invocação, Ritual, com aprimoramento por círculo superior e bloco de estatísticas nos detalhes. As magias existentes são reutilizadas sem alterar seus textos. O catálogo completo passa a ter 392 magias, 13 classes e 52 subclasses.

A tradução lista Invisibilidade Maior no 2º círculo; o original confirma Invisibility, e o vínculo usa a magia existente Invisibilidade. O exemplo de progressão da prosa portuguesa também é divergente; o texto é acompanhado por uma nota de conferência e a tabela correta está disponível como referência. Os dados e as notas de auditoria estão no JSON da carga.

`GET /api/classes/:id/features` retorna as características de classe com fonte e página. `GET /api/characters/:id/subclass` passa a incluir `classFeatures`, com `unlocked` conforme nível, mesmo sem subclasse selecionada. Isso permite consultar Conjuração e Funilaria Mágica no nível 1. Os modelos do Armeiro são `infiltrador`, `protetor` e `reforcado`, configurados em `subclassVariant`. As magias fixas usam o mesmo mecanismo por nível já implementado para as outras subclasses; o Alquimista inclui os acessos especiais a Restauração Menor e Caldeirão Borbulhante de Tasha com observações das condições de uso.

As características e referências são consultas de regras: não criam inventário pessoal nem aplicam automaticamente bônus de armadura, itens, elixires ou usos gratuitos. Os espaços de magia continuam configurados pelo jogador e os poderes informam os custos e condições específicos. Publique o backend antes do frontend; a inicialização aplica a carga uma vez e preserva personagens, sessões e configurações existentes.


### Limpeza de quebras de linha dos textos

`npm run db:cleanup-text -- --dry-run` apresenta a contagem de alterações sem modificar textos. `npm run db:cleanup-text -- --apply` aplica a limpeza ao banco do `.env` (PostgreSQL com `DATABASE_URL`, SQLite com `DATABASE_PATH`). O script atua nas descrições e metadados textuais de magias e nas descrições de subclasses e características de classe/subclasse. Não modifica nomes, vínculos, níveis, recursos de personagens, JSONs originais ou migrações de carga.

A limpeza une linhas de diagramação com espaços, preserva parágrafos em branco, quebras existentes após pontuação final, títulos, listas e linhas de tabelas. Não cria quebras em todos os pontos do texto. Hífens de divisão de palavra são reconstruídos; pronomes enclíticos, compostos reconhecidos no catálogo e prefixos comuns de compostos mantêm o hífen. A reconstrução de estrutura é heurística, já que o texto extraído não registra todos os limites tipográficos do PDF.

Cada execução com alterações grava os valores anteriores e posteriores em `text_cleanup_backups`, identificados por `runId`, dentro da mesma transação das atualizações. Comparações com o valor lido impedem sobrescrever edições concorrentes; qualquer conflito reverte a execução inteira. Para restaurar: `npm run db:cleanup-text -- --restore UUID_DA_EXECUCAO`. A restauração também é transacional e recusa textos editados depois da limpeza. Guarde o backup no banco enquanto desejar manter a possibilidade de restauração. O script não é executado automaticamente ao iniciar ou publicar a API; pode ser reaplicado após futuras importações.

### Talentos do Livro do Jogador 5.5

As migrações SQLite 9 / PostgreSQL 8 acrescentam 75 talentos: 10 de Origem, 43 Gerais, 10 Estilos de Luta e 12 Dádivas Épicas. O catálogo `database/feats-2024.json` conserva o texto extraído e a descrição para consulta, fonte, página e regras estruturadas. A inicialização aplica a carga uma vez, preservando os personagens existentes. Publique o backend antes do frontend.

- `GET /api/feats?name=&category=&limit=30&offset=0`: busca e paginação no servidor; categorias `origin`, `general`, `fighting`, `epic`.
- `GET /api/feats/:id` e `GET /api/feats/:id/spell-options?classId=`: regras e escolhas válidas do catálogo.
- `GET/POST /api/characters/:id/feats`: consultar ou adicionar talentos.
- `PUT/DELETE /api/characters/:id/feats/:entryId`: editar escolhas ou remover o vínculo.
- `POST /api/characters/:id/feats/reset`: restaurar usos gratuitos após um Descanso Longo, por ação explícita do jogador.

A seleção informa `featId` e, quando necessário, `confirmPrerequisites: true`. Os campos de escolha são `increases` (lista de `{ ability, amount }`), `castingAbility`, `classId`, `spellIds` e `repeatChoice`, conforme o talento. O nível de aquisição é registrado pelo servidor a partir do nível atual do personagem. Consulte o contrato das regras retornado pelo catálogo e os exemplos dos testes da API. A API valida nível, repetição, lista, escola, círculo e escolhas; pré-requisitos sem dados na ficha exigem confirmação do jogador. Todas as alterações exigem propriedade do personagem e são serializadas em transação.

Bônus ao atributo de conjuração configurado recalculam modificador, CD e ataque. `spellcastingScore` continua sendo o valor base; `effectiveSpellcastingScore` e `featAbilityBonus` representam o resultado, sem duplicar aumentos ao editar. Limites de 20/30 e nível de aquisição são respeitados. Outros atributos têm suas escolhas guardadas, mas não possuem ficha numérica neste grimório. Benefícios de perícias, armas, armadura, vida e demais regras não representadas ficam descritos para aplicação manual.

Magias concedidas entram automaticamente nas preparadas, sem cópias homebrew nem alteração global da lista da classe. Iniciado em Magia, Conjurador Ritualista, Telecinético, Telepático, Tocado Pelas Sombras e Tocado Por Fadas oferecem as escolhas e concessões correspondentes. Usos gratuitos têm contadores próprios, seleção no diálogo de conjuração e restauração ao desfazer. O uso compartilhado de Conjurador Ritualista também reconhece outros rituais preparados; mudanças de proficiência sinalizam escolhas adicionais pendentes. Conjurador Bélico sinaliza vantagem para manter concentração. Dádiva da Recordação de Magia rola 1d4 no servidor ao gastar espaços de círculos 1–4 e preserva o espaço quando o resultado coincide, sem duplicação ao desfazer. Benefícios ficam inativos se o nível deixar de atender ao vínculo.

### Ficha integrada, espécies e poderes de classe

As migrações SQLite 10 / PostgreSQL 9 acrescentam `character_sheets` e `species`, além de 176 entradas das classes base do Livro do Jogador 5.5 (características e referências de opções). Os 14 poderes do Artífice UA e todas as subclasses existentes são preservados. Ataque Extra e sua evolução passam a aparecer no catálogo das classes e nos poderes dos personagens pelo nível. O catálogo de auditoria é `database/character-sheet-2024.json`, com texto extraído original, descrição de consulta e páginas impressas.

- `GET /api/species`: 10 espécies públicas do livro, com descrição, fonte e regras básicas de tamanho, deslocamento, Visão no Escuro e linhagens.
- `GET /api/characters/:id/sheet`: seis atributos, salvaguardas, 18 perícias, bônus de proficiência, iniciativa, Percepção passiva, espécie, escolhas e anotações. Exige propriedade do personagem.
- `PUT /api/characters/:id/sheet`: grava a ficha inteira. Corpo: `revision`, `abilities` (objeto str/dex/con/int/wis/cha, valores 1–30 ou null), `skills` (objeto de IDs retornados pelo GET; 0 sem proficiência, 1 proficiente, 2 especialista), `savingThrows` (lista de IDs de atributos), `speciesId` (ID ou null), `choices` (`size`, `variant`, `castingAbility`) e `notes` (até 10000 caracteres).

A ficha nova inicia sem valores inventados para os atributos; o atributo de conjuração existente é reutilizado e as salvaguardas iniciais correspondem à classe. O valor-base fica separado dos bônus dos talentos; os modificadores usam o valor efetivo, respeitando limites e nível de aquisição. Perícias somam modificador + rank × proficiência. Campos sem atributo definido retornam bônus null. Salvaguardas podem ser marcadas pelo jogador. A edição do atributo de conjuração pelo Grimório ou pela ficha sincroniza o mesmo valor e invalida revisões antigas da ficha.

Cada gravação exige a revisão atual. Conflitos entre abas retornam `409 SHEET_CHANGED`, sem sobrescrever os dados; alterações são serializadas por personagem e transacionais. A API valida atributos, perícias, salvaguardas e escolhas de tamanho/linhagem. Deslocamento de Elfo Silvestre e Visão no Escuro de Drow são derivados da linhagem escolhida. Não há aplicação automática de HP, CA, resistências, proficiências raciais, recursos de classe, magias raciais ou escolhas de talentos raciais; esses efeitos e seus requisitos ficam disponíveis no texto completo para o jogador. Trata-se da base da ficha completa, com atributos e perícias integrados, sem inventário, ataques ou progressão multiclasse.

Publique o backend antes do frontend. A inicialização aplica as migrações automaticamente; não execute o seed original novamente. As migrações preservam personagens, sessões, magias, talentos, espaços e conteúdo anterior. A carga não altera o banco de produção enquanto a nova API ou o comando de migração não forem executados contra ele.


### Estado de jogo e vida na ficha

A migração SQLite 11 / PostgreSQL 10 inclui a tabela separada `character_combat`. GET da ficha retorna `combat` com `maxHp`, `currentHp`, `temporaryHp`, `shield`, `inspiration`, `deathSuccesses`, `deathFailures` e `revision`. Sem vida configurada, máximo e restante são null. PUT da ficha aceita `maxHp` opcional, entre 1 e 9999; a primeira configuração inicia restante no máximo. Alterações posteriores preservam a vida restante e apenas limitam ao novo máximo se necessário. O jogador informa o total final, incluindo benefícios de classe/espécie/talentos.

`PATCH /api/characters/:id/combat` exige a revisão atual e um ou mais campos de estado. Vida restante aceita -9999 até o máximo configurado; temporária aceita 0–9999. Escudo e inspiração exigem booleanos. O escudo participa do cálculo de CA descrito adiante. Contadores de morte aceitam 0–3 apenas quando a vida é zero ou negativa; ambos não podem atingir três simultaneamente. Ao recuperar vida positiva, os dois contadores são zerados. Alterar temporários não cura nem substitui a vida restante automaticamente: a interface oferece edição direta dos dois valores, sem executar regras de dano.

O estado de jogo possui revisão independente dos atributos da ficha. Conflitos entre abas retornam `409 COMBAT_CHANGED`; gravações são serializadas por personagem e protegidas por transação e propriedade. Alterar a vida total na edição participa da mesma transação de salvar a ficha. As migrações de ficha e de estado de jogo são separadas para preservar o checksum da carga já aplicada.

### Características de espécie na ficha e no Grimório

A migração SQLite 12 / PostgreSQL 11 acrescenta `species_features` com 67 entradas conferidas nas páginas 186–197 do Livro do Jogador 5.5. A carga separa traços comuns, opções e benefícios de linhagem, com nível mínimo, referência da fonte e vínculos para consulta de magias existentes. Não altera o texto de magias nem cria magias homebrew. O catálogo de auditoria é `database/species-features-2024.json`, com texto extraído e descrição de consulta. As tabelas de Linhagem Élfica e Legados Ínferos foram extraídas por célula, incluindo níveis 1, 3 e 5.

`GET /api/characters/:id/species` exige propriedade do personagem e retorna a espécie configurada, tamanho, linhagem, atributo racial e `features`, com `unlocked` por nível e `spells` para consulta. Só entram traços comuns ou da linhagem selecionada; a UI oculta níveis futuros por padrão. Sem espécie configurada, retorna `species: null` e lista vazia. As opções de Revelação Celestial de Aasimar são apresentadas como opções do mesmo poder a partir do nível 3; não são tratadas como linhagem permanente.

A carga corrige o rótulo de Gnomo da Floresta para Gnomo do Bosque, preservando seleções existentes e incrementando a revisão das fichas corrigidas. Magias raciais abrem detalhes, mas esta etapa não adiciona automaticamente preparações, usos gratuitos, resistências ou bônus numéricos; os traços informam as regras aplicáveis. Os limites já existentes de deslocamento/Visão no Escuro continuam calculados pela espécie e linhagem. Publique a API antes da interface. Essa migração é posterior à PostgreSQL 10 já aplicada e deve ser executada antes de usar o novo endpoint em produção.

A listagem de talentos do personagem inclui agora `description`, `prerequisites`, `source` e `sourcePage`, além de `spellDescription` em cada magia concedida. As descrições são lidas em lote dos registros existentes, sem novas migrações ou alteração dos textos. A consulta de elegibilidade do catálogo mantém o fluxo anterior.

O PATCH de estado de jogo aceita `hpDelta` inteiro entre -19998 e 19998 como alternativa a `currentHp`. O delta é aplicado atomicamente à vida confirmada, limitado entre -9999 e o total configurado, respeitando a revisão existente. Não aceita os dois campos na mesma requisição. Uma repetição com a mesma revisão retorna conflito e não reaplica o ajuste. Não requer migração adicional; publique o backend antes do frontend com debounce.

O PATCH também aceita `damage` (inteiro positivo, 1–9999), isolado dos campos `currentHp`, `hpDelta`, `temporaryHp` e `maxHp`. A operação consome temporários e desconta o excedente da vida restante atomicamente, respeitando o limite inferior de -9999 e a revisão. A prévia da interface não substitui o cálculo do servidor. Dano não executa automaticamente regras adicionais de morte instantânea ou fracassos de salvaguardas.

CA manual: as migrações SQLite 13 / PostgreSQL 12 acrescentam `baseArmorClass` (1–99, ou null) e `shieldMagicBonus` (0–99, padrão 0) à ficha. PUT da ficha aceita esses campos; campos omitidos preservam os valores. A base deve incluir Destreza e bônus permanentes, sem escudo. GET retorna `armorClass` derivada: base + 2 + bônus mágico apenas quando `combat.shield` está ativo; base não configurada mantém CA null. A revisão da ficha protege a edição e a revisão de combate protege o marcador de escudo. Publique a API com a migração antes da interface.

Escolhas e tópicos de poderes: as migrações SQLite 14 / PostgreSQL 13 criam `character_feature_choices`, com escolhas por personagem/origem/característica e revisão independente, e acrescentam 39 ocorrências de Aumento no Valor de Atributo às classes do Livro do Jogador. Guerreiro: 4, 6, 8, 12, 14, 16; Ladino: 4, 8, 10, 12, 16; demais classes do livro: 4, 8, 12, 16. O nível 19 mantém Dádiva Épica. O Artífice UA, compêndios e descrições originais não são alterados.

`GET /api/characters/:id/subclass` inclui `choice` em Estilo de Luta, Estilo de Luta Adicional e Superioridade em Combate. `PUT /api/characters/:id/features/:featureId/choices` recebe `{kind:"class"|"subclass",revision,optionIds,spellIds}`. Exige propriedade, nível, opções válidas e distintas, limite exato e revisão atual; grava dentro da transação e do bloqueio do personagem. Estilos duplicados entre características ou com talentos pessoais são recusados. Manobras: 3 no nível 3, 5 no 7, 7 no 10 e 9 no 15. Seleções são preservadas ao baixar o nível; a interface pede ajuste se excederem o limite. Ao trocar classe/subclasse, escolhas incompatíveis deixam de ser apresentadas e não concedem magias.

Os estilos usam os dez talentos existentes do livro; as vinte manobras são recortadas do texto de Superioridade em Combate em `maneuvers-2024.json`. Combatente Druídico/Abençoado permitem escolher dois truques da lista correspondente, disponibilizados automaticamente no Grimório. Bônus permanentes de CA continuam manuais, sem reaplicação automática. Publique e migre o backend antes do frontend.

PUT da ficha aceita também `featureChoices`, uma lista opcional de até 20 entradas `{featureId,kind,revision,optionIds,spellIds}`. Valida origem, nível, revisão e opções de cada característica e salva tudo na mesma transação da ficha. Características repetidas no corpo são recusadas. Uma escolha inválida ou conflito reverte atributos, notas e todas as escolhas da requisição; não há gravação parcial. Sem `featureChoices`, preserva as seleções anteriores. Esse contrato permite confirmar as escolhas de Guerreiro pelo botão Salvar ficha; não exige outra migração além de SQLite 14 / PostgreSQL 13.

Escolhas para todas as classes, espécies e talentos: a migração SQLite 15 / PostgreSQL 14 acrescenta `character_power_selections`, com vínculo ao personagem, tipo/ID do item e revisão independente. `GET /api/characters/:id/choices` retorna os itens liberados, grupos de opções, pré-requisitos representados e seleções persistidas. Parâmetros `speciesId`, `variant`, `subclassId` e `subclassVariant` permitem pré-visualizar escolhas válidas da edição sem gravar o personagem. O acesso exige a mesma conta proprietária; conteúdos incompatíveis com nível, classe, subclasse ou linhagem não são oferecidos.

PUT da ficha aceita `powerSelections: [{kind,itemId,revision,values}]` (até 150 itens) e `characterOptions: {subclassId,subclassVariant}` opcionais, além de `featureChoices` já existente. A troca de subclasse, escolhas e atributos participam da mesma transação. IDs estrangeiros, quantidades indevidas, opções repetidas, requisitos representados e revisões antigas são recusados. Ao remover um talento, suas seleções são excluídas para impedir herança acidental se um ID for reutilizado no SQLite. Seleções de classe/espécie ficam preservadas mas inativas quando não correspondem ao personagem atual.

`power-choice-options.json` conserva opções das fontes: 28 invocações, 10 metamagias, 38 tipos de armas, ferramentas, instrumentos e idiomas. As regras e progressões ficam em `power-choice-rules.js`. Além dos seletores, escolhas abertas (formas animais de outras fontes, diagramas dependentes do Livro do Mestre, aparência e vínculos) usam texto/listas com referência ao poder, sem inventar catálogos ou automatizar decisões de combate. Preferências de uso são identificadas como lembretes: não fixam alvos, não gastam recursos e não alteram as condições do texto.

Perícias e Especializações configuradas são derivadas sobre as proficiências manuais; GET da ficha retorna `rank` efetivo, `baseRank` manual e `choiceRank` concedido pelos poderes. Remover a origem desfaz apenas seu benefício. A edição preserva os valores manuais. Truques concedidos por escolhas tipadas são incluídos no Grimório; outras escolhas de magia e condições de uso ficam disponíveis para consulta junto ao poder. A contagem da busca continua em lote: personagens sem seleções não fazem consultas extras de elegibilidade por magia.

### Recuperação de senha por SMTP

Configure `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD`, `SMTP_FROM` (remetente verificado) e `PASSWORD_RESET_URL` com a URL HTTPS completa do frontend terminada em `/redefinir-senha`. Sem essas variáveis, a recuperação fica indisponível; configuração parcial impede a inicialização. Não coloque credenciais SMTP no frontend ou no Git.

`SMTP_SECURE=true` usa TLS desde a conexão (normalmente porta 465); `false` exige STARTTLS. O Render gratuito bloqueia as portas SMTP 25, 465 e 587: escolha um provedor que aceite uma porta alternativa, por exemplo 2525, e confirme a conectividade. [Limitações oficiais do Render](https://render.com/docs/free#other-limitations).

O usuário acessa “Esqueci minha senha” no login. A API sempre responde de forma genérica para e-mails cadastrados ou desconhecidos. O link expira em 30 minutos, tem uso único e seu token é armazenado somente como hash. A troca encerra todas as sessões da conta e invalida os demais links. Solicitações têm limite por IP e por conta. Falhas de envio registram um aviso sem endereço, token ou detalhes SMTP. A entrega é assíncrona: resposta aceita não comprova recebimento do e-mail.

A migração SQLite 016 / PostgreSQL 015 cria apenas a tabela de tokens e seus índices; é aplicada automaticamente na inicialização. Após configurar o provedor em produção, valide o recebimento em uma conta de teste, incluindo a pasta de spam.
