variable "name" {
  description = "Nom du service ECS (= nom du Component Backstage)."
  type        = string
}

variable "cluster_arn" {
  description = "ARN du cluster ECS."
  type        = string
}

variable "image" {
  description = "Image Docker complète, tag inclus."
  type        = string
}

variable "container_port" {
  description = "Port du conteneur. null = aucun port exposé (worker)."
  type        = number
  default     = null
}

variable "cpu" {
  description = "Unités CPU Fargate (256 = 0,25 vCPU)."
  type        = number
  default     = 256
}

variable "memory" {
  description = "Mémoire en Mio (doit former un couple valide avec cpu)."
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Nombre de tasks souhaité."
  type        = number
  default     = 1
}

variable "deployment_minimum_healthy_percent" {
  description = "Part minimale de tasks saines pendant un déploiement. 0 = arrêter l'ancienne task avant de lancer la nouvelle : obligatoire sur floci, où deux tasks ne peuvent pas publier le même port sur l'hôte. Sur un vrai AWS, passe 100 (déploiement sans coupure)."
  type        = number
  default     = 0
}

variable "environment" {
  description = "Variables d'environnement en clair : NOM => valeur."
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Variables injectées depuis Secrets Manager : NOM => ARN du secret."
  type        = map(string)
  default     = {}
}

variable "subnet_ids" {
  description = "Subnets de la task (réseau awsvpc)."
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security groups de la task."
  type        = list(string)
}

variable "execution_role_arn" {
  description = "Rôle d'exécution ECS (pull ECR, logs, secrets)."
  type        = string
}

variable "tags" {
  description = "Tags ajoutés à toutes les ressources du module."
  type        = map(string)
  default     = {}
}
