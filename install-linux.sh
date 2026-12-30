#!/usr/bin/env bash
# ==============================================================================
# Automatisches Linux-Installationsskript für EcoSkeleton Ultra Pro
# Alleiniger Eigentümer: Enrico Siebert (geb. 1978)
# ==============================================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FONT_FILES=()

while IFS= read -r -d '' f; do
    FONT_FILES+=("$f")
done < <(find "$SCRIPT_DIR" -maxdepth 1 -type f \( -iname "*EcoSkeleton*.ttc" -o -iname "*EcoSkeleton*.ttf" -o -iname "*EcoSkeleton*.otf" \) -print0)

echo "========================================================================="
echo " EcoSkeleton Ultra Pro – Linux-Installation"
echo " Alleiniger Eigentümer: Enrico Siebert (geb. 1978)"
echo "========================================================================="

if [ ${#FONT_FILES[@]} -eq 0 ]; then
    echo "HINWEIS: In diesem Ordner wurde noch keine .ttc / .ttf Schriftdatei gefunden."
    echo "Bitte legen Sie Ihre 'EcoSkeletonUltra Pro' Schriftdatei (.ttc oder .ttf)"
    echo "in diesen Ordner ($SCRIPT_DIR) und starten Sie das Skript erneut."
    exit 1
fi

MODE="${1:-ask}"
if [ "$MODE" = "ask" ]; then
    echo ""
    echo "Gefundene Schriftdatei(en):"
    for ff in "${FONT_FILES[@]}"; do
        echo "  - $(basename "$ff")"
    done
    echo ""
    echo "Wie möchten Sie die Schrift installieren?"
    echo "  [1] Nur für meinen Benutzer installieren (ohne Passwort)"
    echo "  [2] Systemweit für alle Benutzer installieren (benötigt sudo)"
    echo "  [3] Systemweit installieren UND als Linux-Standardschrift setzen"
    read -rp "Bitte wählen (1/2/3) [Standard: 2]: " CHOICE
    CHOICE="${CHOICE:-2}"
elif [ "$MODE" = "--standard" ]; then
    CHOICE="3"
else
    CHOICE="2"
fi

if [ "$CHOICE" = "1" ]; then
    TARGET_DIR="$HOME/.local/share/fonts/EcoSkeletonUltraPro"
    mkdir -p "$TARGET_DIR"
    cp "${FONT_FILES[@]}" "$TARGET_DIR/"
    fc-cache -f "$HOME/.local/share/fonts"
    echo "OK: Schrift wurde für Ihren Benutzer in $TARGET_DIR installiert."
else
    TARGET_DIR="/usr/local/share/fonts/EcoSkeletonUltraPro"
    sudo mkdir -p "$TARGET_DIR"
    sudo cp "${FONT_FILES[@]}" "$TARGET_DIR/"
    sudo chmod 644 "$TARGET_DIR"/*
    if [ "$CHOICE" = "3" ] && [ -f "$SCRIPT_DIR/99-ecoskeleton-standard.conf" ]; then
        sudo cp "$SCRIPT_DIR/99-ecoskeleton-standard.conf" /etc/fonts/conf.d/
        echo "OK: EcoSkeleton Ultra Pro wurde als systemweite Standardschrift gesetzt."
    fi
    sudo fc-cache -f -v
    echo "OK: Schrift wurde systemweit in $TARGET_DIR installiert."
fi

echo ""
echo "Tipp: Führen Sie jetzt './setup-libreoffice-sparmodus.sh' aus, um in"
echo "LibreOffice Writer automatisch 82 % Dunkelgrau (#2E2E2E) einzurichten."
