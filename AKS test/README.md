# AKS Cluster avec Azure Bastion via Terraform

## Description
Déploie un cluster AKS avec accès SSH via Azure Bastion :
- Cluster **AKS** avec System Assigned Identity
- **Azure Bastion** pour SSH sécurisé aux nœuds
- **VNet** avec subnets AKS et Bastion
- Configuration SSH avec clés publiques

## Architecture
```
Internet → Azure Bastion (172.16.2.0/24) → AKS Nodes (172.16.1.0/24)
                                         ↓
                              Kubernetes Workloads (10.200.0.0/16)
                              Services (10.100.0.0/16)
```

**Plages réseau :**
- VNet : 172.16.0.0/16
- AKS Nodes : 172.16.1.0/24  
- Bastion : 172.16.2.0/24
- Kubernetes Pods : 10.200.0.0/16
- Kubernetes Services : 10.100.0.0/16

**Cas d'usage :**
- Debug des nœuds AKS en SSH
- Accès kubectl depuis d'autres VMs via Bastion

## Prérequis
- Azure CLI + Terraform + kubectl
- Azure CLI extension 
- Paire de clés SSH : `ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa`
- Permissions Azure pour AKS et Bastion

## Déploiement

### 1. Configuration
```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
# Éditer avec vos valeurs
```

### 2. Déployer l'infrastructure
```powershell
#Prend 10 min
terraform init
terraform apply
```

### 3. Déployer Bastion Standard (manuel)
```powershell
# Récupérer les IDs des ressources
$publicIpId = terraform output -raw bastion_public_ip_id

# Déployer Bastion Standard avec tunneling 
# Prend au moins 5 minutes
az network bastion create --name "aks-demo-bastion" --resource-group "rg-aks-demo" --vnet-name "aks-demo-vnet" --public-ip-address $publicIpId --sku Standard --enable-ip-connect true --enable-tunneling true
```

### 4. Configurer kubectl
```powershell
#Mode user
.\Configure-kubectl.ps1 -ResourceGroup "rg-aks-demo" -ClusterName "aks-demo"
kubectl get nodes
```

```powershell
#En mode admin
.\Configure-kubectl.ps1 -ResourceGroup "rg-aks-demo" -ClusterName "aks-demo" -Admin
kubectl get nodes
```

## Accès SSH aux nœuds AKS

### 1. Obtenir les IPs des nœuds
```powershell
kubectl get nodes -o wide
```

### 2. Se connecter via Bastion Standard

#### Option A: SSH avec clés (nœuds AKS)
```powershell
# SSH direct via Bastion
az network bastion ssh --name "aks-demo-bastion" --resource-group "rg-aks-demo" --target-ip-address "172.16.1.4" --auth-type ssh-key --username "azureuser" --ssh-key "~/.ssh/id_rsa"

# SSH avec tunneling (recommandé)
az network bastion tunnel --name "aks-demo-bastion" --resource-group "rg-aks-demo" --target-ip-address "172.16.1.4" --resource-port 22 --port 2222
# Dans un autre terminal: ssh azureuser@localhost -p 2222 -i ~/.ssh/id_rsa
```

#### Option B: SSH avec login/password (VM Ubuntu)
```powershell
ssh azureuser@<public-ip>
# Saisir le mot de passe quand demandé (Password123!)
```

**Note :** Pour les VMs Ubuntu avec authentification par password, assurez-vous que :
- L'authentification par password SSH est activée : `PasswordAuthentication yes` dans `/etc/ssh/sshd_config`
- Le service SSH est redémarré après modification : `sudo systemctl restart ssh`

## Accès depuis une autre machine/VM

### Scripts d'export/import automatique

**Utilisation simple :**

1. **Sur machine originale :**
```powershell
powershell.exe -ExecutionPolicy Bypass -File .\Export-AKSConfig.ps1
```

2. **Transférer** le dossier `aks-config-export` vers la nouvelle machine

3. **Sur nouvelle machine :**
```powershell
powershell.exe -ExecutionPolicy Bypass -File .\Import-AKSConfig.ps1
```

**C'est tout !** Les scripts gèrent automatiquement :
- ✅ Export/import des clés SSH
- ✅ Export/import du kubeconfig
- ✅ Reconnexion Azure
- ✅ Test de connectivité kubectl et Bastion

## Cleaning
Tuer le RG :
```powershell
az group list -o
az group delete --name rg-aks-demo --yes --no-wait
```
