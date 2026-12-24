# Estratégia de testes

## Aplicativo

- `npm test`: executa a suíte Jest.
- `npm run test:watch`: modo interativo.
- `npm run test:coverage`: cobertura.
- `npm run typecheck`: verificação TypeScript.
- `npm run lint`: ESLint.
- `npm run format:check`: verifica formatação.
- `npm run check:expo`: confere compatibilidade de pacotes Expo.
- `npm run check`: typecheck, lint, formatação e testes.

## Banco de dados

Requer Docker e Supabase CLI:

```bash
npm run db:start
npm run db:reset
npm run db:test
```

Os testes pgTAP ficam em `supabase/tests/database`. Eles verificam as entidades, RLS nas tabelas públicas, isolamento de grupos privados, leitura privada do ledger e bloqueio de escrita direta em tabelas financeiras e de XP.

O workflow `.github/workflows/database-tests.yml` inicia o Supabase local no runner e executa pgTAP. Não conecta a nenhum projeto remoto.

## Camadas

### Unitários
Regras puras e determinísticas: valores monetários, economia líquida, marcos, consistência, conquistas, penalidades, XP e desempates.

### Integração
Supabase, migrations, RLS, fluxos de grupo/desafio, transações, idempotência, concorrência e privacidade.

### Interface
React Native Testing Library para navegação, formulários, estados vazios, erros, carregamento e confirmação de operações.

### E2E
Fluxos críticos em dispositivo/emulador com dados descartáveis e ambiente isolado.

## Regras

- Toda correção deve incluir teste de regressão.
- Testes financeiros devem cobrir limites, valores inválidos, repetição e concorrência.
- Nunca usar dados financeiros reais.
- Nunca declarar teste aprovado sem execução real.
