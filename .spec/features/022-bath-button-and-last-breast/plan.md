# Plan

Reutilizar BathOverview com um OutlinedButton contendo título/tempo. CareDraft e
CareEntry guardam lastBreast; editor usa chips e ícones existentes. Persistência
segura por conta/criança; contrato validado com core/breast_side.py.
API/web não serão alteradas. Testes e APK somente no Docker Jatobá, diretório
exclusivo `~/builds/babybuddy-for-android/bath-breast-20261130`.
Testar restauração/erro/envio, controles condicionais, botão inteiro clicável,
prévia claro/escuro e backend descartável. Preservar assinatura.
