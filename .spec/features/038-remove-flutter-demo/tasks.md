# Validação de 02/12/2026

- Removidos o modo de demonstração da interface e os dados simulados de produção. Os testes de unidade podem instanciar TestCareStore em test/support.
- Execução no Jatobá em ~/builds/babybuddy-for-android/remove-demo.ohNRVe com babybuddy-flutter:3.38.3.
- Teste do formulário de sessão Flutter com HTTP real, SQLite isolado e servidor Django no Jatobá. Login, criança cadastrada, remédio cadastrado e botão de widgets verificados. O banco desta execução era descartável. Contrato de sessão, fralda, cronômetro, anotação e dose também aprovado.
- flutter test com 210 aprovados, 54 ignorados e 4 falhas em health_widget_test.dart. As mesmas quatro falhas foram reproduzidas nos fontes anteriores à remoção. Análise estática com nove observações informativas nos arquivos de Saúde.
- flutter build apk --debug --no-pub --target-platform android-arm64 concluído. APK em artifacts/remove-flutter-demo/BabyBuddy-debug-arm64.apk. Sem instalação em aparelho físico.
- Após corrigir as interações nos testes de Saúde e as respostas de teste usadas na troca de criança, os quatro cenários passaram em execução isolada. A nova execução de `flutter test --no-pub --concurrency=3 --reporter expanded` no Docker do Jatobá (imagem babybuddy-flutter:3.38.3) terminou com código 0, 214 aprovados, 54 ignorados e zero falhas. Log remoto em `~/builds/babybuddy-for-android/remove-demo.ohNRVe/suite-fixed.log`.
