TF ?= terraform
ENVS := dev staging prod
STATE_DIR := $(CURDIR)/shared-state
EXPIRES ?= $(shell date -v+7d +%F 2>/dev/null || date -d '+7 days' +%F)

.PHONY: help fmt validate plan up down platform-up platform-down envs-up envs-down preview-up preview-down status

help:
	@echo "Targets: up, down, deploy, plan, fmt, validate, status"
	@echo "Preview: make preview-up PR=42 / make preview-down PR=42"

fmt:
	$(TF) fmt -recursive infra

validate:
	$(TF) fmt -check -recursive infra
	@for d in infra/platform $(addprefix infra/envs/,$(ENVS)) infra/preview; do echo "== $$d"; $(TF) -chdir=$$d init -backend=false -input=false >/dev/null && $(TF) -chdir=$$d validate || exit 1; done

plan:
	@for d in infra/platform $(addprefix infra/envs/,$(ENVS)); do echo "== $$d"; $(TF) -chdir=$$d init -input=false >/dev/null && $(TF) -chdir=$$d plan -input=false || exit 1; done

up:
	$(MAKE) platform-up
	$(MAKE) envs-up

down:
	$(MAKE) envs-down
	$(MAKE) platform-down

platform-up:
	$(TF) -chdir=infra/platform init -input=false
	$(TF) -chdir=infra/platform apply -auto-approve -input=false -target=module.cluster
	$(TF) -chdir=infra/platform apply -auto-approve -input=false

platform-down:
	$(TF) -chdir=infra/platform init -input=false
	$(TF) -chdir=infra/platform destroy -auto-approve -input=false

envs-up:
	@for e in $(ENVS); do echo "== $$e"; $(TF) -chdir=infra/envs/$$e init -input=false >/dev/null && $(TF) -chdir=infra/envs/$$e apply -auto-approve -input=false || exit 1; done

envs-down:
	@for e in prod staging dev; do echo "== $$e"; $(TF) -chdir=infra/envs/$$e init -input=false >/dev/null && $(TF) -chdir=infra/envs/$$e destroy -auto-approve -input=false || exit 1; done

preview-up:
	@test -n "$(PR)" || (echo "usage: make preview-up PR=42" && exit 1)
	mkdir -p $(STATE_DIR)/preview
	$(TF) -chdir=infra/preview init -input=false -reconfigure -backend-config=path=$(STATE_DIR)/preview/pr-$(PR).tfstate
	$(TF) -chdir=infra/preview apply -auto-approve -input=false -var pr_number=$(PR) -var expires=$(EXPIRES)

preview-down:
	@test -n "$(PR)" || (echo "usage: make preview-down PR=42" && exit 1)
	$(TF) -chdir=infra/preview init -input=false -reconfigure -backend-config=path=$(STATE_DIR)/preview/pr-$(PR).tfstate
	$(TF) -chdir=infra/preview destroy -auto-approve -input=false -var pr_number=$(PR) -var expires=$(EXPIRES)

status:
	kubectl get nodes
	kubectl get ns -L env,owner,purpose,expires
	kubectl get pods -n monitoring

export KUBECONFIG ?= $(HOME)/.kube/notes-config
ENV ?= dev

.PHONY: deploy

deploy:
	kubectl apply -k k8s/overlays/$(ENV)
	kubectl apply -k monitoring/k8s
	kubectl -n $(ENV) rollout status statefulset/postgres --timeout=180s
	kubectl -n $(ENV) rollout status deployment/notes --timeout=300s