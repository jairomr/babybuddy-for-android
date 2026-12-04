# App Updates — Tasks

- [x] Inspecionar fluxo e contratos dos dois projetos.
- [x] Implementar publicação pela plataforma/API (backend feature 054).
- [x] Implementar consulta automática discreta e opção em Configurações.
- [x] Implementar download autenticado, progresso, hash e validação nativa.
- [x] Integrar permissão por origem e confirmação pelo instalador Android.
- [x] Completar mensagens nos 28 idiomas da plataforma e variantes ARB.
- [x] Executar análise, testes, formatação e build no Docker do Jatobá.
- [x] Conferir pacote, versão, assinatura e download LAN do APK.
- [ ] Inspecionar tela conectada em claro/escuro e instalar atualização real.
- [ ] Implantar a API/plataforma; não alterada na instalação em uso.

## Validation — 2026-12-04

Base: `feature/multiplatform-releases`,
`b5bd61edb18867a75c1043efcd3dd0607c3415d6`, mais alterações locais.
Alterações preexistentes na tela/teste de tratamentos e feature 047 preservadas.
Sem commit ou push nesta tarefa.

Diretório remoto exclusivo:
`~/builds/babybuddy-for-android/app-updates-20261204/android`.
Imagem `babybuddy-flutter:3.38.3`,
`sha256:2bf694a4dc98069054e692cb97ca7b075c54974d026d6fb002629b8b06641173`.
Flutter 3.38.3, Dart 3.10.1, JDK 21.0.8, Android Build Tools 36.0.0.
Containers: quatro CPUs, 8 GiB, caches Pub/Gradle/Maven/SDK persistentes;
chave existente montada do diretório `signing`, sem cópia ao Git.

- `dart format --output=none --set-exit-if-changed lib test`: 216 arquivos,
  nenhuma alteração necessária.
- `flutter analyze --no-pub`: sem problemas.
- `flutter test --coverage --reporter expanded`: **253 aprovados, 58 ignorados**
  (contratos/prévias condicionais sem seus ambientes específicos).
- `./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2`:
  **29 testes nativos aprovados**, incluindo dois novos de atualizações.
- `flutter build apk --release --target-platform android-arm64`: aprovado.
- Backend: oito unidades, 100% de cobertura (173 linhas), oito testes de
  integração/regressão com APK final real; web 250 testes, 98,55% no escopo
  alterado, tipos e build aprovados. Ver feature 054 do backend.

A primeira análise encontrou cota inotify esgotada para root no host. Aumentar
nofile não resolveu; a análise foi executada com UID exclusivo **dentro do
container descartável**, sem mudar sysctl nem interromper serviços. Procedimento
versionado em `tools/app-updates/analyze-isolated-user.sh`. Runner reproduzível:
`bash tools/app-updates/remote.sh`; scripts verificados com `bash -n` no container.

## Artifact

APK release ARM64 **3.2.0+38**, pacote
`org.babybuddy.preview.babybuddy_mobile`, Android mínimo 29, target 36.
Certificado SHA256, igual ao APK 3.1.5 de referência:
`6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
Verificado com `apksigner verify --print-certs` e `aapt dump badging`.

APK SHA256:
`20b22fe33fc9fa0d6ca59c68b56735453a9d26a7aef7498b50ce8e955d7cfe25`.
Tamanho: 39.883.469 bytes.
Download LAN HTTP 200 e conteúdo integral com o mesmo SHA256:
`http://192.168.10.1:18765/babybuddy-3.2.0-updates.apk`.
O arquivo anterior `babybuddy.apk` não foi substituído.
Cópia local: `artifacts/app-updates/babybuddy-3.2.0.apk`.
Log final e lcov em `artifacts/app-updates/`.

## Pending real validation

Nenhum dispositivo em `adb devices`; `/dev/kvm` ausente. CUA sem browsers/apps.
Não foram simuladas telas para substituir o fluxo conectado. Entrega do APK não
comprova permissão/instalação nem preservação dos dados no aparelho. A primeira
versão com o atualizador requer instalação manual. API/plataforma não implantadas;
servidor antigo pode não oferecer consulta até receber a feature 054.
