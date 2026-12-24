# Questões em Aberto — QuemPoupaMais

Estas questões precisam de decisão do responsável pelo produto antes da implementação das regras afetadas. O desenvolvimento independente pode continuar.

1. **Alteração das regras do desafio:** quem pode propor, aprovar e efetivar alterações? Alterações afetam desafios em andamento ou apenas novos?
2. **Desistência:** quais estados, efeitos no ranking, saldo, histórico, XP e conquistas?
3. **Privacidade retroativa:** quando o consentimento de exposição é revogado, publicações antigas são editadas, removidas ou mantidas sem valores? Qual o comportamento de caches e notificações já entregues?
4. **XP definitivo:** tabela de concessão, progressão de nível, limites, eventos elegíveis e política contra farming.
5. **Fórmula da penalidade leve:** a V1.2 define intensidade leve, proporcional ao valor retirado e crescente conforme recorrência, mas não fixa fórmula numérica, arredondamento nem teto. Aprovar esses parâmetros antes da implementação do cálculo.
6. **Etapas de consistência:** regra exata para dividir desafio em quatro etapas quando duração não é divisível por quatro; limites inclusivos/exclusivos, fuso horário e depósitos nos limites.
7. **Conquistas e retiradas posteriores:** conquista histórica não é removida; confirmar se os 50 pontos competitivos permanecem mesmo se o progresso cair.
8. **Parâmetros do desafio:** quais parâmetros são congelados ao início e quais podem mudar?
9. **Fuso horário:** fuso do desafio é definido pelo criador, pelo grupo ou pelo sistema? Como tratar mudança de fuso durante o desafio?
10. **Convites:** expiração, uso único, revogação e limite de participantes.
11. **Desempates:** confirmar ordem completa e como tratar empate persistente após número de conquistas.
12. **Desafio encerrado:** política para lançamentos tardios, correções administrativas e reabertura.

## Premissas que não podem ser decididas pelo agente

Não definir os pontos acima como regras definitivas sem aprovação. Implementar apenas módulos não dependentes dessas escolhas.
