# gke-kubernetes-step-lab

GCP 上で Kubernetes / GKE を段階的に学ぶための小さな教材リポジトリです。

Go の小さな HTTP API を題材にして、次の流れを一通り体験できます。

1. ローカルで Go アプリを動かす
2. Docker image を作る
3. Artifact Registry に push する
4. GKE Autopilot cluster を作る
5. Deployment / Service / ConfigMap でデプロイする
6. Rolling Update を試す
7. Pod / Service / Events / Logs を見ながらデバッグする
8. 最後に GCP リソースを削除する

> 注意: GKE cluster、Load Balancer、Artifact Registry には料金が発生する可能性があります。試したら `scripts/99-cleanup.sh` で削除してください。

---

## Repository structure

```text
.
├── app/                         # Go HTTP API
├── k8s/
│   ├── base/                    # Kubernetes manifests
│   └── optional/                # HPA など追加教材
├── scripts/                     # GCP / GKE 操作用スクリプト
├── docs/                        # 概念・手順・デバッグ資料
├── Dockerfile
├── Makefile
└── README.md
```

---

## Prerequisites

ローカル PC でも Cloud Shell でも動かせます。最初は Google Cloud Shell 推奨です。

必要なもの:

- Google Cloud project
- Billing が有効な状態
- `gcloud`
- `kubectl`
- `docker`
- `go` 1.22 以上

Cloud Shell を使う場合、`gcloud` / `kubectl` / `docker` はほぼ揃っています。

---

## 0. Configure environment

`env.example` をコピーして、自分の GCP project ID に変更してください。

```bash
cp env.example .env
vi .env
```

`.env` の例:

```bash
PROJECT_ID="your-gcp-project-id"
REGION="asia-northeast1"
CLUSTER_NAME="gke-step-lab"
AR_REPO="gke-lab"
IMAGE_NAME="hello-k8s"
NAMESPACE="gke-step-lab"
```

読み込みます。

```bash
source .env
```

---

## 1. Run locally

```bash
make run
```

別ターミナルで確認します。

```bash
curl http://localhost:8080/
curl http://localhost:8080/healthz
curl http://localhost:8080/version
```

---

## 2. Build Docker image locally

```bash
make docker-build
make docker-run
```

確認:

```bash
curl http://localhost:8080/
```

---

## 3. Enable GCP APIs

```bash
./scripts/00-enable-apis.sh
```

---

## 4. Create Artifact Registry repository

```bash
./scripts/01-create-artifact-registry.sh
```

---

## 5. Build and push image

```bash
TAG=v1 ./scripts/02-build-and-push.sh
```

作られる image URI は以下の形式です。

```text
REGION-docker.pkg.dev/PROJECT_ID/AR_REPO/IMAGE_NAME:TAG
```

例:

```text
asia-northeast1-docker.pkg.dev/my-project/gke-lab/hello-k8s:v1
```

---

## 6. Create GKE Autopilot cluster

```bash
./scripts/03-create-cluster.sh
./scripts/04-get-credentials.sh
```

確認:

```bash
kubectl get nodes
```

GKE Autopilot では、Node の細かい管理を Google に任せ、Kubernetes manifest に書いた workload を中心に学べます。

---

## 7. Deploy to GKE

```bash
TAG=v1 ./scripts/05-deploy.sh
```

確認:

```bash
./scripts/06-check.sh
```

外部 IP が出たらブラウザまたは curl で確認します。

```bash
curl http://EXTERNAL_IP/
curl http://EXTERNAL_IP/version
```

---

## 8. Try rolling update

`v2` image を build / push して Deployment を更新します。

```bash
./scripts/07-update-v2.sh
```

確認:

```bash
kubectl rollout status deployment/hello-k8s -n "$NAMESPACE"
kubectl get pods -n "$NAMESPACE" -w
```

戻したい場合:

```bash
kubectl rollout undo deployment/hello-k8s -n "$NAMESPACE"
```

---

## 9. Debugging commands

Pod の状態を見る:

```bash
kubectl get pods -n "$NAMESPACE"
kubectl describe pod -n "$NAMESPACE" POD_NAME
```

ログを見る:

```bash
kubectl logs -n "$NAMESPACE" deployment/hello-k8s
kubectl logs -n "$NAMESPACE" deployment/hello-k8s -f
```

Service を見る:

```bash
kubectl get svc -n "$NAMESPACE"
kubectl describe svc hello-k8s -n "$NAMESPACE"
kubectl get endpoints -n "$NAMESPACE"
```

イベントを見る:

```bash
kubectl get events -n "$NAMESPACE" --sort-by=.lastTimestamp
```

---

## 10. Optional: HPA

CPU 使用率に応じた autoscaling を試す教材です。

```bash
./scripts/08-apply-hpa.sh
```

負荷をかけたい場合:

```bash
kubectl run -n "$NAMESPACE" -i --tty load-generator \
  --rm --image=busybox:1.36 --restart=Never -- \
  /bin/sh -c "while true; do wget -q -O- http://hello-k8s/; done"
```

---

## 11. Cleanup

課金を止めるため、最後に削除します。

```bash
./scripts/99-cleanup.sh
```

---

## Learning path

詳しくは docs を順に読んでください。

1. [Kubernetes concepts](docs/01-kubernetes-concepts.md)
2. [GCP deployment guide](docs/02-gcp-deploy-guide.md)
3. [Debugging guide](docs/03-debugging-guide.md)
4. [Next steps: GitOps / Helm / Terraform](docs/04-next-steps.md)

---

## Recommended first commit

GitHub に置く場合:

```bash
git init
git add .
git commit -m "Add GKE Kubernetes step lab"

gh repo create gke-kubernetes-step-lab --public --source=. --remote=origin --push
```

GitHub CLI を使わない場合は、GitHub 上で空リポジトリを作ってから:

```bash
git remote add origin git@github.com:YOUR_NAME/gke-kubernetes-step-lab.git
git branch -M main
git push -u origin main
```
