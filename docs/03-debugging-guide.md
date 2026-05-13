# 03. Debugging guide

Kubernetes で詰まったら、基本はこの順で見ます。

## 1. Pod が存在するか

```bash
kubectl get pods -n "$NAMESPACE"
```

よく見る状態:

- `Running`: 起動済み
- `Pending`: 配置またはリソース確保待ち
- `CrashLoopBackOff`: 起動してすぐ落ちている
- `ImagePullBackOff`: image pull に失敗
- `ErrImagePull`: image 名や認証が怪しい

## 2. Pod の詳細を見る

```bash
kubectl describe pod POD_NAME -n "$NAMESPACE"
```

見るべき場所:

- Events
- Containers
- Image
- Environment
- Readiness probe
- Liveness probe

## 3. ログを見る

```bash
kubectl logs POD_NAME -n "$NAMESPACE"
```

Deployment 全体で見る:

```bash
kubectl logs deployment/hello-k8s -n "$NAMESPACE"
```

追尾:

```bash
kubectl logs deployment/hello-k8s -n "$NAMESPACE" -f
```

## 4. Service が Pod を見つけているか

```bash
kubectl get svc -n "$NAMESPACE"
kubectl describe svc hello-k8s -n "$NAMESPACE"
kubectl get endpoints -n "$NAMESPACE"
```

`endpoints` が空の場合、Service の selector と Pod の label が一致していない可能性があります。

この教材では Service は以下の label を探します。

```yaml
app.kubernetes.io/name: hello-k8s
```

Deployment の Pod template にも同じ label が必要です。

## 5. Rollout を見る

```bash
kubectl rollout status deployment/hello-k8s -n "$NAMESPACE"
kubectl rollout history deployment/hello-k8s -n "$NAMESPACE"
```

ロールバック:

```bash
kubectl rollout undo deployment/hello-k8s -n "$NAMESPACE"
```

## 6. よくある失敗

### Artifact Registry の image URI が間違っている

確認:

```bash
echo "$IMAGE_URI"
gcloud artifacts docker images list "${REGION}-docker.pkg.dev/${PROJECT_ID}/${AR_REPO}"
```

### GKE cluster の認証先が違う

確認:

```bash
kubectl config current-context
kubectl get nodes
```

再設定:

```bash
./scripts/04-get-credentials.sh
```

### Load Balancer の external IP が pending

数分待つことがあります。

```bash
kubectl get svc hello-k8s -n "$NAMESPACE" -w
```

### Probe が失敗する

この教材では以下を使います。

- `/healthz`
- `/readyz`

アプリ側で port 8080 を listen しているか確認してください。
