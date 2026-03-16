# Oracle Docker : PDB + utilisateur + tablespaces + accès depuis l'hôte

## Sources docs
- Variables ORACLE_PASSWORD / ORACLE_DATABASE / APP_USER : Docker Hub gvenzl/oracle-free
- Init scripts : /container-entrypoint-initdb.d (exécutés en SYSDBA et en ordre alphabétique)

## Démarrage
```bash
cp .env.example .env
docker compose up -d
```

Pour rejouer (volume vide) :
```bash
docker compose down -v
docker compose up -d
```

## Connexion depuis la machine hôte
- Listener: localhost:1521
- Service: COURSPDB (PDB)

SQL*Plus:
```bash
sqlplus STAGIAIRE/StagiairePwChangeMe!@//localhost:1521/COURSPDB
```

JDBC:
```
jdbc:oracle:thin:@//localhost:1521/COURSPDB
```

## Vérifier listener/services
```bash
docker exec -it cours-oracle lsnrctl status
```
