# Plan

1. Ler `core/food_forms.py`, `food_portions.py`, `feeding_quantity_forms.py`,
   `feeding_quantities.py`, projeção dos formulários e FoodPortions.vue no projeto irmão.
2. Consumir `workspace/forms/feedings/?child_id=...`; sugestões/quick_options e
   opções de unidade do servidor. Enviar `food_entries` como string JSON em values,
   junto ao timer, sem writes separados ao catálogo.
3. Persistir porções e unidade nos rascunhos existentes; mostrar campos nativos
   localizados e manter sequência de timers. Servidor antigo conserva fluxo antigo,
   recusando salvar porções se deixar de oferecer suporte.
4. Testes e formatação exclusivamente Docker no Jatobá, diretório exclusivo
   `~/builds/babybuddy-for-android/food-catalog-20261130`.
5. Contrato HTTP em backend descartável, APK com assinatura persistente e prévias.
