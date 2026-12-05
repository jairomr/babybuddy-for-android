# Plano

1. Autorização para app e API confirmada em 05/12/2026. Referência definida:
   média dos mínimos e média dos máximos por tamanho das tabelas oficiais
   Pampers Brasil e Huggies Brasil. Dados ausentes não entram como zero.
2. Backend feature058: migração core.0062, campo opcional rash_severity,
   formulário e APIs compatíveis, detalhe no Diário e constraint no banco.
3. Cálculo puro e adaptador com permissão de peso; schema Ninja tipado
   size_forecast na resposta do estoque. Não alterar saldos/tamanho ativo.
4. Flutter: card existente em Cuidados/Resumo, escolhas opcionais na troca e
   edição, rascunho por conta/criança, histórico pendente via formulário em cache.
   Catálogos existentes atualizados, inglês fonte e português revisado.
5. Validação no Docker Jatobá: regras, banco SQLite/PostgreSQL, análise Flutter,
   testes de interação/offline, contrato HTTP sintético, testes nativos e APK.
   Fluxo conectado em dispositivo Android é evidência separada.

Método, tabela consolidada e fontes em
[backend feature058](../../../../babybuddy/.spec/features/058-diaper-size-forecast-and-rash/spec.md).
Publicação e implantação foram autorizadas posteriormente em 05/12/2026:
implantar API 3.5.0 e conferir o contrato antes de publicar APK 3.6.0+48
no atualizador da plataforma. Verificar assinatura, download e oferta da atualização.

Correção de 05/12/2026: remover o corte de 30 dias no serviço de previsão,
preservando a reta calculada a partir dos dois últimos pesos em datas distintas.
Responder data e dias até atingir o máximo médio, sem ocultar datas distantes.
O card mostra tamanho atual → próximo tamanho, prazo e data em destaque;
retirar as datas intermediárias de pesagem. Recalcular com novos pesos.
Manter o consumo do estoque como saldo dividido pela média diária existente.
Regressão unitária, HTTP e widget para P → M em 84 dias; publicar a correção
como API 3.5.1 e app 3.6.1+49 após os checks no Docker Jatobá.

Para a mudança de local, compartilhar estimate_on entre relatório de Peso e
previsão de tamanho. Acrescentar métrica localizada ao contrato existente de
insights; o renderer de Peso já consome esse contrato. Remover apenas a linha
de peso estimado das fraldas. Testar valor medido/estimado separados, unidades,
permissão exclusiva de peso e ausência de gravação.
