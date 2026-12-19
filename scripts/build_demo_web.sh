#!/usr/bin/env bash
# Assemble le site statique de démo : accueil + 4 apps Flutter Web en mode mémoire.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
out="${1:-"$root/build/kaba-demo-site"}"

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter n'est pas dans le PATH."
  exit 1
fi

rm -rf "$out"
mkdir -p "$out"

build_app() {
  local dir="$1"
  local href="$2"
  local dest="$3"
  echo "== $dest ($href) =="
  (
    cd "$root/$dir"
    flutter build web --release --base-href "$href" --dart-define=KABA_DEMO=true
  )
  python3 - "$root/$dir/build/web" "$out/$dest" << 'PY'
import os, sys
src, dst = sys.argv[1], sys.argv[2]
for dirpath, _dirnames, filenames in os.walk(src):
    rel = os.path.relpath(dirpath, src)
    target = dst if rel == "." else os.path.join(dst, rel)
    os.makedirs(target, exist_ok=True)
    for name in filenames:
        with open(os.path.join(dirpath, name), "rb") as src_file, open(os.path.join(target, name), "wb") as dst_file:
            dst_file.write(src_file.read())
PY
}

build_app apps/client_app /client/ client
build_app apps/courier_app /livreur/ livreur
build_app apps/backoffice_web /backoffice/ backoffice
build_app packages/kaba_design_system/example /design-system/ design-system
cp "$root/demo/index.html" "$out/index.html"

echo "Site de démo : $out"
du -sh "$out"
