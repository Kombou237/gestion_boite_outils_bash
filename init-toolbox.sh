#!/bin/bash

#nom du dossier principal
TOOLBOX=".sh-toolbox"

#nom du fichier archive
ARCHIVES_FILE="archives"

#chemin du fichier archives dans le dossier TOOLBOX
ARCHIVES_CHEMIN="$TOOLBOX/$ARCHIVES_FILE"

# 1. Verification/Creation du dossier
if [ ! -d "$TOOLBOX" ]; then
    mkdir $TOOLBOX
    if [ $? -ne 0 ]; then
        echo "le dossier $TOOLBOX n'a pas ete cree"
        exit 1
    fi
    echo "le dossier $TOOLBOX a ete cree"
else
    echo "le dossier $TOOLBOX existe deja"
fi

#Verification/Creation du fichier archives
if [ ! -f "$ARCHIVES_CHEMIN" ]; then
    echo "0" > "$ARCHIVES_CHEMIN"
    if [ $? -ne 0 ]; then
        echo "Erreur impossible de creer le fichier $ARCHIVES_FILE"
        exit 1
    fi
    echo "le fichier $ARCHIVES_FILE cree"
else
    echo "Le fichier $ARCHIVES_FILE existe deja"
fi

#Verification des fichiers intrus (Avec wc -l)

# On liste tout le contenu (-A pour les cachés sauf . et ..)
# On envoie le résultat (|) vers la commande qui compte les lignes (wc -l)
nbr_element=$(ls -A "$TOOLBOX" | wc -l)

# Si le nombre est strictement plus grand que 1
# (C'est à dire : il y a "archives" + autre chose)
if [ "$nbr_element" -gt 1 ]; then
    echo "ERREUR : Le dossier $TOOLBOX contient d'autres fichiers !" >&2
    echo "Nombre d'éléments trouvés : $nbr_element" >&2
    exit 2
fi

exit 0
