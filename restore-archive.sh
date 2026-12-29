#!/bin/bash
# Usage : ./restore-archive.sh DOSSIER_DE_DESTINATION

TOOLBOX=".sh-toolbox"
ARCHIVES_CHEMIN="$TOOLBOX/archives"

if [ "$#" -ne 1 ]; then
    echo "Usage : $0 DOSSIER_DE_DESTINATION" >&2
    exit 1
fi
doss_dest="$1"

if [ ! -f "$ARCHIVES_CHEMIN" ]; then
    echo "ERREUR : registre introuvable, lancez ./init-toolbox.sh" >&2
    exit 2
fi

echo "Archives disponibles :"
tail -n +2 "$ARCHIVES_CHEMIN" | cut -d: -f1

echo "Quelle archive voulez-vous restaurer ?"
read -r archive

# Seules les archives inscrites au registre sont acceptées
if ! awk -F: -v n="$archive" 'NR>1 && $1==n {t=1} END {exit !t}' "$ARCHIVES_CHEMIN" \
    || [ ! -f "$TOOLBOX/$archive" ]; then
    echo "ERREUR : l'archive '$archive' n'existe pas." >&2
    exit 4
fi

if ! mkdir -p -- "$doss_dest"; then
    echo "ERREUR : impossible de créer $doss_dest" >&2
    exit 2
fi

if ! tar -xzf "$TOOLBOX/$archive" -C "$doss_dest"; then
    echo "ERREUR : la restauration a échoué." >&2
    exit 3
fi

echo "Archive restaurée dans $doss_dest"
