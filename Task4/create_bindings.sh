#!/usr/bin/env bash

set -euo pipefail

SECRET_NAMESPACE="${SECRET_NAMESPACE:-development}"
SECRET_OWNER="${SECRET_OWNER:-dev-operator}"

echo ">>> создание ClusterRoleBinding: platform-cluster-admin"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: platform-cluster-admin-binding
subjects:
- kind: User
  name: platform-admin
  apiGroup: rbac.authorization.k8s.io
- kind: Group
  name: platform-admins
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: platform-cluster-admin
  apiGroup: rbac.authorization.k8s.io
EOF

echo ">>> создание ClusterRoleBinding: cluster-viewer"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: cluster-viewer-binding
subjects:
- kind: User
  name: dev-viewer
  apiGroup: rbac.authorization.k8s.io
- kind: Group
  name: viewers
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: cluster-viewer
  apiGroup: rbac.authorization.k8s.io
EOF

echo ">>> создание ClusterRoleBinding: cluster-configurator"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: cluster-configurator-binding
subjects:
- kind: User
  name: dev-operator
  apiGroup: rbac.authorization.k8s.io
- kind: Group
  name: developers
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: cluster-configurator
  apiGroup: rbac.authorization.k8s.io
EOF

echo ">>> RoleBinding: namespace-secret-owner (namespace '${SECRET_NAMESPACE}')"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  namespace: ${SECRET_NAMESPACE}
  name: namespace-secret-owner-binding
subjects:
- kind: User
  name: ${SECRET_OWNER}
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: namespace-secret-owner
  apiGroup: rbac.authorization.k8s.io
EOF

kubectl get clusterrolebinding platform-cluster-admin-binding cluster-viewer-binding cluster-configurator-binding
kubectl get rolebinding namespace-secret-owner-binding -n "${SECRET_NAMESPACE}"
