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
