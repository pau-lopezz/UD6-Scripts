#!/bin/bash
# ------------------------------------------------------------------
# Nom:         check_root.sh
# Descripció:  Comprova si l'script s'executa amb privilegis de
#              superusuari (root, UID = 0).
# Autor:       Pau Lopez
# Data:        16/12/2026
# Ús:          sudo ./check_root.sh
# ------------------------------------------------------------------

# Comprovem l'UID de l'usuari que executa l'script
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi

# Si som root, mostrem l'usuari i el directori de treball
echo "Usuari actual: $(whoami)"
echo "Directori de treball: $PWD"
exit 0
