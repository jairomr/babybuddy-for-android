# 017 — Tasks

- [x] Definir escopo, compatibilidade e preservação dos dados.
- [x] Implementar banho nativo e escolhas diretas de pomada.
- [x] Concluir testes, cobertura, contrato HTTP e inspeção visual.
- [x] Gerar APK, verificar assinatura e publicar download LAN.
- [ ] Validar no aparelho Android físico (depende de dispositivo).

Execução remota: Docker Jatobá, fonte em custom-care-20261130. Análise inicial passou.
Execuções seguintes atingiram limite de inotify do usuário root no host; execução
isolada como UID 1000 dentro do container resolveu a análise sem mudar limites do host.
Resultados finais registrados abaixo.


## Final evidence — 2026-11-30

- Docker `babybuddy-flutter:3.38.3`, image
  `bbfe082f214218926fa17698dc666e40eb6a1df322d17a2b4d3b63a7d83dfb03`.
- Static analysis: no issues. Formatting applied inside Docker; formatted files
  retrieved. Source-only host editing; no local SDK/test/build execution.
- **92 Dart/widget unit tests pass**, 13 optional integration/preview tests skipped
  in that unit run. Real BathStore, screens, drafts and serialization with fake API,
  clock and storage; tests cover errors, permissions, uncertainty, duplicate taps,
  time picker, lifecycle, history paging, native navigation and legacy server behavior.
- Unit coverage: **296/297 executable lines (99.66%)** across entire new bath modules
  plus changed executable lines in CareStore, ApiCareStore, CareScreen, CareIcon,
  error mapping and PlatformBrowser. BathStore 98/98, BathScreen 122/122,
  BathOverview 32/33 (96.97%). New files included in full. Integration/preview runs
  did not contribute to this LCOV file. Scope is this feature, not all app code or
  the unfinished custom-activity feature 016.
- Unit command: `flutter test --coverage --reporter expanded` in Docker/Jatobá.
  Full scope measured from `mobile/coverage/lcov.info` and zero-context production
  diff; report helper `coverage-bath.py` in exclusive remote build directory.
  Log: `artifacts/bath-care/final-unit.log`; LCOV: `artifacts/bath-care/lcov.info`.
- **1 actual HTTP integration test passes**: authenticated native client saves bath,
  retroactive bath and cream Yes/No, then reads server state. Disposable container
  `babybuddy-bath-api-test`, no published ports or family volume.
  Command: `flutter test test/bath_api_integration_test.dart
  --dart-define=BATH_API_URL=http://babybuddy-bath-api-test:8000 --reporter expanded`.
- **7 native Robolectric tests pass**: notes/files/reminder regressions. Gradle
  `:app:testDebugUnitTest --no-daemon --max-workers=2 --no-watch-fs`.
- **2 preview tests pass**, bath and diaper screens in light/dark, width 390.
  Inspected all four PNGs under `artifacts/bath-care/`: bath time/notes/save/history,
  cream direct chips selected/unselected, preserved diaper artwork and save action.
  No overflow found. No global theme-token changes or comprehensive theme audit.
- Final APK build: `flutter build apk --debug --target-platform android-arm64`,
  Docker container `babybuddy-bath-apk-verify` exited **0**. Build log saved in
  `artifacts/bath-care/final-build.log`. Application ID preserved:
  `org.babybuddy.preview.babybuddy_mobile`; version **0.7.0+13**.
- `apksigner verify --print-certs` passes. Certificate SHA-256 unchanged:
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
- APK SHA-256:
  `2097b0bb569c05609e82fa762392607967164f871e2e7fb9dece2596a25a463d`.
  Published `http://192.168.10.1:18765/Maria-Morgana-0.7.0.apk` and current
  `Maria-Morgana.apk` alias, HTTP **200**, 91,673,353 bytes. Version 0.6.0 preserved.
- API/web target: existing preview `http://192.168.10.1:18767`, configured by user
  inside app. No server fixed in client. Separate k3s port 18766 unchanged.
- No physical Android installation/interaction test. Jatobá `/dev/kvm` unavailable;
  widget previews and Robolectric do not establish physical-device behavior.
