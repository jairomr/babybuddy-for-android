# Implementation Plan

Regra Dart pura, comparando duração sem arredondar minutos. SummaryPanel lê
preferências da conta/criança ao abrir, retomar e voltar da configuração; erro
local preserva os limites conhecidos. Aplicar cor somente ao texto do intervalo.
Testar limites exatos e widgets nos dois temas, inclusive virada automática para
vermelho e troca de configuração. Formatação/análise/testes/build no Docker Jatobá.
APK 0.5.1+11, mantendo assinatura e versões anteriores no download LAN.

A primeira verificação nativa falhou antes de executar os testes por HTTP 429 ao
baixar android-all-instrumented (SDK 33) do Maven Central. Cache Maven persistente
adicionado ao runner Docker (`babybuddy-flutter-maven` em `/root/.m2`). Artefatos
13-robolectric-9030017-i7 (JAR/POM) obtidos do espelho Google do Maven Central,
checksums SHA-512 conferidos. Nenhum SDK/dependência instalado no PC local.
