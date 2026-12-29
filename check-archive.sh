#!/bin/bash

TOOLBOX=".sh-toolbox"
ARCHIVES_FILE="archives"
ARCHIVES_CHEMIN="$TOOLBOX/$ARCHIVES_FILE"
d_temp="dossTemp"

#Vérification de base

if [ ! -d "$TOOLBOX" ]; then
    echo "ERREUR : Le dossier $TOOLBOX n'existe pas." >&2
    exit 1
fi

if [ ! -f "$ARCHIVES_CHEMIN" ]; then
    echo "ERREUR : Le registre $ARCHIVES_FILE n'existe pas." >&2
    exit 2
fi

#selection de l'archive
echo "Listons les archives : "

while IFS=':' read -r nom reste; do
    echo "$nom"
done < <(tail -n +2 "$ARCHIVES_CHEMIN")

echo -e "\n"
echo "Entrez le nom de l'archive à analyser :"
read -r archive_choisie

chemin_archive_choisie="$TOOLBOX/$archive_choisie"

if [ ! -f "$chemin_archive_choisie" ]; then
    echo "ERREUR : L'archive est introuvable." >&2
    exit 2
fi

#DÉCOMPRESSION
mkdir -p "$TOOLBOX/$d_temp"

echo "Décompression en cours..."

# Utilisation de tar avec -z (pour utiliser gzip) -x (extract) -f (file)
tar -xzf "$chemin_archive_choisie" -C "$TOOLBOX/$d_temp"

if [ $? -ne 0 ]; then
    echo "ERREUR : La décompression a échoué" >&2
    exit 3
fi

#Recherche de l'instant de l'attaque

file_log="$TOOLBOX/$d_temp/var/log/auth.log"

if [ ! -f "$file_log" ]; then
    echo "ERREUR : Fichier logs manquant." >&2
    exit 4
fi

# On cherche la dernière ligne contenant admin
ligne_admin=$(grep " admin" "$file_log" | tail -n 1)

if [ -z "$ligne_admin" ]; then
    echo "Aucune trace de 'admin' trouvée."
    exit 0
fi

#extraction de la date et affichage

dt_heur_der_conx=$(echo "$ligne_admin" |awk '{print $1, $2, $3}')
echo "Derniere connexion admin : $dt_heur_der_conx"


#afiiche la liste des fichiers modifiés apres connexion
chemin_data="$TOOLBOX/$d_temp/data" 


# Vérification si dossier data vide
if [ ! -d "$chemin_data" ]; then
    echo "ERREUR : Dossier data vide." >&2
    exit 5
fi


echo " FICHIERS MODIFIÉS APRÈS L'ATTAQUE"

#On crée un fichier témoin avec la date exacte de l'attaque.

ref_file="$TOOLBOX/$d_temp/temoin"
touch -d "$dt_heur_der_conx" "$ref_file"

for i in $(find "$chemin_data" -type f); do
	if [ "$i" -nt "$ref_file" ]; then
		echo "fichier modifier apres la connexion:  $i"
	fi
done

echo -e "\n"
#supression du dossier temporaire
rm -rf "$TOOLBOX/$d_temp"


echo "Analyse terminée."
exit 0
