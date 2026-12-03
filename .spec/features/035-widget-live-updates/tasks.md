# Tarefas

- [x] Inspecionar sincronização e cálculo de tempo existentes.
- [x] Corrigir amostragem após requisições independentes.
- [x] Validar regressões no Docker Jatobá: oito testes direcionados e análise limpa.
- [x] Confirmar ampliação de escopo para API (02/12/2026).
- [x] Implementar e validar atualização por eventos em ambiente isolado.
- [x] Gerar e conferir APK assinado3.0.3+31.
- [ ] Validar no dispositivo físico.

## Evidência da correção de relógio — 2026-12-01

Host confirmado: jairo-Jatoba. Diretório exclusivo:
`~/builds/babybuddy-for-android/widget-live-20261201/source`.
Imagem `babybuddy-flutter:3.38.3`, ID
`sha256:10e5e4b9eec13fa5b1b6c613f30054326b4f2c040f6f8fe26306c54b1992cd2d`.
Container limitado a 4 CPUs/8 GiB. Checkout de origem:
`feature/multiplatform-releases`, HEAD `4d529f36895abdbc88a685e82a2c437a7a7d3664`,
com alterações anteriores preservadas e correção local não commitada.

Comandos dentro do container: `dart format --output=none --set-exit-if-changed`
nos três arquivos da correção; `flutter analyze`; `flutter test --reporter expanded
test/widget_clock_test.dart test/widget_records_test.dart test/widget_action_test.dart
test/widget_stop_test.dart`. Análise limpa e oito testes aprovados.
Log: `artifacts/widget-live/validation.log`.

Primeira análise encontrou assets legados ausentes na cópia remota. Executado
`tools/flutter/fetch-icons.sh` dentro do Docker, checksums aprovados, e repetidas
análise e suíte direcionada com sucesso. Testes usam API falsa e relógio controlado;
não acessam registros da família. Nenhum APK novo, publicação ou teste físico.
Atualização automática por eventos continua pendente; esta correção não a substitui.


## Validação SSE — 02/12/2026

Host `jairo-Jatoba`; cópia exclusiva `~/builds/babybuddy-for-android/sse-20261202/`.
Fontes Android na subpasta `mobile-source`; backend na subpasta `backend`.
Imagem Flutter `babybuddy-flutter:3.38.3`, ID
`sha256:f43046319afdebf0a94b4f69bedd5810552d211e218609977ef0e1d0b431f8d9`.
Containers Flutter limitados a4CPUs/8GiB, backend a3CPUs/4GiB e Nginx a1CPU/128MiB.
Imagem anterior Flutter havia sido removida; reconstruída do Dockerfile versionado,
com base3.38.3 fixada por digest. Assinatura persistente preservada fora do checkout.

- `flutter analyze`: sem problemas.
- `flutter test --reporter expanded`:202 aprovados,51 condicionais ignorados.
- Após ajustes finais de logout, compatibilidade com backend antigo e rejeição de
  conclusão de ação sobre criança removida: análise repetida e13 testes pertinentes
  aprovados (`home_widgets_test`, `widget_action_test`, `widget_clock_test`,
  `care_events_test`, `care_events_http_test`).
- `./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2`:26 aprovados,
  zero falhas/erros, incluindo sete novos cenários de sincronização em SDK34.
- HTTP real: `flutter test --reporter expanded
  --dart-define=SSE_API_URL=http://babybuddy-sse-proxy:8000
  test/care_events_api_integration_test.dart`:1 aprovado,7s.
  Nginx1.28 com buffering padrão e Gunicorn2workers/4threads: salvar por outra
  sessão, invalidar, reler horário da fralda, reconectar, excluir e invalidar/logout.
- Backend: sete unidades,100% (98/98 linhas, incluindo migração) e32 regressões/
  integração aprovadas. Escopo e comandos em feature046 do backend.
- Prévias nativas de fralda clara/escura inspecionadas: último cuidado, relógio,
  vermelho de atraso, opções e botão preservados. Essas imagens não provam entrega
  física de SSE, notificação ou JobScheduler.

Falhas de preparação resolvidas: teste HTTP separado dos testes que instalam
TestWidgetsFlutterBinding (que intercepta rede); widgets Robolectric registrados
no AppWidgetManager antes de renderizar. Suítes pertinentes repetidas com sucesso.
Logs: `artifacts/sse/final-validation.log`, `final-adjustments.log`,
`mobile-validation.log`, `backend-final.log`; XMLs em `native-results/` e imagens
em `previews/`. Manifestações SHA256 de348 arquivos Android e753 arquivos backend
comparadas com as cópias remotas. Assets versionados de reports/data também
sincronizados; nenhum dado local/familiar transferido.

A estação local foi usada apenas para edição, Git, leitura e transferência.
Host sem comando ADB disponível e sem /dev/kvm. Launcher real, suspensão/Doze,
reboot e entrega de notificação permanecem pendentes. API de produção não alterada;
SSE exige a implantação da feature046 e migração core0057. Backend antigo usa
recuperação REST, sem serviço SSE contínuo. Nenhuma publicação GitHub nesta tarefa.


## APK entregue

`flutter build apk --release` aprovado (119,8s na compilação final).
APK3.0.3+31,79.728.251bytes, Android10+ (min29,target36), ARM32/ARM64/x86_64.
Identidade `org.babybuddy.preview.babybuddy_mobile` preservada.
`apksigner verify --print-certs` comparou3.0.3 e3.0.2:
certificado SHA256 `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
Chave permaneceu em `~/builds/babybuddy-for-android/signing/debug.keystore`.

SHA256APK: `3b81f8b74946df3f6fb7d43a5c85c6084303f0867752b5cca8630de0d6e5888b`.
Download: http://192.168.10.1:18765/Baby-Buddy-3.0.3.apk — HTTP200 e checksum
integral do download iguais ao build. Cópia local:
`artifacts/sse/Baby-Buddy-3.0.3.apk`. Evidências: `apk-verification.log`,
`download-headers.txt`, `download-sha256.txt` na pasta de artefatos SSE.

Containers e rede de backend/Nginx de teste removidos após coleta dos logs;
nenhum serviço existente foi interrompido. Caches de compilação preservados.
