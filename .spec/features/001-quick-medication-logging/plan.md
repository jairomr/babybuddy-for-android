# Quick Medication Logging — technical plan

## Contratos existentes verificados no código

Base: `/api/v2/`, autenticação por sessão/cookies; escritas com CSRF.

| Operação | Contrato |
| --- | --- |
| Doses de hoje | `GET upcoming/?child_id=<id>&dose_days=1` |
| Próximos três dias locais | `GET upcoming/?child_id=<id>&dose_days=3` |
| Calendário para consulta por mês | `GET calendar/?year=<ano>&month=<mes>&child_id=<id>` |
| Confirmar ocorrência | `POST treatments/<id>/confirm/` |

Uma dose projetada contém `id`, `title`, `child`, `at`, `detail`,
`treatment_id`, `signature`, `taken_at`, `medication_id`, `can_confirm`
e `is_future`. `server_now` acompanha a consulta.

Payload de confirmação: `scheduled_at` vindo de `at`, `expected_signature`
vinda de `signature`, `request_key` UUID, `time_mode` (`now` ou `explicit`),
`taken_at` apenas para horário explícito e `confirm_early` quando autorizado
na interação. A resposta traz `medication_id`, `taken_at` e `recorded_at`.

O backend cria `Medication` e vincula `DoseAdministration` à ocorrência,
com responsável e instante de registro. Uma transação e as verificações de
chave/ocorrência evitam administrações duplicadas. Conflitos retornam HTTP 409.
Repetição só é idempotente com a mesma chave, usuário, modo e horário explícito.

## Organização Flutter planejada

- `features/medications/`: modelos de agenda, repositório, controlador de estado,
  cartões de doses e confirmação compacta reutilizada na home e na lista.
- Cliente HTTP, sessão, CSRF e armazenamento vêm da fundação compartilhada;
  não duplicar autenticação no módulo de medicação.
- Repositório interpreta contratos e erros; controlador coordena seleção,
  confirmação e atualização. Widgets apresentam os estados e intenções.
- Não derivar agenda, quantidade ou identificação por parsing de `detail` ou
  `href`. `detail` é texto de apresentação localizado; usar as identidades e
  instantes próprios para operações. Se forem necessários campos estruturados
  adicionais, documentar a lacuna no backend antes de depender deles.
- O DTO atual traz nome da criança, mas não `child_id`; consultar sempre com
  filtro explícito e manter o contexto da criança na requisição/estado local.

## Confirmação e recuperação

- Estados: consultando, pendente, confirmando, enviando, dada, erro e resultado
  desconhecido após timeout. Este último não significa falha certa da gravação.
- Gerar uma chave por intenção de confirmação e guardar o payload correspondente
  antes do envio. Preservar chave/contexto para recuperação após perda da resposta
  ou reinício; não criar fila de gravação automática offline.
- Em timeout, consultar o estado e oferecer repetição explícita da mesma intenção
  com a mesma chave/payload. Não trocar de `now` para `explicit` sob a mesma chave.
- Em 409, recarregar e mostrar se a dose já foi dada ou o tratamento mudou.
  Não sobrescrever nem repetir automaticamente com outra chave.
- Em sucesso, guardar o resultado retornado antes de recarregar. Se a consulta
  seguinte falhar, manter Dada e o horário confirmado, indicando falha de atualização.
- Invalidar buscas obsoletas ao trocar de criança; vincular mutações à ocorrência
  original. Atualizar ao retomar o app e após confirmação.
- A agenda usa o dia/fuso ativo no servidor. Evitar assumir que o relógio ou fuso
  do aparelho coincide com ele; horário explícito deve ter interpretação inequívoca.

## Sequência de implementação futura

1. Concluir fundação remota e autenticação previstas em AGENTS.md.
2. Modelos/repositório e testes dos contratos com respostas sintéticas.
3. Cartões de hoje e próximas doses; filtro e estados de consulta.
4. Confirmação em dois toques, horário anterior e antecipação explícita.
5. Histórico, recuperação, concorrência, acessibilidade e localização.
6. Integração Android com backend isolado e APK de homologação no Jatobá.

## Fontes inspecionadas

Caminhos relativos ao projeto irmão `/home/jairomr/projetos/babybuddy`:

- `frontend/app/components/workspace/MedicationWorkspace.vue`
- `frontend/app/components/workspace/UpcomingCare.vue`
- `frontend/app/components/workspace/AgendaEntry.vue`
- `frontend/app/components/workspace/DoseConfirmation.vue`
- `frontend/app/lib/calendar.ts`
- `api_v2/upcoming.py`
- `careplans/queries.py`, `careplans/administrations.py`
- `careplans/models.py`, `careplans/forms.py`
- `.spec/features/002-medication-treatment-tracking/spec.md`
- `.spec/features/004-medication-calendar/spec.md`

As especificações web contêm etapas históricas e propostas ainda pendentes.
Revalidar o código ao implementar; não inferir disponibilidade apenas pelo plano.
