# CloudForge : infrastructure AWS avec Terraform

Infrastructure as Code modulaire pour AWS : réseau, IAM et cluster EKS, déclinée en trois environnements (dev, staging, prod). Le projet est développé et testé sur **Floci**, un émulateur AWS local, sans compte AWS.

## Architecture

```mermaid
flowchart TB
    subgraph VPC["VPC (10.x.0.0/16)"]
        IGW[Internet Gateway]
        subgraph Public["Subnets publics (2 AZ)"]
            NAT[NAT Gateway]
        end
        subgraph Private["Subnets privés (2 AZ)"]
            EKS[Cluster EKS + node group]
        end
    end
    Internet((Internet)) --> IGW --> Public
    Private -->|sortie| NAT
    IAM[Rôles IAM cluster et nodes] --> EKS
```

## Structure

| Dossier | Rôle |
|---|---|
| `modules/network` | VPC, 2 subnets publics, 2 privés, IGW, NAT, routage |
| `modules/iam` | Rôles et policies pour le cluster et les nœuds EKS |
| `modules/eks` | Cluster EKS 1.31 et node group |
| `envs/dev`, `envs/staging`, `envs/prod` | Mêmes modules, noms et CIDR distincts (10.0, 10.1, 10.2) |
| `bootstrap` | Bucket S3 chiffré et versionné pour le state distant |
| `.github/workflows` | CI : `terraform fmt` et `validate` sur chaque PR |

## Lancer le projet en local

Prérequis : Docker Desktop et Terraform.

```bash
docker run -d --name floci -p 127.0.0.1:4566:4566 \
  -v /var/run/docker.sock:/var/run/docker.sock -u root floci/floci:latest

cd envs/dev
terraform init
terraform apply
```

## Résultats

- 22 ressources déployées dans l'environnement dev (réseau, IAM, EKS)
- Cluster Kubernetes 1.31 opérationnel, nœud `Ready` (voir `docs/kubectl-nodes.txt`)
- Plans staging et prod validés, 22 ressources chacun
- Temps de déploiement : à Days              : 0
Hours             : 0
Minutes           : 0
Seconds           : 23
Milliseconds      : 213
Ticks             : 232139563
TotalDays         : 0,000268680049768518
TotalHours        : 0,00644832119444444
TotalMinutes      : 0,386899271666667
TotalSeconds      : 23,2139563
TotalMilliseconds : 23213,9563 

## Limites

- Testé sur un émulateur, **pas sur un vrai compte AWS** : le comportement réel du réseau et des permissions IAM n'est pas validé.
- Floci lance un seul nœud k3s, même si le node group en demande deux.
- Staging et prod ne sont validés que par `terraform plan`.
- Un seul NAT Gateway : acceptable en dev, un point de défaillance unique en production (prévoir un NAT par zone).

## Suite

Pipeline CI/CD sécurisé (SBOM, signature des images, Kyverno), puis GitOps avec Argo CD.