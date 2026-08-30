#!/usr/bin/env bash

set -euo pipefail

SECRET_NAMESPACE="${SECRET_NAMESPACE:-development}"

echo ">>> Создание ClusterRole: platform-cluster-admin (привилегированная роль)"

cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: platform-cluster-admin
rules:
- apiGroups: ["*"]
  resources: ["*"]
  verbs: ["*"]
- apiGroups: [""]
  resources: ["secrets"]
  verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]
EOF

echo ">>> создание ClusterRole: cluster-viewer (только просмотр ресурсов)"

cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: cluster-viewer
rules:
# Просмотр (чтение) всех нечувствительных ресурсов во всех namespaces.
# Секреты, RBAC и другие чувствительные ресурсы НЕ включены.
- apiGroups: ["apps", "batch", "extensions", "networking.k8s.io", "autoscaling", "policy", ""]
  resources:
    - deployments
    - deployments/scale
    - statefulsets
    - daemonsets
    - replicasets
    - pods
    - pods/log
    - services
    - endpoints
    - configmaps
    - persistentvolumes
    - persistentvolumeclaims
    - namespaces
    - nodes
    - ingresses
    - jobs
    - cronjobs
    - horizontalpodautoscalers
    - poddisruptionbudgets
    - events
  verbs: ["get", "list", "watch"]
EOF

echo ">>> создание ClusterRole: cluster-configurator (настройка кластера)"

cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: cluster-configurator
rules:
- apiGroups: ["apps", "batch", ""]
  resources:
    - deployments
    - statefulsets
    - daemonsets
    - replicasets
    - pods
    - services
    - configmaps
    - jobs
    - cronjobs
    - persistentvolumeclaims
    - ingresses
  verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]
# Секреты исключены — доступ к ним имеет только привилегированная группа
EOF

echo ">>> Создание Role: namespace-secret-owner (секреты в namespace '${SECRET_NAMESPACE}')"

cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  namespace: ${SECRET_NAMESPACE}
  name: namespace-secret-owner
rules:
- apiGroups: [""]
  resources: ["secrets"]
  verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]
EOF

kubectl get clusterroles platform-cluster-admin cluster-viewer cluster-configurator
kubectl get role namespace-secret-owner -n "${SECRET_NAMESPACE}"
