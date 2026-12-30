#!/usr/bin/env bash
# ==============================================================================
# Automatisches Konfigurations-Skript für LibreOffice Writer Graudruck-Sparmodus
# Setzt EcoSkeleton Ultra Pro (10,5 pt) + 82 % Dunkelgrau (#2E2E2E) als Standard
# Alleiniger Eigentümer: Enrico Siebert (geb. 1978)
# ==============================================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_SRC="$SCRIPT_DIR/EcoSkeleton_Sparvorlage.ott"

if [ ! -f "$TEMPLATE_SRC" ]; then
    echo "Fehler: 'EcoSkeleton_Sparvorlage.ott' wurde im Ordner nicht gefunden."
    exit 1
fi

if pgrep -x "soffice.bin" >/dev/null 2>&1; then
    echo "HINWEIS: Bitte schließen Sie LibreOffice zuerst vollständig."
    exit 1
fi

FONT_NAME="EcoSkeleton Ultra Pro"
if fc-list : family | grep -qi "EcoSkeleton Ultra Pro"; then
    FONT_NAME="EcoSkeleton Ultra Pro"
elif fc-list : family | grep -qi "EcoSkeleton Ultra"; then
    FONT_NAME="EcoSkeleton Ultra"
fi

LO_DIRS=(
    "$HOME/.config/libreoffice/4/user"
    "$HOME/.var/app/org.libreoffice.LibreOffice/config/libreoffice/4/user"
    "$HOME/snap/libreoffice/current/.config/libreoffice/4/user"
)

TARGET_USER_DIR=""
for d in "${LO_DIRS[@]}"; do
    if [ -d "$d" ]; then
        TARGET_USER_DIR="$d"
        break
    fi
done

if [ -z "$TARGET_USER_DIR" ]; then
    TARGET_USER_DIR="$HOME/.config/libreoffice/4/user"
    mkdir -p "$TARGET_USER_DIR"
fi

TEMPLATE_DIR="$TARGET_USER_DIR/template"
mkdir -p "$TEMPLATE_DIR"
cp "$TEMPLATE_SRC" "$TEMPLATE_DIR/EcoSkeleton_Sparvorlage.ott"

REG_FILE="$TARGET_USER_DIR/registrymodifications.xcu"
if [ ! -f "$REG_FILE" ]; then
    cat << 'EOF' > "$REG_FILE"
<?xml version="1.0" encoding="UTF-8"?>
<oor:items xmlns:oor="http://openoffice.org/2001/registry" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
</oor:items>
EOF
fi

python3 - "$REG_FILE" "$TEMPLATE_DIR/EcoSkeleton_Sparvorlage.ott" "$FONT_NAME" << 'PYEOF'
import sys, os, urllib.parse
import xml.etree.ElementTree as ET

reg_file, tpl_path, font_name = sys.argv[1], os.path.abspath(sys.argv[2]), sys.argv[3]
tpl_uri = "file://" + urllib.parse.quote(tpl_path)

OOR = "http://openoffice.org/2001/registry"
XS = "http://www.w3.org/2001/XMLSchema"
ET.register_namespace("oor", OOR)
ET.register_namespace("xs", XS)

tree = ET.parse(reg_file)
root = tree.getroot()

entries = [
    ("/org.openoffice.Office.Writer/DefaultFont", "Standard", "xs:string", font_name),
    ("/org.openoffice.Office.Writer/DefaultFont", "Heading", "xs:string", font_name),
    ("/org.openoffice.Office.Writer/DefaultFont", "List", "xs:string", font_name),
    ("/org.openoffice.Office.Writer/DefaultFont", "Caption", "xs:string", font_name),
    ("/org.openoffice.Office.Writer/DefaultFont", "Index", "xs:string", font_name),
    ("/org.openoffice.Office.Writer/DefaultFont", "StandardHeight", "xs:int", "370"),
    ("/org.openoffice.Office.Writer/DefaultFont", "HeadingHeight", "xs:int", "494"),
    ("/org.openoffice.Office.Writer/DefaultFont", "ListHeight", "xs:int", "370"),
    ("/org.openoffice.Office.Writer/DefaultFont", "CaptionHeight", "xs:int", "335"),
    ("/org.openoffice.Office.Writer/DefaultFont", "IndexHeight", "xs:int", "370"),
    ("/org.openoffice.Setup/Office/Factories/org.openoffice.Setup:Factory['com.sun.star.text.TextDocument']", "ooSetupFactoryTemplateFile", "xs:string", tpl_uri),
]

existing = {}
for item in root.findall(f"{{{OOR}}}item"):
    path = item.attrib.get(f"{{{OOR}}}path", "")
    prop = item.find(f"{{{OOR}}}prop")
    if prop is not None:
        existing[(path, prop.attrib.get(f"{{{OOR}}}name", ""))] = item

for path, name, xtype, val in entries:
    if (path, name) in existing:
        val_el = existing[(path, name)].find(f"{{{OOR}}}prop/{{{OOR}}}value")
        if val_el is not None: val_el.text = val
    else:
        item = ET.SubElement(root, f"{{{OOR}}}item", {f"{{{OOR}}}path": path})
        prop = ET.SubElement(item, f"{{{OOR}}}prop", {f"{{{OOR}}}name": name, f"{{{OOR}}}op": "fuse"})
        val_el = ET.SubElement(prop, f"{{{OOR}}}value")
        val_el.text = val

tree.write(reg_file, encoding="UTF-8", xml_declaration=True)
PYEOF

echo "========================================================================="
echo "FERTIG! LibreOffice Writer wurde auf '$FONT_NAME' (10,5 pt)"
echo "und 82 % Dunkelgrau (#2E2E2E) als Standardvorlage eingerichtet!"
echo "========================================================================="
