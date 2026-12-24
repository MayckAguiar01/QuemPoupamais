# Project Plan — QuemPoupaMais

## Estado atual em 24/12/2026

- Repositório: `MayckAguiar01/QuemPoupamais`
- Branch de trabalho: `feat/phase-2-database`
- Branch padrão: `main`
- Commit inicial: `2eda30e220f15c5d163dc6b1e495e829a3854d6e`
- Árvore inicial: somente `README.md`, sem código, configuração, migrations ou testes.
- Permissão de leitura e escrita confirmada pelo conector GitHub.

## Fase 0 — Inspeção e planejamento

**Status: concluída.**

- [x] Inspecionar raiz e árvore recursiva do repositório.
- [x] Ler README e commit inicial.
- [x] Registrar arquitetura proposta.
- [x] Consolidar os requisitos disponíveis no MASTER DEVELOPMENT PROMPT v1.0.
- [x] Registrar decisões técnicas e questões em aberto.
- [x] Preparar documentação para revisão.

**Limitação:** o material recebido contém o MASTER DEVELOPMENT PROMPT v1.0, que referencia a especificação funcional V1.2 e reproduz regras centrais; o arquivo integral independente da V1.2 não foi localizado no repositório. Antes de implementar regras competitivas complexas, o documento integral deve ser conferido.

## Fase 1 — Fundação do aplicativo

**Status: estrutura criada; validação de execução pendente.**

- [x] Adicionar package manifest baseado no template oficial Expo SDK 58.
- [x] Configurar Expo Router e TypeScript strict.
- [x] Criar tela inicial temporária para verificar o bootstrap.
- [x] Configurar ESLint, Prettier e Jest.
- [x] Adicionar testes iniciais de unidade e componente.
- [x] Adicionar exemplo de variáveis de ambiente e regras de Git ignore.
- [x] Adicionar workflow inicial de CI.
- [ ] Executar instalação de dependências e gerar `package-lock.json`.
- [ ] Executar typecheck, lint, formatação e testes novamente após correção TypeScript.
- [x] Corrigir TS5101 removendo a opção baseUrl obsoleta no TypeScript 6.
- [x] Verificação Expo: dependências reconhecidas como compatíveis pelo Expo SDK 58.
- [x] TypeScript strict e ESLint passaram na primeira execução da CI após ajuste do TS5101.
- [ ] Corrigir formatação detectada pelo Prettier em jest.config.js e tsconfig.json e repetir a suíte completa.
- [ ] Confirmar execução no Android e/ou dispositivo com Expo Go.
- [ ] Ajustar divergências encontradas pela validação real.

## Fase 2 — Banco e autorização

**Status: schema e migration aplicados no PostgreSQL local da CI; testes RLS passaram; ajuste e nova execução do teste de integridade em andamento.**

- A aplicação da migration `20261224220000_initial_schema.sql` foi concluída no stack Supabase local da CI.
- Os 13 testes de autorização/isolamento passaram na primeira execução.
- O teste de integridade foi ajustado: as duas verificações `has_column()` agora são asserções pgTAP independentes (19 verificações planejadas no total).
- A CI também apontou uma chave de configuração de Auth obsoleta; atualizada para `auth.email.enabled`.

- [x] Modelar entidades relacionais e FKs.
- [x] Criar migration versionada para o schema inicial.
- [x] Definir constraints, índices e tipos.
- [x] Habilitar RLS e grants por operação/coluna.
- [x] Não codificar teto ou fórmula numérica de penalidade ainda não aprovada.
- [x] Criar testes pgTAP para schema e isolamento de usuários.
- [x] Documentar matriz de acesso e limites em DATABASE.md.
- [x] Executar `supabase db reset`: migration aplicada com sucesso na CI.
- [x] Executar os testes RLS: 13 verificações passaram na primeira execução.
- [ ] Confirmar a nova execução completa do teste de integridade e da suíte pgTAP.
- [ ] Corrigir eventuais erros de SQL/política identificados na execução.
- [ ] Gerar e revisar tipos TypeScript a partir do schema validado.
- [ ] Revisar e aprovar decisões de produto que continuam em OPEN_QUESTIONS.md.

## Fase 3 — Identidade e grupos

- Autenticação, perfil, grupos privados, convites e membros.

## Fase 4 — Desafios

- Criação, participação, metas, datas, estados e regras configuráveis.

## Fase 5 — Registros financeiros

- Depósitos e retiradas manuais, ledger imutável, validações e concorrência.

## Fase 6 — Gamificação

- Pontuação, consistência, conquistas, penalidades, XP e ranking.

## Fase 7 — Social e incentivos

- Feed, comentários, reações, privacidade e incentivos.

## Fase 8 — Qualidade e entrega

- Testes E2E, segurança, acessibilidade, observabilidade, documentação e preparação para publicação.
