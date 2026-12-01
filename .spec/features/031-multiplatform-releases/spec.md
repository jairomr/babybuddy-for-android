# Multiplatform GitHub Releases

Autorização explícita de01/12/2026 amplia o escopo inicial: iOS/Windows e builds
no GitHub Actions, incluindo APK Android nas Releases. iOS sem assinatura foi
confirmado pelo usuário. GitHub Actions é a exceção autorizada à execução
exclusiva no Jatobá; builds/testes locais continuam proibidos.

Mesma interface e API, servidor/login configuráveis. Portar navegador e anexos
usando implementações nativas suportadas, mantendo cópias próprias, rascunhos e
limite10MB por arquivo. Credenciais permanecem no armazenamento seguro nativo.
Alarmes/histórico de notificações ainda exclusivos do Android; não mostrar
opções que fingem agendamento em sistemas sem implementação. Alertas em tela
continuam disponíveis.

Entregas: APK universal com assinatura existente; instalador Windows por usuário
e ZIP portátil x64; IPA iOS sem assinatura, claramente identificado; checksums
em Release por tag igual à versão do pubspec. Nunca publicar chave, certificados
privados ou perfis de assinatura nos artefatos/código. Usuário autorizou armazenar
chave atual no Secret ANDROID_KEYSTORE_BASE64 do GitHub Actions.
