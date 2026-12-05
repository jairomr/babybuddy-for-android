# Consultar e registrar cuidados offline

## Pedido confirmado em 05/12/2026

O aplicativo deve permitir consultar dados sincronizados e registrar cuidados
sem internet, enviando as operações quando a conexão voltar. A resposta do
usuário foi: “Consultar e registrar offline”.

Preservar telas, atalhos, escolhas, rascunhos e sequência dos registros atuais.
Não criar um app ou modo de demonstração separado. Primeiro login e acesso a
um servidor nunca sincronizado exigem conexão.

## Comportamento esperado

- Após uma conexão autenticada e sincronização inicial, abrir o app sem rede,
  inclusive após encerramento do processo ou reinício do aparelho.
- Manter dados separados por servidor, conta e criança. Trocar criança offline
  somente entre as disponíveis localmente; nunca transferir pendências para
  outra conta ou servidor.
- Salvar cada registro no armazenamento persistente antes de informar sucesso
  local. Exibir “Salvo neste aparelho”/“Pendente de sincronização”, distinguindo
  confirmação local de confirmação do servidor.
- Iniciar, parar e concluir timers sem rede, conservando o horário original e
  os campos já existentes. Não usar o horário de reconexão como horário do cuidado.
- Sincronizar ao retornar ao app e ao recuperar acesso real à API, com fila
  persistente e ordenação das operações dependentes. Wi-Fi conectado não é
  evidência de acesso ao servidor. Execução com app fechado precisa de integração
  própria e validação das restrições Android; não prometê-la por um timer Dart.
- Preservar pendências após falhas, resposta perdida, encerramento durante envio
  e atualização do aplicativo. Impedir duplicação entre app, widget e reenvios.
- Mostrar última sincronização, pendências e conflitos sem bloquear os cuidados
  com barras de carregamento ou diálogos em cada registro.
- Revalidar sessão e permissões ao reconectar. Resposta explícita de sessão
  revogada/expirada não pode ser mascarada como falta de rede. Pausar os envios,
  preservar pendências e solicitar autenticação no próprio aplicativo.
- Logout não descarta silenciosamente registros pendentes: permitir sincronizar,
  manter os dados protegidos para a mesma conta ou descartá-los explicitamente.
- Edições concorrentes exigem comparação de versão; não sobrescrever outra
  pessoa silenciosamente. Ações independentes podem continuar quando uma entra
  em conflito; ações dependentes aguardam resolução.

## Cobertura da entrega completa

| Área | Consulta offline | Gravação offline e particularidades |
| --- | --- | --- |
| Crianças e configuração | Perfis e preferências sincronizados | Separar preferências locais de alterações de perfil compartilhadas |
| Alimentação, comida, sono, extração, bruços | Histórico e formulários/catálogos locais | Timers locais, horários originais, rascunhos, porções e extração simultânea |
| Fraldas e banho | Últimos cuidados e opções locais | Registro imediato; estoque confirmado e alterações locais separados |
| Notas e anexos | Notas e arquivos já disponíveis no aparelho | Copiar anexos para armazenamento privado durável; limites existentes |
| Medicações | Tratamentos e ocorrências sincronizados | Administração local pendente; horário explícito e conflitos por ocorrência |
| Contagens e atividades | Definições e execuções locais | Início/fim originais, cancelamento e notas; conciliar execução do worker |
| Marcos, eventos, métricas e intercorrências | Dados e períodos disponíveis localmente | Operações pendentes com versão e reconciliação |
| Diário | Histórico sincronizado e registros pendentes | Edição/exclusão com identificação local e versão do servidor |
| Resumo, alertas e estoque | Última informação confirmada com sua data | Distinguir projeção local; não alterar fórmulas do servidor |
| Widgets e notificações | Estado e alarmes locais disponíveis | Mesma persistência/fila; evitar dois consumidores da mesma operação |
| Relatórios PDF, fotos e atualizações | Arquivos já baixados | Novo PDF, download de APK e recursos remotos exigem conexão |

Histórico disponível deve mostrar sua cobertura. Não alegar histórico completo
quando apenas páginas/períodos foram baixados. A política de pré-carregamento e
retenção será definida na implementação e documentada; pendências nunca entram
na limpeza de cache. Consultas ainda não sincronizadas mostram indisponibilidade,
sem apresentar lista vazia como ausência de registros.

## Contratos que precisam evoluir

Inspeção do checkout da API em 05/12/2026:

- `api_v2/workspace.py`: `EntryInput` e criação de recursos não têm identificador
  de operação para repetição segura; criação chama `resources.save_entry`.
- Confirmação de doses já recebe `request_key` e `expected_signature`, mas
  `time_mode=now` durante reenvio mudaria o horário real; offline exige horário
  explícito capturado no ato.
- `countdowns.StartInput` recebe `request_id`, mas não o instante original de
  início. Reenviar o início após reconectar não reproduz uma contagem offline.
- A proteção existente em operações específicas não constitui contrato geral
  de sincronização para todos os cuidados.

Proposta de extensão compatível: identificador estável por operação, consulta de
resultado, detecção de payload diferente para a mesma chave, revisão dos recursos
editáveis e preservação dos horários. Identidade, autorização, aplicação da
mutação e registro do resultado precisam ser coordenados atomicamente no
servidor. Incluir efeitos associados como baixa de estoque e extração simultânea.
Anexos precisam de recuperação e limpeza próprias, pois armazenamento de arquivos
não participa automaticamente da transação do banco.

Não detectar duplicatas apenas comparando horário/conteúdo: dois cuidados
legítimos podem ter os mesmos valores. Não implementar reenvio cego de POST.

O AGENTS.md limita alterações ao aplicativo por padrão. A extensão necessária
no projeto irmão está descrita aqui para delimitar a ampliação de escopo; não
foi implementada nem implantada nesta inspeção.

## Critérios de aceite

1. Abrir sem rede depois de sincronizar e depois de reiniciar o processo.
2. Registrar e consultar cuidados no fluxo normal sem passos adicionais.
3. Voltar à conexão e verificar os dados na API de teste, com horários originais.
4. Perder a resposta após commit e repetir a operação sem duplicar dados/efeitos.
5. Reiniciar durante envio e recuperar exatamente as pendências persistidas.
6. Validar duas contas, duas crianças, dois aparelhos e alterações concorrentes.
7. Validar sessão expirada/revogada, permissão removida, servidor indisponível,
   TLS inválido, disco cheio e erro de migração sem perder registros.
8. Conservar funcionamento conectado e a mecânica de registro existente.
9. Conferir notificações e widgets no Android real, além dos testes automatizados.

Estado: implementação app/API em homologação automatizada; validação Android
física e implantação da API permanecem separadas e pendentes. Ver tasks.md.
