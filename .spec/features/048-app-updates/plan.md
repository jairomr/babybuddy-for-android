# App Updates — Technical Plan

AppRelease em babybuddy, migração aditiva. Serviços em app_releases.py isolam
regras de views Ninja. Androguard lê metadados binários em arquivo temporário;
streaming limita memória do upload. Arquivo privado persistente e download via
sessão, sem redirecionar cookies a outra origem. Componente Nuxt no menu staff.
Android consulta versão/certificado nativos, baixa em cache privado, verifica hash,
pacote/versão/certificado e encaminha ao instalador. Permissão por origem com
retorno explícito para instalar. Builds/testes em diretório exclusivo do Jatobá.
