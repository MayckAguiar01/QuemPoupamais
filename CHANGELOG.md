# Changelog

Todas as mudanças relevantes do projeto serão registradas aqui.

## 0.1.0 — 2026-12-24

- Inspeção do repositório e documentação da Fase 0.
- Criada branch `feat/phase-1-foundation`.
- Adicionada fundação Expo SDK 58, Expo Router e TypeScript strict.
- Configurados ESLint, Prettier, Jest e testes iniciais.
- Adicionadas instruções permanentes de agente e fluxo de contribuição.
- Corrigida configuração TypeScript 6 após falha TS5101 identificada pela CI.
- Verificação Expo SDK 58, typecheck e ESLint passaram na execução inicial da CI.
- CI apontou dois arquivos fora do padrão Prettier; correção e nova execução registradas nesta branch.


## Fase 2 — 2026-12-24

- Criada migration inicial com 16 tabelas do domínio.
- Implementadas chaves, constraints, índices, tipos e triggers de perfil/consentimento/grupo.
- Ativada RLS em todas as tabelas públicas, com políticas e privilégios mínimos.
- Adicionados testes pgTAP de integridade do schema e isolamento de usuários.
- Adicionado ambiente local Supabase e workflow de teste do banco.
- Primeira execução local confirmou aplicação da migration e aprovação dos 13 testes RLS; corrigido o teste de existência de colunas após verificar o retorno textual do pgTAP.

- Removido teto de 20 pontos para penalidades, pois a V1.2 aprova intensidade leve, mas não define fórmula nem limite numérico.


## [Unreleased] — Fase 3: operações financeiras

- Adicionadas RPCs autenticadas `record_deposit` e `record_withdrawal`.
- Adicionada serialização por participante/desafio para impedir retiradas concorrentes acima do saldo.
- Adicionadas validações de participação, desafio ativo, janela retroativa de 24 horas e período do desafio.
- Adicionada idempotência com rejeição de reutilização de chave para payload diferente.
- Adicionados testes pgTAP para os fluxos financeiros e suas condições de erro (79 verificações da suíte de banco aprovadas na CI).
- Adicionado teste de integração com duas sessões PostgreSQL para validar retiradas concorrentes; uma operação foi confirmada, a outra rejeitada e o saldo final permaneceu não negativo.
- CI e Database Tests aprovados para a entrega.
- Penalidade, score, XP, estorno e projeções continuam fora do escopo desta entrega.
