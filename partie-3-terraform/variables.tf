variable "ssh_user" {
  description = "Nom d'utilisateur SSH pour se connecter au VPS (doit avoir sudo)"
  type        = string
}

variable "ssh_host" {
  description = "Adresse IP du VPS"
  type        = string
  default     = "37.60.250.220"
}

variable "group_name" {
  description = "Nom du groupe à créer"
  type        = string
  default     = "students-inf-361"
}

variable "user_file" {
  description = "Chemin vers le fichier des utilisateurs (CSV)"
  type        = string
  # Le CSV doit être copié dans ce répertoire
  default     = "Login et mot de passe.xlsx - Réponses au formulaire 1.csv"
}
