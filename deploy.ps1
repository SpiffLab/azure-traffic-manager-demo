<#
.SYNOPSIS
    One-click deployment of the Traffic Manager + Web Apps failover demo.

.DESCRIPTION
    Creates the resource group (if needed) and deploys all resources defined
    in main.bicep.  Outputs the Traffic Manager URL and individual app URLs.

.PARAMETER ResourceGroupName
    Name of the target resource group. Default: demo-tm-web-app-01

.PARAMETER PrimaryLocation
    Azure region for the primary web app. Default: westus2

.PARAMETER SecondaryLocation
    Azure region for the secondary web app. Default: centralus

.EXAMPLE
    .\deploy.ps1
    .\deploy.ps1 -ResourceGroupName my-rg -PrimaryLocation eastus2 -SecondaryLocation westus
#>

[CmdletBinding()]
param (
    [string]$ResourceGroupName  = 'demo-tm-web-app-01',
    [string]$PrimaryLocation    = 'westus2',
    [string]$SecondaryLocation  = 'centralus'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# ── Pre-flight checks ──────────────────────────────────────────────────────
Write-Host "`n🔍  Checking prerequisites..." -ForegroundColor Cyan

if (-not (Get-Module -ListAvailable -Name Az.Accounts)) {
    Write-Error "The Az PowerShell module is not installed. Run:  Install-Module -Name Az -Scope CurrentUser -Repository PSGallery -Force"
}

$context = Get-AzContext -ErrorAction SilentlyContinue
if (-not $context) {
    Write-Host "⚡  No active Azure session — launching login..." -ForegroundColor Yellow
    Connect-AzAccount
}

Write-Host "✅  Authenticated as: $((Get-AzContext).Account.Id)" -ForegroundColor Green
Write-Host "    Subscription:     $((Get-AzContext).Subscription.Name)`n" -ForegroundColor Green

# ── Resource Group ──────────────────────────────────────────────────────────
Write-Host "📦  Ensuring resource group '$ResourceGroupName' exists..." -ForegroundColor Cyan

$rg = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue
if (-not $rg) {
    New-AzResourceGroup -Name $ResourceGroupName -Location $PrimaryLocation | Out-Null
    Write-Host "    Created resource group in $PrimaryLocation" -ForegroundColor Green
} else {
    Write-Host "    Resource group already exists in $($rg.Location)" -ForegroundColor Green
}

# ── Deployment ──────────────────────────────────────────────────────────────
Write-Host "`n🚀  Starting Bicep deployment (this may take a few minutes)...`n" -ForegroundColor Cyan

$templateFile = Join-Path $PSScriptRoot 'main.bicep'

$deployment = New-AzResourceGroupDeployment `
    -Name "tm-failover-demo-$(Get-Date -Format 'yyyyMMdd-HHmmss')" `
    -ResourceGroupName $ResourceGroupName `
    -TemplateFile $templateFile `
    -primaryLocation $PrimaryLocation `
    -secondaryLocation $SecondaryLocation `
    -Verbose

# ── Results ─────────────────────────────────────────────────────────────────
Write-Host "`n✅  Deployment succeeded!`n" -ForegroundColor Green
Write-Host "────────────────────────────────────────────────────────────────" -ForegroundColor DarkGray
Write-Host "  Traffic Manager URL :  $($deployment.Outputs.trafficManagerUrl.Value)" -ForegroundColor White
Write-Host "  Primary App URL    :  $($deployment.Outputs.primaryAppUrl.Value)" -ForegroundColor White
Write-Host "  Secondary App URL  :  $($deployment.Outputs.secondaryAppUrl.Value)" -ForegroundColor White
Write-Host "────────────────────────────────────────────────────────────────`n" -ForegroundColor DarkGray

Write-Host "To test failover, stop the primary app:" -ForegroundColor Yellow
Write-Host "  Stop-AzWebApp -ResourceGroupName $ResourceGroupName -Name `$primaryAppName`n" -ForegroundColor Yellow

Write-Host "To tear down all resources:" -ForegroundColor Yellow
Write-Host "  Remove-AzResourceGroup -Name $ResourceGroupName -Force`n" -ForegroundColor Yellow
