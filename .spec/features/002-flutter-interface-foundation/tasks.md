# Flutter Interface Foundation — tasks

## Desenvolvimento

- [x] Atualizar autorização no AGENTS.md e registrar visual novo/ícones preservados.
- [x] Criar branch `feature/flutter-interface`, mantendo referência pré-migração.
- [x] Gerar projeto Flutter Android no Docker do Jatobá.
- [x] Implementar navegação, temas, localização e reutilização dos ícones.
- [x] Implementar demonstração de cuidados, medicação e diário por criança.
- [x] Adicionar testes de estado e interação e renderização de prévias.
- [x] Análise estática sem apontamentos e 20 testes de estado/interação aprovados.
- [x] Renderizar e inspecionar as telas principais e os formulários nos dois temas.
- [x] Concluir compilação e conferir identidade, versão, SDK mínimo e ABI do APK.

## Evidências

Comandos executados via SSH no Jatobá, dentro do container com limite de
4 CPUs/8 GiB, em 29/11/2026:

- `bash tools/flutter/remote.sh format`: formatação realizada no container e
  fontes devolvidos ao checkout local.
- `bash tools/flutter/remote.sh check`: formatação sem alterações, análise
  estática sem apontamentos; 20 testes passaram (14 de estado/regras e 6 de
  widgets). Dois testes de renderização ficam desabilitados nesta execução
  comum e são executados explicitamente pelo comando preview.
- `bash tools/flutter/remote.sh preview`: dois cenários de renderização
  passaram, gerando oito PNGs (Hoje, Remédios, confirmação e alimentação,
  cada um claro/escuro) em `artifacts/previews/`.

Inspecionadas visualmente as telas Hoje e Remédios nos dois temas, alimentação
nos dois temas e confirmação escura. Verificados ícones carregados, contraste,
seleção direta de alimento/método, quantidade opcional e ações da confirmação.
O teste de widgets também verifica largura 320 e escala de texto 1,5 nas três
abas. Isso não comprova todos os aparelhos, estados de teclado ou acessibilidade
por leitor de tela; não declarar revisão visual completa de todas as jornadas.

O editor de alimentação foi ajustado para manter Fechar e Salvar fora da área
rolável. Rascunho e timer sobrevivem ao cancelamento/retomada dentro da sessão.

Flutter 3.38.3 / Dart 3.10.1; JDK OpenJDK 21.0.8; Gradle 8.14;
AGP 8.11.1; Kotlin Android 2.2.20; compile/target SDK 36; mínimo 29;
NDK 28.2.13676358. Imagem base fixada pelo digest no Dockerfile.

APK debug compilado em 62,6 segundos na rodada final e recuperado em
`artifacts/babybuddy-preview.apk` (aproximadamente 77 MiB). `aapt dump badging`,
executado em Docker no Jatobá, confirmou pacote
`org.babybuddy.preview.babybuddy_mobile`, versão 0.1.0+1, mínimo API 29,
target API 36 e ABI `arm64-v8a`. Não contém assinatura de distribuição.

Revisão-base: `76044cb0e25c8903dc71e3d3be01ab6888ae0b82`, branch
`feature/flutter-interface`, com arquivos desta entrega ainda não commitados.
Manifesto SHA-256 dos fontes em `artifacts/sources.sha256`; logs completos
em `artifacts/check.log` e `artifacts/preview.log`. Relatório de cobertura em
`artifacts/lcov.info`; não foi estabelecido um limiar de cobertura nesta etapa.

Instalação e teste em aparelho/emulador **não realizados**.
Não havia `/dev/kvm` disponível na inspeção do Jatobá. Não confundir a
demonstração funcional com integração real da feature 001, migração de dados
ou compatibilidade de assinatura com o aplicativo anterior.
