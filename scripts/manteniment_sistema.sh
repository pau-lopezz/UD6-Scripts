#!/bin/bash
# ------------------------------------------------------------------
# Nom:         manteniment_sistema.sh
# Descripció:  Neteja els fitxers temporals antics i controla l'espai
#              en disc. Tota la informació es guarda en un fitxer de log.
# Autor:       Pau Lopez
# Data:        16/12/2026
# Ús:          sudo ./manteniment_sistema.sh
# ------------------------------------------------------------------

fitxer_log="/var/log/manteniment_sox.log"

# Comprovem que s'executa com a root (cal per escriure a /var/log)
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi

# Funció que afegeix una línia al log amb la data i l'hora davant
escriure_log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $1" >> "$fitxer_log"
}

escriure_log "Inici del manteniment del sistema."

# Neteja de fitxers temporals de més de 7 dies
fitxers_esborrats=$(find /tmp -type f -mtime +7 2>/dev/null | wc -l)
find /tmp -type f -mtime +7 -delete 2>/dev/null
escriure_log "Neteja de /tmp: s'han esborrat $fitxers_esborrats fitxers amb més de 7 dies."

# Control d'espai en disc de la partició arrel
us_disc=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
escriure_log "Ús actual de la partició arrel (/): ${us_disc}%"

if [ "$us_disc" -gt 80 ]; then
    escriure_log "[ALERTA] Espai en disc ocupat per sobre del 80% (Ús actual: ${us_disc}%)"
fi

escriure_log "Fi del manteniment del sistema."
exit 0

# ------------------------------------------------------------------
# Planificació: línia per afegir al crontab de root (sudo crontab -e)
# per executar l'script cada diumenge a les 02:00 hores:
#
# 0 2 * * 0 /home/usuari/scripts/manteniment_sistema.sh
# ------------------------------------------------------------------
