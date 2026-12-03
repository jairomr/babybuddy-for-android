# 034 — Technical Plan

Parser Dart valida prefixo, JSON, URL, token e cookie ingress_session. UI separa
leitor de câmera da tela de pareamento; mostra servidor e permite entrada manual.
MobileScanner 7.5.0 (MIT; Android ML Kit embarcado) é adaptador de captura; callback
injetável para testes, sem mockar parser. Suporte de câmera desta entrega somente
Android; outras plataformas mantêm token manual e senha.

BabyBuddyApi faz bootstrap CSRF e POST session/connect, depois confirma sessão.
Persistir apenas cookies existentes no armazenamento seguro. Nenhuma autenticação
por token habilitada globalmente na API. Backend liga sessão a ID/hash e verifica
revogação em cada request. Testar parser, transporte, restauração, UI, cancelamento,
erros, CSRF e revogação integrada. Gerar prévias claro/escuro e APK universal com
assinatura existente. Dependência: https://pub.dev/packages/mobile_scanner/versions/7.5.0.
