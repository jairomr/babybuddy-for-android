# Windows Screen Validation — Tasks

- [x] Conferir runner Windows e artefato executável da versão3.1.0.
- [x] Criar testes visuais e workflow específicos de Windows.
- [x] Executar no Windows e corrigir falhas encontradas.
- [x] Baixar e inspecionar todas as capturas.
- [x] Registrar telas, estados e limites efetivamente verificados.

Build Windows do commit2fa776f passou no job144340102930/run47130499675.
Artifact15736700184 contém instalador e ZIP portátil. Build não prova aparência
nem uso manual do aplicativo instalado; esta tarefa complementa essa evidência.

## Verification on 2026-12-03

- Windows runner: run 47134580639, job 144353071826, source 6ededd0.
- Artifact 15737982813: 92 PNG captures (23 screens/states × four variants).
- Variants: light/dark, 1366×768 at 100%, 960×720 at 125% text scale.
- Inspected all captures in four contact sheets; inspected compact event editor
  and notes at full resolution. No overlap or layout exception observed in the
  captured viewports. Windows Segoe UI and application icons loaded.
- Screens: login, token connection, invalid server feedback, home, settings,
  medications empty/populated/confirmation, milestones compatibility state,
  activities, summary, metrics, BMI/head/height/incident/temperature/weight
  editors, bath, notes, countdown presets, calendar, event editor.
- Verified desktop navigation rail and absence of Android-only widget settings
  and unsupported camera scanner button. Synthetic API/storage fixtures only.
- Command: `flutter test --update-goldens --dart-define=WINDOWS_PREVIEW=true test/windows_screens_test.dart --reporter expanded`.
- No production behavior changed; this is a visual test harness, not unit
  coverage evidence. Native installer execution, platform dialogs, real server
  pairing, keyboard traversal, and scrolled content outside captures remain
  outside this verification.
- Local evidence: `artifacts/windows-screen-validation/windows-previews.zip`
  and four `windows-*.jpg` contact sheets (ignored build artifacts).
