# 045 — Care Infographics and WHO Reference

Status: released 3.1.4; physical-device validation unavailable. Created: 2026-12-04.

Transformar cards de peso, altura e mamadas em infográficos no resumo, relatórios web, Android e PDF. Preservar narrativas e contratos anteriores. Destacar última medida, variação e extrapolação de 30 dias, e mediana, faixa central e percentil pessoal de mamadas nos 7 dias anteriores, com exclusões estatísticas explícitas.

Comparar medida de crescimento com P3–P97 das tabelas diárias OMS já utilizadas pelos gráficos, por sexo cadastrado e idade na medição. Não confundir essa faixa descritiva com diagnóstico, nem P3/P97 com −2/+2 escores-z. Indicar abaixo/dentro/acima da faixa, unidades e fonte. Peso isolado não classifica sobrepeso. Exibir idade corrigida quando aplicável e pressuposto de postura para comprimento/altura. Dados ausentes ou idade fora da tabela: referência indisponível com motivo, sem extrapolação.

Critérios: mesmos valores nos três canais; limites inclusivos; sem alteração de registros, banco, permissões ou temas globais; tradução gettext; testes e cobertura unitária >=95% de código novo/alterado; PDF renderizado e inspeção visual web/Android quando ambiente disponível.

## Weekly comparison update

Usuário escolheu7 dias anteriores, mediana e faixa central Q1–Q3; pediu excluir
pontos fora da curva só da comparação e registrar exigência de evidência OMS/
científica em AGENTS.md. Servidor define janela/filtro e envia métricas, contagens
e fonte NIST. App apenas renderiza, mantendo os registros originais. Semântica e
referências completas na feature049 do servidor. Versão final3.1.4+36.
