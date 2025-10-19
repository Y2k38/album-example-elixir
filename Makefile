# Variables
IMAGE_NAME = album-example-elixir
IMAGE_TAG = v1.0.0
REGISTRY = your-registry.com
FULL_IMAGE = $(REGISTRY)/$(IMAGE_NAME):$(IMAGE_TAG)
ELIXIR_VERSION = 1.18.4
OTP_VERSION = 28
ALPINE_VERSION = 3.22.2

# Development
.PHONY: dev
dev:
	mix run --no-halt

.PHONY: build
build:
	mix compile

.PHONY: release
release:
	MIX_ENV=prod mix release

.PHONY: release-run
release-run:
	MIX_ENV=prod mix release
	_build/prod/rel/album_example/bin/album_example start

.PHONY: demo-start
demo-start:
	@echo "⚠️  WARNING: This is for development/demo only!"
	@echo "DO NOT use in production environments!"
	@./scripts/start-with-env.sh

.PHONY: test
test:
	mix test# Docker operations
.PHONY: docker-build
docker-build:
	docker build -t $(IMAGE_NAME):$(IMAGE_TAG) .

.PHONY: docker-build-multiarch
docker-build-multiarch:
	docker buildx build --platform linux/amd64,linux/arm64 -t $(FULL_IMAGE) . --push

.PHONY: docker-push
docker-push:
	docker push $(FULL_IMAGE)

.PHONY: docker-clean
docker-clean:
	docker system prune -f

# Help
.PHONY: help
help:
	@echo "Available commands:"
	@echo "  dev                  - Run in development mode"
	@echo "  build                - Build the project"
	@echo "  release              - Build production release"
	@echo "  release-run          - Build and run production release"
	@echo "  demo-start           - Demo start with .env (DEV ONLY!)"
	@echo "  test                 - Run tests"
	@echo "  docker-build         - Build Docker image"
	@echo "  docker-build-multiarch - Build multi-architecture image"
	@echo "  docker-push          - Push image to registry"
	@echo "  docker-clean         - Clean Docker resources"
	@echo "  version-info         - Show current versions".PHONY: version-info
version-info:
	@echo "Current versions:"
	@echo "  Elixir: $(ELIXIR_VERSION)"
	@echo "  OTP: $(OTP_VERSION)"
	@echo "  Alpine: $(ALPINE_VERSION)"
	@echo "  Image: $(IMAGE_NAME):$(IMAGE_TAG)"
	@echo "  Full Image: $(FULL_IMAGE)"