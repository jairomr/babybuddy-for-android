# Server connection and diaper color

## Correção solicitada

O APK 0.1.0 era uma demonstração; o usuário esperava registros reais. A entrada
normal deve pedir endereço, usuário e senha no próprio app, como o Android
legado. Não pedir endereço nem credenciais pelo chat, nem fixar um servidor.

- Autenticar na API v2 por sessão/CSRF do servidor informado. Aceitar subcaminho.
- Carregar crianças, registros, timers e tratamentos reais; nenhuma criança ou
  dose fictícia na entrada normal. Demonstração somente por injeção nos testes.
- Salvar alimentação, sono, tummy time, extração, fralda e notas pela API.
- Preservar mecânica dos timers e ícones. Reconhecer nomes legados e `-bbapp:N`.
- Cor opcional da fralda: black, brown, gray, green, orange, red, white, yellow.
  Traduzir rótulos; enviar o código estável, sem inferir diagnóstico pela cor.
- Confirmação rápida de dose usa assinatura, UUID persistido e horário real.
  Repetição após resposta perdida deve reproduzir a mesma intenção.
- Sem sucesso otimista, reenvio automático ou gravações de teste no servidor
  familiar. Armazenar sessão/rascunhos criptografados; não guardar a senha.

## Limites

Este incremento exige os endpoints workspace e upcoming da API v2 do projeto
irmão. Não promete suporte a servidores antigos somente com `/api/` e token.
QR, exclusão/edição e migração dos dados locais do aplicativo Kotlin continuam
na matriz de paridade; o APK usa identidade distinta e não substitui o legado.
