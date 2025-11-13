#!/bin/bash
# Este es un script de shell para procesar archivos JSON

# Leemos el primer argumento que se le pasa al script.
# Este será el nombre del contrato que queremos encontrar, por ejemplo, "FundMe".
CONTRACT_NAME=$1 
# Leemos el segundo argumento, que es el ID de la cadena (chain ID).
CHAIN_ID=$2

# Usamos 'jq' para leer y procesar el archivo JSON.
# jq es una herramienta de línea de comandos para manipular JSON.
# Si no la tienes, necesitarás instalarla (ej: sudo apt-get install jq en Ubuntu).
jq -r ".transactions[] | select(.contractName==\"$CONTRACT_NAME\") | .contractAddress" broadcast/DeployFundMe.s.sol/$CHAIN_ID/run-latest.json