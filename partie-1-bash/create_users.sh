#!/bin/bash

# Vérification du nombre d'arguments
if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <nom_du_groupe> <fichier_des_utilisateurs>"
    echo "Exemple: $0 students-inf-361 users.csv"
    exit 1
fi

GROUP_NAME="$1"
USER_FILE="$2"

echo "Démarrage de la création des utilisateurs et du groupe : $GROUP_NAME"

# 1. Créer le groupe s'il n'existe pas
if ! getent group "$GROUP_NAME" > /dev/null; then
    sudo groupadd "$GROUP_NAME"
    echo "Groupe '$GROUP_NAME' créé."
else
    echo "Le groupe '$GROUP_NAME' existe déjà. Continuation."
fi

# Lecture du fichier CSV ligne par ligne, en ignorant l'entête
# Le séparateur est la virgule (,)
# La colonne du Nom d'utilisateur est la 2ème (INDEX 1)
# La colonne du Mot de passe est la 3ème (INDEX 2)
# La colonne du Nom complet est la 4ème (INDEX 3)
# La colonne du Shell est la 7ème (INDEX 6)

# Définir le délimiteur IFS à la virgule, mais utiliser une boucle while/read
# pour gérer les champs contenant des espaces et éviter de lire l'entête.

# Utilisation de awk pour ignorer la première ligne (entête)
awk -F',' 'NR > 1 {
    # Nettoyage des champs et suppression des espaces blancs
    username=$2; gsub(/^[ \t]+|[ \t]+$/, "", username);
    password=$3; gsub(/^[ \t]+|[ \t]+$/, "", password);
    full_name=$4; gsub(/^[ \t]+|[ \t]+$/, "", full_name);
    shell=$7; gsub(/^[ \t]+|[ \t]+$/, "", shell);
    
    # Exécution des commandes (avec sudo pour l'exécution réelle)
    # Vérification que le nom d'utilisateur n'est pas vide
    if (username != "") {
        print "--- Traitement de l\'utilisateur : " username " ---"
        
        # 2.a. Création de l'utilisateur et ajout au groupe
        # Utilisation de /bin/bash par défaut si le shell est mal renseigné ou vide
        final_shell = (shell == "bash" || shell == "/bin/bash" || shell == "/bin/zsh") ? shell : "/bin/bash"
        
        # Commande useradd : -m (créer le home), -c (full name), -g (groupe principal), -s (shell)
        system("sudo useradd -m -c \"" full_name "\" -g " GROUP_NAME " -s " final_shell " " username)
        
        if ($? == 0) {
            print "Utilisateur " username " créé avec succès."
            
            # 2.c. Définir le mot de passe (utiliser chpasswd ou echo | passwd)
            # chpasswd est plus sûr pour les scripts
            system("echo \"" username ":" password "\" | sudo chpasswd")
            
            # 2.d. Définir la propriété du home (si la commande useradd ne l'a pas fait, dépend de l'OS)
            system("sudo chown -R " username ":" GROUP_NAME " /home/" username)
            
            # 2.e. Créer le répertoire .ssh et ajuster les permissions (préparation pour la clé publique)
            system("sudo mkdir -p /home/" username "/.ssh")
            system("sudo chmod 700 /home/" username "/.ssh")
            
            # 2.b. Personnalisation de l'environnement (exemple: ajouter un alias dans .bashrc si shell est bash)
            if (final_shell == "/bin/bash") {
                system("echo \"alias ll='ls -alF'\" | sudo tee -a /home/" username "/.bashrc > /dev/null")
            }
            
            # 2.f. Définir la stratégie d'expiration du mot de passe (forcer le changement à la première connexion)
            system("sudo chage -d 0 " username) # Force le changement à la prochaine connexion
            
            print "Configuration de l\'utilisateur " username " terminée."
            
        } else {
            print "Erreur lors de la création de l\'utilisateur " username "."
        }
    }
}' "$USER_FILE"

echo "Script d'ajout des utilisateurs terminé."
