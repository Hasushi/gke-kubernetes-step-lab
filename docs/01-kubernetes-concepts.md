# 01. Kubernetes concepts

この教材で使う Kubernetes resource は、まず次の4つです。

## Pod

Kubernetes でコンテナを動かす最小単位です。

ただし、この教材では Pod を直接作らず、Deployment から作らせます。

## Deployment

同じ Pod を指定個数だけ維持する controller です。

この教材では:

```yaml
replicas: 2
```

としているので、Kubernetes は常に `hello-k8s` Pod が2個ある状態を維持しようとします。

Pod が落ちた場合、新しい Pod が作られます。

## Service

Pod への安定した入口です。

Pod は作り直されると IP が変わるため、外部や他の Pod は Pod に直接依存しません。
代わりに Service にアクセスします。

この教材では簡単に外部公開するために:

```yaml
type: LoadBalancer
```

を使っています。

GKE では、これにより Google Cloud の Load Balancer が作られます。

## ConfigMap

アプリケーション設定をコンテナイメージから分離するための resource です。

この教材では:

```yaml
MESSAGE: "Hello from GKE"
LOG_LEVEL: "info"
```

を ConfigMap から環境変数として注入しています。

---

## Apply の裏側

```bash
kubectl apply -f k8s/base
```

を実行すると、kubectl は Kubernetes API Server に manifest を送ります。

流れはこうです。

```text
kubectl
  ↓
kube-apiserver
  ↓
etcd に desired state を保存
  ↓
controller が差分を検知
  ↓
scheduler が Pod の配置先 Node を決める
  ↓
kubelet がコンテナを起動
```

重要なのは、`kubectl` が直接コンテナを起動するわけではないことです。
`kubectl` は「こうなってほしい」という desired state を登録しています。
