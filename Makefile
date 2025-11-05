# Makefile - autodokumentovani Kubernetes helper sa emoji hijeroglifima

# ---- Konfiguracija ----
K8S_OPENAPI=openapi.json
SWAGGER_PORT=8080
NAMESPACE=default

# ==========================
# Targets
# ==========================

# 📡 Fetch OpenAPI spec & start Swagger UI
k8s-swagger: ## Start Swagger UI
	kubectl get --raw /openapi/v2 > $(K8S_OPENAPI)
	@echo "🚀 Swagger UI running on port $(SWAGGER_PORT)..."
	docker run --rm -p $(SWAGGER_PORT):8080 \
		-e SWAGGER_JSON=/data/$(K8S_OPENAPI) \
		-v $(PWD):/data swaggerapi/swagger-ui

# 🔗 Start kubectl proxy
proxy: ## Start kubectl proxy
	kubectl proxy
	@echo "Proxy running at http://localhost:8001"

# 📦 List pods in namespace
pods: ## List pods
	kubectl get pods -n $(NAMESPACE)

# 🌐 List services in namespace
svc: ## List services
	kubectl get svc -n $(NAMESPACE)

# 📝 Show logs for pod
logs: ## Show logs POD=<pod>
ifeq ($(POD),)
	@echo "❌ Please specify POD variable, e.g., make logs POD=my-pod"
else
	kubectl logs -n $(NAMESPACE) $(POD)
endif

# 🔄 Restart deployment
restart: ## Restart deployment DEPLOYMENT=<dep>
ifeq ($(DEPLOYMENT),)
	@echo "❌ Please specify DEPLOYMENT variable, e.g., make restart DEPLOYMENT=my-deploy"
else
	kubectl rollout restart deployment/$(DEPLOYMENT) -n $(NAMESPACE)
endif

# 🧹 Clean generated Swagger JSON
clean: ## Remove generated Swagger JSON
	rm -f $(K8S_OPENAPI)

# 🛠️ Show this help
help: ## Show this help
	@echo "📖 Available make targets:"
	@grep -E '^[a-zA-Z0-9._-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  %-20s %s\n", $$1, $$2}'

