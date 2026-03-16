\
#!/usr/bin/env bash
set -euo pipefail

PDB="${ORACLE_DATABASE:-COURSPDB}"
APP_USER="${APP_USER:-STAGIAIRE}"
APP_PASSWORD="${APP_PASSWORD:-c0ursDbS1}"
MODE="${DP_MODE:-SCHEMA}"

DUMP="/opt/oracle/dpdump/expStagiaire.dmp"
LOG="/opt/oracle/dpdump/impdp.log"

if [[ ! -f "${DUMP}" ]]; then
  echo "IMPDP: dump introuvable (${DUMP}). Placez expStagiaire.dmp dans ./dpdump/ puis redémarrez avec un volume vide."
  exit 0
fi

echo "IMPDP: create DIRECTORY object DP_DIR in PDB=${PDB}"
sqlplus -s / as sysdba <<SQL
WHENEVER SQLERROR EXIT SQL.SQLCODE
ALTER SESSION SET CONTAINER=${PDB};

CREATE OR REPLACE DIRECTORY DP_DIR AS '/opt/oracle/dpdump';
GRANT READ, WRITE ON DIRECTORY DP_DIR TO ${APP_USER};

EXIT
SQL

echo "IMPDP: start import MODE=${MODE} into PDB=${PDB}"
PARFILE="/tmp/impdp.par"
cat > "${PARFILE}" <<PAR
userid=${APP_USER}/${APP_PASSWORD}@//localhost:1521/${PDB}
directory=DP_DIR
dumpfile=expStagiaire.dmp
logfile=impdp.log
logtime=all
metrics=yes
table_exists_action=replace
transform=segment_attributes:n
schemas=STAGIAIRE
exclude=USER
exclude=SYSTEM_GRANT
exclude=DEFAULT_ROLE
exclude=ROLE_GRANT
PAR


if [[ "${MODE}" == "FULL" ]]; then
  echo "FULL=Y" >> "${PARFILE}"
else
  echo "schemas=${APP_USER}" >> "${PARFILE}"
fi

# Lancer impdp (Data Pump)
impdp parfile="${PARFILE}" 2>&1 | tee -a "${LOG}"

echo "IMPDP: done. Log: ${LOG}"



sqlplus -s / as sysdba <<SQL
WHENEVER SQLERROR EXIT SQL.SQLCODE
ALTER SESSION SET CONTAINER=${PDB};

select 'Alimentation des tables du schéma Stagiaire taille : 476091' as ' ' from dual;

select count(*) as control
from stagiaire.clients
    join stagiaire.commandes using( code_client)
    join stagiaire.employes using(no_employe)
    join stagiaire.details_commandes using(no_commande)
    join stagiaire.produits using(ref_produit)
    join stagiaire.categories using(code_categorie)
    join stagiaire.fournisseurs using(no_fournisseur);
    
SQL