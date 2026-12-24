# Contribuindo

## Fluxo

1. Consulte `Agente.md`, `REQUIREMENTS.md` e a documentação da feature.
2. Crie uma branch específica a partir de `main`.
3. Identifique requisitos, dependências, riscos e critérios de aceite.
4. Implemente a menor unidade coerente de trabalho.
5. Adicione ou atualize testes.
6. Execute `npm run check` e `npm run check:expo`.
7. Atualize a documentação e abra um Pull Request.

## Convenção de branches

- `feat/<assunto>`: funcionalidade.
- `fix/<assunto>`: correção.
- `docs/<assunto>`: documentação.
- `chore/<assunto>`: manutenção.

## Commits

Use mensagens curtas e descritivas, preferencialmente no formato Conventional Commits:

```text
feat(auth): implement user registration
fix(transactions): prevent duplicate withdrawals
test(scoring): cover milestone boundaries
docs(architecture): record database decisions
```

## Segurança

- Nunca commitar segredos, tokens ou dados financeiros reais.
- Nunca expor service role key no aplicativo.
- Toda mudança de banco exige migration versionada.
- Nunca contornar RLS com filtros exclusivamente no frontend.
- Não modificar regras de negócio aprovadas sem decisão documentada.
