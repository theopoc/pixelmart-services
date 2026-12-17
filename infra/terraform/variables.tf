variable "use_floci" {
  description = "true : cible l'émulateur floci (localhost:4566). false : vrai compte AWS (annexe A)."
  type        = bool
  default     = true
}

variable "image_tag" {
  description = "Tag des images Docker à déployer (ex. v1, v2)."
  type        = string
  default     = "v1"
}

variable "github_user" {
  description = "Ton nom d'utilisateur GitHub (propriétaire du repo pixelmart-services)."
  type        = string
}

