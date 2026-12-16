#!/bin/bash
# ------------------------------------------------------------------
# Nom:         backup_servidor.sh
# Descripció:  Fa una còpia de seguretat comprimida d'un directori,
#              amb la data i l'hora al nom del fitxer.
# Autor:       Pau Lopez
# Data:        16/12/2026
# Ús:          sudo ./backup_servidor.sh <origen> <destinacio>
# ------------------------------------------------------------------

# Comprovem que hem rebut els 2 arguments
if [ $# -ne 2 ]; then
    echo "Ús: ./backup_servidor.sh <origen> <destinacio>"
    exit 1
fi

origen="$1"
destinacio="$2"

# Comprovem que el directori d'origen existeix
if [ ! -d "$origen" ]; then
    echo "Error: El directori d'origen $origen no existeix."
    exit 2
fi

# Si el directori de destinació no existeix, el creem
if [ ! -d "$destinacio" ]; then
    mkdir -p "$destinacio"
    echo "S'ha creat el directori de destinació $destinacio."
fi

# Generem el nom del fitxer amb la data i l'hora actuals
data=$(date +%Y%m%d_%H%M%S)
nom_backup="backup_${data}.tar.gz"

# Creem el fitxer comprimit
if tar -czf "$destinacio/$nom_backup" -C "$(dirname "$origen")" "$(basename "$origen")" 2>/dev/null; then
    echo "Còpia de seguretat creada correctament: $destinacio/$nom_backup"
    exit 0
else
    echo "Error: No s'ha pogut crear la còpia de seguretat."
    exit 3
fi
