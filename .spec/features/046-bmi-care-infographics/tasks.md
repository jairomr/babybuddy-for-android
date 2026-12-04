# Tasks

- [x] Inspecionar regras existentes e fonte OMS.
- [x] Verificar card genérico existente com IMC e fontes de medidas.
- [x] Testar em Docker Jatobá e compilar APK.
- [ ] Confirmar publicação final do servidor.

2026-12-04: Flutter3.38.3 Docker Jatobá no mesmo ambiente documentado na feature045.
Componente Dart existente já suporta kind=bmi/ícone e contrato genérico; não houve
mudança de produção no cliente. Novo teste verifica quatro cards, fontes de peso/
altura e ícone IMC em320px nos temas claro/escuro. `flutter analyze`: sem problemas.
`flutter test --coverage test/care_insights_test.dart test/summary_widget_test.dart
test/health_widget_test.dart`:16 testes aprovados. `flutter build apk --release`:
90,8s, versão3.1.5+37. Package, SDK mínimo29 e certificado preservados.
APK SHA25617b371c273f925e14d1eb6a440345735d5b0904987169dd28ec39f7bed76fbfd.
Download versionado Jatobá verificado integralmente; alias permanece3.1.4 até
confirmar a nova implantação. Nenhum dispositivo físico foi testado.
Servidor feature051:97 testes unitários,400/400 linhas100%,8 integrações e6 testes
web direcionados. PDF de4 páginas e componente SSR sintético conferidos no navegador.
