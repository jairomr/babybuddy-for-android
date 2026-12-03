# 034 — Tasks

- [x] Inspecionar login Flutter, QR e autenticação atual da API.
- [x] Confirmar host Jatobá, Docker e chave de assinatura existente.
- [x] Parser, câmera Android, formulário token e integração da sessão.
- [x] Catálogos, testes unitários/widgets/HTTP, análise e prévias.
- [x] Build APK, conferir assinatura/versão e registrar download.
- [ ] Validação de câmera em aparelho físico (depende de dispositivo).

## Evidências — 2026-12-01

Host `jairo-Jatoba`, Docker `babybuddy-flutter:3.38.3`; fonte isolada em
`/home/jairomr/builds/babybuddy-for-android/qr-pairing-20261201/source`.
Nenhum build/teste Flutter executado na estação local.

- `flutter analyze`: análise sem alertas antes do build final.
- `flutter test --reporter expanded`: 195 aprovados, 50 condicionais ignorados.
- `flutter test --coverage test/app_pairing_test.dart test/app_pairing_widget_test.dart test/app_pairing_http_test.dart test/qr_camera_adapter_test.dart test/pairing_session_gate_test.dart --reporter expanded`: 11 aprovados. Cobertura de unidade separada da integração: parser 26/26 (100%), adaptador de câmera 26/26 (100%), tela 77/81 (95,06%), método HTTP `pair` 11/11 (100%), método de integração `SessionGate.pair` 11/11 (100%). LCOV em `artifacts/qr-pairing/unit-lcov.info`; demais linhas preexistentes não constituem escopo desta feature.
- `flutter test --dart-define=PAIRING_API_URL=http://babybuddy-qr-backend:8000 test/qr_pairing_api_integration_test.dart --reporter expanded`: 1 aprovado. Backend e SQLite descartáveis, usuário/criança/cuidado sintéticos; QR real do backend, CSRF, restauração, criação de cuidado e revogação independente. Não usa família real.
- `flutter test --update-goldens --dart-define=PREVIEW=true test/qr_pairing_preview_test.dart`: 2 aprovados, seis imagens. Login, pareamento e erro de câmera inspecionados em claro/escuro, 390px, pt-BR. Ver `artifacts/qr-pairing/previews/`.
- `./gradlew :app:testDebugUnitTest`: 19 testes nativos aprovados, zero falhas.
- O ambiente não tem dispositivo ADB ou KVM disponível. Captura física, permissão do Android e leitura ótica no aparelho permanecem pendentes; testes do adaptador não substituem essa validação.

Backend necessário: feature 043 Mobile App Pairing, implementada e validada, ainda
sem implantação nesta tarefa. Tokens compartilhados legados não são aceitos pelo
novo pareamento; login por usuário/senha continua disponível.

## APK

`flutter build apk --release` aprovado. APK universal 3.0.2+30, 79.628.311 bytes,
Android 10+ (SDK mínimo 29), ARM32/ARM64/x86_64. Identidade preservada:
`org.babybuddy.preview.babybuddy_mobile`.

- SHA256 APK: `0ed558156b2b5f3f8054336ce3f6d4fd0219cb87cbb733831e9d16ccb1dbf8f9`.
- Certificado SHA256: `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`, igual à versão 3.0.1.
- `apksigner verify --print-certs` e `aapt dump badging` aprovados; câmera opcional no manifesto.
- Download LAN: http://192.168.10.1:18765/Baby-Buddy-3.0.2.apk.
- Cópia local: `artifacts/qr-pairing/Baby-Buddy-3.0.2.apk`.

Uma repetição de análise simultânea ao Gradle atingiu limite de observadores
de arquivos no ambiente (`errno 24`). Nenhum limite global do host foi alterado.
O build e os testes foram aprovados; a análise anterior do mesmo código de
produção foi limpa. Logs guardados em `artifacts/qr-pairing/`.
