#!/bin/bash

#VARIABLES
TOOLBOX=".sh-toolbox"
ARCHIVES_FILE="archives"
ARCHIVES_CHEMIN="$TOOLBOX/$ARCHIVES_FILE"

# On utilise un "Drapeau" (comme pour import-archive)
# false = Tout va bien / true = Il y a une erreur
ERREUR_DETECTEE=false

#Verifications de base
if [ ! -d "$TOOLBOX" ]; then
    echo "ERREUR : Le dossier $TOOLBOX n'existe pas." >&2
    exit 1
fi

if [ ! -f "$ARCHIVES_CHEMIN" ]; then
    echo "ERREUR : Le fichier $ARCHIVES_FILE n'existe pas." >&2
    exit 2
fi


#Parcours du fichier archives

while IFS=':' read -r NOM DATE CLE; do

    echo "Archive : $NOM"
    echo "Date : $DATE"
    if [ -z "$CLE" ]; then
        echo "Clé non connue"
    else
        echo "Clé connue"
    fi
    echo -e "\n"

    #BONUS : Vérifier si le fichier existe vraiment
    CHEMIN_REEL="$TOOLBOX/$NOM"

    if [ ! -f "$CHEMIN_REEL" ]; then
        echo "ALERTE : Ce fichier est introuvable physiquement (Fantôme) !"
        ERREUR_DETECTEE=true
    else
        echo "Fichier présent."
    fi


done < <(tail -n +2 "$ARCHIVES_CHEMIN")


echo -e "\n"


#Parcours des fichiers du dossier

# On boucle sur tous les fichiers qui sont réellement dans le dossier
for FICHIER_REEL in "$TOOLBOX"/*; do

    # On récupère juste le nom
    NOM_FICHIER=$(basename "$FICHIER_REEL")

    # On ignore le fichier "archives", car c'est normal qu'il soit la 
    if [ "$NOM_FICHIER" == "archives" ]; then
        continue
    fi

    # BONUS : On cherche si ce nom existe dans le fichier archives
    # grep -q veut dire "Cherche en silence". 
    # Si grep ne trouve rien, alors c'est un intrus.

    if ! awk -F: -v n="$NOM_FICHIER" 'NR>1 && $1==n {t=1} END {exit !t}' "$ARCHIVES_CHEMIN"; then
        echo "ALERTE : $NOM_FICHIER est un INTRUS (Non listé dans le registre)."
        ERREUR_DETECTEE=true
    fi
done

# Si le drapeau est levé (true), on renvoie 3 
if [ "$ERREUR_DETECTEE" = true ]; then

    echo "Résultat : Des erreurs ont été détectées."
    exit 3
fi

# Sinon tout est parfait
echo ""
echo "Résultat : Tout est correct."
exit 0
