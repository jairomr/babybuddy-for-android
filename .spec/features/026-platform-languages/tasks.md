# Tarefas e evidências

- [x] Conferir as 28 opções na configuração e contrato da plataforma.
- [x] Catálogos completos: 333 mensagens por catálogo; variantes e fallbacks.
- [x] Select compacto no login e Aparência, com nomes nativos.
- [x] Preferência local, Accept-Language e recursos nativos de lembretes.
- [x] 31 testes específicos: cobertura, placeholders, variantes, troca sem
  perder rascunho, RTL, datas e números para todos os idiomas.
- [x] Suíte completa, prévias, testes nativos e APK.
- [ ] Revisão por falantes dos novos idiomas e validação no aparelho.

## Ambiente

- Checkout local: `feature/flutter-interface`, HEAD
  `b969d8d71da450427d18da7fa07a0c703544ffd5`, com alterações anteriores preservadas.
- Plataforma consultada, sem alterações: HEAD
  `34ac02a00fd1701fd5063f5b6e75609b241e1c55`.
- Host confirmado via `ssh jatoba`: `jairo-Jatoba`.
- Diretório exclusivo: `/home/jairomr/builds/babybuddy-for-android/platform-languages`.
- Imagem `babybuddy-flutter:3.38.3`, ID
  `sha256:10e5e4b9eec13fa5b1b6c613f30054326b4f2c040f6f8fe26306c54b1992cd2d`.
- Docker: 4 CPUs, 8 GiB; volumes persistentes Pub/Gradle/Maven/SDK e assinatura
  em `/root/.android` a partir de `~/builds/babybuddy-for-android/signing`.
- Nenhum teste, build, geração de assets ou instalação de dependência local.
- Traduções: catálogos gettext existentes, tradução automática inicial de
  textos exclusivos e correções pontuais de contexto; revisão linguística
  completa permanece pendente. Ver `tools/l10n/README.md`.

## Comandos no container, via SSH

Bind mount do diretório exclusivo em `/workspace`. Em `/workspace/mobile`:

```sh
flutter gen-l10n
dart format lib test
flutter analyze
flutter test --no-pub --reporter expanded test/language_test.dart
flutter test --no-pub --concurrency=2 --reporter expanded --coverage
flutter test --no-pub --dart-define=PREVIEW=true --update-goldens test/language_preview_test.dart
(cd android && ./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2)
flutter build apk --debug --target-platform android-arm64
```

Logs em `artifacts/platform-languages/`. O servidor pode priorizar o idioma
salvo no perfil para seus próprios textos; a seleção local não altera o perfil.

## Resultado — snapshot 0.13.0+22

- Análise sem problemas; formatação sem diferenças.
- 151 testes Dart/widgets aprovados; 35 testes condicionais de contratos HTTP
  e prévias não habilitados nessa suíte. As duas prévias desta feature foram
  executadas separadamente e inspecionadas em claro/escuro, 360 × 640.
- 10 testes Robolectric aprovados, sem falhas ou erros, incluindo lembrete no
  idioma salvo diferente do idioma do aparelho.
- Após as últimas correções dos textos, `flutter gen-l10n` foi executado
  explicitamente, e os hashes dos arquivos gerados permaneceram idênticos aos
  usados no APK. Análise, suíte de 151 testes e duas prévias passaram novamente.
  O runner agora sempre executa `flutter gen-l10n` depois de `flutter pub get`.
- APK arm64 compilado, applicationId preservado, versão 0.13.0+22.
- Certificado SHA256: `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
- APK SHA256: `f6aa4a38e2657c1694cfc2ef8dd8ea3019933e01a2f14522d4dc06b5a472bb4b`.
- Download LAN HTTP200: <http://192.168.10.1:18765/Maria-Morgana-0.13.0.apk>.
- APK, logs finais, relatórios nativos, cobertura, prévias e manifesto dos
  fontes em `artifacts/platform-languages/`.
- ADB sem dispositivos; não houve teste em aparelho físico, push ou mudança
  no backend da família.

### Trabalho concorrente

Durante a validação, outra tarefa iniciou alertas na versão 0.14.0+23, alterando
`care_screen.dart`, `pubspec.yaml` e adicionando mensagens aos catálogos.
Essas alterações foram preservadas, sem sincronizá-las para o snapshot 0.13.
O manifesto `sources.sha256` identifica os fontes efetivamente compilados;
não representa todo o checkout após as alterações concorrentes. O download
é versionado; o alias geral não foi substituído para não disputar outra entrega.
As novas mensagens de futuros incrementos devem ser adicionadas a todos os
catálogos; o teste de cobertura detecta as ausências.
