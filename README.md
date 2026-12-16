# Scripts d'administració en Bash

- **Autor:** Pau Lopez · 2n SMX B
- **Data:** 16/12/2026

Aquesta activitat consisteix a crear diversos scripts en Bash per automatitzar tasques d'administració d'un servidor Linux: comprovació de permisos, càlcul d'espai, gestió d'usuaris, còpies de seguretat i manteniment del sistema.

---

## Índex

1. [Entorn de treball](#entorn-de-treball)
2. [Estructura del repositori](#estructura-del-repositori)
3. [Instruccions d'ús](#instruccions-dús)
4. [Bloc 1: Scripts bàsics i control de flux](#bloc-1-scripts-bàsics-i-control-de-flux)
5. [Bloc 2: Gestió d'usuaris i grups](#bloc-2-gestió-dusuaris-i-grups)
6. [Bloc 3: Automatització d'accions i manteniment](#bloc-3-automatització-daccions-i-manteniment)

---

## Entorn de treball

Com que no disposava del fitxer .OVA de l'activitat anterior, he instal·lat un servidor nou. Els scripts d'aquesta activitat no depenen de cap configuració prèvia.

- **Sistema operatiu:** Ubuntu Server 26.04 LTS
- **Xarxa:** un adaptador NAT (accés a Internet) i un adaptador només-amb-amfitrió (connexió amb l'amfitrió)

![img](./img/1.png)

Abans de començar, actualitzem el sistema i instal·lem git per poder treballar amb el repositori:

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install git -y
```

![img](./img/2.png)

---

## Estructura del repositori

```
.
├── README.md
└── scripts/
    ├── check_root.sh
    ├── check_space.sh
    ├── crea_usuari.sh
    ├── alta_massiva.sh
    ├── usuaris.txt
    ├── backup_servidor.sh
    └── manteniment_sistema.sh
```

Tots els scripts inclouen la línia shebang `#!/bin/bash`, una capçalera amb la descripció, l'autor i la data, i fan servir variables en minúscula i `snake_case`.

---

## Instruccions d'ús

Clonem el repositori al servidor i donem permisos d'execució als scripts:

```bash
git clone <url-del-repositori>
cd <nom-del-repositori>/scripts
chmod +x *.sh
```

![img](./img/3.png)

Per comprovar el codi de retorn de qualsevol script, just després d'executar-lo fem:

```bash
echo $?
```

| Script | Ús | Cal root |
|---|---|---|
| `check_root.sh` | `sudo ./check_root.sh` | Sí |
| `check_space.sh` | `./check_space.sh <directori>` | No |
| `crea_usuari.sh` | `sudo ./crea_usuari.sh <usuari> <contrasenya>` | Sí |
| `alta_massiva.sh` | `sudo ./alta_massiva.sh <fitxer>` | Sí |
| `backup_servidor.sh` | `sudo ./backup_servidor.sh <origen> <destinacio>` | Sí, per copiar directoris del sistema |
| `manteniment_sistema.sh` | `sudo ./manteniment_sistema.sh` | Sí |

---

## Bloc 1: Scripts bàsics i control de flux

### Exercici 1.1: `check_root.sh`

Comprova si l'script s'executa com a superusuari utilitzant `$(id -u)`. L'usuari root sempre té l'UID 0.

| Situació | Missatge | Codi |
|---|---|---|
| No s'executa com a root | `Error: Aquest script requereix privilegis de superusuari.` | 1 |
| S'executa com a root | Mostra l'usuari actual i el directori de treball (`$PWD`) | 0 |

**Proves:**

Executem l'script com a usuari normal:
```bash
./check_root.sh
echo $?
```

![img](./img/4.png)

Executem l'script com a root:
```bash
sudo ./check_root.sh
echo $?
```

![img](./img/5.png)

---

### Exercici 1.2: `check_space.sh`

Rep la ruta d'un directori i mostra l'espai que ocupa, calculat amb `du -sh`.

| Situació | Missatge | Codi |
|---|---|---|
| No s'ha passat cap argument (`$#`) | `Error: Cal indicar un directori.` | 1 |
| El directori no existeix (`-d`) | `Error: El directori indicat no existeix.` | 2 |
| Tot correcte | `L'espai ocupat pel directori [directori] és de [espai] bytes.` | 0 |

`du -sh` mostra la mida en format llegible (per exemple, `8.6M`). Amb `cut -f1` ens quedem només amb la mida, sense la ruta.

**Proves:**

```bash
./check_space.sh
echo $?
./check_space.sh /no_existeix
echo $?
./check_space.sh /etc
echo $?
```

![img](./img/6.png)

---

## Bloc 2: Gestió d'usuaris i grups

### Exercici 2.1: `crea_usuari.sh`

Crea un usuari amb la contrasenya indicada, després de fer les validacions necessàries.

**Paràmetres:**
- `$1`: nom d'usuari
- `$2`: contrasenya

| Situació | Missatge | Codi |
|---|---|---|
| No s'executa com a root | `Error: Aquest script requereix privilegis de superusuari.` | 1 |
| No hi ha exactament 2 arguments | `Ús: ./crea_usuari.sh <usuari> <contrasenya>` | 2 |
| L'usuari ja existeix | `L'usuari <usuari> ja existeix al sistema.` | 3 |
| Usuari creat | `Usuari <usuari> creat correctament.` | 0 |

Per saber si l'usuari existeix, fem servir `id "$1" &>/dev/null`, que redirigeix tant la sortida com els errors a `/dev/null` perquè no es mostri res per pantalla. Si l'usuari no existeix, el creem amb `useradd -m -s /bin/bash` i li assignem la contrasenya amb una canonada: `echo "$1:$2" | chpasswd`.

**Proves:**

```bash
sudo ./crea_usuari.sh prova
echo $?
sudo ./crea_usuari.sh prova01 Passw0rd
echo $?
sudo ./crea_usuari.sh prova01 Passw0rd
echo $?
```

![img](./img/7.png)

Comprovem que l'usuari s'ha creat:
```bash
id prova01
```

![img](./img/8.png)

---

### Exercici 2.2: `alta_massiva.sh`

Crea usuaris de forma massiva a partir d'un fitxer de text.

**Paràmetres:**
- `$1`: ruta d'un fitxer de text amb el format `nom_usuari:contrasenya` a cada línia.

Fitxer d'exemple (`usuaris.txt`):
```
usuari01:Passw0rd01
usuari02:Passw0rd02
usuari03:Passw0rd03
```

**Funcionament:**
1. Comprova que s'executa com a root i que el fitxer existeix.
2. Defineix la funció `processar_usuari`, que rep el nom i la contrasenya, comprova si l'usuari ja existeix i, si no, el crea.
3. Llegeix el fitxer línia per línia amb un bucle `while read`. Amb `IFS=:` separa els dos camps pel caràcter `:` i crida la funció per a cada línia.
4. En acabar, mostra un resum amb el nombre total de línies processades.

**Proves:**

Executem l'script per primera vegada:
```bash
sudo ./alta_massiva.sh usuaris.txt
```

![img](./img/9.png)

Si l'executem una segona vegada, detecta que els usuaris ja existeixen:
```bash
sudo ./alta_massiva.sh usuaris.txt
```

![img](./img/10.png)

Comprovem que els usuaris s'han creat:
```bash
tail -n 3 /etc/passwd
```

![img](./img/11.png)

---

## Bloc 3: Automatització d'accions i manteniment

### Exercici 3.1: `backup_servidor.sh`

Fa una còpia de seguretat comprimida d'un directori del servidor.

**Paràmetres:**
- `$1`: directori d'origen (per exemple, `/etc`)
- `$2`: directori de destinació (per exemple, `/var/backups`)

| Situació | Missatge | Codi |
|---|---|---|
| No hi ha 2 arguments | `Ús: ./backup_servidor.sh <origen> <destinacio>` | 1 |
| El directori d'origen no existeix | `Error: El directori d'origen <origen> no existeix.` | 2 |
| Error en crear la còpia | `Error: No s'ha pogut crear la còpia de seguretat.` | 3 |
| Còpia creada | `Còpia de seguretat creada correctament: <ruta>` | 0 |

Si el directori de destinació no existeix, el crea amb `mkdir -p`. El nom del fitxer inclou la data i l'hora actuals, generades amb la comanda `date`:

```bash
data=$(date +%Y%m%d_%H%M%S)
nom_backup="backup_${data}.tar.gz"
```

La còpia es crea amb `tar -czf`, que agrupa i comprimeix el directori.

**Proves:**

```bash
sudo ./backup_servidor.sh /etc /var/backups/proves
echo $?
ls -l /var/backups/proves
```

![img](./img/12.png)

Prova amb un directori d'origen que no existeix:
```bash
sudo ./backup_servidor.sh /no_existeix /var/backups
echo $?
```

![img](./img/13.png)

---

### Exercici 3.2: `manteniment_sistema.sh`

Script de manteniment automàtic que guarda tota la informació al fitxer de registre `/var/log/manteniment_sox.log`.

**Funcionament:**
- **Fitxer de registre:** la funció `escriure_log` afegeix cada línia al log amb el redirector `>>`, i davant de cada línia hi posa la data i l'hora (`YYYY-MM-DD HH:MM:SS`).
- **Neteja de fitxers temporals:** esborra els fitxers de `/tmp` de més de 7 dies amb `find /tmp -type f -mtime +7 -delete`.
- **Control d'espai en disc:** obté el percentatge d'ús de la partició arrel amb `df /`. Si supera el 80%, escriu al log: `[ALERTA] Espai en disc ocupat per sobre del 80% (Ús actual: X%)`.
- **Planificació:** al final de l'script hi ha, com a comentari, la línia per afegir al crontab de root.

**Proves:**

Creem un fitxer temporal amb una data antiga per comprovar que s'esborra:
```bash
touch -d '10 days ago' /tmp/fitxer_antic.txt
```

Executem l'script i consultem el log:
```bash
sudo ./manteniment_sistema.sh
sudo cat /var/log/manteniment_sox.log
```

![img](./img/14.png)

**Planificació amb cron:**

Per executar l'script cada diumenge a les 02:00, editem el crontab de root:
```bash
sudo crontab -e
```

I hi afegim la línia següent, canviant la ruta per la ubicació real de l'script:
```
0 2 * * 0 /home/usuari/scripts/manteniment_sistema.sh
```

Els camps de la línia són: minut (0), hora (2), dia del mes (qualsevol), mes (qualsevol) i dia de la setmana (0 = diumenge).

Comprovem que la tasca s'ha guardat:
```bash
sudo crontab -l
```

![img](./img/15.png)
