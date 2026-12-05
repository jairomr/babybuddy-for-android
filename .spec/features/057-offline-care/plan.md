# Plano de implementação

## Estado observado

`SessionGate.restore` consulta `session/` antes de abrir o app. O cookie salvo
não inclui identidade suficiente para restaurar o usuário offline;
`BabyBuddyApi.session` preenche `username` pela rede. `ApiCareStore.initialize`
consulta dashboard e recarrega histórico, doses e timers. `SessionStorage`
armazena credenciais e rascunhos em armazenamento seguro, sem banco local dos
cuidados nem fila geral de envio. As funcionalidades têm stores separados e
algumas gravações são multipart. Widgets usam outro contexto de execução.

Não basta interceptar requisições e retornar um sucesso fictício: callers usam
IDs, horários, permissões e estado confirmado do servidor.

## 1. Persistência e identidade

- Selecionar armazenamento transacional compatível com Android e as plataformas
  existentes; conferir manutenção/licença e suporte antes de adicionar biblioteca.
- Modelar conta, crianças, entidades, formulários/catálogos, cobertura das
  consultas, anexos e fila. Usar versões de schema e migrações recuperáveis.
- Guardar segredos no armazenamento seguro; definir proteção dos dados locais
  e excluir arquivos sensíveis de backup sem proteção.
- Transacionar alteração local e inclusão na fila. Falha ao persistir não pode
  limpar rascunho nem produzir mensagem de sucesso.
- Restaurar somente a conta previamente autenticada, sem tratar cache como
  autorização atual do servidor. Separar falta de rede de autenticação negada.

## 2. Contrato de sincronização no servidor

Dependência de ampliação do escopo para `/home/jairomr/projetos/babybuddy`.

- Acrescentar identificação durável da operação e recuperação de resultado,
  incluindo criação, edição, exclusão e multipart conforme cada domínio.
- Vincular chave a usuário/servidor e fingerprint do payload; chave reutilizada
  com conteúdo diferente retorna conflito. Repetição idêntica retorna resultado
  original. Validar requisições simultâneas e commit seguido de resposta perdida.
- Definir revisões e conflitos de recursos; revalidar permissões e não expor
  resultados de outra conta. Negociar capacidade/versão com clientes antigos.
- Suportar tempos originais de contagens/atividades e recuperação de anexos.
- Não publicar automaticamente a API; separar alteração, testes e implantação.

## 3. Registro local e reconciliação

- Repositórios oferecem leitura local e operações locais duráveis; sincronização
  atualiza o banco e notifica as telas, preservando as proteções da feature056.
- Fila: pendente, em envio, confirmada, conflito, autenticação necessária e erro
  que exige correção. Tentativas transitórias usam espera progressiva limitada;
  rejeições de validação não entram em repetição infinita.
- IDs locais estáveis, associação posterior ao ID remoto e dependências entre
  criação/edição/exclusão, timer/cuidado e nota/anexo. Conteúdo enviado fica
  imutável para a mesma chave; correções geram nova operação quando necessário.
- Coordenar consumidores entre app e widgets com transações/leases recuperáveis.
- Reter operação até confirmação persistida; processo morto durante envio
  recupera resultado usando a mesma chave antes de considerar nova gravação.
- Capturar horário e fuso originais. Offset do servidor tem instante de amostra;
  não reaplicar indefinidamente uma referência velha após mudança do relógio.
- Medicações pendentes têm estado próprio; jamais exibir confirmação remota
  antes da resposta. Resolver concorrência usando ocorrência e assinatura.
- Recalcular alarmes locais a partir da ação local claramente identificada;
  reconciliar ao confirmar/rejeitar sem emitir aviso duplicado.

## 4. Integração de todas as superfícies

Começar pela jornada vertical fralda + alimentação/timer + Diário, cobrindo
abertura offline, persistência e replay real. Em seguida integrar os demais
fluxos da tabela em spec.md, inclusive anexos, widgets e permissões.
Cada incremento terá seu estado explícito; o primeiro não encerra a entrega.

Mostrar disponibilidade local, última sincronização e pendências de forma
compacta. Manter inglês fonte e novas mensagens em todos os catálogos atuais.
Consultas e cálculos dependentes da API conservam resultados datados, sem
inventar relatórios atualizados a partir de histórico parcial.

## 5. Validação e entrega

Executar formatação, análise, testes e builds apenas em Docker no Jatobá,
com diretório exclusivo, imagem identificada e limites CPU/memória. Backend
descartável com dados sintéticos. Não gravar na instalação da família.

Cobrir atomicidade, recuperação após falha, idempotência concorrente, anexos,
permissões, migração e isolamento; contratos HTTP com falha introduzida após
commit. No app normal, sincronizar servidor de teste, retirar rede, registrar,
encerrar/reabrir e reconectar. Conferir resultado no servidor e no Diário.
Verificar ADB/KVM antes de afirmar disponibilidade de validação instrumentada.

APK, assinatura, instalação conectada, jornada offline e implantação de API
são evidências separadas. Não anunciar funcionamento completo sem concluir os
critérios de aceite e registrar as limitações restantes.

## Implementação realizada

- SQLite local com WAL, transações e schema 2; arquivos no diretório privado do
  aplicativo. Credenciais continuam em SessionStorage. Banco separado logicamente
  por URL normalizada e ID autenticado do usuário, não apenas nome exibido.
- GETs bem-sucedidos são guardados por rota/parâmetros. Inicialização prepara a
  primeira página do Diário, timers, formulários, agenda do mês, doses e contagens
  por criança. Demais páginas/períodos ficam disponíveis depois de consultados.
  Ausência local retorna indisponibilidade; não inventa histórico vazio.
- Cada POST suportado é persistido antes de retornar `_pending`. O payload e a
  chave UUID permanecem estáveis em tentativas transitórias. Há lease de 15 min
  para consumidores concorrentes e recuperação após encerramento; uma dependência
  indisponível não impede registros independentes.
- Sincronização ao retomar e a cada 30 s em primeiro plano; widgets aproveitam sua
  execução já existente. Não foi acrescentado serviço Android contínuo para
  prometer envio com aplicativo totalmente fechado.
- Revisões protegem edição/exclusão de recursos e ajustes absolutos de estoque.
  Conflitos de recursos abrem o editor existente com valores atuais do servidor;
  correção gera uma nova chave. Exclusão de uma pendência rejeitada é explícita,
  e não pode remover a origem de outra operação dependente.
- Anexos selecionados são copiados antes do envio para diretório durável. Arquivos
  baixados e fotos lidas ficam disponíveis localmente. Instalação de APK e geração
  de PDF continuam exigindo servidor. Sem limpeza automática de pendências/cache
  nesta versão; um logout conserva a fila para a mesma conta.
- Fórmulas de relatórios/estoque continuam autoritativas na API: dados em cache
  não são apresentados como um recálculo completo. Registros locais aparecem no
  Diário; doses têm estado pendente e não recebem “Dada” antes da confirmação.
- A API anuncia offline_sync_version=1 e user_id na sessão. Sem esse contrato,
  o cliente continua com o comportamento conectado e não habilita reenvios.
- Novo Dockerfile padrão inclui clang/lld/LLVM18 para os native assets SQLite.
  `tools/flutter/offline-remote.sh` cria um diretório exclusivo e executa o
  contrato, testes e APK no Jatobá. Requer imagem/venv de testes da API já
  disponíveis, cuja identidade é registrada antes da execução.
