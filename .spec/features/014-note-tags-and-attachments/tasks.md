# Tasks

- [x] Inspecionar contratos atuais de tags/categorias e anexos.
- [x] Cliente multipart e download privado.
- [x] Notas com tags, anexos e persistência de rascunho.
- [x] Seletor/abertura Android e integração ao Diário.
- [x] Testes, prévias e build no Docker Jatobá.
- [x] Assinatura e download LAN conferidos.
- [ ] Validar seleção, cancelamento e abertura externa dos arquivos em Android físico.

## Evidências — 30/11/2026

Entrega 0.6.0+12. Comandos `bash tools/flutter/remote.sh format`, `check`,
`preview` e `notes-api`, executados em containers no host `jatoba`
(`jairo-Jatoba`), com caches persistentes e limites de CPU/memória.
Nenhum build ou teste executado no computador local.

- Flutter `babybuddy-flutter:3.38.3`, imagem
  `sha256:bbfe082f214218926fa17698dc666e40eb6a1df322d17a2b4d3b63a7d83dfb03`.
- Fontes em `~/builds/babybuddy-for-android/flutter-interface`; checkout base
  `76044cb0e25c8903dc71e3d3be01ab6888ae0b82` com alterações locais da migração.
  Manifesto `artifacts/notes-sources.sha256`, SHA256
  `cbc55d98509b104edfaec402d3e1539fc264958d66162b50ff3bf6d931043ade`.
- Análise sem problemas; 81 testes Dart/widgets aprovados, 10 condicionais
  ignorados na execução padrão; 7 testes nativos JUnit/Robolectric aprovados.
  Logs `artifacts/notes-format.log`, `notes-check.log` e XML em
  `artifacts/notes-native-tests/`.
- Seis prévias aprovadas em execução específica; notas nos temas claro/escuro
  em `artifacts/previews/notes-light.png` e `notes-dark.png`. Botão Salvar fixo
  na parte inferior; limites atuais de 10 MB por arquivo e 90 MB por envio.
- Contrato de notas aprovado contra Django descartável: categorias, tags com
  vírgula, upload multipart, download autenticado, edição, remoção e acesso
  negado sem permissão. Log `artifacts/notes-contract.log`.
- Backend de teste: runtime `ghcr.io/jairomr/babybuddy:1.0.6`, imagem
  `sha256:8485620dd71c2f3e0e156ca7b725f2fd2ecf81ae7194dfce340d8318dd9ec9de`,
  com fontes do backend `1af88ab04ca6e48454694b7843e5f2596e605cd1` montadas
  somente para leitura sobre `/app/www/public`. A imagem 1.0.6 sozinha não
  representa essa revisão. SQLite, mídia e usuários sintéticos descartáveis;
  container sem portas publicadas e sem banco da família. Fixtures versionadas
  em `tools/flutter/api-test/notes_start.py` e `notes_test_settings.py`.
- Tentativa da suíte HTTP completa não concluiu após falhas de isolamento e
  disponibilidade corrigidas no runner; não é declarada aprovada. O contrato
  específico de notas foi reexecutado e passou com os fontes finais.
- APK `artifacts/babybuddy-preview.apk`, nome distribuído
  `Maria-Morgana-0.6.0.apk`, SHA256
  `31149744b8bc3ec90b5c77b5f1b94c8fc58f2fe374ac007c2a1c54ef76f8c655`.
  Assinatura igual à 0.5.1, certificado SHA256
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
  Identidade e versão verificadas em `artifacts/notes-identity.log`.
- Download LAN: <http://192.168.10.1:18765/Maria-Morgana-0.6.0.apk>;
  alias `Maria-Morgana.apk` atualizado, versões anteriores preservadas.
  Resposta registrada em `artifacts/notes-download.log`.

Robolectric e testes de widgets não comprovam comportamento em aparelho.
Jatobá sem `/dev/kvm`; seleção pelo provedor de documentos, abertura no aplicativo
externo e atualização instalada continuam pendentes de teste físico.
Não houve alteração ou implantação da API/web nem publicação em loja.

## Documentation showcase — 2026-11-30

README principal atualizado para Flutter 0.6.0+12, com cinco prévias fictícias
(início, remédios, eventos, resumo e notas) e comandos conferidos nos scripts
remote.sh/container.sh. Guia legado preservado em README.legacy.md.
Documentados comandos Docker genéricos, sem nomes ou caminhos de máquinas
pessoais, assinatura persistente debug, artefatos e backend sintético dos testes HTTP.
Guia mobile alinhado com notas e lembretes locais já implementados.
Validação somente documental: imagens inspecionadas, links locais e diff
conferidos. Nenhum build ou teste executado para esta alteração documental.
