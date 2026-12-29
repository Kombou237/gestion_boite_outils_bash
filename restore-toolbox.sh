#!/bin/bash

TOOLBOX=".sh-toolbox"
ARCHIVES_FILE="archives"
ARCHIVES_CHEMIN="$TOOLBOX/$ARCHIVES_FILE"

echo -e "\t DIAGNOSTIC DE L'ENVIRONNEMENT"


#Dossier .sh-toolbox manquant

if [ ! -d "$TOOLBOX" ]; then
    echo "Problème : Le dossier $TOOLBOX n'existe pas."
    echo "Voulez-vous le créer ? (o/n)"
    read -r REPONSE

    if [[ "$REPONSE" == "o" || "$REPONSE" == "O" ]]; then
        mkdir "$TOOLBOX"
        echo "Dossier créé."
    else
        echo "Ignoré."
        exit 1 # Impossible de continuer sans dossier
    fi
else
    echo "Dossier .sh-toolbox : OK"
fi


#Fichier archives manquant 
if [ ! -f "$ARCHIVES_CHEMIN" ]; then
    echo "Problème : Le fichier registre '$ARCHIVES_FILE' n'existe pas."
    echo "Voulez-vous le créer ? (o/n)"
    read -r REPONSE

    if [[ "$REPONSE" == "o" || "$REPONSE" == "O" ]]; then
        echo "0" > "$ARCHIVES_CHEMIN"
        echo "Fichier archives créé."
    else
        echo "Ignoré."
        exit 1 # Impossible de continuer sans fichier
    fi
else
    echo "Fichier archives : OK"
fi

#Archive inexistante mentionnée

echo ""
echo " Analyse du registre"

while IFS=':' read -r NOM DATE CLE RESTE; do
    
    CHEMIN_REEL="$TOOLBOX/$NOM"

    # Si le fichier est listé MAIS n'existe pas
    if [ ! -f "$CHEMIN_REEL" ]; then
        echo "Problème  : $NOM est listé mais introuvable."
        echo "   -> Voulez-vous supprimer $NOM du registre ? (o/n)"
        read -r REPONSE

        if [[ "$REPONSE" == "o" || "$REPONSE" == "O" ]]; then
            # Suppression de la ligne avec sed
            sed -i "/^$NOM:/d" "$ARCHIVES_CHEMIN"
            echo "Entrée supprimée."
        fi
    fi

done < <(tail -n +2 "$ARCHIVES_CHEMIN")

#Archive présente mais non mentionnée 

echo ""
echo "--- Analyse du dossier (Recherche d'intrus) ---"

for FICHIER_REEL in "$TOOLBOX"/*.gz; do
    
    # Sécurité pour éviter le bug si le dossier est vide
    if [ ! -e "$FICHIER_REEL" ]; then break; fi

    NOM_FICHIER=$(basename "$FICHIER_REEL")

    # Si le fichier n'est pas trouvé dans le registre (! grep)
    if ! awk -F: -v n="$NOM_FICHIER" 'NR>1 && $1==n {t=1} END {exit !t}' "$ARCHIVES_CHEMIN"; then
        
        echo "Problème : '$NOM_FICHIER' est présent mais non listé."
        echo "   -> Voulez-vous l'ajouter au registre ? (o/n)"
        read -r REPONSE

        if [[ "$REPONSE" == "o" || "$REPONSE" == "O" ]]; then
            DATE_AJOUT=$(date "+%Y%m%d-%H%M%S")
            echo "$NOM_FICHIER:$DATE_AJOUT:" >> "$ARCHIVES_CHEMIN"
            echo "  Ajouté au registre."
        fi
    fi
done


# NETTOYAGE FINAL : Recalcul du compteur (Avec CUT)

#wc -l "$ARCHIVES_CHEMIN" affiche : "5 .sh-toolbox/archives"
#cut -d' ' -f1 coupe au niveau de l'espace et garde le 1er morceau 
TOTAL_LIGNES=$(wc -l "$ARCHIVES_CHEMIN" | cut -d' ' -f1)

# Le nombre d'archives est le total moins la ligne du compteur
NOUVEAU_COMPTEUR=$((TOTAL_LIGNES - 1))

# Mise à jour de la ligne 1
sed -i "1s/.*/$NOUVEAU_COMPTEUR/" "$ARCHIVES_CHEMIN"

echo ""
echo " Restauration terminé "
exit 0
