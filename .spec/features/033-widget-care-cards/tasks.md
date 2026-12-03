# Tasks

- [x] Último registro e cores por perfil, separados do timer ativo.
- [x] Visual e controles como os cards do app.
- [x] Testes e prévias no Docker Jatobá.
- [x] APK 3.0.1, assinatura e download conferidos.
- [ ] Validação física no launcher.

## Evidências — 01/12/2026

Fontes locais sobre a branch feature/multiplatform-releases, incluindo as
features 032/033 ainda não commitadas. Execução exclusiva no Docker Jatobá,
diretório ~/builds/babybuddy-for-android/widget-cards-20261201/source.
Imagem babybuddy-flutter:3.38.3,
sha256:10e5e4b9eec13fa5b1b6c613f30054326b4f2c040f6f8fe26306c54b1992cd2d,
limites de quatro CPUs e 8 GiB; caches Pub/Gradle/Maven/SDK persistentes.

Análise sem problemas; suíte Flutter completa com 184 testes aprovados e
47 condicionais ignorados. Robolectric: 19 testes aprovados, incluindo oito
dos widgets. Logs em artifacts/widget-cards/. Prévias dos três widgets em
temas claro/escuro em artifacts/widget-cards/previews/.

Alimentação usa o fim do último registro confirmado; timer em andamento
não reinicia o intervalo. Cache protege contra leituras anteriores ao registro.
Meta diária de fraldas tem precedência e preserva frações do intervalo.
Normal verde, amarelo a partir de 80%, vermelho estritamente após o prazo.
Sem intervalo válido, não aplicar alerta. Opções de cor e pomada são diretas.
Paletas vêm do tema Flutter; modo sistema acompanha a configuração Android.

Atualização do relógio é local. Mudança de cor agenda redesenho local, sem
consulta de rede; Android pode atrasar alarmes inexatos. Registros de outros
cuidadores exigem sincronização pelo app ou botão atualizar do widget.
Nenhuma escrita no backend familiar. Prévias Robolectric não comprovam
comportamento no launcher físico; ADB sem dispositivo e KVM indisponível na
verificação desta sessão. Widgets antigos podem exigir redimensionar ou
adicionar novamente para acomodar a nova altura.


APK universal 3.0.1+29: Baby-Buddy-3.0.1.apk, 61.910.795 bytes.
SHA256: ddaeac74505a8f4ab1d41d196a95f2c479a5093cbab2480c29537846e8cd7138.
Assinatura preservada:
6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172.
Download LAN: http://192.168.10.1:18765/Baby-Buddy-3.0.1.apk.
