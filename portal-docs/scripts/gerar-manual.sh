#!/usr/bin/env bash
set -euo pipefail

VERSAO="${1:-4.7}"
MANUAL="${2:-atendimento-online}"

LISTA="pdf-templates/manuais/$MANUAL.txt"
BASE="epaper_versioned_docs/version-$VERSAO"
DESTINO="pdf-output/ePaper_${VERSAO}_${MANUAL}.pdf"

if [[ ! -f "$LISTA" ]]; then
  echo "Lista de capítulos não encontrada: $LISTA"
  exit 1
fi

FICHEIROS=()
RECURSOS=()

while IFS= read -r TOPICO || [[ -n "$TOPICO" ]]; do
  [[ -z "$TOPICO" || "$TOPICO" == \#* ]] && continue

  FICHEIRO="$BASE/$TOPICO"

  if [[ ! -f "$FICHEIRO" ]]; then
    echo "Ficheiro não encontrado: $FICHEIRO"
    exit 1
  fi

  FICHEIROS+=("$FICHEIRO")
  RECURSOS+=("$(dirname "$FICHEIRO")")
done < "$LISTA"

if [[ ${#FICHEIROS[@]} -eq 0 ]]; then
  echo "O manual não contém capítulos."
  exit 1
fi

mkdir -p pdf-output

sed "s/{4.7}/{$VERSAO}/g" \
  pdf-templates/dados-capa.tex > pdf-output/dados-capa.tex

CABECALHO=$(mktemp --suffix=.tex)
trap 'rm -f "$CABECALHO"' EXIT

sed "s/Versão 4.7/Versão $VERSAO/g" \
  pdf-templates/cabecalho.tex > "$CABECALHO"

CAMINHOS=$(IFS=:; echo "${RECURSOS[*]}")

pandoc "${FICHEIROS[@]}" \
  --metadata-file=pdf-templates/manual.yaml \
  -V titlepage=false \
  --metadata="title:" \
  --metadata="author:" \
  --metadata="subtitle:ePaper | Versão $VERSAO" \
  --include-in-header="$CABECALHO" \
  --include-before-body=pdf-templates/capa.tex \
  --include-after-body=pdf-templates/contracapa.tex \
  --resource-path="$CAMINHOS" \
  --pdf-engine=xelatex \
  --standalone \
  --toc \
  --number-sections \
  -V classoption=oneside \
  -o "$DESTINO"

echo "Manual gerado: $DESTINO"
