# Tasks

- [x] Três widgets Android com configuração por criança/conta.
- [x] Alimentação inicia pelo widget; Parar abre método no app e conserva o horário.
- [x] Fralda: xixi/cocô/cor e gravação direta, com confirmação e sem reenvio automático.
- [x] Comida abre formulário direto sem timer; atalho abre a criança.
- [x] Nome Baby Buddy e versão 3.0.0+28, com identidade/assinatura preservadas.
- [x] Testes, análise, APK e assinatura no Docker Jatobá.
- [ ] Validação física no launcher Android (separada dos testes automatizados).

## Evidências — 01/12/2026

- Fontes remotos: `~/builds/babybuddy-for-android/widgets-20261201/source`.
- Imagem `babybuddy-flutter:3.38.3`, ID
  `sha256:10e5e4b9eec13fa5b1b6c613f30054326b4f2c040f6f8fe26306c54b1992cd2d`;
  containers limitados a quatro CPUs e 8 GiB, caches Pub/Gradle/Maven/SDK.
- `flutter analyze`: sem problemas. Suíte Dart/widgets com 179 testes aprovados
  e 47 condicionais ignorados; depois, três novos testes de navegação e nove
  casos pertinentes (incluindo regressão de Atividades) aprovados na revisão final.
- `:app:testDebugUnitTest`: 16 testes nativos aprovados, cinco específicos dos
  widgets (isolamento, intents, toque duplicado, resposta incerta e RemoteViews).
- Prévias Android renderizadas no Robolectric e inspecionadas: alimentação,
  fralda e comida em `artifacts/widgets/previews/`. Não são capturas de aparelho.
- APK release universal ARMv7/ARM64/x86_64: `3.0.0+28`, Android mínimo 29,
  label `Baby Buddy`, applicationId `org.babybuddy.preview.babybuddy_mobile`.
- Certificado SHA-256, conferido com apksigner 36.0.0:
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
- `Baby-Buddy-3.0.0.apk`, 61.849.223 bytes, SHA-256:
  `1b8a1a1603b6c2f92dadbda393ae8e5435f0b49f1a99f1581bda7ab070add4e5`.
- Download LAN: `http://192.168.10.1:18765/Baby-Buddy-3.0.0.apk`.
- Logs: `artifacts/widgets/check-final.log`, `release-final.log`, `apk-final.log`.
- ADB consultado em Docker com USB: nenhum dispositivo; `/dev/kvm` ausente.
  Fixação real, entrega do serviço em segundo plano e interação no launcher
  permanecem pendentes. Nenhuma gravação de teste no backend da família.

## Limites e funcionamento

O widget de alimentação consulta timers antes de iniciar e tem atualização
manual para alterações de outros cuidadores. Não há polling contínuo fechado.
Parar conserva o término no rascunho daquele timer, inclusive ao reabrir o app.
A fralda usa uma execução de serviço em primeiro plano por toque e a sessão
segura existente; só confirma após resposta do servidor. Após salvar é preciso
Novo registro; resposta incerta pede conferir o app antes de criar outro.
Os alarmes de intervalo são atualizados após confirmação da fralda.

Os três widgets aparecem separadamente no seletor Android, com tamanhos próprios.
O ícone no cartão da criança solicita fixação do widget ou do atalho no launcher.
Nome/versão também ajustados nos fontes iOS/Windows; nenhum novo build dessas
plataformas nem publicação GitHub faz parte desta evidência Android. Rótulos
novos possuem inglês/pt-BR; demais idiomas usam inglês como fallback nesses
rótulos, preservando seus catálogos anteriores.
