# Estratégia de testes

## Comandos

- `npm test`: executa a suíte Jest.
- `npm run test:watch`: modo interativo.
- `npm run test:coverage`: cobertura.
- `npm run typecheck`: verificação TypeScript.
- `npm run lint`: ESLint.
- `npm run format:check`: verifica formatação.
- `npm run check:expo`: confere compatibilidade de pacotes Expo.
- `npm run check`: typecheck, lint, formatação e testes.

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
- Nunca declarar teste executado sem ter executado.
