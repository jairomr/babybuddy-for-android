# Plan

1. Reutilizar GET calendar, upcoming e workspace; POST resources/events com CSRF.
2. Implementar agenda nativa, editor e preferências de lembretes localizadas.
3. Integrar AlarmManager/NotificationManager por MethodChannel, persistir somente
   projeção necessária e cancelar no logout. Sem envio de credenciais a alarmes.
4. Testar projeção, cancelamento/duplicação, widgets e contrato HTTP isolado.
5. Build/validação Docker Jatobá; artefato assinado Maria-Morgana.apk.

Referência Android: https://developer.android.com/develop/background-work/services/alarms
