# Tasks

- [x] Inspecionar layouts, manifesto e regras do repositório.
- [x] Implementar navegação e cartões adaptativos.
- [x] Validar rotação, janela dividida, texto ampliado e interações.
- [x] Análise, regressão e prévias no Docker Jatobá.
- [x] APK assinado e download LAN.
- [ ] Instalação e validação em tablet físico.

## Validação — 01/12/2026

- Snapshot exclusivo `~/builds/babybuddy-for-android/tablet-20261201`, host
  jairo-Jatoba. Base Git b969d8d71da450427d18da7fa07a0c703544ffd5 mais fontes
  locais preservados. Manifesto de 236 arquivos em artifacts/tablet/sources.sha256,
  SHA256 a4bca4ff0bb33da989bdc94533124e763a3c06495cb43ef080c00de2c2924a4b;
  verificação remota de todos os arquivos após retorno da formatação.
- Imagem babybuddy-flutter:3.38.3,
  sha256:10e5e4b9eec13fa5b1b6c613f30054326b4f2c040f6f8fe26306c54b1992cd2d.
  Containers com 4 CPUs/8GiB, caches existentes e chave de assinatura persistente.
- `bash tools/flutter/container.sh format`, `flutter analyze`,
  `flutter test --coverage --reporter expanded`: 171 testes aprovados e 47 testes
  condicionais ignorados (integração/prévias). Análise sem problemas.
- Quatro cenários novos: estado/timer/fralda preservados ao alternar 1280×800,
  800×1280 e480×800; duas colunas e retorno a uma; texto 1,6× em 1024×600;
  confirmação de dose em dois toques; atividade em andamento e título do evento
  preservados ao rotacionar, sem duplicar início; formulário limitado a 640dp.
- Dois testes antigos passaram a aguardar o layout estabilizar e trazer o botão
  à tela antes do toque. A nova composição monta todos os cartões de cada grupo;
  o teste não pode assumir que montar o widget significa já estar visível.
- Fixture de navegação ganhou o contrato de formulário de evento, necessário
  para o novo cenário de rotação com formulário aberto. Sem alteração na API.
- `flutter test --dart-define=PREVIEW=true --update-goldens
  test/tablet_preview_test.dart`: quatro cenários aprovados, 28 PNGs gerados
  (sete telas × duas orientações × dois temas). Amostras de cada orientação/tema
  e das telas Hoje, cuidados, atividades, Resumo/Diário, calendário e formulário
  inspecionadas. Após acertar o fundo da navegação lateral até o rodapé,
  análise, quatro testes específicos e prévias em paisagem repetidos e aprovados.
- Layout compacto mantém os cuidados e o menu inferior. Navegação lateral começa
  em 840dp de janela; cartões usam duas colunas desde 760dp úteis (limite cresce
  com a escala de fonte). Não há identificação por modelo de aparelho.
- Nenhum SDK, build, teste ou geração de imagens executado localmente. Logs,
  cobertura e prévias em artifacts/tablet/. Dados sintéticos; nenhuma escrita
  no backend da família. Não há mudança de contrato que exija nova API.

`cd mobile/android && ./gradlew :app:testDebugUnitTest --no-daemon
--max-workers=2` aprovado: 11 testes nativos, zero falhas/erros, XML coletados.
Build universal solicitado com `flutter build apk --debug --target-platform
android-arm,android-arm64,android-x64`. Android mínimo 29 (Android 10) preservado;
sem travar orientação, sem usar dimensão física/modelo para escolher layout.

Validação em tablet físico/emulador Android não realizada nesta entrega. Os
cenários acima são testes de widgets em janelas simuladas, não teste Android
instrumentado nem comprovação de entrega de notificações.


## Entrega

APK **0.16.0+26**, Maria Morgana, applicationId preservado
`org.babybuddy.preview.babybuddy_mobile`. Build universal concluído com retorno 0;
libflutter.so conferido nas três arquiteturas: arm64-v8a, armeabi-v7a e x86_64.
Assinatura SHA256 preservada:
6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172.

SHA256 do APK:
2c0940c5d2a282f0f76197c18ab08baa2a51f1aa0b0d4f951cd99f66a10bf85e.
Arquivo local, publicado e alias Maria-Morgana.apk conferidos com mesmo hash.
Download LAN HTTP200 confirmado, 161771682 bytes:
http://192.168.10.1:18765/Maria-Morgana-0.16.0.apk.
Mesmo APK atualiza o celular e instala no tablet Android 10+.
Teste em tablet físico permanece pendente.
