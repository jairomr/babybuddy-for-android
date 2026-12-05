# Execução e evidências

## Cobertura da revisão dos fontes

- Hoje/cuidados/Diário: escolhas, filtros, tags e ações com espaço entre linhas;
  cartões de atalhos mantêm o espaçamento do grid existente.
- Resumo: separação dos cartões analíticos; Resumo de cuidados e Métricas mantêm
  AdaptiveCards, que já oferece 12 pontos nas duas direções.
- Estoque: 12 pontos entre ações e campos do diálogo; seletor de operação ocupa
  largura disponível para não estourar em português/fonte ampliada.
- Perfil: espaço entre foto, nome do arquivo e botão; formulário já usa 16 pontos.
- PDFs: campos separados e cartões com margem inferior de12 pontos.
- Eventos, banho, contagens, atividades e porções: cartões consecutivos separados;
  botões e escolhas que quebram linha têm runSpacing. Formulário de atividade,
  notas de contagem e ações de evento recebem separação vertical.
- Alertas, histórico de saúde, tags, alimentos e configurações: Wrap sem intervalo
  vertical corrigido; diálogos recebem espaço entre ações quando empilhadas.
- Lembretes de intervalo: cartões e aviso de configuração separados.
- Login, conexão QR, atualizações, doses e tratamentos já tinham separação entre
  ações; preservada. Editores de cuidados/saúde já separam blocos; mantidos,
  exceto quebras de linha identificadas e ações de diálogos.
- Não alterado o tema global de margem dos cartões para evitar duplicar espaços
  em grids, listas separadas e widgets compostos. Nenhuma ação foi removida.

## Validação

Destino exclusivo: ~/builds/babybuddy-for-android/spacing-review-20261204.
Imagem babybuddy-flutter:3.38.3,
sha256:2bf694a4dc98069054e692cb97ca7b075c54974d026d6fb002629b8b06641173.
Build/testes com4CPU/8GiB; análise com2CPU/4GiB e UID isolado.
Testes de widgets reais em360/640 pontos, fonte1/1,6, estoque/diálogo/PDF.
Primeira rodada corrigiu o finder de FilledButton.icon; segunda reproduziu
RenderFlex overflow no seletor de operação de estoque, corrigido com isExpanded.
Assets legados copiados do diretório de build anterior no Jatobá.
Logs locais em artifacts/spacing-review/. Sem testes escritos na base da família.

Inspeção visual no app Android conectado e instalação física permanecem pendentes.
Testes de widgets não são apresentados como validação visual no dispositivo.

Os4cenários direcionados de espaçamento passaram após considerar tolerância
numérica de0,01ponto nas coordenadas do Flutter. A primeira suíte completa usou
cache de assets criado antes da cópia dos ícones; a execução exclusiva foi
interrompida e o cache limpo via flutter clean no Docker. Nova suíte com assets
completos em andamento; logs anteriores preservados para diagnóstico.

Resultado com cache limpo:267 testes aprovados,59 condicionais ignorados, sem
falhas (80s). Análise estática final sem problemas (17,9s). Inclui os4cenários de
espaçamento e as regressões existentes de navegação, tablet, registros e estoque.
Hashes de todos os módulos de features, tema/layout e pubspec iguais entre
checkout e diretório remoto, em sources.sha256/built-sources.sha256.

Comandos executados dentro de mobile/ no container de validação:

```sh
dart format lib test/layout_spacing_test.dart
flutter clean
flutter pub get
flutter test --coverage --reporter expanded
flutter build apk --release --target-platform android-arm64
/opt/android-sdk-linux/build-tools/36.0.0/apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk
/opt/android-sdk-linux/build-tools/36.0.0/aapt dump badging build/app/outputs/flutter-apk/app-release.apk
```

Análise: bash tools/app-updates/analyze-isolated-user.sh em container separado.

## Lançamento

APK3.3.2+42 Android ARM64 release compilado em153,8s. Assinatura preservada:
6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172.
Pacote org.babybuddy.preview.babybuddy_mobile, minSdk29/targetSdk36.
APK SHA256:1be9b3be1d80511c491033ae81b92cc048282a6e9a5bf2f19748c3657df8857f.
Publicado em https://babybuddy.gcl.app.br, AppRelease id=3, status published.
Download autenticado conferido por hash; app-updates a partir da versão40 retorna
esta publicação. Respostas sem credenciais preservadas em artifacts/spacing-review/.
Download LAN HTTP200: http://192.168.10.1:18765/babybuddy-3.3.2-spacing.apk.
Fonte local conferida novamente contra hashes do build antes do commit.
Inclui feature052/card de estoque e todas as alterações pendentes autorizadas.
Sem push Git nesta entrega. Instalação/inspeção física continuam pendentes.
