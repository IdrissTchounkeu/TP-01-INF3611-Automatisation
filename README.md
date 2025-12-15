Ce projet s'inscrit dans le cadre du cours d'Administration Systèmes et Réseaux (INF 3611) et a pour objectif d'appliquer les principes d'automatisation et de sécurité système sur un serveur Linux distant (VPS : `37.60.250.220`).

Le but principal est de créer et de configurer un ensemble de comptes utilisateurs pour un groupe de travail (`students-inf-361`) en explorant différentes approches d'automatisation :

1.  **Sécurité et Configuration SSH** (Partie 0)
2.  **Scripting Shell (Bash)** (Partie 1)
3.  **Gestion de Configuration (Ansible)** (Partie 2)
4.  **Infrastructure-as-Code (Terraform)** (Partie 3)

-----

## Arborescence du Projet

```
.
├── PARTIE_0_SSH
│   └── README.md             (Réponses aux questions de sécurité SSH)
├── PARTIE_1_BASH
│   ├── create_users.sh       (Script Bash pour la création d'utilisateurs)
│   ├── users.csv             (Source des données utilisateurs)
│   └── README.md
├── PARTIE_2_ANSIBLE
│   ├── create_users.yml      (Playbook Ansible)
│   ├── inventory             (Fichier d'inventaire)
│   ├── users.csv             (Source des données utilisateurs)
│   └── README.md
├── PARTIE_3_TERRAFORM
│   ├── main.tf               (Configuration Terraform)
│   ├── variables.tf          (Variables d'environnement)
│   ├── create_users.sh       (Copie du script Bash)
│   └── README.md
└── README.md                 (Ce document - Documentation globale)
```

-----

## 🛠️ Exécution et Utilisation

### 1\. Prérequis

  * Accès SSH à la machine cible (`37.60.250.220`) avec un compte disposant des droits `sudo`.
  * Clé SSH configurée pour l'accès.
  * **Pour la Partie 2 (Ansible) :** Ansible installé sur la machine locale (poste de travail).
  * **Pour la Partie 3 (Terraform) :** Terraform installé sur la machine locale.

### 2\. Partie 0 : Sécurité SSH

  * Les réponses détaillées sur la procédure de configuration, les risques et la justification des cinq paramètres de sécurité SSH (Port, `PermitRootLogin`, `PasswordAuthentication`, `MaxAuthTries`, `AllowUsers`) se trouvent dans le fichier `PARTIE_0_SSH/README.md`.

### 3\. Partie 1 : Script Bash

Le script `create_users.sh` est conçu pour être exécuté sur la machine cible (le VPS).

**Fichier de données :** `users.csv` (utilise le fichier fourni, format CSV).

**Exécution :**

```bash
# Se connecter d'abord au VPS
ssh mon_login_admin@37.60.250.220

# Transférer et exécuter le script
# (Depuis la machine locale)
scp PARTIE_1_BASH/create_users.sh mon_login_admin@37.60.250.220:/tmp/
scp PARTIE_1_BASH/users.csv mon_login_admin@37.60.250.220:/tmp/

# (Sur le VPS)
sudo /tmp/create_users.sh students-inf-361 /tmp/users.csv
```

### 4\. Partie 2 : Playbook Ansible

Cette partie utilise la méthode de gestion de configuration pour la création d'utilisateurs, incluant le hachage des mots de passe, la gestion des permissions SSH, et l'envoi d'un email de notification (nécessite une configuration SMTP fonctionnelle).

**Fichiers :** `inventory` et `create_users.yml`.

**Exécution :**

```bash
cd PARTIE_2_ANSIBLE/
ansible-playbook -i inventory create_users.yml
```

### 5\. Partie 3 : Terraform (Exécution du Script Bash)

Terraform est utilisé pour gérer l'état d'exécution du script `create_users.sh` sur le serveur distant.

**Fichiers :** `main.tf`, `variables.tf`, `create_users.sh` (copie).

**Étapes d'exécution :**

1.  **Initialisation :**
    ```bash
    cd PARTIE_3_TERRAFORM/
    terraform init
    ```
2.  **Planification (Vérification) :**
    ```bash
    terraform plan -var 'ssh_user=mon_login_admin'
    ```
3.  **Application (Déploiement) :**
    ```bash
    terraform apply -var 'ssh_user=mon_login_admin'
    # Entrez 'yes' pour confirmer.
