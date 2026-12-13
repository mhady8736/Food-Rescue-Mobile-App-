# Starts the Firebase Local Emulator Suite (Auth, Firestore, Storage) for development.
# Data is loaded from ./emulator-data at start and saved back there when you stop (Ctrl+C),
# so test accounts and documents survive restarts. The folder is not committed to git.
#
# Usage (from the project folder):  .\scripts\start-emulators.ps1
# Emulator UI: http://127.0.0.1:4000

$root = Split-Path -Parent $PSScriptRoot
$data = Join-Path $root 'emulator-data'

# Emulator programs are downloaded here (on D:, not in C:\Users\...\.cache).
if (-not $env:FIREBASE_EMULATORS_PATH) { $env:FIREBASE_EMULATORS_PATH = 'D:\dev\firebase-emulators' }

Set-Location $root
if (Test-Path (Join-Path $data 'firebase-export-metadata.json')) {
  firebase emulators:start --import $data --export-on-exit $data
} else {
  firebase emulators:start --export-on-exit $data
}
