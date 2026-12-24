# QuemPoupaMais

Aplicativo mobile de economia pessoal gamificada entre amigos.

## Objetivo

Permitir que grupos privados criem desafios de economia, registrem depósitos e retiradas manualmente e acompanhem progresso, pontuação e conquistas sem integração bancária na primeira versão.

## Estado do projeto

O repositório está na **Fase 0 — inspeção e planejamento**. A arquitetura e os requisitos iniciais estão documentados; a configuração do aplicativo e o banco de dados ainda não foram implementados.

## Documentação

- [Plano do projeto](PROJECT_PLAN.md)
- [Arquitetura](ARCHITECTURE.md)
- [Requisitos](REQUIREMENTS.md)
- [Decisões técnicas](DECISIONS.md)
- [Questões em aberto](OPEN_QUESTIONS.md)

## Stack prevista

- React Native, Expo, TypeScript e Expo Router
- Supabase Auth e PostgreSQL
- TanStack Query; Zustand somente quando necessário
- React Hook Form e Zod
- Jest/Vitest e React Native Testing Library

As versões e compatibilidades serão verificadas na Fase 1 antes da instalação.

## Princípios

Segurança desde o início, regras financeiras no servidor, valores monetários em centavos inteiros, RLS, migrations versionadas, idempotência e testes das regras críticas.

## Especificação de referência

MASTER DEVELOPMENT PROMPT v1.0 e especificação funcional V1.2 fornecidos pelo responsável pelo produto.
