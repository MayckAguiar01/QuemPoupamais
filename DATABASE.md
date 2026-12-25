# DATABASE.md — Modelo de Dados do QuemPoupaMais

## 1. Escopo

Esta é a versão inicial do schema relacional da V1, com entidades, integridade referencial, índices e isolamento de dados. A migration financeira posterior adiciona RPCs transacionais autenticadas para depósitos e retiradas. Algoritmos de pontuação, consistência, penalidade e XP continuam em fases posteriores.

**Fonte da regra de negócio:** MASTER DEVELOPMENT PROMPT v1.0 recebido. A especificação funcional V1.2 integral e independente ainda precisa ser conferida antes de codificar regras de pontuação e consistência.

## 2. Entidades e relacionamentos

- `auth.users` 1:1 `profiles`: identidade de autenticação e projeção pública segura do perfil.
- `auth.users` 1:1 `user_privacy_settings`: preferências de exposição financeira.
- `profiles` 1:N `groups`: criador do grupo.
- `groups` N:N `profiles` por `group_members`: membros com papéis `owner`, `admin` e `member`.
- `groups` 1:N `challenges`.
- `challenges` 1:1 `challenge_rules`: snapshot versionado das regras aplicadas.
- `challenges` N:N `profiles` por `challenge_members`.
- `challenge_members` 1:N `transactions`: impede lançamento para usuário que não participa daquele desafio.
- `challenge_members` 1:1 `challenge_scores`: projeção recalculável.
- `challenge_members` 1:N `score_events`: histórico imutável de eventos competitivos.
- `achievements` 1:N `user_achievements`: catálogo e desbloqueios históricos.
- `profiles` 1:N `xp_events`: ledger de XP permanente.
- `groups` 1:N `feed_posts`; posts 1:N `comments` e `reactions`.

Todos os identificadores do domínio são UUID. Valores financeiros são armazenados em centavos inteiros (`BIGINT`). Datas operacionais usam `TIMESTAMPTZ`.

## 2.1 Diagrama entidade-relacionamento

```mermaid
erDiagram
  AUTH_USERS ||--|| PROFILES : "has"
  PROFILES ||--|| USER_PRIVACY_SETTINGS : "has"
  PROFILES ||--o{ GROUPS : creates
  GROUPS ||--o{ GROUP_MEMBERS : contains
  PROFILES ||--o{ GROUP_MEMBERS : joins
  GROUPS ||--o{ CHALLENGES : organizes
  CHALLENGES ||--|| CHALLENGE_RULES : configures
  CHALLENGES ||--o{ CHALLENGE_MEMBERS : includes
  PROFILES ||--o{ CHALLENGE_MEMBERS : participates
  CHALLENGE_MEMBERS ||--o{ TRANSACTIONS : records
  CHALLENGE_MEMBERS ||--o| CHALLENGE_SCORES : aggregates
  CHALLENGE_MEMBERS ||--o{ SCORE_EVENTS : generates
  ACHIEVEMENTS ||--o{ USER_ACHIEVEMENTS : unlocks
  CHALLENGE_MEMBERS ||--o{ USER_ACHIEVEMENTS : earns
  PROFILES ||--o{ XP_EVENTS : accumulates
  GROUPS ||--o{ FEED_POSTS : has
  CHALLENGES o|--o{ FEED_POSTS : references
  FEED_POSTS ||--o{ COMMENTS : receives
  FEED_POSTS ||--o{ REACTIONS : receives
```

O diagrama usa `AUTH_USERS` como entidade externa gerenciada pelo Supabase Auth. As demais entidades pertencem ao schema `public`.

## 3. Tabelas

| Tabela | Responsabilidade |
|---|---|
| `profiles` | Nome público, avatar, XP total e nível projetados. Não armazena e-mail. |
| `groups` | Grupos privados e seu criador. |
| `group_members` | Participação, papel e saída do grupo. |
| `challenges` | Meta, intervalo, estado e grupo associado. |
| `challenge_rules` | Snapshot JSON versionado da configuração do desafio. |
| `challenge_members` | Participantes explícitos de cada desafio. |
| `transactions` | Ledger financeiro manual, append-oriented, com idempotência e metadados de estorno. |
| `challenge_scores` | Projeção recalculável de pontos e economia líquida. |
| `score_events` | Eventos auditáveis de ganho e penalidade. |
| `achievements` | Catálogo de conquistas metafóricas. |
| `user_achievements` | Conquistas históricas por usuário e desafio. |
| `xp_events` | Ledger de concessões de XP com idempotência. |
| `user_privacy_settings` | Consentimento individual para exposição financeira. |
| `feed_posts` | Publicações associadas a um grupo e, opcionalmente, a um desafio. |
| `comments` | Comentários em publicações. |
| `reactions` | Reações de usuários a publicações. |

### Regras de integridade relevantes

- Montantes financeiros devem ser estritamente positivos e representados em centavos.
- Uma transação depende de uma linha correspondente em `challenge_members`.
- `idempotency_key` é única em transações, eventos de score e eventos de XP.
- `challenge_scores.final_points` é coluna gerada: `max(0, economia + consistência + conquistas - penalidades)`.
- Pontos de economia, consistência e conquistas têm limites de 700, 200 e 100. A penalidade é armazenada como inteiro não negativo, sem teto codificado: a V1.2 aprova intensidade leve, mas não fixa fórmula numérica nem limite máximo.
- A tabela de transações não recebe escrita direta do cliente.
- As tabelas de eventos não têm permissões de escrita para usuários autenticados.
- Exclusões em cadeia não removem histórico financeiro, score, XP ou conquistas.
- A configuração de regras fica em JSON versionado e é escrita apenas por backend confiável.

## 4. Política de acesso (RLS)

RLS fica habilitado em todas as tabelas públicas. Além de políticas por operação, privilégios SQL são concedidos por tabela e, em algumas tabelas, por coluna.

| Entidade | Leitura autenticada | Escrita autenticada |
|---|---|---|
| profiles | Projeção pública segura | Próprio nome/avatar |
| groups | Apenas membros ativos | Criar grupo próprio; administradores editam nome/descrição |
| group_members | Membros ativos do mesmo grupo | Sem DML direto; futura operação backend |
| challenges | Membros do grupo | Gerentes criam; podem editar nome/descrição |
| challenge_rules | Membros do grupo do desafio | Sem DML direto; backend |
| challenge_members | Membros do grupo | Usuário pode aderir a si mesmo enquanto desafio não foi concluído |
| transactions | Apenas o próprio usuário | Sem DML direto; depósitos e retiradas somente pelas RPCs autenticadas da Fase 3 |
| challenge_scores | Apenas o próprio usuário | Sem DML direto; projeção do backend |
| score_events | Apenas o próprio usuário | Sem DML direto; backend |
| achievements | Todos os autenticados | Sem DML de cliente |
| user_achievements | Membros do grupo do desafio | Sem DML de cliente |
| xp_events | Apenas o próprio usuário | Sem DML direto; backend |
| user_privacy_settings | Apenas o próprio usuário | Somente o booleano de consentimento próprio |
| feed_posts | Membros ativos do grupo | Criar/editar/excluir publicação própria no grupo |
| comments | Membros do grupo da publicação | Criar/editar/excluir comentário próprio |
| reactions | Membros do grupo da publicação | Criar/excluir reação própria |

As funções auxiliares em schema `private` usam `SECURITY DEFINER`, `search_path = ''` e nomes qualificados para evitar recursão de políticas ao consultar relacionamentos. O schema `private` não é exposto pela API.

## 5. Privacidade financeira

- `transactions` e `challenge_scores` não revelam valores brutos a outros membros.
- A configuração começa em `show_financial_values = false`.
- A tabela de settings é própria de cada usuário. O trigger registra horário de consentimento e revogação.
- **Ainda não existe endpoint ou view de compartilhamento financeiro com consentimento.** Até a implementação de um mecanismo de projeção seguro, os valores permanecem privados mesmo quando o usuário muda a preferência. Isso evita uma exposição acidental.
- Publicações antigas após revogação ainda dependem de decisão de produto em `OPEN_QUESTIONS.md`.

## 6. Limites deliberados desta migration

- Não há tabela de convites: expiração, uso único e revogação ainda aguardam decisão.
- Não há regras para desistência/remoção de membros no desafio.
- `challenges.timezone_name` é nullable; a regra que escolhe o fuso civil do desafio está pendente.
- As RPCs `record_deposit` e `record_withdrawal` existem; ainda não há RPC para cálculo de pontuação, XP ou ranking.
- Não há view pública de ranking; valores de score e transações continuam privados por padrão.
- Catálogo de conquistas existe, mas critérios e atribuição automática serão definidos na feature de gamificação.

## 7. Desenvolvimento e testes locais

Requisitos: Docker compatível com a API Docker, Supabase CLI e Node.js.

```bash
npm run db:start
npm run db:reset
npm run db:test
```

O comando `db reset` recria o banco local e aplica todas as migrations. Não use `db reset --linked` em produção. O workflow GitHub de testes de banco inicia o stack local, executa pgTAP e o teste de concorrência sem usar credenciais remotas.

## 8. Deploy

Quando um projeto Supabase de desenvolvimento for criado e revisado, vincule o projeto explicitamente pelo seu project ref. Não há project ref nem senha configurados nesta fase. Nunca executar `supabase db push` remoto sem revisão da migration, backup e aprovação expressa.


## 9. Operações financeiras transacionais (Fase 3)

A migration `20261225120000_financial_operations.sql` expõe duas RPCs autenticadas:

- `record_deposit`: registra depósito em centavos inteiros.
- `record_withdrawal`: registra retirada em centavos inteiros somente quando o saldo do ledger permite.

Ambas delegam à função privada `private.record_financial_transaction`, que:

1. Obtém a identidade exclusivamente por `auth.uid()`.
2. Exige participação explícita no desafio e estado `active`.
3. Aceita `occurred_at` somente entre o instante atual e as 24 horas anteriores, e dentro do intervalo do desafio.
4. Usa uma chave de idempotência UUID e rejeita a reutilização da chave com payload diferente.
5. Serializa operações do mesmo participante/desafio bloqueando a linha correspondente em `challenge_members`.
6. Calcula o saldo a partir das transações `posted` e valida a retirada antes do INSERT.
7. Insere no ledger dentro da mesma transação PostgreSQL.

O cliente autenticado recebe EXECUTE apenas nas duas RPCs públicas; a função privada não é executável pelo cliente. INSERT/UPDATE/DELETE direto no ledger continuam bloqueados.

**Contrato de idempotência:** o cliente deve persistir a chave e repetir exatamente o mesmo payload (desafio, tipo, valor, instante e descrição) ao tentar novamente uma solicitação cujo resultado ficou incerto.

**Limites desta entrega:** não calcula penalidade, pontuação, consistência, XP ou projeções de ranking. A fórmula da penalidade e a divisão das etapas continuam pendentes de decisão de produto. Operações de correção/estorno e política para desafios encerrados também não são introduzidas nesta migration.

### Verificação de concorrência

A validação concorrente é automatizada por `supabase/tests/database/financial_operations_concurrency.sh` e executada no workflow de banco após pgTAP. Em duas sessões PostgreSQL independentes, o teste prepara saldo de 10.000 centavos e dispara duas retiradas de 7.000 centavos para o mesmo participante/desafio. Resultado validado na CI: exatamente uma retirada foi confirmada, a outra falhou por saldo insuficiente e o saldo final permaneceu em 3.000 centavos.
