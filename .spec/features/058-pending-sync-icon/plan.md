# Plano técnico

Mover OfflineStatus de AppBar.bottom para junto do botão “+” em AppBar.leading,
mantendo centerTitle e largura fixa do grupo esquerdo. O componente observa
OfflineClient e retorna SizedBox.shrink quando pending está vazio; nos demais
casos usa IconButton com o painel atual. Não reservar altura adicional.

Validar formatação, análise e regressões existentes no Docker do Jatobá.
Compilar APK 3.5.2+47 com a assinatura persistente e publicar no atualizador,
seguindo a entrega autorizada desta melhoria offline. Registrar separadamente
a ausência de validação visual em dispositivo conectado.
