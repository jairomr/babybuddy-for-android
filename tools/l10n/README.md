# Catálogos Android

As 28 opções seguem `babybuddy/settings/base.py:LANGUAGES` da plataforma
(inspeção em 2026-12-01, HEAD `34ac02a00fd1701fd5063f5b6e75609b241e1c55`).
O mapa entre códigos da plataforma e Flutter fica em `language_select.dart`.
Os catálogos base `en`, `pt` (pt-BR legado) e `zh` são fallbacks do gerador;
o select apresenta somente as 28 opções explícitas.

Origem: inglês e pt-BR existentes; textos coincidentes reutilizados dos
`locale/*/LC_MESSAGES/django.mo` da plataforma. Demais mensagens receberam
tradução automática inicial (Google Translate), seguida de correções de
contexto de administração, horários, datas e abreviações de duração.
Ainda é necessária revisão por falantes dos novos idiomas. Nomes/conteúdo
escritos pelos cuidadores não são traduzidos. O servidor pode priorizar o
idioma do perfil do usuário para seu conteúdo, apesar de Accept-Language.

`translate_catalogs.py` é ferramenta de manutenção explícita, não faz parte
do build ou runtime. Envia somente os textos públicos da interface. Preserva
arquivos existentes para não sobrescrever revisão manual. Executar apenas
em Docker no Jatobá, com checkout em `/workspace` e catálogos da plataforma
em `/platform-locale` (somente leitura). Os ARBs e recursos Android gerados
são versionados; o aplicativo não depende do serviço de tradução.

Validação offline no mesmo container:

```sh
python3 tools/l10n/validate_catalogs.py
cd mobile
flutter test test/language_test.dart
```

A validação confere cobertura integral e placeholders; não comprova qualidade
linguística nem visualização no aparelho. Prévias ficam em
`test/language_preview_test.dart`, ativadas por `PREVIEW=true`.
