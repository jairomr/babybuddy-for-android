# 047 — Tasks

- [x] Inspecionar contratos, editor, confirmações e sincronização de alarmes.
- [x] Implementar gestão, modos e registro manual reutilizando componentes.
- [x] Traduzir novos textos em todos os catálogos do app.
- [x] Testar modos, ativação, falhas, editor e confirmação manual em Docker/Jatobá.
- [x] Finalizar cobertura, suíte completa e APK.
- [ ] Validar tela conectada e aparelho físico.

Workspace exclusivo: `/home/jairomr/builds/babybuddy-for-android/treatment-alerts-20261204`.
Imagem `babybuddy-flutter:3.38.3`, 4 CPUs/8 GiB. Não usar instalação familiar.
Navegador não disponível nesta sessão; ADB verificado nesta conversa sem dispositivo,
e Jatobá sem KVM. Testes de widgets não representam validação visual conectada.
Nenhum deploy, publicação ou instalação realizado.

## Validation — 2026-12-04

Docker/Jatobá: `dart format test/treatment_management_test.dart`,
`flutter analyze`, `flutter test --coverage --reporter expanded`,
`flutter build apk --debug --target-platform android-arm64`.
Análise sem problemas; 247 testes passaram e 58 testes condicionais ignorados.
Build debug ARM64 concluído. Os comandos Flutter foram executados exclusivamente
no contêiner remoto; transferências por `uv run --no-project rsync`.

Cobertura unitária dos três módulos novos: 127/127 linhas (100%), conforme
evidence/new-files-coverage.json. O relatório de linhas alteradas compara com HEAD
e inclui linhas de mudanças anteriores ainda não commitadas; os dados brutos estão
em evidence/flutter-unit.lcov. Nenhum teste de integração foi usado nessa medição.

APK local: artifacts/treatment-alerts/babybuddy-treatment-alerts.apk.
SHA-256: 3406cf6ff481189a625bfd8e1f18d45b2c3587bbf04639d8fceaaea536b96a3e.
Requer o backend com a feature 053 e sua migração. Não publicado nem instalado.

Módulos novos + linhas alteradas medidas: 190/196 (96.94%).

## Treatment card spacing — 2026-12-04

Captura enviada pelo usuário mostra botão e cards encostados. Ajuste local:
16 dp abaixo de Novo tratamento, 12 dp entre cards, 8 dp após título e
12 dp antes das ações; ações quebradas em linhas recebem 8 dp entre linhas.
Teste de geometria verifica separação efetiva. Docker/Jatobá: formatação,
`flutter test test/treatment_management_test.dart` (6 testes aprovados) e
`flutter build apk --debug --target-platform android-arm64` concluídos.
APK: http://192.168.10.1:18765/Baby-Buddy-treatment-spacing.apk .
SHA-256: 8bf78b67f7ca91cf9176d9e71859f8d0ebf5243ce86f40aa78dfcb62df191a5d.
Captura do usuário inspecionada; aparência após ajuste em aparelho conectado
continua pendente. Teste geométrico não substitui essa inspeção.
