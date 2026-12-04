#!/usr/bin/env bash
set -euo pipefail

VERSAO="${1:-}"

if [[ "$VERSAO" != "4.6" && "$VERSAO" != "4.7" ]]; then
  echo "Utilização: ./scripts/gerar-pdf.sh 4.6|4.7"
  exit 1
fi

PASTA="epaper_versioned_docs/version-$VERSAO/Manuais/atendimento-online"
ORIGEM="$PASTA/criar-pedido.md"
DESTINO="pdf-output/ePaper_${VERSAO}_Criar_Pedido.pdf"

mkdir -p pdf-output

CABECALHO=$(mktemp --suffix=.tex)
CAPA=$(mktemp --suffix=.tex)
trap 'rm -f "$CABECALHO" "$CAPA"' EXIT

sed "s/{4.7}/{${VERSAO}}/" pdf-templates/capa.tex > "$CAPA"

sed "s/Versão 4.7/Versão $VERSAO/g" \
  pdf-templates/cabecalho.tex > "$CABECALHO"

pandoc "$ORIGEM" \
  --metadata-file=pdf-templates/manual.yaml \
  --metadata="subtitle:ePaper | Versão $VERSAO" \
  --include-in-header="$CABECALHO" \
  --include-before-body=pdf-templates/capa.tex \
  --include-after-body=pdf-templates/contracapa.tex \
  --metadata="title:" \
  --resource-path="$PASTA" \
  --pdf-engine=xelatex \
  --standalone \
  --toc \
  --number-sections \
  -V classoption=oneside \
  -o "$DESTINO"

echo "PDF gerado: $DESTINO"
