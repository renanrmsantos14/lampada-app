#!/usr/bin/env bash
# Prepara a VM das sessões cloud do Claude Code. Quem chama é o hook SessionStart
# (.claude/hooks/session-start.sh), dentro da sessão. Idempotente; não usa token (sem registro privado).
# App Android (Expo/React Native) sem UI web: sem Chromium. Termina com o typecheck, o mesmo do CI.
set -euo pipefail
log() { printf '\n[cloud-setup] %s\n' "$*"; }

ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$ROOT"

WANT=22
HAVE="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
if [ "$HAVE" -lt "$WANT" ]; then
  for d in "${NVM_DIR:-}" /opt/nvm "$HOME/.nvm"; do
    if [ -n "$d" ] && [ -s "$d/nvm.sh" ]; then export NVM_DIR="$d"; break; fi
  done
  if [ ! -s "${NVM_DIR:-}/nvm.sh" ]; then
    export NVM_DIR="$HOME/.nvm"
    curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
  fi
  # shellcheck disable=SC1091
  . "$NVM_DIR/nvm.sh"
  nvm use "$WANT" >/dev/null 2>&1 || { log "Instalando Node $WANT (atual: $HAVE)"; nvm install "$WANT" >/dev/null; }
fi
log "Node $(node -v)"
# O shell da sessão não lê ~/.bashrc: o PATH vai pelo arquivo de ambiente da sessão.
if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
  echo "export PATH=\"$(dirname "$(command -v node)"):\$PATH\"" >> "$CLAUDE_ENV_FILE"
fi

PM_FIELD="$(node -p 'require("./package.json").packageManager||""')"
corepack enable
if [[ "$PM_FIELD" == pnpm@* ]]; then corepack prepare "$PM_FIELD" --activate; fi
pnpm install --frozen-lockfile

pnpm exec tsc --noEmit
log "Pronto. pnpm $(pnpm -v), typecheck ok."
