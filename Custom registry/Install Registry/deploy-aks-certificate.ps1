param(
    [string]$aksclustername,
    [string]$resourcegroup,
    [string]$privatekeyToconvert_path
)

# Convertir le certificat en Base64

$certContent = Get-Content -Path "$privatekeyToconvert_path" -Raw
$certBase64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($certContent))

# Update du cluster AKS avec le certificat CA personnalisé
az aks update --resource-group $resourcegroup --name $aksclustername --custom-ca-trust-certificates $privatekeyToconvert_path
