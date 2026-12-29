# Boîte à outils d'analyse d'archives

Scripts Bash pour importer des archives `.tar.gz`, contrôler un registre et repérer les fichiers modifiés après la dernière connexion administrateur.

**Prérequis :** Linux avec Bash, `tar` et les outils GNU.

## Démarrage

```bash
chmod +x *.sh
./init-toolbox.sh
./import-archive.sh mon_archive.tar.gz
```

## Commandes

| Commande | Rôle |
|---|---|
| `./init-toolbox.sh` | Crée le dossier `.sh-toolbox` et le registre |
| `./import-archive.sh [-f] archive...` | Importe une ou plusieurs archives (`-f` : écrase sans demander) |
| `./ls-toolbox.sh` | Liste les archives et signale les fichiers manquants ou non enregistrés |
| `./check-archive.sh` | Analyse une archive contenant `var/log/auth.log` et un dossier `data/` |
| `./restore-toolbox.sh` | Répare le dossier et le registre |
| `./restore-archive.sh DOSSIER` | Extrait une archive enregistrée dans le dossier indiqué |
