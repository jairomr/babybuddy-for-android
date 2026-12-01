# Tasks

- [x] Corrigir botão Banho e incluir último seio opcional para Ambos.
- [x] Persistir seleção e integrar last_breast com proteção contra perda silenciosa.
- [x] Testes, análise e contrato HTTP no Jatobá.
- [x] Inspeção visual, APK, assinatura e download.
- [ ] Validação no aparelho.

## Evidências — 30/11/2026

Docker Jatobá, diretório exclusivo
`/home/jairomr/builds/babybuddy-for-android/bath-breast-20261130`.
Imagem `babybuddy-flutter:3.38.3`, ID
`sha256:bbfe082f214218926fa17698dc666e40eb6a1df322d17a2b4d3b63a7d83dfb03`.
Flutter3.38.3/Dart3.10.1, JDK21, Android build-tools36.0.0.
Limites de3–4 CPUs/6–8 GB para validação/build; backend2 CPUs/2 GB.

- Formatação e `flutter analyze`: aprovados, sem problemas.
- `flutter test --no-pub --concurrency=2 --reporter expanded --coverage`:
  **112 aprovados**, 25 condicionais pulados. Testes novos cobrem restauração,
  falha preservando escolha, envio somente para Ambos, servidor sem suporte,
  alternar/limpar seleção, fechar/retomar e salvar. Teste de banho confirma que
  o texto do tempo é descendente do botão e que tocar nele abre o registro.
- `last_breast_api_integration_test.dart` com API_TEST_URL explícita: aprovado;
  registro HTTP real retorna method=both breasts e last_breast=left.
  Runtime1.0.6 e snapshot somente leitura da feature020, SQLite/mídia em /tmp,
  usuários sintéticos e nenhuma porta publicada ou banco da família.
  Container `babybuddy-bath-breast-api-test` removido após o teste.
- `bath_breast_preview_test.dart` com PREVIEW=true: duas execuções aprovadas,
  quatro PNGs inspecionados (banho/amamentação nos temas claro/escuro).
  Tempo dentro do botão, sem cartão externo; último seio com controles diretos,
  seleção e notas legíveis em390×844.
- Manifesto lib/test local e remoto conferido, SHA256
  `9ca1e4ad00a866ce8aacac8eb2d4212dacc5bbade6ed5dbd651a8fe6935a8223`.
  Artefatos, cobertura, manifestos e logs em `artifacts/bath-breast/`.
- API/web não alteradas. Sem push ou validação física declarada.

## Entrega

- APK **0.9.2+18**, `artifacts/bath-breast/Maria-Morgana-0.9.2.apk`.
- Sete testes nativos aprovados em `:app:testDebugUnitTest`, zero falhas/erros.
- `flutter build apk --debug --target-platform android-arm64`: aprovado.
- Pacote `org.babybuddy.preview.babybuddy_mobile`, min29/target36 preservados.
- Assinatura SHA256 preservada:
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
- APK SHA256 `8d4b412e0fa8979206348741ce11b0abc67cbb986e8e7eb41bdbbb0407362b19`.
- Download LAN HTTP200: <http://192.168.10.1:18765/Maria-Morgana-0.9.2.apk>.
  Alias Maria-Morgana.apk atualizado; versões anteriores preservadas.
- ADB sem dispositivos e host sem KVM; validação da nova versão no aparelho pendente.
