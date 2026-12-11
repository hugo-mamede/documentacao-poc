#!/usr/bin/env bash
set -euo pipefail

VERSAO="${1:-}"

if [[ "$VERSAO" != "4.6" && "$VERSAO" != "4.7" ]]; then
  echo "Utilização: ./scripts/gerar-pdf.sh 4.6|4.7"
  exit 1
fi

# Identificação dinâmica do manual
PRODUTO="ePaper"
MODULO="${MODULO:-Atendimento Online}"
TITULO="${TITULO:-Manual de Utilização}"
VERSAO_CAPA="$VERSAO"

PASTA="epaper_versioned_docs/version-$VERSAO/Manuais/atendimento-online"
TOPICO="${2:-criar-pedido.md}"
ORIGEM="$PASTA/$TOPICO"

if [[ ! -f "$ORIGEM" ]]; then
  echo "Ficheiro não encontrado: $ORIGEM"
  exit 1
fi

RECURSOS="$(dirname "$ORIGEM")"
NOME=$(basename "$ORIGEM" .md)
DESTINO="pdf-output/ePaper_${VERSAO}_${NOME}.pdf"

mkdir -p pdf-output

# Gerar os dados da capa para a versão selecionada
sed \
  -e "s|{ePaper}|{$PRODUTO}|g" \
  -e "s|{Atendimento Online}|{$MODULO}|g" \
  -e "s|{Manual de Utilização}|{$TITULO}|g" \
  -e "s|{4.7}|{$VERSAO_CAPA}|g" \
  pdf-templates/dados-capa.tex > pdf-output/dados-capa.tex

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
  --resource-path="$RECURSOS" \
  --pdf-engine=xelatex \
  --standalone \
  --toc \
  --number-sections \
  -V classoption=oneside \
  -o "$DESTINO"

echo "PDF gerado: $DESTINO"
