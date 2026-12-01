# GitHub Releases

Workflow: `.github/workflows/flutter-release.yml`, Flutter 3.38.3.
As versões em `mobile/pubspec.yaml` e na tag devem coincidir: `0.17.0+27` → `v0.17.0`.
Branches/PRs validam e produzem artifacts; tags `v0.*` publicam a Release somente
quando validação e os três builds passarem. Não reutilizar tags já publicadas.

Downloads: APK Android universal, Windows x64 portátil e instalador por usuário,
IPA iOS sem assinatura e SHA256SUMS.txt. O ZIP Windows precisa ser extraído por
inteiro. A primeira entrega iOS não instala sem assinatura/provisionamento Apple.
Nenhum upload automático à App Store, TestFlight ou Microsoft Store.

## Assinatura Android

Secret do repositório: `ANDROID_KEYSTORE_BASE64`. Usar a chave persistente já
existente em `~/builds/babybuddy-for-android/signing/debug.keystore` no Jatobá.
Não gerar outra chave, não anexar a chave à Release, não incluí-la no Git.
O workflow verifica o certificado público antes de compilar e remove o arquivo
privado no fim do job. A senha/alias são os padrões da chave debug existente;
a identidade preservada permite atualizar as versões já entregues.

Com GitHub CLI autenticado, executar no Jatobá (sem imprimir o conteúdo):

```sh
base64 -w0 ~/builds/babybuddy-for-android/signing/debug.keystore |
  gh secret set ANDROID_KEYSTORE_BASE64 --repo jairomr/babybuddy-for-android
```

## Limites da primeira entrega

- Alarmes locais e caixa de notificações ainda são Android; as opções nativas
  não são oferecidas no iOS/Windows. Alertas de Hoje usam a API normalmente.
- Servidor configurado no próprio aplicativo. Abertura da web não transporta
  cookies/senha. Anexos usam cópias privadas e respeitam 10 MB por arquivo.
- Sessão no Keychain iOS/armazenamento seguro Windows. Entitlement de Keychain
  presente; certificado/perfil Apple ficam para uma entrega assinada futura.
- Instalador Windows não tem assinatura Authenticode nesta entrega.
- Build aprovado não substitui uso em dispositivo real.

Referências: [Flutter iOS](https://docs.flutter.dev/deployment/ios),
[armazenamento seguro](https://pub.dev/packages/flutter_secure_storage/versions/10.0.0),
[seletor nativo](https://pub.dev/packages/file_selector),
[abertura de URLs](https://pub.dev/packages/url_launcher).
