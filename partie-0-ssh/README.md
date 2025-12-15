1. Procédure correcte pour modifier la configuration du service SSH

    - Copier le fichier de configuration original : Avant toute modification, faire une copie de sauvegarde : sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak

    - Modifier le fichier : Éditer le fichier de configuration principal : sudo nano /etc/ssh/sshd_config (ou utiliser vi/vim).

    - Tester la syntaxe (Recommandé) : Sur certains systèmes d'exploitation (comme Debian/Ubuntu), on peut valider la syntaxe sans redémarrer : sudo sshd -t

    - Redémarrer/Recharger le service : Appliquer les modifications : sudo systemctl restart sshd (ou sudo service sshd restart).

    - Vérification immédiate : Ouvrir une nouvelle session SSH pour s'assurer que la connexion fonctionne avec les nouveaux paramètres. Ne jamais fermer la session de travail actuelle avant cette vérification.

2. Principal risque encouru

Le risque principal est de se verrouiller hors du serveur (lockout). Si la configuration contient une erreur de syntaxe ou si un paramètre essentiel (comme le port ou l'authentification) est mal configuré et que le service SSH ne redémarre pas ou refuse la connexion, l'administrateur n'aura plus d'accès distant. L'accès physique ou via la console du fournisseur Cloud deviendrait nécessaire.

3. Cinq paramètres de sécurité à modifier

Port, PermitRootLogin no, PasswordAuthentication no, MaxAuthTries 3, AllowUsers ou AllowGroups
