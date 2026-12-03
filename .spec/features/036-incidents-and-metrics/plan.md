# Plano

1. Reutilizar cliente autenticado, armazenamento seguro, tema e navegação.
2. Implementar estado específico para seis recursos de saúde e suas permissões.
3. Formulários dedicados: escolhas diretas de situação/intensidade e medição numérica
   com unidade do perfil, data, horário quando suportado e notas opcionais.
4. Cards de métricas com último valor do resource list; histórico paginado e gráfico
   de séries retornadas por reports/{kind}/?reference=off.
5. Integrar Hoje, Resumo e filtro de Intercorrências no Diário.
6. Testar contratos HTTP contra backend sintético, regras de rascunhos, concorrência,
   permissões, paginação, widgets, claro/escuro e fonte ampliada.
7. Compilar release com assinatura existente; coletar evidências e APK versionado.

Contratos inspecionados: dashboard/workspace/{catalog,resources,form_projection}.py,
core/{forms,incident_forms,measurement_forms}.py, reports/{services,insights}.py.
Fonte atual: branch feature/multiplatform-releases, HEAD 4d529f36895abdbc88a685e82a2c437a7a7d3664,
com alterações anteriores preservadas. Jatobá confirmado como jairo-Jatoba;
image babybuddy-flutter:3.38.3 sha256:f43046319afdebf0a94b4f69bedd5810552d211e218609977ef0e1d0b431f8d9.
Execução exclusiva: ~/builds/babybuddy-for-android/incidents-metrics-20261202.
