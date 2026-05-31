#!/usr/bin/env bash
# 05-install-cluster.sh — on the AIR-GAPPED host: install binaries and bootstrap
# the cluster with kubeadm, pulling images ONLY from the local registry.
#
# Run as root on the control-plane node. Worker nodes use the printed join cmd.
# Usage: sudo REGISTRY=registry.local:5000 ./05-install-cluster.sh ./bundle/bin
set -euo pipefail

BIN_DIR="${1:-./bundle/bin}"
REGISTRY="${REGISTRY:-registry.local:5000}"
K8S_VERSION="${K8S_VERSION:-1.29.4}"

echo ">> Installing binaries from $BIN_DIR"
install -m 0755 "$BIN_DIR/kubeadm"  /usr/local/bin/kubeadm
install -m 0755 "$BIN_DIR/kubelet"  /usr/local/bin/kubelet
install -m 0755 "$BIN_DIR/kubectl"  /usr/local/bin/kubectl

echo ">> Bootstrapping control plane (images from $REGISTRY)"
kubeadm init \
  --kubernetes-version "v${K8S_VERSION}" \
  --image-repository "${REGISTRY}" \
  --pod-network-cidr "192.168.0.0/16"

echo ">> Configuring kubectl for the current admin user"
mkdir -p "$HOME/.kube"
cp -f /etc/kubernetes/admin.conf "$HOME/.kube/config"

cat <<'EOF'

Control plane is up. Next:
  1. Apply your CNI from the offline charts/ (e.g. Calico) using local images.
  2. Join workers with the `kubeadm join ...` command printed above
     (it already points at the control-plane endpoint; ensure each worker has
     the binaries installed and can reach the local registry).
EOF
