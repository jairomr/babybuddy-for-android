# 045 — Tasks

- [x] Inspecionar Hoje, rascunho, serialização e sugestões do servidor.
- [x] Implementar cinco sugestões por frequência e busca sem acentos.
- [x] Integrar salvamento, restauração e falha sem perder seleção.
- [x] Adicionar textos em todos os catálogos de idioma.
- [x] Escrever testes unitários de catálogo, interação e persistência.
- [x] Concluir suíte e medir cobertura no Jatobá.
- [x] Compilar APK no Jatobá.
- [ ] Validar visualmente em sessão conectada e aparelho Android.

## Evidence

Workspace remoto exclusivo:
`/home/jairomr/builds/babybuddy-for-android/diaper-tags-20261204`.
Imagem `babybuddy-flutter:3.38.3`, ID
`sha256:2bf694a4dc98069054e692cb97ca7b075c54974d026d6fb002629b8b06641173`.
Containers limitados a 4 CPUs e 8 GiB; fontes transferidos sem segredos/caches.
Ícones existentes restaurados no workspace e checksums verificados.

Análise estática aprovada. Suíte completa: **242 aprovados, 58 condicionais
ignorados** (integração conectada, prévias e plataformas específicas), zero falhas.
Comandos executados via `uv run --no-project ssh jatoba`, dentro da imagem acima:
`dart format` nos arquivos alterados, `flutter analyze` e
`flutter test --coverage --reporter expanded`.

Cobertura exclusivamente unitária/widget, sem habilitar testes HTTP conectados:
arquivo novo `quick_diaper_tags.dart` **57/57 (100%)**; linhas executáveis adicionadas
a `api_care_store.dart` **13/13**, `care_store.dart` **1/1** e `care_screen.dart`
**1/1**, todas 100%. Incluídas linhas não executadas na contagem. Os demais trechos
dos arquivos preexistentes não entram como código desta feature. Catálogos de
tradução são dados e código de localização gerado não é contado como implementação
manual. Relatório bruto em `evidence/flutter-unit.lcov`, escopo e totais em
`evidence/coverage-summary.json`. Não se trata de cobertura global do aplicativo.

Testes específicos cobrem top cinco, busca por acentos/caixa, seleção/remoção,
disabled, erro/retry/carregamento, vazio, persistência/reabertura, falha de envio,
payload real do store e servidor sem suporte ao campo. Regressões existentes
cobrem troca de criança, cuidados, navegação e layouts.

ADB com `ADB_LIBUSB=0` iniciou e listou zero dispositivos; `/dev/kvm` indisponível.
Não houve instalação, publicação ou validação física.

APK debug arm64 compilado com `flutter build apk --debug --target-platform
android-arm64`, usando a chave debug persistente do Jatobá. Artefato local:
`artifacts/diaper-tags/babybuddy-diaper-tags.apk`. SHA256 local e remoto iguais:
`197b0b169bf7c92904b0b08ef92019dbe45627fc8884b55c7c2b86db0e14b597`.
Log final em `evidence/flutter-validation.log`. Nenhuma versão foi publicada
nem servidor atualizado; frequência exige o backend desta feature.
