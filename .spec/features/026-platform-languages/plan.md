# Plano

1. Usar os catálogos gettext da plataforma para textos idênticos. Completar
   os textos próprios do app com tradução automática inicial, preservando
   placeholders; registrar essa origem e a necessidade de revisão linguística.
2. Manter as traduções ARB versionadas, sem serviço externo em runtime ou build.
3. Criar seletor compartilhado com as 28 opções e códigos regionais explícitos.
4. Validar cobertura, placeholders, troca de idioma, RTL e layout no Docker
   do Jatobá. Compilar APK com a assinatura persistente.
