
param(
    [string]$VM_IP_PUBLIC,
    [string]$VM_IP_PRIVE,
    [string]$PRIVATEKEY_PATH,
    [string]$USERNAME,
    [string]$REGISTRY_CERTIFICATE_PATH
)

function cmd-wrapper {
    param ([string]$cmd)

    $COMMAND = $cmd
    $output = Invoke-Expression $cmd
    
    Write-Host "commande: $COMMAND" -ForegroundColor Yellow
    Write-Host "code de sortie: $LASTEXITCODE" -ForegroundColor Yellow
    
    #if ($LASTEXITCODE -ne 0) { exit 1 }

    Start-Sleep -Seconds 5
}

function ssh-wrapper {
    param ([string]$user, [string]$VM_IP_PUBLIC, [string]$PRIVATEKEY_PATH, [string]$sshcmd)

    $CMD = "ssh "+$user+"@"+$VM_IP_PUBLIC + " -i " + $PRIVATEKEY_PATH + " '" + $sshcmd + "'"
    cmd-wrapper $CMD
}
function scp-wrapper {
    param ([string]$user, [string]$VM_IP_PUBLIC, [string]$PRIVATEKEY_PATH, [string]$source, [string]$destination)

    $CMD = "scp" + " -i " + "'" + $PRIVATEKEY_PATH + "'" + " -r " + "'" + $source + "'" + " " + $user + "@" + $VM_IP_PUBLIC + ":" + $destination
    cmd-wrapper $CMD
}

# Validation des paramètres d'entrée
Write-Host "Validation des paramètres d'entrée..." 

if ([string]::IsNullOrWhiteSpace($VM_IP_PUBLIC)) { 
    Write-Host "ERREUR: Le paramètre VM_IP_PUBLIC est vide ou non défini"
    exit 1
}
if ([string]::IsNullOrWhiteSpace($VM_IP_PRIVE)) { 
    Write-Host "ERREUR: Le paramètre VM_IP_PRIVE est vide ou non défini"
    exit 1
}
if ([string]::IsNullOrWhiteSpace($PRIVATEKEY_PATH)) { 
    Write-Host "ERREUR: Le paramètre PRIVATEKEY_PATH est vide ou non défini"
    exit 1
}
if ([string]::IsNullOrWhiteSpace($USERNAME)) { 
    Write-Host "ERREUR: Le paramètre USERNAME est vide ou non défini"
    exit 1
}
if ([string]::IsNullOrWhiteSpace($REGISTRY_CERTIFICATE_PATH)) { 
    Write-Host "ERREUR: Le paramètre REGISTRY_CERTIFICATE_PATH est vide ou non défini"
    exit 1
}

# Premier Test de connection SSH
Write-Host "0 Premier test de connection SSH"
ssh-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH "sudo ls"
if ($LASTEXITCODE -ne 0) { exit 1 }

Write-Host "1 Création des répertoires home"
ssh-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH "sudo mkdir ~/ubuntu-package && sudo mkdir ~/images && sudo mkdir ~/yml"
ssh-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH "sudo chmod 777 ~/ubuntu-package && sudo chmod 777 ~/images && sudo chmod 777 ~/yml"

Write-Host "2 Création des répertoires var"
ssh-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH "sudo mkdir /var/docker-volume && sudo mkdir /var/docker-volume/registry-3 && sudo mkdir /var/docker-volume/registry-tls"
ssh-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH "sudo chmod -R 777 /var/docker-volume"

# Installation des packages
Write-Host "3 Copie des packages linux"
scp-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH ".\bin\ubuntu packages\*.deb" "~/ubuntu-package"

Write-Host "4 Installation des packages"
ssh-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH "sudo dpkg -i ~/ubuntu-package/*.deb"

# Copie des images et yml
Write-Host "5 Copie des images"
scp-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH ".\bin\images\*.tar" "~/images"

Write-Host "6 Copie des YML"
scp-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH ".\bin\yml\*.yml" "~/yml"

# Chargement de l'ensemble des images docker dans la registry locale docker
$tarFiles = Get-ChildItem -Path ".\bin\images\*.tar" -File

foreach ($tarFile in $tarFiles) {
    Write-Host "Traitement de: $($tarFile.Name)"

    ssh-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH "sudo docker load -i ~/images/$($tarFile.Name)"
    
    Write-Host "$($tarFile.Name) traité" -ForegroundColor Green
}

Write-Host "7 Generation du fichier de configuration TLS"
Write-Host $VM_IP_PRIVE

$CNF_PATH               = ".\bin\cnf"
$registryConfigSource   = ".\bin\cnf\registry.cnf"
$registryConfigTemp     = ".\bin\cnf\registry_temp.cnf"

$configLines = Get-Content $registryConfigSource

$modifiedLines = @()
foreach ($line in $configLines) {
    $modifiedLine = $line -replace '<VM IP>', $VM_IP_PRIVE
    $modifiedLines += $modifiedLine
}
$linuxContent = $modifiedLines -join "`n"
$linuxContent | Out-File -FilePath $registryConfigTemp -Encoding utf8 #-NoNewline

scp-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH $registryConfigTemp "/var/docker-volume/registry-tls/registry.cnf"

Write-Host "8 Création de la clé privé"

ssh-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH "sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /var/docker-volume/registry-tls/tls.key -out /var/docker-volume/registry-tls/tls.crt -config /var/docker-volume/registry-tls/registry.cnf"

Write-Host "9 Récupération du certificat"

ssh-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH "sudo chmod 777 /var/docker-volume/registry-tls/*"

$scpcmd ="scp -i " + $PRIVATEKEY_PATH + " -r " +  $USERNAME+"@" + $VM_IP_PUBLIC + ":\var\docker-volume\registry-tls\tls.crt" + " '" + "$REGISTRY_CERTIFICATE_PATH" + "'"
cmd-wrapper $scpcmd

Write-Host "10 Nettoyage du fichier de configuration temporaire"

if (Test-Path $registryConfigTemp) {
    Remove-Item $registryConfigTemp -Force 
}

Write-Host "11 Déploiement de la registry"

ssh-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH "sudo docker compose -f ~/yml/docker-compose-registry3.yml up -d"

ssh-wrapper $USERNAME $VM_IP_PUBLIC $PRIVATEKEY_PATH "sudo docker tag busybox:latest localhost:5000/busybox:latest && sudo docker push localhost:5000/busybox:latest"




