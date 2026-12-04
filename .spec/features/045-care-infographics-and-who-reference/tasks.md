# Tasks

- [x] Inspecionar implementação e fontes oficiais OMS.
- [x] Implementar apresentação compartilhada e cards web/Android/PDF.
- [x] Testes unitários e cobertura >=95%, integração e regressões.
- [x] Renderizar PDF e verificar layouts disponíveis.
- [x] Registrar resultados e limitações.

## Validation — 2026-12-04

Diretório Jatobá~/builds/babybuddy-for-android/growth-feeding-20261204,
Docker babybuddy-flutter:3.38.3 digest
sha256:2bf694a4dc98069054e692cb97ca7b075c54974d026d6fb002629b8b06641173,
4CPUs/8GB, caches persistentes. dart format e flutter analyze aprovados.
`flutter test --coverage test/care_insights_test.dart test/summary_widget_test.dart
 test/health_widget_test.dart`:14 aprovados,161/161 linhas (100%) em
lib/features/summary/care_insights.dart. LCOV:artifacts/care-infographics/lcov.info.
Testes cobrem tema claro/escuro,320px/fonte1,6x, expansão, faixa WHO e pessoal,
referência indisponível, servidor antigo e atualizações/falhas de consulta.
`flutter test --reporter expanded`:232 aprovados,58 condicionais ignorados.

Servidor irmão feature049 entrega métricas/OMS localizadas compartilhadas com
web/PDF. Nenhuma regra clínica duplicada em Dart. Branding preexistente mantido,
sem alterações de formulários ou mecânica dos cuidados. Versão3.1.3+35 preparada.
Build release em andamento; nenhum aparelho conectado, fluxo real não validado.

APK release universal 3.1.3+35 compilado em 128,7s; mesmo package/SDK mínimo29 e
certificado SHA256 6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172
que a versão 3.1.2. SHA256 do APK local/remoto:
7d375c6ecc553b863d68de314700033fa28a6c4b4a4f8b74770081ad6010c0d3.
Backend: 1.085 testes aprovados (1 ignorado), 100% cobertura do escopo novo.

Commit 4920c51 enviado. APK versionado disponível em
http://192.168.10.1:18765/Baby-Buddy-3.1.3.apk; download integral confirmou SHA256.
Servidor v3.1.3 em publicação no workflow 47352621673. Alias ainda na versão
anterior até concluir a implantação. Nenhuma exposição de rede alterada.

## Weekly comparison update

Contrato de7 dias/mediana/faixa central/exclusões testado em320px/fonte1,6x,
claro/escuro. `flutter analyze` e14 testes direcionados aprovados novamente no
mesmo Docker Jatobá. Fontes do componente não mudaram, apenas teste e versão;
LCOV repetido em artifacts/care-infographics/weekly-lcov.info. Nova versão3.1.4+36
em build. AGENTS.md recebeu regra científica solicitada, preservando branding.

Build final3.1.4+36 concluído em93,3s; análise limpa,14 testes direcionados e
161/161 linhas do componente cobertas. Sem cálculo replicado no cliente.

Final release3.1.4: workflow47356150125 image/deploy succeeded. Site HTTP200,
new build0574e73c-7e61-4150-9060-27e0c84cad15 verified. Versioned APK and
babybuddy.apk alias on Jatobá verified by complete download, SHA256
6b367a09163fdc3fc5132d5bffc51b0f229b134c7b1cbb73113118961204a5b0.
Documentation strict build passed. Physical Android device and authenticated
family flow were not available; synthetic browser/PDF and widget checks recorded above.
