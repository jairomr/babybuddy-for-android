# Implementation Plan

Usar activity-charts por criança para registros completos (sem truncamento do
Diário) e categorias autorizadas. Pedir datas adjacentes (dois dias em cada lado)
para cobrir diferenças entre fuso do servidor e aparelho; recortar localmente.
Histórico filtrado por tipo/criança para último registro, sem limitar ao dia.
Ignorar datas futuras; distinguir ausência de dados de falta de permissão.

SummaryStore publica snapshot somente quando todas as leituras necessárias
terminam; mantém anterior em erro, deduplica refresh e ignora descarte. Tela
atualiza tempo localmente e sincroniza por minuto/retorno/manual/virada do dia.
Troca de criança recria estado sem expor snapshot da criança anterior.

Validar regras e widgets, temas claro/escuro e prévias em Docker Jatobá. APK
0.5.0+10 com assinatura existente. Nenhuma alteração no servidor.
