# Registro de Decisões Técnicas — QuemPoupaMais

## D-001 — Stack inicial
**Status:** proposta aprovada pela referência técnica; versões pendentes de verificação.

React Native, Expo, TypeScript, Expo Router, TanStack Query, Zustand quando necessário, React Hook Form, Zod, Supabase e PostgreSQL. Verificar compatibilidade e versões atuais antes de instalar.

## D-002 — Organização por funcionalidades
**Status:** adotada como direção arquitetural.

Separar apresentação, domínio, persistência, infraestrutura, validação e autorização.

## D-003 — Valores monetários
**Status:** definido.

Armazenar valores em centavos inteiros, nunca ponto flutuante.

## D-004 — Ledger como fonte primária
**Status:** definido.

Registros financeiros são a fonte dos cálculos; saldo e ranking são projeções reconstruíveis. Não apagar fisicamente registros financeiros.

## D-005 — Regras financeiras no servidor
**Status:** definido.

Saldo, retiradas, pontuação e autorização devem ser validados no backend. O cliente nunca é fonte autoritativa.

## D-006 — Operações críticas atômicas e idempotentes
**Status:** definido.

Retirada deve validar saldo e registrar a operação na mesma transação. Eventos recebem chave de idempotência.

## D-007 — Privacidade padrão
**Status:** definido em princípio.

Valores financeiros ocultos por padrão no feed; exposição requer consentimento individual explícito.

## D-008 — Identificadores e datas
**Status:** definido.

UUID para entidades de domínio e timestamps com fuso horário.

## D-009 — Nenhuma integração bancária na V1
**Status:** definido.

Registros manuais apenas.

## D-010 — Sem implementação de regra ambígua
**Status:** obrigatório.

Questões de produto em aberto permanecem documentadas. Configuração provisória só quando não alterar resultado de negócio e estiver segura.


## D-011 — RLS por recurso e privilégio mínimo
**Status:** adotado na migration inicial.

Todas as tabelas do schema público têm RLS. Grants são concedidos por operação e, quando necessário, por coluna. Operações críticas do ledger financeiro, score e XP não são graváveis diretamente pelo cliente autenticado.

## D-012 — Projeções de ranking e consentimento
**Status:** adotado na primeira versão do banco.

Transações e pontuações detalhadas ficam visíveis apenas ao próprio usuário. O ranking público deverá usar um endpoint/projeção que respeite privacidade individual; não será liberada leitura direta das colunas financeiras. Consentimento é inicialmente falso e tem timestamps auditados por trigger. Até existir uma projeção segura, ativar a preferência não libera os valores por leitura direta.

## D-013 — Fuso civil do desafio
**Status:** pendente.

O campo `challenges.timezone_name` fica nullable até que o responsável defina a origem do fuso horário e a regra para consistência por dia civil.


## D-014 — Penalidade V1.2 sem fórmula numérica presumida
**Status:** regra qualitativa aprovada; parâmetros numéricos pendentes.

A penalidade deve ter intensidade leve, ser proporcional ao valor retirado e aumentar conforme a recorrência. A fórmula, o arredondamento e eventual teto não foram definidos numericamente na V1.2 disponível. O banco não deve impor um teto arbitrário; o campo de projeção aceita inteiro não negativo até aprovação da regra.
