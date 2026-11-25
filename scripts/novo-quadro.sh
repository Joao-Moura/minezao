#!/bin/sh
# Uso: ./scripts/novo-quadro.sh <nome> <largura> <altura> "<Título>" ["<Autor>"]
# Ex.:  ./scripts/novo-quadro.sh novoquadro 2 1 "Novo Quadro"
set -eu

[ $# -ge 4 ] || { echo "uso: $0 <nome> <largura> <altura> \"<Título>\" [\"<Autor>\"]" >&2; exit 1; }

NOME=$1; W=$2; H=$3
TITULO=$(printf '%s' "$4" | sed 's/[\\"]/\\&/g')
AUTOR=$(printf '%s' "${5:-Jombas}" | sed 's/[\\"]/\\&/g')
 
case "$NOME" in
  ''|*[!a-z0-9_]*) echo "erro: nome só com a-z, 0-9 e _" >&2; exit 1 ;;
esac

for n in "$W" "$H"; do
  case "$n" in
    [1-4]) ;;
    *) echo "erro: largura/altura de 1 a 4" >&2; exit 1 ;;
  esac
done

DATA=datapacks/datapack-jombastico/data
PNG=resourcepack/assets/jombas-texturas/textures/painting/$NOME.png

cat > "$DATA/jombas-texturas/painting_variant/$NOME.json" << JSON
{
  "asset_id": "jombas-texturas:$NOME",
  "width": $W,
  "height": $H,
  "title": { "color": "yellow", "text": "$TITULO" },
  "author": { "color": "gray", "text": "$AUTOR" }
}
JSON

cat > "$DATA/jombas-texturas/recipe/$NOME.json" << JSON
{
  "type": "minecraft:stonecutting",
  "ingredient": "minecraft:painting",
  "result": {
    "id": "minecraft:painting",
    "count": 1,
    "components": { "minecraft:painting/variant": "jombas-texturas:$NOME" }
  }
}
JSON

# Recria a tag com todos os quadros existentes
VALORES=$(ls "$DATA/jombas-texturas/painting_variant" | sed 's/\.json$//; s/.*/    "jombas-texturas:&"/' | paste -sd, - | sed 's/,/,\n/g')
printf '{\n  "replace": false,\n  "values": [\n%s\n  ]\n}\n' "$VALORES" > "$DATA/minecraft/tags/painting_variant/placeable.json"

echo "Quadro '$NOME' criado."
[ -f "$PNG" ] || echo "Falta a imagem: $PNG (proporção ${W}x${H})"
