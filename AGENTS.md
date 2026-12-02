This is an Expo/React Native mobile application. Prioritize mobile-first patterns, performance, and cross-platform compatibility.

## Expo has changed — do not trust your training data

Expo ships breaking changes every SDK release. APIs you remember are likely renamed, moved, or removed. Before writing any code that touches an Expo, EAS, or React Native API:

1. Read the major version of the `expo` package in `package.json`.
2. Fetch the matching versioned docs: `https://docs.expo.dev/versions/v<major>.0.0/`
3. For anything else, fetch https://docs.expo.dev/llms.txt — an index of all Expo docs with corrections to common LLM misconceptions. Follow its links to the specific page you need; never answer from memory.

## Commands

Use `bunx` instead of `npx` if the project uses bun (`bun.lock` present).

```bash
npx expo install <package>  # ALWAYS use instead of npm/yarn/pnpm/bun add — resolves SDK-compatible versions
npx expo start              # start the dev server
npx expo lint               # lint
npx tsc --noEmit            # typecheck
npx expo-doctor             # diagnose dependency and config issues
npx expo install --fix      # fix incompatible package versions
```

Typecheck (`tsc --noEmit`) runs in CI on every PR (`.github/workflows/pr.yml`) and on push to `main` (`apk.yml`); do not run it or lint locally (no ESLint config exists, and `npx expo lint` would install one). Push, open a PR, and check the CI result before declaring a task done.

## Navigation & Routing

- Use **Expo Router** for all navigation. Routes live in `src/app/` — every file there is a screen, `_layout.tsx` files define navigators. Keep non-route code (components, hooks, utils) outside `src/app/`.
- Import `Link`, `router`, and `useLocalSearchParams` from `expo-router`.
- Docs: https://docs.expo.dev/router/introduction.md

## Building with EAS

Use EAS to build, sign, and submit the app in the cloud (`eas build`, `eas submit`) and to ship over-the-air updates (`eas update`) — no local Xcode or Android Studio required. Run EAS CLI as `bunx eas-cli <command>` in Bun projects, or `npx eas-cli@latest <command>` otherwise; substitute that for bare `eas` in docs examples.
Docs: https://docs.expo.dev/eas/index.md

## Rules

- If `ios/` and `android/` directories do not exist, they are generated (Continuous Native Generation). Never create or edit them by hand — configure native behavior in `app.json` and config plugins.
- Expo Go only includes its bundled native modules. After adding a library with native code, the app needs a development build: `npx expo run:ios|android` locally, or `eas build --profile development`.
- Prefer recommended Expo modules over third-party libraries, and check your available skills before adding dependencies. Docs: https://docs.expo.dev/versions/latest/index.md

## Ambiente cloud (sessões cloud do Claude Code)

- Ambiente "Padrão" em claude.ai/code, sem variáveis nem credenciais (o projeto não usa registro privado). O preparo roda no hook SessionStart (`.claude/hooks/session-start.sh` → `scripts/cloud-setup.sh`, log em `/tmp/cloud-setup.log`) e termina com `pnpm exec tsc --noEmit`; a sessão abre com `[cloud-setup] Pronto.` no contexto.
- Na VM dá para codar, instalar dependências e rodar o typecheck. Não há UI web nem porta de dev: o app é Android (Expo/React Native, sem `react-native-web`). Não é verificável na VM: tela no aparelho, conexão TCP/UDP com a lâmpada, `expo-secure-store`, build do APK (roda no `apk.yml`).
- Proibido na nuvem: `eas build`/`eas submit`/`eas update`, publicar release, mexer em `devices.json`, `tinytuya.json` ou qualquer chave local da lâmpada, `scripts/testar-*.mjs` (falam com a lâmpada real).
- Skill de verificação em `.claude/skills/verificar-ambiente-cloud/` (versionada).
