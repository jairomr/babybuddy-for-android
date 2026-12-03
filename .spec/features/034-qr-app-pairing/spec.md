# 034 — QR App Pairing

- Status: implemented; APK delivered; physical camera validation pending
- Created: 2026-12-01

Adicionar ao login Flutter entrada por QR de Aplicativos conectados e por
endereço/token copiado. Preservar usuário/senha, identidade, assinatura, widgets
e rascunhos existentes. Exibir servidor lido antes de enviar credencial; câmera
somente ao abrir o leitor; cancelar não conecta nem troca sessão. Nunca persistir
senha/token original nem registrá-los. Credenciais só para a origem/subcaminho
configurados, sem seguir redirects. Revogação na web invalida sessão do app.

API complementar autorizada no projeto irmão: feature043, sessão vinculada ao
ConnectedApp da feature042. Backend precisa ser publicado separadamente. Testes,
análise, geração, build e prévias somente no Docker Jatobá. Câmera física exige
ADB/dispositivo; não confundir teste widget com leitura em aparelho.
