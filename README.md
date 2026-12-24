# QuemPoupaMais

Aplicativo mobile de economia gamificada entre amigos. O objetivo é tornar desafios de economia em grupo simples, transparentes e seguros.

## Estado do projeto

- **Fase 0 — inspeção e planejamento:** concluída com a documentação inicial registrada.
- **Fase 1 — fundação:** estrutura Expo, TypeScript, qualidade e testes adicionados na branch `feat/phase-1-foundation`.
- **Validação local:** pendente. O conector GitHub permite editar o repositório, mas não executa `npm install`, Expo ou testes no ambiente do desenvolvedor.

## Stack

- React Native + Expo SDK 58 + TypeScript.
- Expo Router para navegação baseada em arquivos.
- Supabase Auth + PostgreSQL para backend.
- TanStack Query, Zustand (somente quando necessário), React Hook Form e Zod serão introduzidos conforme as features.
- Jest, jest-expo e React Native Testing Library.
- ESLint, Prettier e TypeScript strict.

A versão do Expo SDK foi selecionada conforme a documentação e o template oficial consultados em 24/12/2026. SDK 58 requer Node LTS compatível (22.13 ou superior na linha 22; consulte os requisitos da documentação antes de instalar).

## Começar

```bash
npm install
npm run check
npm start
```

Para Android: `npm run android`. Para iOS: `npm run ios`. Para web: `npm run web`.

## Configuração do Supabase

Copie `.env.example` para `.env.local` quando um projeto Supabase for criado e preencha somente URL e publishable key. Nunca coloque a secret key ou senha do banco no aplicativo. RLS deve proteger todas as tabelas acessadas pelo cliente.

## Banco de dados

Consulte [DATABASE.md](DATABASE.md). O schema usa migrations versionadas e RLS; os testes SQL são executados com Supabase CLI e pgTAP.

## Documentação do projeto

- [Instruções permanentes para agentes](Agente.md)
- [Plano de desenvolvimento](PROJECT_PLAN.md)
- [Arquitetura](ARCHITECTURE.md)
- [Requisitos](REQUIREMENTS.md)
- [Decisões técnicas](DECISIONS.md)
- [Questões em aberto](OPEN_QUESTIONS.md)
- [Como contribuir](CONTRIBUTING.md)
- [Estratégia de testes](TESTING.md)
- [Histórico de alterações](CHANGELOG.md)

## Escopo da primeira versão

Grupos privados, convites, desafios, lançamentos manuais de depósitos e retiradas, economia líquida, pontuação, penalidades leves, conquistas, XP, ranking, feed social e privacidade configurável. Não haverá integração bancária nem comprovação automática de depósitos na V1.

## Regra de produto

A especificação funcional V1.2 prevalece sobre qualquer interpretação do agente. Ambiguidades devem ser registradas em `OPEN_QUESTIONS.md`, sem inventar regras silenciosamente.
