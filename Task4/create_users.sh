#!/usr/bin/env bash

set -euo pipefail

CERT_DIR="${CERT_DIR:-./certs}"
CLUSTER_NAME="${CLUSTER_NAME:-minikube}"
KUBECONFIG_FILE="${KUBECONFIG_FILE:-${KUBECONFIG:-${HOME}/.kube/config}}"

CA_CERT="$(kubectl config view --raw -o jsonpath='{.clusters[?(@.name=="'"${CLUSTER_NAME}"'")].cluster.certificate-authority-data}' | base64 -d)"
if [ -z "${CA_CERT}" ]; then
  CA_CERT="${HOME}/.minikube/ca.crt"
  CA_KEY="${HOME}/.minikube/ca.key"
else
  mkdir -p "${CERT_DIR}"
  CA_KEY="${HOME}/.minikube/ca.key"
fi

mkdir -p "${CERT_DIR}"

USERS=(
  "dev-operator:developers"
  "dev-viewer:viewers"
  "platform-admin:platform-admins"
)

for entry in "${USERS[@]}"; do
  USER="${entry%%:*}"
  GROUP="${entry##*:}"

  echo ">>> Создание пользователя '${USER}' (группа '${GROUP}')"

  openssl genrsa -out "${CERT_DIR}/${USER}.key" 2048

  openssl req -new -key "${CERT_DIR}/${USER}.key" -out "${CERT_DIR}/${USER}.csr" \
    -subj "/CN=${USER}/O=${GROUP}"

  openssl x509 -req -in "${CERT_DIR}/${USER}.csr" \
    -CA "${CA_CERT}" -CAkey "${CA_KEY}" -CAcreateserial \
    -out "${CERT_DIR}/${USER}.crt" -days 365

  kubectl config set-credentials "${USER}" \
    --client-certificate="${CERT_DIR}/${USER}.crt" \
    --client-key="${CERT_DIR}/${USER}.key" \
    --embed-certs=true
done
