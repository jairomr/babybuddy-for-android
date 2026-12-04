# Execução
- Menu Mais e três telas integrados nos fontes; Métricas/Intercorrências usam
  os fluxos existentes. Perfil usa campos do servidor, incluindo intervalos/foto.
- Leitura da proposta: feature037, design/penpot-flutter/README.md e conversa
  original 01a2374e-a65c-7df2-a7ce-b34337f8b883.
- Destino exclusivo Jatobá: ~/builds/babybuddy-for-android/more-menu-20261204.
- Flutter Docker babybuddy-flutter:3.38.3, imagem
  sha256:2bf694a4dc98069054e692cb97ca7b075c54974d026d6fb002629b8b06641173,
  quatro CPUs/8 GiB. Cache Pub remoto persistente.
- Backend descartável more-menu-api, rede babybuddy-more-menu-20261204, SQLite
  e mídia em /tmp do container. Fixtures em tools/more-menu. Sem dados da família.
- Análise inicial passou. Primeira rodada teve falhas nos testes de navegação
  (fake sem contratos novos) e tradução (ícone antigo); ajustes em validação.
- Inspeção visual no app Android conectado e seletor/visualizador físicos pendentes.

## Contrato real

Backend sintético isolado no Docker Jatobá: login, alteração do nome da criança,
configuração de tamanho/alerta, definição de estoque em20, entrada adicional de5
(saldo25), criação de relatório7dias, acompanhamento até ready e download com
assinatura `%PDF-`: aprovados. Nenhum dado da família foi lido ou escrito.

A suíte completa inicial encontrou dois testes antigos incompatíveis com o estado
atual: Diário ainda sem seleção de aba e fixture de calendário com datas fixas de
novembro. Ajustados para a aba Diário e datas coerentes com o cenário corrente.
Na leitura dos contratos foi corrigida a rota do idioma para workspace/account/profile/;
a integração de ida/volta foi adicionada ao teste real.

Textos novos disponíveis em inglês e português; outros idiomas usam inglês nos
novos rótulos. Não declarar tradução revisada dos novos textos em28 idiomas.

Backend de referência: projeto irmão HEAD0d91ea70ad66d38d5e2bf8c425429a7d82f3eea5,
fontes sincronizados em diretório exclusivo. Imagem de validação
babybuddy-update-validation:20261204, com venv/cache do Jatobá; banco/mídia exclusivos.
O teste de calendário passou a escolher explicitamente um evento no dia consultado,
sem mudar o evento futuro usado pelos testes de lembretes.

## Resultado final de testes

- Análise estática: sem problemas, em Docker com UID isolado para contornar
  esgotamento de inotify do root, sem alterar sysctl/serviços do host.
- Suíte Flutter completa:260 aprovados,59 ignorados por configuração (prévia/
  integração sem seus ambientes). Nenhuma falha.
- Teste HTTP real: aprovado, incluindo envio de PNG no campo picture, idioma do
  perfil pt-BR→en-US→pt-BR, operações de estoque e PDF privado pronto/download.
- A mudança de data da fixture foi limitada ao cenário do calendário, mantendo
  os eventos futuros dos testes de lembretes. Regressão completa passou depois.
- Formulários reais estão no fluxo do app. Testes automatizados/HTTP não são
  evidência de inspeção visual ou instalação Android física.

## APK entregue

- Release Android arm64 3.3.0+40 compilado no Docker Jatobá (155 s).
- applicationId org.babybuddy.preview.babybuddy_mobile; minSdk29/targetSdk36.
- Assinatura persistente preservada: SHA-256
  6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172.
- APK: artifacts/more-menu/babybuddy-3.3.0.apk, 40015269 bytes.
  SHA-256 f123c447a10885788e893694c908238e61039bc4e7b41a4f2f0ad2260c22c9ee.
- Download LAN verificado HTTP200:
  http://192.168.10.1:18765/babybuddy-3.3.0-more-menu.apk.
- Logs completos e cobertura em artifacts/more-menu/final-validation.log e
  lcov.info; logs do backend isolado preservados no mesmo diretório.
- Container more-menu-api e rede exclusivos removidos após validação.
  Fontes/artefatos remotos e caches mantidos; serviços existentes preservados.
- Esta versão não foi publicada na plataforma. Instalação e inspeção visual
  em aparelho Android conectado continuam pendentes.

## Publicação autorizada

Versão 3.3.0+40 publicada em https://babybuddy.gcl.app.br pela API,
AppRelease id=2, status published. Download autenticado conferido pelo SHA-256
f123c447a10885788e893694c908238e61039bc4e7b41a4f2f0ad2260c22c9ee.
Consulta app-updates a partir de version_code=39 retorna esta publicação.
Respostas sem credenciais em artifacts/more-menu/platform-published.json e
platform-update-check.json. Token permanece somente no .env ignorado pelo Git.
Commit usa os fontes mobile do diretório de build validado no Jatobá; alterações
concorrentes da versão 3.3.1/feature052 são preservadas fora deste commit.
