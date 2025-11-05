# Makefile - mini Kubernetes helper

# ---- Konfiguracija ----
K8S_OPENAPI=openapi.json
SWAGGER_PORT=8080
NAMESPACE=default

# ---- Swagger UI ----
k8s-swagger:
	@echo "📡 Fetching OpenAPI spec from Kubernetes..."
	kubectl get --raw /openapi/v2 > $(K8S_OPENAPI)
	@echo "🚀 Starting Swagger UI on port $(SWAGGER_PORT)..."
	docker run --rm -p $(SWAGGER_PORT):8080 \
		-e SWAGGER_JSON=/data/$(K8S_OPENAPI) \
		-v $(PWD):/data swaggerapi/swagger-ui

# ---- Proxy za API (lokalni pristup) ----
proxy:
	@echo "🔗 Starting kubectl proxy on http://localhost:8001"
	kubectl proxy

# ---- Pods ----
pods:
	@echo "📦 Listing pods in namespace '$(NAMESPACE)'"
	kubectl get pods -n $(NAMESPACE)

# ---- Services ----
svc:
	@echo "🌐 Listing services in namespace '$(NAMESPACE)'"
	kubectl get svc -n $(NAMESPACE)

# ---- Logs ----
logs:
	@echo "📝 Showing logs for pod '$(POD)' in namespace '$(NAMESPACE)'"
ifeq ($(POD),)
	@echo "❌ Please specify POD variable, e.g., make logs POD=my-pod"
else
	kubectl logs -n $(NAMESPACE) $(POD)
endif

# ---- Restart deployment ----
restart:
	@echo "🔄 Restarting deployment '$(DEPLOYMENT)' in namespace '$(NAMESPACE)'"
ifeq ($(DEPLOYMENT),)
	@echo "❌ Please specify DEPLOYMENT variable, e.g., make restart DEPLOYMENT=my-deploy"
else
	kubectl rollout restart deployment/$(DEPLOYMENT) -n $(NAMESPACE)
endif

# ---- Clean Swagger JSON ----
clean:
	@echo "🧹 Removing $(K8S_OPENAPI)"
	rm -f $(K8S_OPENAPI)

