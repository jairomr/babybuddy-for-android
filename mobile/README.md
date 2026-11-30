# Maria Morgana — Flutter Android

Aplicativo Flutter Android com visual novo e ícones preservados. A versão 0.4.0
abre no login: informe **endereço do seu servidor, usuário e senha** no app.
Usa a API v2 do projeto irmão para crianças, cuidados, timers, diário e doses.
A entrada normal não oferece dados fictícios.

## Executar verificações

Na raiz do repositório, o script usa SSH/rsync para executar Docker no Jatobá:

```bash
bash tools/flutter/remote.sh format
bash tools/flutter/remote.sh check
bash tools/flutter/remote.sh preview
```

Não instalar Flutter/SDK nem executar builds localmente. A imagem é fixada por
digest; Pub e Gradle usam caches remotos dedicados. Destino exclusivo:
`~/builds/babybuddy-for-android/flutter-interface` no Jatobá; renderizações usam
`flutter-interface-preview`, separado da compilação Android. Não executar
`format` e `check` simultaneamente, pois compartilham o checkout remoto.

`check` verifica formatação, análise e testes e compila APK debug arm64.
`format` devolve os fontes formatados; `preview` devolve imagens dos widgets.
Resultados locais em `artifacts/`: `babybuddy-preview.apk`, `lcov.info`,
logs e `previews/`. O APK usa `org.babybuddy.preview.babybuddy_mobile`, diferente
do legado, e exige aparelho ARM64 com Android 10/API 29 ou posterior.

## Recursos e limitações

- Contagens regressivas reutilizáveis (por exemplo, arroto): motivo/duração,
  iniciar, prazo/progresso, cancelar, histórico paginado e notas após o término.
  Abra **Contagens regressivas** na tela inicial; o Diário também oferece atalho
  para o histórico. O servidor mantém o prazo mesmo com o app fechado.
  Nesta entrega, aviso visual em primeiro plano; sem alarme/push nativo fechado.
- Iniciar/concluir timers; registrar alimento/método, notas e quantidade opcional.
- Fralda com xixi/cocô e cor opcional, enviada ao servidor e relida no Diário.
- Medicações reais em dois toques, horário anterior e confirmação de antecipação.
- Crianças e fotos do servidor, histórico paginado, atualização ao retomar e botão Atualizar.
  Foto no cartão e no seletor; ausência ou falha de carregamento mantém a inicial.
- Sessão e rascunhos criptografados; senha não persistida. Sair/trocar servidor nas
  configurações. Um servidor com somente a API legada `/api/` não é suportado.
- Nomes de timers legados reconhecidos (inclusive `-bbapp:N`). Novo login é
  necessário: armazenamento privado do app Kotlin não é importado.
- Sem reenvio automático de escritas. Se a resposta não chegar, conferir histórico
  antes de reenviar um cuidado. Doses têm UUID persistido para repetição idempotente.
- Diário com botão Abrir plataforma e ação por registro na nova web, pelo navegador
  externo. O navegador pode pedir login próprio.
- QR, exclusão/edição nativa e validação instrumentada Android continuam pendentes.

O teste de contagem aguarda a expiração real de um minuto pelo worker isolado.

Testes HTTP reais usam `bash tools/flutter/remote.sh api`, com container isolado
`babybuddy-mobile-api-test` na rede Docker `babybuddy-mobile-test`; consultar a
feature 003 para fixtures e evidências. Não apontar testes a um servidor familiar.

Os ícones Flaticon são baixados **no Docker** pelo script versionado e não entram
no Git, seguindo o legado. Os mesmos desenhos e créditos são mantidos. Ícones
livres de amamentação estão em `assets/icons/`. A tela de créditos preserva as
atribuições originais. A compilação depende de acesso às fontes desses recursos.

O código Android original continua em `../app/`; o backup está descrito em
[AGENTS.md](../AGENTS.md). Paridade e migração completa seguem o plano geral.

## Assinatura de homologação

Desde 0.2.2, o build usa chave debug persistente no Jatobá (fora do checkout).
Se a chave estiver ausente, restaurá-la antes de executar `remote.sh check`;
não gerar outra silenciosamente. As versões 0.2.0/0.2.1 usaram certificados
diferentes e não aceitam atualização por cima: salvar rascunhos antes de reinstalar
a prévia. Registros enviados ficam no servidor; será necessário entrar novamente.

## Eventos e lembretes

Na tela inicial, abra **Eventos** para consultar meses, criar, editar ou cancelar
um compromisso. O calendário também mostra os remédios dos tratamentos existentes.
Ative **Lembretes de remédios e eventos**, autorize notificações e permita alarmes
exatos nas configurações do Android para evitar atrasos do agendamento inexato.

Remédios avisam no horário; eventos, 15 minutos antes. Eventos cadastrados a menos
de 15 minutos do início geram aviso logo após sincronizar. Nenhum aviso registra
uma administração: confirme o remédio na tela de medicações depois de dar a dose.

A projeção inclui todas as crianças acessíveis e os próximos três dias da API.
Abra/atualize o aplicativo diariamente para renovar os avisos e incorporar
alterações de outros cuidadores. Não existe push/consulta de rede com app fechado:
nesse estado, o Android entrega os avisos já sincronizados. O app mostra o horizonte
conservador de cobertura (36 horas, ou menos se atingir o limite de 256 alarmes).
Sem conexão, mantém a última agenda; ao sair da conta, apaga todos os lembretes.
Reiniciar o celular ou atualizar o APK restaura os alarmes ainda válidos.

Validação em aparelho (app fechado, reboot, som, permissões e economia de bateria)
é separada da análise, testes Dart e compilação. Ver feature 008 para evidências.
