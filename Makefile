APP_NAME := hello-k8s
TAG ?= local

.PHONY: run test docker-build docker-run fmt

run:
	go run ./app

test:
	go test ./...

fmt:
	go fmt ./...

docker-build:
	docker build --build-arg APP_VERSION=$(TAG) -t $(APP_NAME):$(TAG) .

docker-run:
	docker run --rm -p 8080:8080 \
		-e MESSAGE="Hello from local Docker" \
		$(APP_NAME):$(TAG)
