#!/bin/bash

TOOLBOX=".sh-toolbox"
ARCHIVES_FILE="archives"
ARCHIVES_CHEMIN="$TOOLBOX/$ARCHIVES_FILE"

#GESTION DU BONUS FORCE (-f)
FORCE=false # Par défaut, on ne force pas

# On regarde si le premier argument est "-f"
if [ "$1" == "-f" ]; then
    FORCE=true
    shift # La commande 'shift' décale les arguments. $2 devient $1, etc.

fi

#Verification du dossier


if [ ! -d "$TOOLBOX" ]; then
    echo "ERREUR : Le dossier $TOOLBOX n'existe pas."
    exit 1
fi

#Boucle pour tous les fichiers passé en argument

# "$@" représente tous les arguments
for CHEMIN_ARCHIVE_SOURCE in "$@"; do

    echo "--- Traitement de $CHEMIN_ARCHIVE_SOURCE ---"

    #Vérifier si l'archive existe
    if [ ! -f "$CHEMIN_ARCHIVE_SOURCE" ]; then
        echo "ERREUR : L'archive '$CHEMIN_ARCHIVE_SOURCE' est introuvable."
        exit 2
    fi

    #Préparation des chemins
    NOM_ARCHIVE=$(basename "$CHEMIN_ARCHIVE_SOURCE")
    DESTINATION="$TOOLBOX/$NOM_ARCHIVE"
    DOIT_COPIER=true # Variable témoin pour savoir si on y va ou pas

    #Gestion de l'existence (Avec le Bonus FORCE)
    if [ -f "$DESTINATION" ]; then
        
        # Si le mode FORCE est activé, on ne pose PAS de question
        if [ "$FORCE" = true ]; then
            echo "Fichier existant. Mode FORCE activé : Écrasement automatique."
        else
            # Sinon, on demande comme d'habitude
            echo "Attention : Le fichier $NOM_ARCHIVE existe déjà."
            echo "Voulez-vous l'écraser ? (o/n)"
            read -r REPONSE

            if [[ "$REPONSE" != "o" && "$REPONSE" != "O" ]]; then
                echo "Copie annulée pour ce fichier."
                DOIT_COPIER=false # On note qu'on ne doit pas copier
            fi
        fi
    fi

    #Exécution (Si on a le feu vert)
    if [ "$DOIT_COPIER" = true ]; then
        
        # Copie
        cp -f "$CHEMIN_ARCHIVE_SOURCE" "$DESTINATION"
        if [ $? -ne 0 ]; then
            echo "ERREUR : Echec copie." >&2
            exit 3
        fi

        # On retire l'ancienne ligne de cette archive (évite les doublons avec -f)
        awk -F: -v n="$NOM_ARCHIVE" 'NR==1 || $1!=n' "$ARCHIVES_CHEMIN" > "$ARCHIVES_CHEMIN.tmp" \
            && mv "$ARCHIVES_CHEMIN.tmp" "$ARCHIVES_CHEMIN"

        # Ajout ligne info
        DATE_AJOUT=$(date "+%Y%m%d-%H%M%S")
        echo "$NOM_ARCHIVE:$DATE_AJOUT:" >> "$ARCHIVES_CHEMIN"
        
        if [ $? -ne 0 ]; then
            echo "ERREUR : Echec mise à jour archives." >&2
            exit 4
        fi

        # Mise à jour compteur : nombre de lignes moins celle du compteur
        sed -i "1s/.*/$(( $(wc -l < "$ARCHIVES_CHEMIN") - 1 ))/" "$ARCHIVES_CHEMIN"

        echo "Succès : $NOM_ARCHIVE importée."
    fi

done # Fin de la boucle (On remonte pour le fichier suivant)

exit 0
