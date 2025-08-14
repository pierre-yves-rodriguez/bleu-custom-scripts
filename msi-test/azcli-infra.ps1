
# chargement des variables de contextes $SUB $RG $LOCATION $ADMIN_USR $ADMIN_PWD
# Créer le fichier si absent
. .\context.ps1

# az group delete --name rg-msitest --yes --no-wait

Write-Host "1 - Création du Resource Group"
az group create `
  --name $RG `
  --location $LOCATION

Write-Host "2  - Création du Virtual Network et du NSG"
az network vnet create `
  --resource-group $RG `
  --name vnet-msitest `
  --address-prefix 10.0.0.0/16 `
  --subnet-name default `
  --subnet-prefix 10.0.0.0/24 `
  --location $LOCATION

Write-Host "3.1 - Création du NSG"
az network nsg create `
  --resource-group $RG `
  --name nsg-msitest `
  --location $LOCATION

Write-Host "3.2 - Création de la règle NSG pour SSH"
az network nsg rule create `
  --resource-group $RG `
  --nsg-name nsg-msitest `
  --name Allow-SSH `
  --protocol Tcp `
  --priority 1000 `
  --destination-port-range 22 `
  --access Allow

Write-Host "3.3 - Création de la règle NSG pour ICMP"
az vm create `
  --subscription $SUB `
  --resource-group $RG `
  --name vm-msitest `
  --image Canonical:0001-com-ubuntu-server-jammy:22_04-lts:22.04.202505210 `
  --size Standard_D2s_v5 `
  --vnet-name vnet-msitest `
  --subnet default `
  --nsg nsg-msitest `
  --admin-username azureuser `
  --admin-username $ADMIN_USR `
  --admin-password $ADMIN_PWD `
  --location $LOCATION

Write-Host "4 - Création du Storage Account"
az storage account create `
  --subscription $SUB `
  --name stomsitest `
  --resource-group $RG `
  --location $LOCATION `
  --sku Standard_LRS `
  --kind StorageV2 `
  --allow-blob-public-access false

Write-Host "5 - Récupération de la clé du Storage Account"
$STORAGE_KEY = az storage account keys list `
  --subscription $SUB `
  --resource-group $RG `
  --account-name stomsitest `
  --query "[0].value" -o tsv

Write-Host "6 - Création du conteneur de blobs"
az storage container create `
  --subscription $SUB `
  --name blobcontainer `
  --account-name stomsitest `
  --account-key $STORAGE_KEY `
  --public-access off

Write-Host "6.1 - Téléchargement d'un fichier de test dans le conteneur de blobs"
"helloworld" | Out-File -Encoding utf8 helloworld.txt

az storage blob upload `
  --subscription $SUB `
  --account-name stomsitest `
  --account-key $STORAGE_KEY `
  --container-name blobcontainer `
  --name helloworld.txt `
  --file helloworld.txt

Write-Host "7 - Attribution de l'identité gérée à la VM"
az vm identity assign `
  --subscription $SUB `
  --resource-group $RG `
  --name vm-msitest

Write-Host "8 - Récupération de l'ID principal de l'identité gérée"
$principalId = az vm show `
  --subscription $SUB `
  --resource-group $RG `
  --name vm-msitest `
  --query identity.principalId `
  --output tsv

Write-Host "9 - Attribution du rôle 'Blob Reader' à l'identité gérée pour le Storage Account"
$STORAGE_ID = az storage account show `
  --subscription $SUB `
  --name stomsitest `
  --resource-group $RG `
  --query id `
  --output tsv
Write-Host $STORAGE_ID

Write-Host "10  - Attribution du rôle 'Blob Reader' à l'identité gérée pour le Storage Account"
az role assignment create `
  --subscription $SUB `
  --assignee $principalId `
  --role "Storage Blob Data Reader" `
  --scope $STORAGE_ID

Write-Host "11 - IP publique de la VM :"
az vm show --subscription $SUB --resource-group $RG --name vm-msitest --show-details --query publicIps --output table

Write-Host "done"