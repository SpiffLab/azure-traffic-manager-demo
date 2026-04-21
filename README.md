# Azure Traffic Manager + Web Apps Failover Demo

Infrastructure-as-Code demo that deploys an Azure Traffic Manager profile with
**priority-based routing** and two Azure Web Apps for automatic failover.

| Resource | Region | Priority |
|---|---|---|
| Primary Web App | West US 2 | 1 (highest) |
| Secondary Web App | Central US | 2 |

## Architecture

```
                    ┌──────────────────────┐
                    │   Traffic Manager    │
       User ──────▶│  (Priority Routing)  │
                    └──────────┬───────────┘
                               │
                 ┌─────────────┴─────────────┐
                 │                           │
        ┌────────▼────────┐         ┌────────▼────────┐
        │  Web App        │         │  Web App        │
        │  (West US 2)    │         │  (Central US)   │
        │  Priority: 1    │         │  Priority: 2    │
        └─────────────────┘         └─────────────────┘
```

All traffic goes to the **primary** (West US 2) endpoint. If it becomes
unhealthy, Traffic Manager automatically routes to the **secondary**
(Central US) endpoint.

## Prerequisites

- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) or
  [Az PowerShell module](https://learn.microsoft.com/powershell/azure/install-azure-powershell)
- An active Azure subscription
- [Bicep CLI](https://learn.microsoft.com/azure/azure-resource-manager/bicep/install)
  (bundled with recent Azure CLI versions)

## Quick Start

### One-click PowerShell deployment

```powershell
.\deploy.ps1
```

The script will:
1. Authenticate to Azure (if not already signed in)
2. Create the `demo-tm-web-app-01` resource group
3. Deploy all resources via Bicep
4. Print the Traffic Manager URL and individual app URLs

### Custom parameters

```powershell
.\deploy.ps1 -ResourceGroupName my-rg -PrimaryLocation eastus2 -SecondaryLocation westus
```

### Azure CLI alternative

```bash
az group create --name demo-tm-web-app-01 --location westus2

az deployment group create \
  --resource-group demo-tm-web-app-01 \
  --template-file main.bicep
```

## Testing Failover

1. Open the **Traffic Manager URL** in a browser — traffic goes to West US 2.
2. Stop the primary app:
   ```powershell
   Stop-AzWebApp -ResourceGroupName demo-tm-web-app-01 -Name <primary-app-name>
   ```
3. Wait ~30 seconds for the health probe to detect the failure.
4. Refresh the Traffic Manager URL — traffic now goes to Central US.
5. Restart the primary app to restore normal routing:
   ```powershell
   Start-AzWebApp -ResourceGroupName demo-tm-web-app-01 -Name <primary-app-name>
   ```

## Project Structure

```
├── main.bicep                  # Orchestrator template
├── modules/
│   ├── appServicePlan.bicep    # App Service Plan module
│   ├── webApp.bicep            # Web App module
│   └── trafficManager.bicep    # Traffic Manager module
├── deploy.ps1                  # One-click PowerShell deployment
└── README.md
```

## Clean Up

```powershell
Remove-AzResourceGroup -Name demo-tm-web-app-01 -Force
```

## License

MIT
