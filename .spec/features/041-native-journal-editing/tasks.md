# Verificação no Jatobá

A análise de lib e test passou sem apontamentos. A suíte Flutter teve 220 testes aprovados e 54 ignorados. Em uma execução adicional do app conectado ao backend isolado, o teste abriu Editar pelo Resumo para alimentação, fralda, sono, tempo de bruços, extração, banho e medicação. Em cada formulário, alterou a observação, salvou e conferiu por API o ID, o texto, o total de registros e os instantes originais.

APK Android arm64 de depuração em artifacts/BabyBuddy-Edicao-No-Celular.apk. SHA256 a4daf975dce773febe6b4c7b1fc66a7c91dcbeb2a15a53312da824fbed04023d. Instalação em aparelho físico pendente.

Conferência com a edição web: campos condicionais de alimentação e extração
ajustados no Flutter. A edição apresenta as mensagens de validação da API.
No Docker do Jatobá, 223 testes passaram e 54 foram pulados. Na sessão de teste
conectada, sete editores foram abertos e a API rejeitou datas invertidas de sono.
APK debug ARM64 em artifacts/BabyBuddy-Regras-Edicao.apk. Sem teste físico.

A edição de fralda reutiliza os componentes de conteúdo e cor da tela Hoje.
A data, a quantidade opcional e a pomada seguem o formulário de troca da
plataforma. Notas e etiquetas avançadas ficam juntas e começam abertas se
preenchidas. No Jatobá, o editor conectado foi exercitado com seleção
independente de Xixi/Cocô e troca de cor, sem gravar a alteração de teste.

Revisão dos demais editores, com os formulários Django, os componentes Vue
e o cadastro Flutter consultados antes das mudanças:

| Registro | Comportamento conferido |
|---|---|
| Alimentação | Tipo, métodos válidos, ícones do app, último seio, volume e porções conforme o tipo. |
| Extração | Ajuste de quantidade compartilhado com o cadastro, total ou lados, total calculado. |
| Sono | Início, fim, escolha de soneca, notas e etiquetas. |
| Tempo de bruços | Início, fim, marco opcional, notas e etiquetas. |
| Banho | Mesmo botão de horário do cadastro e notas, sem etiquetas no contrato. |
| Medicação | Horário, nome, dose, unidade, intervalo opcional até a próxima dose, notas e etiquetas. |
| Anotações | Data e hora editáveis e mantidas no rascunho, junto de texto, tags e anexos. |
| Intercorrência | Situação e intensidade da API, data/hora e notas no editor de saúde. |
| Peso, altura, perímetro cefálico, temperatura e IMC | Valor e data do registro, horário quando aplicável, unidade de perfil e campos de notas/etiquetas se disponíveis. |

No app conectado ao backend de testes, foram abertas as 14 telas de edição.
Foram feitas gravações nos 14 tipos, com releitura pela API. Para os sete
cuidados do editor do Diário, a verificação também comparou a quantidade de
registros e os instantes de início/fim antes e depois de editar as notas.
A anotação teve sua data editada. Os testes conectados usam o Flutter test
runner em Docker e não substituem teste em aparelho físico.
