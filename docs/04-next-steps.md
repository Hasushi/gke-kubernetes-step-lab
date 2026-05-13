# 04. Next steps

この教材を終えたら、次は以下を追加すると実務に近づきます。

## 1. Secret

DB password や API key を扱うには Secret が必要です。

ただし、本番では Secret manifest を Git に平文で置かない方がよいです。
GCP なら Secret Manager と External Secrets Operator の組み合わせを検討します。

## 2. Ingress

この教材では簡単にするため `Service type: LoadBalancer` を使っています。

複数サービスを host / path で振り分けたい場合は Ingress または Gateway API を使います。

```text
https://example.com/api  -> api-service
https://example.com/web  -> web-service
```

## 3. Helm / Kustomize

環境差分が増えたら、素の YAML だけだとつらくなります。

- Kustomize: YAML の差分管理に強い
- Helm: package と template に強い

## 4. GitOps

手元で `kubectl apply` する代わりに、Git を source of truth にします。

代表例:

- Argo CD
- Flux

流れ:

```text
git push
  ↓
Argo CD が差分検知
  ↓
Kubernetes cluster に同期
```

## 5. Terraform

GKE cluster、Artifact Registry、IAM などの GCP resource は Terraform で管理するとよいです。

Kubernetes manifest と GCP resource を分けると理解しやすいです。

```text
Terraform:
  - GKE cluster
  - Artifact Registry
  - IAM
  - VPC

Kubernetes manifests / Helm / Argo CD:
  - Deployment
  - Service
  - ConfigMap
  - Secret
  - Ingress
```

## 6. Observability

次に見るべきもの:

- structured logs
- metrics
- traces
- request_id / trace_id の伝播
- readiness / liveness の設計
- SLO / error budget
