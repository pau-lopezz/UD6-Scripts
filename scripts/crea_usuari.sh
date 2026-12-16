#!/bin/bash
# ------------------------------------------------------------------
# Nom:         crea_usuari.sh
# Descripció:  Crea un usuari amb la contrasenya indicada, fent
#              abans les validacions necessàries.
# Autor:       Pau Lopez
# Data:        16/12/2026
# Ús:          sudo ./crea_usuari.sh <usuari> <contrasenya>
# ------------------------------------------------------------------

# Comprovem que s'executa com a root
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi

# Comprovem que hem rebut exactament 2 arguments
if [ $# -ne 2 ]; then
    echo "Ús: ./crea_usuari.sh <usuari> <contrasenya>"
    exit 2
fi

nom_usuari="$1"
contrasenya="$2"

# Comprovem si l'usuari ja existeix (sense mostrar cap sortida)
if id "$nom_usuari" &>/dev/null; then
    echo "L'usuari $nom_usuari ja existeix al sistema."
    exit 3
fi

# Creem l'usuari i li assignem la contrasenya
useradd -m -s /bin/bash "$nom_usuari"
echo "$nom_usuari:$contrasenya" | chpasswd

echo "Usuari $nom_usuari creat correctament."
exit 0
