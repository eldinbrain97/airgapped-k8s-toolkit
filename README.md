# airgapped-k8s-toolkit

Tooling and reference workflow for deploying **Kubernetes into air-gapped
(zero-internet) environments** — the kind of secure, offline rollouts used for
regulated enterprise and on-prem client deployments.

It solves the core air-gap problem: **everything the cluster needs (container
images, binaries, Helm charts, OS packages) must be collected on a connected
"prep" host, transferred across the air gap, and served from inside the isolated
network** — with no calls to the public internet at install time.

> ⚠️ Sanitized, generic reference implementation — no proprietary or client
> configuration. Adapt to your environment before use.

---

## 🧩 The air-gap problem

```
   ┌───────────────────────┐        ┌─────────────────────────────────┐
   │   CONNECTED (prep)     │        │      AIR-GAPPED (target)        │
   │  has internet access   │        │   NO internet — isolated net    │
   │                        │        │                                 │
   │  1. Pull images        │  USB / │  4. Load images → local registry│
   │  2. Download binaries  │  secure│  5. Serve charts/pkgs offline   │
   │  3. Bundle everything ─┼──xfer─▶│  6. Install K8s + workloads     │
   │     into a tarball     │        │     pointing at LOCAL mirrors   │
   └───────────────────────┘        └─────────────────────────────────┘
```

The toolkit automates **steps 1–6**.

---

## 📁 Structure

```
.
├── scripts/
│   ├── 01-collect-images.sh     # pull + save container images to tar
│   ├── 02-collect-binaries.sh   # download kubeadm/kubelet/kubectl/helm/etc.
│   ├── 03-bundle.sh             # package everything into one transfer artifact
│   ├── 04-load-images.sh        # load images into the offline registry
│   └── 05-install-cluster.sh    # kubeadm init/join using local mirrors
├── config/
│   ├── images.txt              # list of images to mirror (edit per release)
│   ├── binaries.txt            # binaries + versions to fetch
│   └── registry-config.yaml    # offline registry (docker registry:2) config
├── charts/                     # vendored Helm charts (offline)
└── README.md
```

---

## 🚀 Workflow

### On the CONNECTED prep host
```bash
# 1. Pull all required images and save them as tarballs
./scripts/01-collect-images.sh config/images.txt ./bundle/images

# 2. Download Kubernetes + tooling binaries
./scripts/02-collect-binaries.sh config/binaries.txt ./bundle/bin

# 3. Bundle everything into a single transfer artifact
./scripts/03-bundle.sh ./bundle airgap-k8s-bundle.tar.gz
```

Transfer `airgap-k8s-bundle.tar.gz` across the air gap (USB, approved transfer).

### On the AIR-GAPPED target
```bash
tar -xzf airgap-k8s-bundle.tar.gz

# 4. Stand up a local registry and load all images
./scripts/04-load-images.sh ./bundle/images

# 5. Install the control plane / join nodes using LOCAL mirrors only
sudo ./scripts/05-install-cluster.sh
```

No step reaches the public internet on the target side.

---

## 🛡️ Design principles

- **Deterministic versions** — images and binaries are pinned in `config/`, so
  the offline bundle is reproducible and auditable.
- **Single transfer artifact** — one checksummed tarball crosses the air gap.
- **Local mirrors only** — install scripts point kubelet/containerd at the
  in-cluster registry; no upstream pulls.
- **Verifiable** — SHA256 checksums generated at bundle time, verified on load.

---

## 👤 Author

**Brain Eldin** — Cloud & DevOps Engineer
[GitHub](https://github.com/eldinbrain97) · [LinkedIn](https://www.linkedin.com/in/braineldin)
