# 044 — Tasks

- [x] Inspecionar infraestrutura existente e contrato backend050.
- [x] Integrar previsão autoritativa em Alertas de Hoje, por criança.
- [x] Integrar plano nativo com chave estável por episódio e histórico existente.
- [x] JobScheduler independente de widgets, com geração para invalidar resultados após logout/desativação.
- [x] Testar compatibilidade403/404, falha temporária, sessão expirada, filtro de criança e reposição.
- [x] Análise, testes Dart/widgets, testes nativos e APK em Docker Jatobá.
- [ ] Fluxo conectado no Jatobá e emissão física, Doze/reboot/retomada; não comprovados por testes isolados.

## Validation — 2026-12-04

Diretório exclusivo: `/home/jairomr/builds/babybuddy-for-android/diaper-inventory-20261204`.
Imagem `babybuddy-flutter:3.38.3`, ID
`sha256:2bf694a4dc98069054e692cb97ca7b075c54974d026d6fb002629b8b06641173`.
Containers com4CPU/8GiB e volumes persistentes de Pub/Gradle/Maven/SDK e assinatura
existente montada. Nenhum SDK/build/teste executado no computador local.

- Suíte Flutter completa:234 testes aprovados,58 cenários condicionais ignorados.
- Regressão final dirigida:14 testes aprovados, incluindo permanência/remoção
  do card real de TodayAlertsPanel e filtro por criança no TodayAlertsStore.
- `flutter analyze`: sem problemas.
- `:app:testDebugUnitTest`:27 testes em8 suítes aprovados. Novo teste verifica
  agendamento sem widget, deduplicação, remoção do aviso e geração após logout.
- `flutter test --coverage`: módulos novos diaper_stock_alerts.dart17/17 e
  diaper_stock_background.dart15/15,100%. ORM/backend não são recalculados aqui.
  Isso não representa cobertura global Flutter nem cobertura medida do Kotlin.
- `flutter build apk --debug --target-platform android-arm64`: aprovado.

Execução final:

```sh
cd /workspace/mobile
dart format lib/features/alerts/today_alerts_panel.dart
flutter analyze
flutter test --coverage test/today_alerts_test.dart test/diaper_stock_alerts_test.dart test/diaper_stock_background_test.dart test/reminders_test.dart
flutter build apk --debug --target-platform android-arm64
```

Comandos acima executados dentro do Docker remoto via SSH. Primeiro teste nativo
teve erro de parâmetro genérico no teste; corrigido antes da execução aprovada.
Assets oficiais existentes foram preparados pelo script versionado fetch-icons.sh.

APK local: `artifacts/diaper-inventory/Baby-Buddy-diaper-inventory-preview.apk`.
Logs e cobertura na mesma pasta. Trata-se de APK debug ARM64 da identidade de
preview existente, não uma publicação de release. Mudanças de branding já presentes
no checkout foram preservadas e fazem parte do snapshot compilado.

Backend050 precisa estar instalado para novos alertas. Servidor antigo404 não quebra
os demais cuidados. Sem deploy de produção, teste físico ou afirmação de conexão
end-to-end. Job periódico solicita15min; limites Android continuam aplicáveis.

SHA256 do APK final conferido local/remoto:
`5fbb8d08b3d122ecd8e42d5dac2cc88646661f94fa86d42fbc10d2fcafa40bc9`.
