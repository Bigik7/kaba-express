#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter n'est pas dans le PATH."
  exit 1
fi

dirs=(
  packages/kaba_design_system
  packages/kaba_design_system/example
  packages/kaba_core
  apps/client_app
  apps/courier_app
  apps/backoffice_web
)

for dir in "${dirs[@]}"; do
  echo "== $dir =="
  (cd "$dir" && flutter pub get && flutter analyze && flutter test)
done
