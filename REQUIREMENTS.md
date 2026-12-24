# Requisitos — QuemPoupaMais

## Fonte e autoridade

Este documento consolida os requisitos do MASTER DEVELOPMENT PROMPT v1.0 recebido. A especificação funcional V1.2 é a autoridade final para regras de negócio. Divergências ou lacunas devem ser registradas, nunca resolvidas silenciosamente.

## Funcionalidades

### Conta e perfil
- Cadastro, login e recuperação de senha.
- Perfil público, XP permanente, nível e preferências.

### Grupos e desafios
- Criar grupos privados.
- Convidar e gerenciar participantes.
- Criar desafios financeiros com metas, datas e regras.
- Participar, acompanhar e encerrar desafios.

### Registros financeiros
- Lançamento manual de depósitos e retiradas.
- Sem integração bancária nem comprovação automática na V1.
- Economia líquida = depósitos válidos menos retiradas válidas.
- Valores inteiros em centavos; valores zero/negativos rejeitados.
- Não utilizar saldo anterior ao desafio.
- Retirada não pode superar saldo disponível.
- Registro retroativo limitado a 24 horas, dentro do período e estado permitido.
- Histórico preservado; operações críticas atômicas e idempotentes.

### Pontuação
- Máximo bruto de 1.000 pontos: economia 700, consistência 200 e conquistas 100.
- Economia: dez marcos de 70 pontos, progresso limitado a 100%.
- Consistência: quatro etapas de 50 pontos, com depósitos em pelo menos dois dias civis e intervalo mínimo de 48 horas.
- Conquistas: 50% e 100% da meta, 50 pontos cada; históricas.
- Penalidade V1.2: intensidade leve, com perda adicional pequena, proporcional ao valor retirado e crescente conforme recorrência. Fórmula numérica, arredondamento e eventual teto ainda não estão definidos; não codificar valores presumidos.
- Pontuação final = máximo entre zero e pontuação bruta menos penalidades.
- XP permanente não participa do ranking.
- Ranking: pontos totais, consistência, economia líquida e número de conquistas.

### Retiradas
- Antes da confirmação, simular valor, equivalência configurável em itens de consumo, saldo atual/projetado, marcos perdidos, penalidade e pontuação projetada.
- Simulação não altera dados.
- Backend recalcula no momento da confirmação.
- Não afirmar que equivalência representa consumo real.

### Conquistas e privacidade
- Conquistas com nomes metafóricos.
- Valores ocultos por padrão no feed.
- Consentimento individual explícito, revogável e específico.
- Revogação impede novas exposições; tratamento de publicações antigas ainda requer decisão.
- Nunca expor valores privados em push, logs públicos ou metadados.

### Feed e incentivos
- Atividades, conquistas, marcos, mudanças de ranking, reações, comentários e sugestões.
- Incentivo competitivo só promete ultrapassagem quando cálculo e desempate garantirem o resultado.
- Mensagens respeitosas, sem humilhação, pressão excessiva, empréstimos ou mecânicas compulsivas.

## Requisitos não funcionais

- Modularidade e separação de responsabilidades.
- TypeScript strict e validação de entradas também no servidor.
- PostgreSQL RLS e autorização no backend.
- Transações, constraints, índices, UUIDs, timestamps com fuso.
- Auditoria e preservação do histórico financeiro.
- Idempotência em eventos críticos.
- Testes unitários, integração, segurança, interface e regressão.
- Acessibilidade, feedback compreensível e estados de carregamento/erro.
- Documentação atualizada conforme o comportamento real.

## Critérios de aceite resumidos

A V1 deve permitir conta, grupos, convites, desafios, depósitos, retiradas, saldo não negativo, cálculo correto, pontuação/penalidades, conquistas históricas, XP, ranking, feed com privacidade, incentivos, encerramento e preservação dos resultados, com testes críticos aprovados.

## Não escopo da V1

- Integração bancária.
- Comprovação automática de depósitos.
- Recompensas aleatórias ou mecânicas compulsivas.
