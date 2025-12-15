terraform {
  required_providers {
    # On utilise un provider 'null' pour exécuter des commandes locales ou distantes
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
  }
}

# Configuration du 'null_resource' pour se connecter au VPS
resource "null_resource" "user_creation_with_bash" {
  
  # Utilise le provisioner 'file' pour copier les fichiers nécessaires
  provisioner "file" {
    source      = "${path.module}/create_users.sh"
    destination = "/tmp/create_users.sh"
    
    connection {
      type        = "ssh"
      user        = var.ssh_user
      host        = var.ssh_host
      # La clé privée doit être configurée dans l'environnement ou dans l'agent SSH
      # private_key = file("~/.ssh/id_rsa") 
      # On suppose ici qu'une authentification par clé est possible
    }
  }

  provisioner "file" {
    source      = "${path.module}/${var.user_file}"
    destination = "/tmp/users_data.csv"
    
    connection {
      type        = "ssh"
      user        = var.ssh_user
      host        = var.ssh_host
    }
  }

  # Utilise le provisioner 'remote-exec' pour exécuter le script Bash sur le VPS
  provisioner "remote-exec" {
    inline = [
      # Rendre le script exécutable
      "chmod +x /tmp/create_users.sh",
      # Exécuter le script avec sudo, en passant le nom du groupe et le fichier des utilisateurs
      "sudo /tmp/create_users.sh ${var.group_name} /tmp/users_data.csv",
      # Nettoyer les fichiers temporaires après exécution
      "rm /tmp/create_users.sh /tmp/users_data.csv" 
    ]
    
    connection {
      type        = "ssh"
      user        = var.ssh_user
      host        = var.ssh_host
    }
  }
}
