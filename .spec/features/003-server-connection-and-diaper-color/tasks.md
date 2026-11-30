# Tasks and evidence

- [x] Conferir login legado e contrato v2, incluindo cor e nomes dos timers.
- [x] Implementar login configurável, sessão, CSRF e armazenamento seguro.
- [x] Ligar registros, histórico, timers, tratamentos e cor da fralda.
- [x] Aprovar teste HTTP integrado contra Django isolado: sessão, cor, registros, timers e dose; repetição após perda de resposta mantém exatamente uma administração.
- [x] Aprovar testes de cliente, widgets e análise estática: 25 testes, análise sem achados.
- [x] Compilar APK 0.2.0+2 no Jatobá e disponibilizar download LAN.
- [ ] Instalação e teste instrumentado em Android real/emulador.

Nenhum teste usa a instalação da família. Ausência de ADB/KVM foi observada
no Jatobá em 29/11/2026; validação via Flutter VM não é teste instrumentado.

Validação visual: `remote.sh preview` aprovou dois cenários (claro/escuro),
produzindo 12 PNGs incluindo login e seleção de cor. Inspeção das imagens do
login claro e da fralda escura confirmou rótulos e seleção legíveis. Fixtures
visuais continuam sintéticas; a entrada normal usa SessionGate/API.

## Entrega de 29/11/2026

- Comandos: `remote.sh format`, `remote.sh check`, `remote.sh preview`.
- `check`: formatação aprovada, `flutter analyze` sem achados, 25 testes aprovados;
  3 skips esperados (dois cenários de renderização e um de contrato, executados à parte).
- Contrato final: `container.sh api` no checkout remoto `flutter-interface-preview`,
  Docker na rede `babybuddy-mobile-test`, 2 CPU/4GiB, mesmo backend/digest do k3s.
  Um teste integrado com múltiplas operações aprovado; `artifacts/api.log`.
- Renderização: 2 cenários aprovados, 12 imagens (6 telas por tema).
- APK: `artifacts/babybuddy-preview.apk`, 89.362.113 bytes, ARM64,
  `org.babybuddy.preview.babybuddy_mobile`, versionCode 2, versionName 0.2.0,
  minSdk 29, target/compileSdk 36, INTERNET presente. A dependência de storage
  também instalou Android SDK Platform 35 no cache remoto durante a compilação.
- SHA-256: `cb0d38c2498fbd0369a63b9d33735d12738bb75726413b4e8457d74d12dc789c`.
- Download LAN temporário: `http://192.168.10.1:18765/BabyBuddy-Preview-0.2.0.apk`.
  HEAD 200, tamanho e tipo APK verificados em container Docker no Jatobá.
- Acesso ao k3s pela LAN autorizado pelo usuário e configurado em
  `http://192.168.10.1:18766`. Gateway somente na interface LAN, ConfigMap com
  hosts/origens explícitos; detalhes e rollback em `tools/k3s/README.md`.
  Deployment Ready 2/2 após rollout; GET frontend/session HTTP 200 e CSRF
  disponível. Sem login automatizado nem escrita de cuidados no banco do k3s.
- APK não instalado em aparelho nesta sessão. Keystore Android real, teclado,
  reconexão em dispositivo e jornadas instrumentadas continuam pendentes.
- QR, exclusão/edição e importação dos dados privados do Kotlin não implementados.
