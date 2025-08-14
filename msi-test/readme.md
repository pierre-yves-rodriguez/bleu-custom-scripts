# Démonstration Managed Identity Azure (Cloud Bleu) – VM & Storage Account

Ce projet propose un script PowerShell utilisant Azure CLI pour tester la fonctionnalité de Managed Identity sur Cloud Bleu, à destination d’un client.  
L’objectif est de déployer une infrastructure minimale :  
- Un Resource Group
- Un Virtual Network et un NSG (port 22 ouvert)
- Une VM Linux avec une identité managée système (System Assigned Managed Identity)
- Un Storage Account de type blob
- Un conteneur blob et un fichier de test uploadé
- Attribution du rôle "Reader" à la VM sur le Storage Account

## Fonctionnement

1. **Création du Resource Group, VNet, NSG et VM**  
   La VM est créée avec une identité managée système et un NSG autorisant SSH.

2. **Création du Storage Account et du conteneur blob**  
   Un Storage Account privé est créé, ainsi qu’un conteneur blob.

3. **Attribution du rôle "Reader"**  
   L’identité managée de la VM reçoit le rôle "Reader" sur le Storage Account.

4. **Test d’accès**  
   Un fichier `helloworld.txt` est uploadé dans le conteneur blob.  
   Depuis la VM, vous pouvez tester l’accès au blob via l’identité managée (ex : avec Azure CLI ou SDK).

## Exécution

- Lancez le script PowerShell `azcli-infra.ps1` dans Azure Cloud Shell (Cloud Bleu).
- Le script effectue toutes les étapes automatiquement.
- Pour tester l’accès depuis la VM, connectez-vous en SSH et utilisez la commande suivante :

```bash
az login --identity
az storage blob list --account-name <nom_storage_account> --container-name blobcontainer --auth-mode login 
```

## Requête

Depuis la VM exécuter la commande pour récupérer le token d'accès oAuth2

```bash
curl 'http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fstorage.azure.com%2F' -H Metadata:true
```

Utilisez le token d'accès pour vérifier votre accès au fichier au fichier helloworld.txt et affichez son contenu

```bash
curl https://<STORAGE ACCOUNT>.blob.core.windows.net/blobcontainer/helloworld.txt -H "x-ms-version: 2017-11-09" -H "Authorization: Bearer <ACCESS TOKEN>"
```

```bash
curl https://<STORAGE ACCOUNT>.blob.core.sovcloud-api.fr/blobcontainer/helloworld.txt -H "x-ms-version: 2017-11-09" -H "Authorization: Bearer <ACCESS TOKEN>"
```

https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/tutorial-linux-managed-identities-vm-access?pivots=identity-linux-mi-vm-access-storage