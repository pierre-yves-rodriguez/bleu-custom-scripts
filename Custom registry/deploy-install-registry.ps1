
$sshDir = "$env:USERPROFILE\.ssh"
$privateKeyFilename = "id_rsa"
$publickeyFilename  = "id_rsa.pub"
$privatekey_path = "$sshDir\$privateKeyFilename"
$publickey_path = "$sshDir\$publickeyFilename"
$registrycertificate_path = "$sshDir\tls.crt"

$AKS_NAME = "aks-demo"
$AKS_RG = "rg-aks-demo"

# ECHAPPEMENT DES COMMANDES TERRAFORM
$SKIP_TERRAFORM = $true

#Vérifier et générer les clés SSH si nécessaire
if (-not (Test-Path $privatekey_path)) {
   Write-Host "Génération de nouvelles clés SSH..." -ForegroundColor Yellow
   ssh-keygen -t rsa -b 2048 -f $privatekey_path -N "" -C "azureuser" | Out-Null
   Write-Host "Clés SSH générées avec succès dans $sshDir" -ForegroundColor Green
} else {
   Write-Host "Clés SSH déjà existantes, utilisation des clés existantes" -ForegroundColor Green
}

Set-Location ".\Terraform"

if (-not $SKIP_TERRAFORM) {

    #terraform init --upgrade

    #terraform destroy -auto-approve -var-file="pyr-azpublic.tfvars"

    # Utiliser le fichier pyrterraform.tfvars 
    # Passer explicitement le chemin de la clé publique pour être sûr
    #terraform apply -auto-approve -var "public_key_path=$publickey_path" -var-file="pyr-azpublic.tfvars"
    terraform apply -auto-approve -var "public_key_path=$publickey_path"
    if ($LASTEXITCODE -ne 0) { exit 1 } #si erreur, on quitte le script

    #En attente que la VM soit prête
    Write-Host "Attente 60 secondes"
    Start-Sleep -Seconds 60
}


$VM_IP_PUBLIC = terraform output -raw ubuntu_vm_public_ip
$VM_IP_PRIVE = terraform output -raw ubuntu_vm_private_ip

#Write-Host $VM_IP_PUBLIC
#Write-Host $VM_IP_PRIVE 

$VM_NAME = terraform output -raw ubuntu_vm_name
$USERNAME = terraform output -raw admin_username
$PRIVATEKEY_PATH = $privatekey_path

Set-Location ".."

#Attention si Azure Just in Time Access est activé, il faut l'activer pour l'utilisateur Azure qui va se connecter à la VM
#Bien vérifier que le port SSH est ouvert dans les règles de sécurité du groupe de sécurité réseau (NSG) associé à la VM

$buildScriptPath = ".\Install Registry\registry-install.ps1"
& $buildScriptPath -VM_IP_PUBLIC $VM_IP_PUBLIC -VM_IP_PRIVE $VM_IP_PRIVE -PRIVATEKEY_PATH $PRIVATEKEY_PATH -USERNAME $USERNAME -REGISTRY_CERTIFICATE_PATH $registrycertificate_path

Write-Host "Installation de la registry terminée"

Write-Host "Installation de la clé dans le cluster AKS"

$postInstall_pushKeyToAKS = ".\Install Registry\deploy-aks-certificate.ps1"
& $postInstall_pushKeyToAKS -aksclustername $AKS_NAME -resourcegroup $AKS_RG -privatekeyToconvert_path $registrycertificate_path

Write-Host "Installation terminée"