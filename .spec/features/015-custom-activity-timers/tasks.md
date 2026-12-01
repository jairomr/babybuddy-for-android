# 015 — Tasks

- [x] Registrar autorização de Android e integração com feature 022 do servidor.
- [x] Ler regras do projeto e inventariar fluxo existente de timers/registro.
- [ ] Concluir serviços e contratos Ninja no servidor.
- [ ] Implementar modelos, cliente/store, rascunhos e reconciliação.
- [ ] Implementar catálogo e Start/Finalizar com histórico por criança.
- [ ] Integrar áreas/categorias cadastráveis e campos próprios.
- [ ] Testar em Docker Jatobá, medir >=95%, analisar e compilar.
- [ ] Comparar interação, validar visualmente e registrar disponibilidade de aparelho.

## Evidence — 2026-11-30

Inspeção estática em `b969d8d`; nenhum código executável Android alterado, nenhum
build/teste Android executado. Fundação backend da feature 022 implementada com
18 testes unitários e 5 de integração SQLite; isso não valida o aplicativo.
