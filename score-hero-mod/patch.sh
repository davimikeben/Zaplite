#!/usr/bin/env bash
# Score! Hero (Android) - unlimited currency mod pipeline
# Usage: ./patch.sh /caminho/ScoreHero.apk
# Requires: JDK 17+, apktool, zipalign, apksigner (Android SDK build-tools)
set -euo pipefail

APK="${1:-}"
if [ -z "$APK" ] || [ ! -f "$APK" ]; then
  echo "ERRO: informe o APK original. Ex: ./patch.sh ~/ScoreHero.apk" >&2
  exit 1
fi
for t in java apktool zipalign apksigner; do
  command -v "$t" >/dev/null 2>&1 || { echo "ERRO: faltou '$t' no PATH" >&2; exit 1; }
done

WORK="$(dirname "$0")/work"
mkdir -p "$WORK"
echo "== APK recebido =="
unzip -l "$APK" | grep -E 'lib/|AndroidManifest' | head -50
echo "== Engine detectada =="
if unzip -l "$APK" | grep -q 'libil2cpp.so'; then
  echo "IL2CPP (Unity): o patch vai em libil2cpp.so / global-metadata.dat - inspecionar offsets de saldo."
elif unzip -l "$APK" | grep -q 'Assembly-CSharp.dll'; then
  echo "Mono (Unity): o patch vai em Assembly-CSharp.dll (dnSpy/ILSpy) ou smali."
else
  echo "Nativa/Java: o patch vai em smali (apktool)."
fi

echo "== Descompilando para inspecao =="
rm -rf "$WORK/decoded"
apktool d -f -o "$WORK/decoded" "$APK"

cat <<'EOF'

PROXIMO PASSO MANUAL (apos inspecionar decoded/):
1. Localizar onde o saldo de moedas/bucks e lido/gasto (metodo de compra/getCoins).
2. Patchar esse metodo para retornar um valor alto (ex.: 999999) - smali, IL ou .so, conforme a engine acima.
3. Recompilar:  apktool b decoded -o modded-unsigned.apk
4. Alinhar:     zipalign -p -f 4 modded-unsigned.apk modded-aligned.apk
5. Assinar com keystore propria: apksigner sign --ks minha.keystore modded-aligned.apk
6. Testar em dispositivo/emulador (APK assinado com outra chave exige desinstalar o original).
EOF
