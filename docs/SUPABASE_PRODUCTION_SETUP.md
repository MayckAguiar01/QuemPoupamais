# Supabase de produção — provisionamento

Este runbook acompanha o card [#9](https://github.com/MayckAguiar01/QuemPoupamais/issues/9). Ele prepara o provisionamento e o vínculo do Supabase sem aplicar migrations nem importar dados.

## Estado

- [x] Revisar a configuração Supabase local e as variáveis públicas do Expo.
- [x] Confirmar que `.env` e `.env.*` são ignorados pelo Git, mantendo apenas arquivos de exemplo.
- [x] Criar este procedimento sem registrar credenciais.
- [ ] Confirmar organização Supabase, região e plano.
- [ ] Criar o projeto remoto de produção.
- [ ] Registrar somente o project ref (identificador não secreto) neste repositório.
- [ ] Configurar Auth e URLs finais.
- [ ] Configurar variáveis/secrets nos ambientes apropriados.
- [ ] Autenticar a CLI e vincular o projeto.
- [ ] Definir e testar backup/restauração e monitoramento.
- [ ] Verificar que o projeto remoto continua sem migrations.

## Decisões de provisionamento pendentes

| Item | Proposta inicial | Confirmação |
|---|---|---|
| Nome | `quemoupamais-prod` | Pendente |
| Região | South America (São Paulo), por proximidade da operação no Brasil | Pendente |
| Organização | Organização controlada pelo proprietário do produto | Informar/selecionar no painel |
| Plano | Escolher após avaliar orçamento, disponibilidade regional, retenção e recursos de backup | Pendente |
| Staging | Projeto separado, sem dados pessoais reais | Definir se será criado agora ou em etapa própria |
| Produção | Projeto exclusivo; nunca compartilhar credenciais com staging/dev | Obrigatório |

Não criar o projeto em uma organização presumida, não contratar plano pago sem aprovação e não registrar senha, token, connection string ou chave secreta neste arquivo.

## Variáveis por ambiente

O aplicativo Expo pode receber somente valores públicos:

- `EXPO_PUBLIC_SUPABASE_URL`
- `EXPO_PUBLIC_SUPABASE_PUBLISHABLE_KEY`

Manter valores diferentes para desenvolvimento, preview/staging e produção. Não reutilizar credenciais entre projetos. A chave publishable/anon é destinada ao cliente e depende de RLS correto.

Credenciais privilegiadas (service role/secret key, senha do banco e token da CLI) devem ficar exclusivamente em um secret manager ou nos secrets protegidos do ambiente de CI que realmente precise deles. Nunca usar prefixo `EXPO_PUBLIC_` para segredos. A service role não pode ser incluída no bundle mobile, em logs, artefatos ou arquivos versionados.

## Vínculo seguro da CLI

Após criar o projeto e obter seu project ref:

```bash
supabase login
supabase projects list
supabase link --project-ref <PROJECT_REF>
supabase status
```

A autenticação deve ser interativa/segura. Não colocar access token na linha de comando compartilhada, em scripts versionados ou no histórico do shell. Confirmar que o project ref selecionado corresponde ao projeto de produção antes de qualquer operação remota.

**Este card não autoriza executar `supabase db push`, `supabase migration up` ou qualquer aplicação de migration remota.** O deploy do schema pertence ao card #10, após revisão e aprovação explícita.

## Auth e URLs

Configurar no painel somente depois de definidos os domínios e esquemas finais do aplicativo:

- habilitar apenas provedores efetivamente suportados pela V1;
- definir Site URL e Redirect URLs estritamente necessárias;
- revisar confirmação de e-mail e recuperação de senha;
- testar links de autenticação em Android, iOS e web, quando aplicável;
- revisar limites de envio, proteção contra abuso e configurações de sessão;
- habilitar MFA para contas administrativas quando disponível e restringir membros/permissões.

A configuração local atual em `supabase/config.toml` usa URLs localhost para desenvolvimento. Não substituir essas URLs por endereços de produção sem definir e testar os destinos reais do app.

## Backups, restauração e monitoramento

A política final depende do plano e dos recursos disponíveis no momento da contratação. Antes de considerar produção pronta:

1. documentar frequência, retenção e escopo dos backups/PITR disponíveis;
2. identificar quem pode iniciar e validar uma restauração;
3. registrar procedimento de recuperação e critérios de RPO/RTO aprovados;
4. executar um teste de restauração em ambiente isolado, sem sobrescrever produção;
5. configurar alertas para indisponibilidade, erros de Auth/API, capacidade e eventos de segurança;
6. restringir acesso ao painel e revisar MFA/permissões periodicamente.

Não afirmar que backup está habilitado até verificar o recurso no painel e testar a recuperação.

## Verificações finais do card

- Project ref documentado; nenhum segredo no Git.
- Projeto remoto correto identificado pela CLI.
- Auth e Redirect URLs revisadas e testadas.
- Segredos armazenados apenas nos ambientes protegidos necessários.
- Bundle Expo contém somente URL e publishable key públicas.
- Política de backup/restauração documentada e verificada.
- Nenhuma migration ou dado real foi enviado ao projeto neste card.
