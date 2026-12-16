#!/bin/bash
# ------------------------------------------------------------------
# Nom:         alta_massiva.sh
# Descripció:  Crea usuaris de forma massiva a partir d'un fitxer
#              de text amb el format nom_usuari:contrasenya.
# Autor:       Pau Lopez
# Data:        16/12/2026
# Ús:          sudo ./alta_massiva.sh <fitxer>
# ------------------------------------------------------------------

# Comprovem que s'executa com a root
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi

# Comprovem que s'ha indicat un fitxer
if [ $# -ne 1 ]; then
    echo "Ús: ./alta_massiva.sh <fitxer>"
    exit 2
fi

fitxer="$1"

# Comprovem que el fitxer existeix
if [ ! -f "$fitxer" ]; then
    echo "Error: El fitxer $fitxer no existeix."
    exit 3
fi

# Funció que crea un usuari si encara no existeix
processar_usuari() {
    local nom_usuari="$1"
    local contrasenya="$2"

    if id "$nom_usuari" &>/dev/null; then
        echo "L'usuari $nom_usuari ja existeix al sistema."
    else
        useradd -m -s /bin/bash "$nom_usuari"
        echo "$nom_usuari:$contrasenya" | chpasswd
        echo "Usuari $nom_usuari creat correctament."
    fi
}

total_linies=0

# Llegim el fitxer línia per línia separant els camps pel caràcter ':'
while IFS=: read -r nom_usuari contrasenya || [ -n "$nom_usuari" ]; do
    # Eliminem el caràcter \r per si el fitxer s'ha editat a Windows
    contrasenya="${contrasenya%$'\r'}"

    # Saltem les línies buides
    if [ -z "$nom_usuari" ]; then
        continue
    fi
    processar_usuari "$nom_usuari" "$contrasenya"
    total_linies=$((total_linies + 1))
done < "$fitxer"

echo "Resum: s'han processat $total_linies línies."
exit 0
