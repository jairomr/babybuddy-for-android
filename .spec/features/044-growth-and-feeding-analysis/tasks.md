# Tasks

- [x] Integrar API compartilhada no Resumo e HealthChart.
- [x] Testar novos componentes e regressões de resumo/saúde.
- [x] Análise estática limpa e build debug ARM64.
- [ ] Inspecionar fluxo conectado em dispositivo real: indisponível nesta sessão.

## Validation — 2026-12-04

Base: feature/multiplatform-releases, fd4cc8fe1348d8ad083b96203a4342104b0bc72f.
SSH: hostname jairo-Jatoba. Destino exclusivo confirmado antes do rsync:
/home/jairomr/builds/babybuddy-for-android/growth-feeding-20261204.
Imagem babybuddy-flutter:3.38.3, sha256:2bf694a4dc98069054e692cb97ca7b075c54974d026d6fb002629b8b06641173,
construída pelo Dockerfile versionado com base fixada por digest.
Containers --cpus=4 --memory=8g; caches e chave debug persistentes mantidos.

Dentro do Docker: `flutter pub get`, `flutter gen-l10n`, `dart format` somente
nos três fontes e novo teste alterados, `flutter analyze`: sem problemas.
`flutter test --coverage test/care_insights_test.dart test/summary_widget_test.dart
test/health_widget_test.dart`: **12 aprovados**. Cobertura LCOV do novo componente:
**45/45, 100%**; interseção do diff dos adaptadores com LCOV: 1/1 HealthChart e
5/5 SummaryPanel. Escopo completo novo/alterado: **51/51, 100%**.

`flutter test --reporter expanded`: **230 aprovados, 58 condicionais ignorados**.
`flutter build apk --debug --target-platform android-arm64`: aprovado.
Build e testes no Jatobá; nenhum Flutter/SDK/teste executado no computador local.
Sem testes instrumentados: /dev/kvm ausente e nenhuma superfície de dispositivo
conectado disponível. Testes de widgets não comprovam o fluxo real.

Artefatos: artifacts/care-analysis/{targeted-tests.log,build.log,lcov.info,
babybuddy-growth-feeding-preview.apk}. SHA256 local e remoto conferidos:
d898d3ccaa7c7ab5db22d1cc5361ab6a03f634c0dc3b4f3d8357b5c5d196bb48.

Backend: feature048 do repositório irmão, 66 testes unitários/12 integrações,
100% das 140 linhas novas/alteradas; PDF sintético renderizado e inspecionado.
Sem commit, push, release, distribuição LAN ou implantação da API.

## Publication preparation — 2026-12-04

Usuário autorizou publicar e disponibilizar download no Jatobá. Versão elevada
para 3.1.2+34, posterior ao APK3.1.1+33 previamente distribuído. Gerar release
universal com a chave persistente, comparar package/certificado com o APK anterior
e publicar arquivo versionado mais alias babybuddy.apk, verificando download
integral. Diretório remoto e container de distribuição confirmados:
~/builds/babybuddy-for-android/download-preview e babybuddy-apk-download,
porta LAN192.168.10.1:18765. Não expandir exposição de rede.

### APK distributed

APK release universal3.1.2+34, SDKmínimo29, ARM64/ARMv7/x86_64, compilado no
Docker Jatobá em154,8s. Certificado idêntico ao APK3.1.1 anterior:
6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172.
Novo download http://192.168.10.1:18765/Baby-Buddy-3.1.2.apk respondeu200;
SHA256 do arquivo baixado integralmente confere com o build:
2ff81ff28f1450cd83181b6a844506239c939eeb9dc1c954fa8cd4a2abdc543a.

Commitc1f1c406997f6491396038aba6d23448f1b2f0b9 enviado e confirmado na branch
feature/multiplatform-releases. Commit restrito à feature/versão; branding já
aprovado e distribuído foi preservado no APK e deixado intacto no checkout.
Publicação do servidor v3.1.2 em acompanhamento no workflow47345638003.

### Server and default download verified

Servidor v3.1.2 publicado: jobs image/deploy do workflow 47345638003 passaram.
Site com novo buildId 1011b41b-0c29-4f15-8597-4f16f76e2ae9; health OK;
OpenAPI e bundle público confirmam integração de análises. Alias
http://192.168.10.1:18765/babybuddy.apk atualizado para 3.1.2 e verificado por
leitura integral/SHA256; APK anterior preservado como Baby-Buddy-3.1.1.apk.
Publicação e download concluídos, sem teste de instalação em aparelho físico.
