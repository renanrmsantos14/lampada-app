---
name: verificar-ambiente-cloud
description: "Verifica o preparo da VM das sessões cloud do Claude Code: hook SessionStart (.claude/hooks/session-start.sh + .claude/settings.json) que roda scripts/cloud-setup.sh. Use após mudar esses arquivos, o .gitignore de .claude/, package.json/packageManager, pnpm-lock.yaml de forma que afete a instalação, ou a seção 'Ambiente cloud' do AGENTS.md."
---
# Verificar ambiente cloud

## Cobre
- `scripts/cloud-setup.sh`, `.claude/hooks/session-start.sh`, `.claude/settings.json` (hook `startup|resume`, timeout 600 s), `.gitignore` (exceções de `.claude/`), `package.json` (`packageManager`).
- O hook roda o setup a cada sessão cloud (log em `/tmp/cloud-setup.log`) e não faz nada fora da nuvem (`CLAUDE_CODE_REMOTE` diferente de `true`). O setup garante Node 22, ativa o pnpm do `packageManager`, faz `pnpm install --frozen-lockfile` e termina com `pnpm exec tsc --noEmit`. Sem UI web, sem Chromium, sem token.

## Roteiro A, sintaxe (qualquer máquina, sem instalar nada)
1. `bash -n scripts/cloud-setup.sh && bash -n .claude/hooks/session-start.sh && node -e 'JSON.parse(require("fs").readFileSync(".claude/settings.json"))'` sem saída.
2. `env -u CLAUDE_CODE_REMOTE bash .claude/hooks/session-start.sh; echo $?` imprime só `0`.

## Roteiro B, definitivo, numa sessão cloud nova (depois do merge na `main`)
Só a `main` vale para sessões novas. Ambiente "Padrão", somente leitura: não rode o setup à mão. Confira:
- `/tmp/cloud-setup.log` termina em `Pronto.`, sem `ERRO`/`FALHOU`.
- A mensagem `[cloud-setup] Pronto.` aparece no contexto inicial.
- `node -v` mostra v22 sem ajuste manual; `pnpm exec tsc --noEmit` verde.

## Armadilhas
- O `~/.bashrc` da imagem sai cedo em shell não interativo: o PATH do Node só chega à sessão pelo `$CLAUDE_ENV_FILE`.
- `pnpm-workspace.yaml` usa `nodeLinker: hoisted`; não troque na VM.
- Não mate processos por nome ou padrão; use o PID guardado.
