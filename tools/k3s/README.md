# Android access to the existing k3s test server

Acesso pela LAN autorizado pelo usuário em 29/11/2026. Endpoint do app:
`http://192.168.10.1:18766`. O frontend/API continuam no namespace
`babybuddy-test`; nenhum banco foi copiado, apagado ou substituído.

Gateway Docker `babybuddy-mobile-gateway` no Jatobá, escutando somente no IP da
interface LAN `enp5s0`. Encaminha ao Service `babybuddy`, ClusterIP observado
`10.43.127.227:3000`. Preserva Host, Origin e CSRF; não reescreve credenciais nem
contorna autenticação. O backend carrega `babybuddy.settings.mobile_access`, arquivo montado pelo
ConfigMap `babybuddy-mobile-settings`, que importa as configurações existentes e
adiciona o host/origem LAN às listas permitidas, mantendo os hosts anteriores.
O sandbox fixa essas listas e ignora um simples override de ALLOWED_HOSTS no env. O frontend e o túnel
local continuam funcionando. A mudança pode ser sobreposta por um futuro apply
dos manifests do projeto irmão; integrar ali esta configuração se for mantida.

Imagem do gateway: frontend existente fixado pelo digest
`192.168.10.1:5000/babybuddy-test/frontend@sha256:3c2d8566c48ad22a77ac9b752a17d078f52df70a7f7bb22bcc9a5257dada6db1`.
Limites: 0,5 CPU, 64 MiB, sem capabilities, filesystem somente leitura e /tmp
em tmpfs. Política `unless-stopped`. Config remoto:
`~/builds/babybuddy-for-android/mobile-access/mobile-nginx.conf`.

Sem Ingress/NodePort ou exposição em interfaces adicionais. O IP LAN é obtido
por DHCP: caso mude, conferir a interface e atualizar bind, server_name e
as listas no ConfigMap. Se o Service for recriado e mudar de IP, atualizar proxy_pass.

## Desfazer somente este acesso

```bash
ssh jatoba docker rm -f babybuddy-mobile-gateway
kubectl --context default -n babybuddy-test patch deployment babybuddy --type=strategic --patch-file tools/k3s/mobile-rollback-patch.yaml
kubectl --context default -n babybuddy-test rollout status deployment/babybuddy --timeout=60s
kubectl --context default -n babybuddy-test delete configmap babybuddy-mobile-settings
```

O override de DJANGO_SETTINGS_MODULE estava ausente antes desta mudança; a
imagem usa `babybuddy.settings.k3s_test` por padrão. Rever a reversão caso outra
manutenção tenha alterado a configuração posteriormente.
O PVC `babybuddy-data` não participa destes comandos.

## Reaplicar a configuração do k3s

```bash
kubectl --context default apply -f tools/k3s/mobile-settings.yaml
kubectl --context default -n babybuddy-test patch deployment babybuddy --type=strategic --patch-file tools/k3s/mobile-deployment-patch.yaml
kubectl --context default -n babybuddy-test rollout status deployment/babybuddy --timeout=60s
```

O gateway usa `mobile-nginx.conf`, montado em `/etc/nginx/nginx.conf`, e inicia
`nginx -g 'daemon off;'`, com entrypoint `nginx`. Diretórios temporários de
nginx ficam exclusivamente no tmpfs. Não há senha/token no ConfigMap ou no proxy.
