# Implementation plan

1. Conferir LoginFragment/GrabAppToken/Client e contratos da API irmã.
2. Criar cliente HTTP com sessão, CSRF, endereço configurável, timeout, TLS
   padrão e recusa de redirecionamentos; persistência segura sem senha.
3. Trocar entrada padrão da demonstração por login/restauração e store remoto.
4. Ligar cuidados, timers, histórico paginado, fraldas com cor e tratamentos.
5. Validar contratos contra banco SQLite descartável em Docker no Jatobá;
   testes de cliente/estado/widgets, análise estática e APK no mesmo host.
6. Disponibilizar APK por download na rede local e registrar limites reais.

Backend isolado: imagem existente `192.168.10.1:5000/babybuddy-test/backend:20261129-calendar-confirm`,
ID `sha256:9026208ebb99727fbe5f74408a305035420d8fa4f5de27d1435709fc7464110b`.
Container `babybuddy-mobile-api-test`, rede exclusiva `babybuddy-mobile-test`,
SQLite `/tmp/mobile-test.sqlite3` dentro do container, sem volumes de dados e
sem portas publicadas. Fixtures versionadas em `tools/flutter/api-test/`.
Não modifica os fontes nem os serviços do projeto irmão.

## k3s verificado em 29/11/2026

O usuário reforçou que já existe servidor no k3s. Namespace `babybuddy-test`,
Deployment `babybuddy`, pod com backend/frontend Ready (2/2), Service ClusterIP
`10.43.127.227`, portas 3000/8001. Sem Ingress/NodePort. O acesso atual usa túnel
local no PC; `127.0.0.1` não identifica o Jatobá no Android.

Backend implantado: `localhost:5000/babybuddy-test/backend@sha256:1b66021e853058cefc488a096c0096fe0be292d038432ee12296ec984be1ebdb`.
O digest de distribuição corresponde à imagem usada no teste descartável
(ID de configuração `9026208...` acima); não é outra versão da API.

ALLOWED_HOSTS observado: `127.0.0.1`, `localhost`, `testserver`.
CSRF_TRUSTED_ORIGINS: `http://127.0.0.1:3000`, `http://localhost:3000`.
Não alterar automaticamente esses valores nem expor o serviço apenas por detectar
sua existência. Confirmar o destino de teste no celular; manter o endereço
configurável no APK. Não excluir PVC, reinicializar SQLite nem semear fixtures
nesse ambiente, que contém uma cópia de dados existentes.

O usuário confirmou posteriormente o uso do k3s pela LAN. Configuração aplicada
com gateway Docker restrito a `192.168.10.1:18766` e ConfigMap de settings que
importa `k3s_test` e estende hosts/origens permitidos. Não há alteração de API,
imagem, banco, PVC ou credenciais. Manifests e rollback em `tools/k3s/`.
