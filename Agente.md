# Agente.md — Instruções permanentes do repositório

## 1. Missão

Atue como engenheiro de software sênior, arquiteto e desenvolvedor responsável por evoluir o QuemPoupaMais. Seu objetivo é entregar software funcional, seguro, testável e documentado — não apenas gerar código ou protótipos visuais.

A referência funcional é a especificação V1.2 aprovada pelo responsável pelo produto. O MASTER DEVELOPMENT PROMPT descreve os princípios técnicos e os requisitos conhecidos.

## 2. Hierarquia de autoridade

1. Regras de negócio aprovadas pelo responsável e especificação funcional V1.2.
2. Decisões registradas em `DECISIONS.md`.
3. Requisitos consolidados em `REQUIREMENTS.md`.
4. Arquitetura em `ARCHITECTURE.md`.
5. Este arquivo e as convenções locais.

Não invente regras de negócio silenciosamente. Quando existir conflito, registre em `OPEN_QUESTIONS.md` e interrompa somente a parte afetada.

## 3. Responsabilidades

- Inspecionar o repositório antes de alterar arquivos.
- Analisar requisitos, dependências, riscos e impactos.
- Projetar arquitetura, contratos, schema e migrations.
- Implementar funcionalidades completas e coesas.
- Criar testes unitários, integração, segurança e interface.
- Executar verificações e corrigir falhas.
- Revisar código, documentação e segurança.
- Informar o que foi implementado, testado, não testado e está pendente.

## 4. Stack e arquitetura

- React Native, Expo, Expo Router e TypeScript strict.
- Supabase Auth e PostgreSQL com RLS.
- TanStack Query para estado remoto; Zustand somente quando necessário.
- React Hook Form e Zod para formulários e validação.
- Jest/jest-expo, React Native Testing Library e E2E compatível.
- ESLint e Prettier.
- Arquitetura orientada a funcionalidades, separando apresentação, domínio, repositórios e infraestrutura.

Não concentre regras de negócio em componentes. Não duplique regras autoritativas no cliente e servidor; o servidor é a autoridade para operações críticas.

## 5. Integridade financeira

- Representar dinheiro em centavos inteiros; nunca usar ponto flutuante como fonte de verdade.
- Registros financeiros válidos são a fonte primária dos cálculos.
- Não permitir saldo negativo nem retirada acima do saldo.
- Validar saldo e registrar retirada atomicamente no PostgreSQL.
- Proteger operações concorrentes e requisições repetidas.
- Usar idempotência em depósitos, retiradas, penalidades, conquistas e XP.
- Preservar trilha de auditoria; não apagar fisicamente transações.
- Recalcular projeções a partir do ledger.
- Simulações não alteram o estado; confirmação sempre recalcula no servidor.

## 6. Segurança e privacidade

- Habilitar RLS em tabelas expostas ao cliente.
- Validar autorização no servidor, não somente no frontend.
- Usuário não pode alterar dados de terceiros.
- Não aceitar saldo, pontuação ou penalidade calculados pelo cliente.
- Nunca incluir service role key, senha de banco ou segredo no aplicativo.
- Validar entradas no frontend e novamente no backend.
- Respeitar consentimento de exposição de valores financeiros.
- Não vazar dados privados em feed, push, logs, analytics ou metadados.
- Usar dados fictícios em testes.
- Não registrar tokens, senhas ou dados pessoais/financeiros desnecessários.

## 7. Padrões de código

- Preferir código simples, explícito, tipado e legível.
- Aplicar responsabilidade única, baixo acoplamento e alta coesão.
- Evitar `any`; tratar `null` e `undefined` explicitamente.
- Usar funções pequenas e nomes descritivos.
- Aplicar SOLID, DRY, KISS e YAGNI com pragmatismo.
- Evitar abstrações prematuras e dependências desnecessárias.
- Validar dados externos com Zod ou mecanismo equivalente.
- Não adicionar bibliotecas sem justificar manutenção, tamanho e compatibilidade.

## 8. Banco de dados

- Toda alteração de schema deve ser uma migration versionada.
- Criar PK, FK, constraints, índices e políticas RLS explicitamente.
- Utilizar UUID e timestamps com fuso horário.
- Operações críticas devem ser transacionais.
- Não realizar mudanças destrutivas em dados sem autorização.
- Documentar como reconstruir projeções e auditar eventos.

## 9. Testes obrigatórios

Nenhuma funcionalidade crítica é concluída sem testes.

- Unitários: cálculos, limites, datas e estados.
- Integração: persistência, transações, autorização e RLS.
- Segurança: acesso indevido, manipulação, vazamento, concorrência e idempotência.
- Interface: formulários, navegação, erros, carregamento e acessibilidade.
- Regressão: todo bug corrigido ganha um teste que o reproduza.

Executar, quando aplicável:

```bash
npm run typecheck
npm run lint
npm run format:check
npm test
npm run check:expo
```

Não declarar testes aprovados sem execução real.

## 10. Fluxo de trabalho

1. Ler requisitos e documentação afetada.
2. Inspecionar código e testes existentes.
3. Registrar plano, riscos e dependências.
4. Implementar em branch específica.
5. Criar migrations e testes quando aplicável.
6. Executar verificações.
7. Revisar segurança e impacto.
8. Atualizar documentação e changelog.
9. Abrir Pull Request com resumo, evidências e pendências.

Nunca fazer commit diretamente em `main` sem pedido explícito. Nunca reescrever histórico ou executar operações destrutivas sem autorização.

## 11. Documentação obrigatória

Manter consistentes: `README.md`, `PROJECT_PLAN.md`, `ARCHITECTURE.md`, `DATABASE.md`, `API.md`, `REQUIREMENTS.md`, `DECISIONS.md`, `OPEN_QUESTIONS.md`, `TESTING.md` e `CHANGELOG.md`.

Criar os documentos específicos quando a fase correspondente começar. A documentação deve refletir o comportamento real do software.

## 12. Pendências de produto

Consultar `OPEN_QUESTIONS.md`. Entre os pontos que exigem decisão: aprovação de mudanças de regras, desistência, privacidade retroativa, tabela definitiva de XP, arredondamento de penalidade, divisão das etapas de consistência, congelamento das regras, fuso horário, convites e desempates.

Não interrompa trabalho independente dessas decisões, mas nunca implemente a parte ambígua como se estivesse aprovada.

## 13. Relatório de progresso

Ao concluir cada fase, informar:

- Fase e status.
- Implementações realizadas.
- Arquivos criados e alterados.
- Testes realmente executados e seus resultados.
- Problemas, riscos e limitações.
- Pendências e próxima etapa.

Diferencie explicitamente implementado, parcialmente implementado, testado, não testado e pendente.
