# Plano técnico

Mover OfflineStatus de AppBar.bottom para AppBar.actions. O componente observa
OfflineClient e retorna SizedBox.shrink quando pending está vazio; nos demais
casos usa IconButton com o painel atual. Não reservar altura adicional.

Validar formatação, análise e regressões existentes no Docker do Jatobá.
Compilar APK 3.5.1+46 com a assinatura persistente e publicar no atualizador,
seguindo a entrega autorizada desta melhoria offline. Registrar separadamente
a ausência de validação visual em dispositivo conectado.
