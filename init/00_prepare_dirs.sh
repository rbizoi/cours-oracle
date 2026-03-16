#!/usr/bin/env bash
set -euo pipefail

PDB="${ORACLE_DATABASE:-COURSPDB}"

# Préparer le dossier des datafiles pour la PDB (par sécurité)
BASE="/opt/oracle/oradata/FREE/${PDB}"
mkdir -p "${BASE}" || true

# Préparer le dossier datapump
mkdir -p /opt/oracle/dpdump || true

echo "INIT: prepared dirs for PDB=${PDB}"
