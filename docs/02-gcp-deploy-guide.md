# 02. GCP deployment guide

## Why GKE Autopilot?

この教材では GKE Autopilot を使います。

理由は、Node pool や VM sizing に最初から深入りせず、Kubernetes の Deployment / Service / Pod / Rollout の理解に集中できるためです。

## Flow

```text
Go app
  ↓ docker build
Docker image
  ↓ docker push
Artifact Registry
  ↓ kubectl apply
GKE
  ↓ Service type LoadBalancer
External IP
```

## Commands

```bash
source .env

./scripts/00-enable-apis.sh
./scripts/01-create-artifact-registry.sh
TAG=v1 ./scripts/02-build-and-push.sh
./scripts/03-create-cluster.sh
./scripts/04-get-credentials.sh
TAG=v1 ./scripts/05-deploy.sh
./scripts/06-check.sh
```

## What each script does

### `00-enable-apis.sh`

有効化する API:

- Kubernetes Engine API
- Artifact Registry API
- Compute Engine API
- Cloud Build API

### `01-create-artifact-registry.sh`

Docker image を保存する Artifact Registry repository を作ります。

### `02-build-and-push.sh`

Docker image を build して Artifact Registry に push します。

### `03-create-cluster.sh`

GKE Autopilot cluster を作ります。

### `04-get-credentials.sh`

`kubectl` が作成した cluster を向くように設定します。

### `05-deploy.sh`

Kubernetes manifest の placeholder を実際の image URI / namespace に置換し、`kubectl apply` します。

### `06-check.sh`

Pod / Service / Events を確認し、Load Balancer の external IP を表示します。
