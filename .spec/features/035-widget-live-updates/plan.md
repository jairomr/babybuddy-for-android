# Widget Live Updates — Plan

Autorização de API e app confirmada em 02/12/2026.

1. Corrigir amostragem de relógios e validar latência com relógio controlado.
2. Backend feature046: revisão opaca por recurso, signals após commit e SSE Ninja.
3. Dart: parser limitado, timeout, reconexão 3–48s, Last-Event-ID, leituras
   serializadas/agrupadas e encerramento por sessão inválida.
4. Android: um FlutterEngine de leitura em WidgetSyncService, sessão no armazenamento
   seguro, sem cookies nos intents; geração do estado rejeita leituras anteriores
   a ações locais/troca de conta. WidgetSyncJob recupera via REST em 15min inexatos.
5. Validar unidades, HTTP real com dois workers e Nginx, Robolectric e APK assinado
   no Docker Jatobá. Sem banco da família e sem implantação de produção.

Referências verificadas: Android dataSync tem cota de seis horas em Android15+
(https://developer.android.com/develop/background-work/services/fgs/timeout).
JobScheduler exige ACCESS_NETWORK_STATE desde Android14 para restrição de rede
(https://developer.android.com/about/versions/14/behavior-changes-14).
SSE WSGI ocupa thread; backend limita admissões e usa leases de20s, preservando
Nginx/Gunicorn existentes. Teste físico em launcher e Doze permanece separado.
