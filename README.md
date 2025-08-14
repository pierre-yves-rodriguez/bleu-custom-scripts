# Infrastructure Azure avec AKS et Registry Docker Privée

Ce projet contient deux modules Terraform pour déployer une infrastructure Azure complète :
- **AKS test** : Déploiement d'un cluster Azure Kubernetes Service (AKS)
- **Custom registry** : VM Ubuntu avec Docker Registry privée sécurisée (HTTPS)

## 📋 Vue d'ensemble du projet

### Architecture globale
```
┌─────────────────┐    ┌──────────────────────┐
│   AKS Cluster   │    │  Custom Registry VM  │
│                 │    │                      │
│ • Kubernetes    │◄───┤ • Docker Registry:3  │
│ • Worker Nodes  │    │ • HTTPS + Certificat │
│ • Load Balancer │    │ • Port 5000          │
└─────────────────┘    └──────────────────────┘
         │                        │
         └────── Azure VNet ──────┘
        (172.16.0.0/16 - France Central)
```

## 🏗️ Modules du projet

### 1. AKS test - Cluster Kubernetes

**📁 Répertoire :** `AKS test/`

**Description :** Déploie un cluster AKS complet avec infrastructure réseau sécurisée.

**Composants déployés :**
- 🎯 **Cluster AKS** avec System Assigned Identity
- 🌐 **Virtual Network** (172.16.0.0/16)
- 🔒 **Network Security Groups** avec règles SSH
- 🖥️ **Azure Bastion** (configuration préparée)
- 💻 **VM Ubuntu optionnelle** (si `create_vm = true`)

**Spécifications réseau :**
- VNet principal : `172.16.0.0/16`
- Subnet AKS : `172.16.1.0/24`
- Subnet Bastion : `172.16.2.0/24`
- Pods Kubernetes : `10.200.0.0/16`
- Services Kubernetes : `10.100.0.0/16`

### 2. Custom registry - Registry Docker Privée

**📁 Répertoire :** `Custom registry/`

**Description :** Déploie une VM Ubuntu avec Docker Registry privée sécurisée par certificat HTTPS.

**Composants déployés :**
- 🖥️ **VM Ubuntu 22.04 LTS** (Standard_D2s_v5)
- 🐳 **Docker.io** + **Registry:3**
- 🔐 **Certificat TLS** pour HTTPS
- 🌍 **IP publique** avec accès sécurisé
- 📦 **Images pré-packagées** (busybox, nginx)

**Caractéristiques :**
- Registry accessible sur le port `5000` (HTTPS)
- Authentification par certificat
- Images offline disponibles dans `bin/images/`
- Scripts d'installation automatisés

## 🚀 Guide de déploiement

### Prérequis

- ✅ **Azure CLI** configuré et connecté
- ✅ **Terraform** v1.12+ installé
- ✅ **PowerShell** 7+ (pour les scripts d'automatisation)
- ✅ **kubectl** pour la gestion AKS
- ✅ **Paire de clés SSH** générée

### Installation des clés SSH

```powershell
# Générer les clés SSH si elles n'existent pas
ssh-keygen -t rsa -b 2048 -f ~/.ssh/id_rsa -N "" -C "azureuser"
```

### Déploiement 1 : Cluster AKS

```powershell
# Navigation vers le module AKS
cd "AKS test"

# Configuration
Copy-Item terraform.tfvars.example terraform.tfvars
# Éditer terraform.tfvars avec vos valeurs

# Déploiement (environ 10 minutes)
terraform init
terraform plan
terraform apply
```

**Variables importantes à configurer :**
```hcl
resource_group_name = "rg-aks-demo"
location           = "France Central"
cluster_name       = "aks-demo"
node_count         = 3
vm_size           = "Standard_D2s_v3"
create_vm         = false  # ou true pour VM de test
```

### Déploiement 2 : Registry Docker

```powershell
# Navigation vers le module Registry
cd "../Custom registry"

# Déploiement automatisé avec script
.\deploy-install-registry.ps1
```

**Ou déploiement manuel :**
```powershell
cd "Terraform"

# Configuration
Copy-Item terraform.tfvars.example terraform.tfvars
# Éditer terraform.tfvars

# Déploiement
terraform init
terraform plan
terraform apply

# Installation Docker et Registry
# Utiliser les scripts dans Install Registry/
```

## 🔧 Configuration post-déploiement

### Configuration AKS

```powershell
# Connexion au cluster AKS
az aks get-credentials --resource-group rg-aks-demo --name aks-demo

# Vérification
kubectl get nodes
kubectl get pods --all-namespaces
```

### Configuration Registry Docker

```powershell
# Test de connexion à la VM Registry
ssh -i ~/.ssh/id_rsa azureuser@<IP_PUBLIQUE_VM>

# Vérification du registry (sur la VM)
docker ps
curl -k https://localhost:5000/v2/_catalog
```

### Intégration AKS ↔ Registry

```powershell
# Ajout du registry privé dans AKS
kubectl create secret docker-registry custom-registry \
  --docker-server=<IP_REGISTRY>:5000 \
  --docker-username=<user> \
  --docker-password=<password>

# Test de pull d'image
kubectl run test-pod --image=<IP_REGISTRY>:5000/nginx:latest \
  --image-pull-secrets=custom-registry
```

## 📁 Structure des fichiers

```
📦 bleu-pirodriguez/
├── 📂 AKS test/
│   ├── 📄 main.tf              # Configuration AKS principale
│   ├── 📄 variables.tf         # Variables d'entrée
│   ├── 📄 output.tf           # Sorties Terraform
│   ├── 📄 providers.tf        # Configuration providers
│   ├── 📄 terraform.tfvars.example
│   └── 📄 README.md           # Documentation AKS
│
├── 📂 Custom registry/
│   ├── 📄 deploy-install-registry.ps1  # Script de déploiement
│   ├── 📂 Terraform/
│   │   ├── 📄 main.tf         # Configuration VM principale
│   │   ├── 📄 variables.tf    # Variables d'entrée
│   │   ├── 📄 output.tf       # Sorties Terraform
│   │   └── 📄 providers.tf    # Configuration providers
│   ├── 📂 Install Registry/
│   │   ├── 📄 registry-install.ps1    # Installation Docker
│   │   └── 📄 deploy-aks-certificate.ps1
│   └── 📂 bin/
│       ├── 📂 images/         # Images Docker offline
│       ├── 📂 cnf/           # Configuration registry
│       └── 📂 yml/           # Fichiers Docker Compose
│
└── 📂 msi-test/              # Tests et utilitaires
```

## 🔍 Surveillance et maintenance

### Commandes utiles AKS

```powershell
# État du cluster
kubectl cluster-info
kubectl get nodes -o wide

# Logs des applications
kubectl logs -f deployment/<app-name>

# Scaling
kubectl scale deployment <app-name> --replicas=5
```

### Surveillance Registry

```powershell
# État du registry
ssh azureuser@<IP_REGISTRY> "docker logs registry"

# Espace disque
ssh azureuser@<IP_REGISTRY> "df -h"

# Images disponibles
curl -k https://<IP_REGISTRY>:5000/v2/_catalog
```

## 🗑️ Nettoyage

```powershell
# Suppression AKS
cd "AKS test"
terraform destroy

# Suppression Registry
cd "../Custom registry/Terraform"
terraform destroy
```

## ⚠️ Notes importantes

- 🔐 **Sécurité** : Les clés SSH et certificats sont critiques
- 💰 **Coûts** : Surveillez les coûts Azure (AKS + VMs)
- 🌍 **Région** : Configuré pour France Central par défaut
- 🔄 **État Terraform** : Sauvegarder les fichiers `.tfstate`
- 📞 **Support** : Logs disponibles dans `/var/log/` sur les VMs

## 🤝 Contribution

Ce projet est destiné aux environnements de développement et test. Pour la production, ajoutez :
- Surveillance avancée (Azure Monitor)
- Sauvegarde automatisée
- Haute disponibilité multi-zones
- Chiffrement avancé des données

---

**Auteur :** Pierre-Yves Rodriguez  
**Version :** 1.0  
**Dernière mise à jour :** Août 2025
