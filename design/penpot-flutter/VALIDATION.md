# Execução — 02/12/2026

- [x] Inventário de 86 telas, formulários e estados em `design/penpot-flutter/screens.json`.
- [x] Página nova “App · Layouts e componentes” no arquivo existente.
- [x] Seis componentes básicos e 86 componentes de tela, com Flex aninhado.
- [x] +, menu lateral, engrenagem, Criança, Resumo/Métricas e Intercorrência em Hoje.
- [x] Fraldas com escolhas diretas em Hoje; sono/bruços concluem sem editor obrigatório.
- [x] Perfil com modos Desativado/Intervalo/Meta diária; exemplos 7, 8 e 9.
- [x] Resize Penpot: Hoje, perfil, comida, menu e login em 320 px sem overflow;
  PrimaryButton com 160 px mantém o centro do texto (diferença inferior a 0,001 px).
- [x] 99 arquivos extraídos da interface do Penpot to Flutter 0.0.48.
- [x] Saída original preservada e normalização reproduzível dos problemas do exportador.
- [x] Análise Flutter sem problemas.
- [x] Cinco testes: 86 telas em 320/430 px; menu→perfil→meta 9; centro do botão;
  renderização de Hoje, perfil, comida e resumo com fontes reais (172 layouts).
- [x] Build web release da galeria isolada aprovado.
- [x] Navegação no viewer Penpot observada: Resumo→+→Criança→meta 9→confirmação→Hoje.
- [x] Imagens do Flutter e do Penpot inspecionadas; fontes e ícones corrigidos.

## Ambiente e evidências

Checkout de referência HEAD `4d529f36895abdbc88a685e82a2c437a7a7d3664`, com alterações
preexistentes. Esta tarefa adiciona `design/penpot-flutter/` e esta especificação;
não substitui os fontes funcionais de `mobile/`.

Jatobá: `/home/jairomr/builds/babybuddy-for-android/penpot-handoff-20261202`.
Imagem `babybuddy-flutter:3.38.3`, ID
`sha256:f43046319afdebf0a94b4f69bedd5810552d211e218609977ef0e1d0b431f8d9`.
Containers limitados a 4 CPUs/8 GB. UID temporário 42420 evita o limite de
instâncias inotify do usuário root do host; nenhum serviço ou sysctl do host foi
alterado. SDK e HOME do container são descartáveis; cache Pub fica nesta execução.

Comando completo: `design/penpot-flutter/validate-remote.sh`.
Revisão final das fontes dos testes: `design/penpot-flutter/validate-remote.sh render`.
Logs e PNGs em `design/penpot-flutter/evidence/`.

## Limites da entrega

Trata-se de código de tela e protótipo de revisão; não há integração da nova
interface no APK, API, persistência, formulários reais, permissões ou notificações.
As telas do sistema são representações e os exemplos de dados são sintéticos.
Paridade funcional do app e validação em aparelho não são demonstradas por esta galeria.
Detalhes das correções do plugin em `design/penpot-flutter/EXPORT_NOTES.md`.
