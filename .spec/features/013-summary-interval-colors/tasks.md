# Tasks

- [x] Regra e integração com intervalos configurados por criança.
- [x] Testes/análise/build no Docker Jatobá.
- [x] Conferir prévias claro/escuro e assinatura.
- [x] Entregar APK 0.5.1+11 na LAN.

## Evidências — 30/11/2026

Docker Jatobá, host jairo-Jatoba, 4 CPUs/8 GiB, Flutter 3.38.3, imagem
`sha256:bbfe082f214218926fa17698dc666e40eb6a1df322d17a2b4d3b63a7d83dfb03`.
`bash tools/flutter/remote.sh format`, `check`, `preview`: análise sem problemas,
71 testes Dart/widgets e 4 testes nativos Robolectric aprovados; 4 cenários de
preview executados separadamente. Três contratos HTTP condicionais não reexecutados.
Prévia visual confirma alimentação amarela, fralda vermelha e demais textos com
cor original nos dois temas. Não houve teste em aparelho físico nem escrita na
instalação familiar. Nenhuma alteração no servidor ou nos alarmes.

Falha inicial de infraestrutura: Maven Central respondeu 429. JAR/POM do SDK33
foram obtidos do espelho Google do Maven Central com SHA-512 conferido; cache Maven
agora persistente no Docker Jatobá. Reexecução completa passou.

APK 0.5.1+11, identidade e assinatura preservadas; certificado SHA-256
`6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
APK SHA-256 `22b762da6e9581eed3765b5b76087c8dec5422b8a34bb6b60dfa71c7abeeaf34`.
Download LAN HTTP 200: `http://192.168.10.1:18765/Maria-Morgana-0.5.1.apk`.
Alias Maria-Morgana.apk atualizado, versões anteriores mantidas.

Logs `artifacts/colors-{format,check,preview,identity,maven-cache}.log`, falha
original em `artifacts/colors-check-maven429.log`, XML em `artifacts/colors-native-tests/`.
Fontes sobre HEAD 76044cb0e25c8903dc71e3d3be01ab6888ae0b82, alterações ainda não
commitadas. Manifesto `artifacts/colors-sources.sha256`, SHA-256 do manifesto:
`df33a460fb1051a60b3d5c8fc37dbedf5a0c35b7f6ff61ea487fdb795e997ce3`.
