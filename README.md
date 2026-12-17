# CloudForge - Infrastructure AWS avec Terraform

Infrastructure as Code (IaC) avec **Terraform** pour déployer une architecture réseau VPC, les rôles IAM associés et un cluster **Amazon EKS** sur trois environnements isolés (`dev`, `staging`, `prod`).

La configuration des providers cible par défaut **LocalStack** (`http://localhost:4566`) pour permettre le provisionnement et la validation en local.

---

## Architecture du dépôt

```text
cloudforge-aws-infra/
├── bootstrap/                 # Réservé à l'initialisation (backend/état distant)
├── docs/                      # Preuves de déploiement
│   ├── kubectl-nodes.txt      # Sortie kubectl confirmant le nœud Ready (k3s/EKS)
│   └── terraform-state-dev.txt# Liste des ressources Terraform déployées en dev
├── envs/                      # Définitions par environnement
│   ├── dev/
│   │   ├── main.tf
│   │   └── providers.tf
│   ├── staging/
│   │   ├── main.tf
│   │   └── providers.tf
│   └── prod/
│       ├── main.tf
│       └── providers.tf
└── modules/                   # Modules Terraform réutilisables
    ├── network/
    │   └── main.tf            # VPC, sous-réseaux publics/privés, IGW, NAT, routes
    ├── iam/
    │   └── main.tf            # Rôles et politiques IAM pour le cluster et les nœuds EKS
    └── eks/
        └── main.tf            # Cluster EKS et groupe de nœuds managés
```

---

## Modules Terraform

### 1. `modules/network`
Déploie la couche réseau dans la région configurée :
- **VPC** avec support DNS et noms d'hôtes DNS activés.
- **Sous-réseaux publics** (`cidrsubnet(var.cidr, 8, index)`) avec attribution d'IP publique automatique.
- **Sous-réseaux privés** (`cidrsubnet(var.cidr, 8, index + 10)`).
- **Internet Gateway**, **Elastic IP** et **NAT Gateway** (placé dans le premier sous-réseau public).
- **Tables de routage** publique (`0.0.0.0/0` → IGW) et privée (`0.0.0.0/0` → NAT Gateway) associées aux sous-réseaux correspondants.
- **Outputs** : `vpc_id`, `private_subnet_ids`.

### 2. `modules/iam`
Crée les identités IAM nécessaires à EKS :
- **Rôle du cluster** (`<name>-eks-cluster`) assumable par `eks.amazonaws.com` avec la politique `AmazonEKSClusterPolicy`.
- **Rôle des nœuds** (`<name>-eks-node`) assumable par `ec2.amazonaws.com` avec les politiques :
  - `AmazonEKSWorkerNodePolicy`
  - `AmazonEKS_CNI_Policy`
  - `AmazonEC2ContainerRegistryReadOnly`
- **Outputs** : `cluster_role_arn`, `node_role_arn`.

### 3. `modules/eks`
Provisionne le plan de contrôle et les nœuds de calcul :
- **Cluster EKS** (`kubernetes_version` par défaut : `1.31`), déployé sur les sous-réseaux privés avec accès privé et public activés.
- **Groupe de nœuds** (`<name>-nodes`) sur instances `t3.medium` avec mise à l'échelle :
  - `desired_size = 2`
  - `min_size = 1`
  - `max_size = 3`
- **Outputs** : `cluster_name`, `cluster_endpoint`.

---

## Environnements

| Environnement | Nom du déploiement | CIDR VPC | Zones de disponibilité (`azs`) |
| --- | --- | --- | --- |
| `dev` | `cloudforge-dev` | `10.0.0.0/16` | `us-east-1a`, `us-east-1b` |
| `staging` | `cloudforge-staging` | `10.1.0.0/16` | `us-east-1a`, `us-east-1b` |
| `prod` | `cloudforge-prod` | `10.2.0.0/16` | `us-east-1a`, `us-east-1b` |

### Configuration du provider
Chaque environnement utilise le provider `hashicorp/aws` (`~> 6.0`) dans `us-east-1`, configuré pour pointer vers **LocalStack** (`http://localhost:4566`) pour les services `ec2`, `eks`, `iam`, `s3` et `sts` (`s3_use_path_style = true`, validation des identifiants et métadonnées désactivée).

> **Note :** Pour un déploiement sur un compte AWS réel, remplacez les identifiants factices (`access_key` / `secret_key`), retirez le bloc `endpoints` ainsi que les options `skip_*` dans `envs/<env>/providers.tf`.

---

## Prérequis et utilisation

### Prérequis
- [Terraform](https://developer.hashicorp.com/terraform) (compatible provider `hashicorp/aws ~> 6.0`)
- [LocalStack](https://localstack.cloud/) lancé et accessible sur `http://localhost:4566` (pour l'exécution locale)
- `kubectl` (optionnel, pour interagir avec le cluster EKS)

### Déployer un environnement

```bash
# Se placer dans l'environnement souhaité (dev, staging ou prod)
cd envs/dev

# Initialiser Terraform et télécharger les providers
terraform init

# Vérifier le plan d'exécution
terraform plan

# Appliquer l'infrastructure
terraform apply
```

### Supprimer l'infrastructure

```bash
cd envs/dev
terraform destroy
```

---

## Preuves de déploiement (`docs/`)

Le dossier [`docs/`](./docs/) contient les traces de validation de l'environnement `dev` :
- [`docs/terraform-state-dev.txt`](./docs/terraform-state-dev.txt) : liste des 22 ressources créées dans l'état Terraform (`network`, `iam` et `eks`).
- [`docs/kubectl-nodes.txt`](./docs/kubectl-nodes.txt) : statut du nœud Kubernetes (`Ready`, version `v1.31.5+k3s1`).
