#!/bin/bash
# ------------------------------------------------------------------
# Nom:         check_space.sh
# Descripció:  Rep la ruta d'un directori i mostra l'espai que ocupa.
# Autor:       Pau Lopez
# Data:        16/12/2026
# Ús:          ./check_space.sh <directori>
# ------------------------------------------------------------------

# Comprovem que s'ha passat un argument
if [ $# -eq 0 ]; then
    echo "Error: Cal indicar un directori."
    exit 1
fi

directori="$1"

# Comprovem que el directori existeix
if [ ! -d "$directori" ]; then
    echo "Error: El directori indicat no existeix."
    exit 2
fi

# Calculem l'espai ocupat (només ens quedem amb la primera columna de du)
espai=$(du -sh "$directori" 2>/dev/null | cut -f1)

echo "L'espai ocupat pel directori $directori és de $espai bytes."
exit 0
