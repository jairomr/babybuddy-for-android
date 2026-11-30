# Flutter Interface Foundation — technical plan

- Flutter 3.38.3 / Dart 3.10.1, imagem Cirrus Labs fixada por digest em
  `tools/flutter/Dockerfile`. JDK e SDKs pertencem à imagem; confirmar as
  versões efetivas nas evidências. Consultado o arquivo oficial de releases:
  https://docs.flutter.dev/install/archive.
- Projeto Android gerado pelo Flutter **no container do Jatobá**; API mínima 29,
  applicationId `org.babybuddy.preview.babybuddy_mobile`, versão inicial 0.1.0+1.
- `app/`: composição e temas; `core/`: ícones; `features/care/`: estado de
  demonstração e registro; `features/medications/`: cartão e confirmação;
  `l10n/`: catálogos ARB com geração padrão do Flutter.
- Estado via ChangeNotifier e relógio injetável. Sem biblioteca externa de
  gerenciamento de estado nesta fundação; as regras de demonstração são testadas
  sem relógio real. Separar este estado dos futuros repositórios HTTP.
- Ícones livres copiados sem redesenho; demais arquivos recuperados no Docker
  usando o mesmo endereço/ID do legado e conferidos por SHA-256 versionado.
- Scripts locais apenas transferem arquivos/operam SSH. Build, formatação,
  análise, testes, assets e prévias executam no container remoto, com 4 CPUs,
  limite de 8 GiB e caches Pub/Gradle em volumes dedicados.
- APK/relatórios/prévias retornam para `artifacts/`, ignorado no Git.
- Prévias são renderizações reais dos widgets Flutter por testes de imagem,
  não mockups HTML. Não substituem teste em dispositivo Android.

## Verificação

1. Formatação e análise estática.
2. Unitários: isolamento por criança, timers, rascunhos, valores opcionais,
   quantidade inválida, fraldas, horário real/antecipado e confirmação duplicada.
3. Widgets: alimentação com cancelamento/retomada, medicação em dois toques,
   cancelamento, escolha de horário, layout estreito e fonte ampliada.
4. Renderização de prévias claras/escuras e inspeção das imagens.
5. Build APK debug arm64. Instalação/dispositivo real permanece verificação
   separada; não declarar realizada se apenas houve build.
