# Project Plan — QuemPoupaMais

## Estado atual

Fase 0 — planejamento. O repositório foi inspecionado em 24/12/2026.

- Repositório: `MayckAguiar01/QuemPoupamais`
- Branch padrão: `main`
- Árvore inicial: somente `README.md`
- Commit inicial: `2eda30e220f15c5d163dc6b1e495e829a3854d6e`
- Nenhum código de aplicativo, configuração, migration ou teste encontrado.
- Permissão de leitura e escrita do conector GitHub confirmada.

## Objetivo

Construir aplicativo mobile de economia gamificada entre amigos, mantendo a especificação funcional V1.2 como autoridade para regras do produto.

## Plano de execução

### Fase 0 — Inspeção e planejamento
- [x] Inspecionar raiz e árvore recursiva do repositório.
- [x] Ler README e commit inicial.
- [x] Registrar arquitetura proposta.
- [x] Registrar requisitos conhecidos.
- [x] Registrar decisões técnicas e questões em aberto.
- [ ] Obter e validar o documento integral da especificação funcional V1.2 separadamente, caso não esteja incorporado ao material de referência.
- [ ] Revisar este planejamento com o responsável.

### Fase 1 — Fundação do aplicativo
- Conferir documentação oficial e compatibilidade das versões de Expo, React Native, TypeScript e Expo Router.
- Inicializar projeto Expo com TypeScript strict.
- Adicionar lint, formatação, testes e scripts.
- Configurar variáveis de ambiente e exemplos seguros.
- Validar execução, typecheck, lint e testes.

### Fase 2 — Banco e autorização
- Desenhar ERD e schema PostgreSQL.
- Criar migrations.
- Implementar constraints, índices e RLS.
- Testar isolamento entre usuários e grupos.

### Fase 3 — Identidade e grupos
- Autenticação, perfil, grupos privados, convites e membros.

### Fase 4 — Desafios
- Criação, participação, metas, datas, estados e regras configuráveis.

### Fase 5 — Registros financeiros
- Depósitos e retiradas manuais, ledger imutável, validações e concorrência.

### Fase 6 — Gamificação
- Pontuação, consistência, conquistas, penalidades, XP e ranking.

### Fase 7 — Social e incentivos
- Feed, comentários, reações, privacidade e incentivos.

### Fase 8 — Qualidade e entrega
- Testes E2E, segurança, acessibilidade, observabilidade, documentação e preparação para publicação.

## Critérios de saída da Fase 0

- Arquitetura e limites de módulos descritos.
- Requisitos rastreáveis.
- Modelo inicial de dados definido.
- Riscos registrados.
- Questões de produto não resolvidas explicitadas.
- Nenhuma regra ambígua implementada silenciosamente.
