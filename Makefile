# Pixelmart : raccourcis du lab. Lance `labenv` dans le terminal avant toute cible.
SHELL   := /bin/bash
TAG     ?= v1
TF_DIR  := infra/terraform
LAB_DIR ?= $(HOME)/backstage-lab
TF_VARS := -var image_tag=$(TAG) -var github_user=$(GITHUB_USER)

.PHONY: check-env up down tf-init ecr images tf-apply deploy destroy

check-env:
	@test -n "$(GITHUB_USER)" || { echo "GITHUB_USER absent : lance 'labenv' d'abord"; exit 1; }

up:
	docker compose -f $(LAB_DIR)/docker-compose.yml up -d

down:
	docker compose -f $(LAB_DIR)/docker-compose.yml stop

tf-init: check-env
	terraform -chdir=$(TF_DIR) init -input=false

# Les repos ECR doivent exister avant de pousser les images : on les crée seuls d'abord.
ecr: tf-init
	terraform -chdir=$(TF_DIR) apply -input=false -auto-approve $(TF_VARS) -target=aws_ecr_repository.services

images: ecr
	./scripts/push-images.sh $(TAG)

tf-apply: tf-init
	terraform -chdir=$(TF_DIR) apply -input=false -auto-approve $(TF_VARS)

deploy: images tf-apply

destroy: tf-init
	terraform -chdir=$(TF_DIR) destroy -input=false -auto-approve $(TF_VARS)

