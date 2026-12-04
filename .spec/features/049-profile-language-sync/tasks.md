# Execução

- Implementados cliente de perfil e sincronização em SessionGate.
- Mantido seletor compacto e preferência local no login.
- Escrita confirmada pelo servidor; erro visível e sem repetição automática.
- Leitura antiga invalidada por escolha nova e logout.
- Checkout: feature/multiplatform-releases, base b5bd61edb18867a75c1043efcd3dd0607c3415d6, com alterações anteriores preservadas.
- Destino exclusivo: jatoba:~/builds/babybuddy-for-android/language-sync-20261204.
- Docker babybuddy-flutter:3.38.3, sha256:2bf694a4dc98069054e692cb97ca7b075c54974d026d6fb002629b8b06641173, 4 CPUs/8 GiB.
- Validação em andamento. Não houve escrita no banco da família.
- ADB não disponível no host e /dev/kvm ausente: fluxo conectado em Android ainda não validado.

## Validação automatizada

- `flutter analyze`: sem problemas.
- `flutter test test/profile_language_test.dart test/language_test.dart test/pairing_session_gate_test.dart`: 35 aprovados.
- Pareamento reexecutado com asserção explícita do idioma do perfil: dois aprovados.
- Comandos executados em Docker no destino acima, com cache Pub persistente.
- Log local: `artifacts/profile-language-sync/check.log`.
- Não executada integração HTTP real desta feature nem validação visual no fluxo conectado; testes usam contrato simulado.
- `flutter build apk --debug --target-platform android-arm64`: aprovado.
- APK de validação preservando versão atual do checkout (3.2.0+38), sem publicação ou substituição do APK distribuído: `artifacts/profile-language-sync/babybuddy-language-sync.apk`.
- Log: `artifacts/profile-language-sync/build.log`. Compilado com montagem da chave persistente do Jatobá.

Na feature051, conferência real corrigiu a rota para
`/api/v2/workspace/account/profile/`. Leitura e gravação pt-BR→en-US→pt-BR
validadas com sessão por senha no backend sintético Jatobá. Sessões de aplicativos
conectados continuam sujeitas às restrições de account/ do backend; sem mudança
nessas permissões neste incremento.
