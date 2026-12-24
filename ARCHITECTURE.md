# Arquitetura — QuemPoupaMais

## 1. Visão

Aplicativo mobile React Native + Expo, com backend Supabase/PostgreSQL. O cliente apresenta e coleta dados; regras financeiras, autorização definitiva e consolidação de pontuação são garantidas pelo banco/backend.

## 2. Stack proposta

- Mobile: React Native, Expo, TypeScript, Expo Router.
- Dados remotos/cache: TanStack Query.
- Estado local global: Zustand somente quando necessário.
- Formulários: React Hook Form + Zod.
- Backend: Supabase Auth, PostgreSQL, RLS e Realtime quando necessário.
- Operações transacionais: funções PostgreSQL; Edge Functions somente quando houver necessidade concreta.
- Testes: Jest ou Vitest conforme compatibilidade, React Native Testing Library e ferramenta E2E compatível.
- Qualidade: ESLint, Prettier, TypeScript strict.
- Infraestrutura: GitHub, Supabase CLI e migrations versionadas.

Versões serão fixadas após validação de compatibilidade na Fase 1, não presumidas nesta fase.

## 3. Organização por funcionalidades

```text
src/
  app/
    (auth)/
    (tabs)/
    groups/
    challenges/
    profile/
  features/
    authentication/
    users/
    groups/
    challenges/
    transactions/
    scoring/
    penalties/
    achievements/
    experience/
    leaderboard/
    feed/
    incentives/
  shared/
    components/
    hooks/
    utils/
    constants/
    types/
    validation/
  infrastructure/
    supabase/
    repositories/
    services/
  theme/
  tests/
    unit/
    integration/
    e2e/
supabase/
  migrations/
  tests/
docs/
```

## 4. Limites de responsabilidade

- Apresentação: componentes, navegação e estados visuais. Não calcula saldo nem pontuação.
- Domínio: regras puras, tipos e validações de negócio testáveis.
- Repositórios: persistência e consultas.
- Infraestrutura: cliente Supabase e integrações.
- Backend: autorização, integridade, transações e operações críticas.

Não duplicar regras autoritativas no cliente. O cliente pode apresentar estimativas; o backend recalcula com estado atual no momento da confirmação.

## 5. Fluxo financeiro

1. Usuário autenticado solicita depósito ou simulação de retirada.
2. Backend valida identidade, participação, estado e período do desafio.
3. Retirada e validação de saldo ocorrem atomicamente no PostgreSQL, protegendo concorrência.
4. Ledger de transações é a fonte primária; valores em centavos inteiros.
5. Eventos de score/penalidade e projeções são derivados de forma auditável e idempotente.
6. Leituras respeitam RLS e preferências de privacidade.

Não armazenar saldo duplicado como verdade independente. Projeções podem ser mantidas se houver mecanismo de reconstrução.

## 6. Modelo inicial de dados

- `auth.users`: identidade gerida pelo Supabase Auth.
- `profiles`: dados públicos, XP, nível e preferências.
- `groups`: grupos privados.
- `group_members`: associação e papel no grupo.
- `challenges`: desafios e período.
- `challenge_members`: participantes e estado no desafio.
- `challenge_rules`: parâmetros versionados do desafio.
- `transactions`: ledger de depósitos/retiradas em centavos.
- `challenge_scores`: projeção de pontuação por participante/desafio.
- `score_events`: eventos de pontos e penalidades.
- `achievements`: catálogo de conquistas.
- `user_achievements`: conquistas históricas por usuário/desafio.
- `xp_events`: ledger de XP com idempotência.
- `feed_posts`, `comments`, `reactions`: camada social.
- `user_privacy_settings`: consentimento e preferências de exposição.

Todos os IDs de domínio serão UUID; timestamps com fuso horário; FKs, constraints e índices serão adicionados nas migrations.

## 7. Segurança

- RLS habilitado em toda tabela exposta pelo cliente.
- Políticas verificam associação atual ao grupo/desafio e papel autorizado.
- Usuário não altera registros de terceiros.
- Regras e pontuação não são aceitas do cliente como autoridade.
- Service role key nunca vai ao aplicativo.
- Operações sensíveis executadas por funções transacionais com privilégios mínimos.
- Dados financeiros ocultos não aparecem em feed, notificações, logs ou metadados públicos.
- Segredos apenas em ambiente seguro; `.env.example` contém placeholders.

## 8. Decisões a detalhar antes da implementação

Consulte `DECISIONS.md` e `OPEN_QUESTIONS.md`. Em particular: limites das etapas de consistência, divisão do calendário, política para retirada após conquista, consentimento retroativo e XP definitivo.


## Banco de dados — primeira versão

O modelo relacional e os limites iniciais de autorização estão descritos em `DATABASE.md`. A migration inicial fica em `supabase/migrations`; RLS está habilitado em todas as tabelas públicas e privilégios são concedidos por operação/coluna. Dados financeiros, score e XP não são graváveis diretamente pelo cliente. Veja também os testes pgTAP em `supabase/tests/database`.
