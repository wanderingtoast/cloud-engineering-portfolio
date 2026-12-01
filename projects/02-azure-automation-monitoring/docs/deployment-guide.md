# Azure Infrastructure Deployment Guide

## 1. Purpose

This guide documents the prerequisites, configuration and deployment process for the Azure Infrastructure Automation & Monitoring project.

The infrastructure was successfully deployed and validated in Sweden Central before being decommissioned.

## 2. Prerequisites

The following tools and resources are required:

| Requirement | Configuration |
|---|---|
| Azure subscription | Active subscription with appropriate deployment permissions |
| Terraform | Version 1.17.0 or later, below 2.0.0 |
| Tested Terraform version | 1.17.1 |
| AzureRM provider | Version 4.x |
| Tested AzureRM provider version | 4.81.0 |
| Azure CLI | Installed and authenticated |
| Git | Installed |
| SSH key pair | Required for Linux VM configuration |
| PowerShell | Used for the documented deployment process |

The Terraform dependency lock file records the selected provider version to support consistent deployments.

## 3. Clone the Repository

```powershell
git clone https://github.com/wanderingtoast/cloud-engineering-portfolio.git

Set-Location cloud-infrastructure-portfolio

Set-Location projects/02-azure-automation-monitoring/terraform
```

## 4. Authenticate with Azure

Sign in to Azure using Azure CLI.

```powershell
az login
```

List the available subscriptions.

```powershell
az account list --output table
```

Select the appropriate subscription.

```powershell
az account set --subscription "YOUR-AZURE-SUBSCRIPTION-ID"
```

Confirm the active subscription.

```powershell
az account show --output table
```

Ensure that the selected subscription has sufficient permissions and regional resource availability.

## 5. Configure Terraform Variables

Copy the provided example variables file.

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Open `terraform.tfvars` and replace the subscription ID placeholder with the appropriate Azure subscription ID.

| Variable | Default value |
|---|---|
| subscription_id | Required — no default |
| location | swedencentral |
| project_name | portfolio-monitoring |
| environment | lab |
| monthly_budget_gbp | 10 |

The subscription ID is defined as a sensitive Terraform variable.

The monthly budget variable is a reference value and does not automatically create an Azure budget or enforce a spending limit.

The actual `terraform.tfvars` file is excluded from Git version control.

## 6. Configure the SSH Public Key

The virtual machine configuration expects an SSH public key at:

`~/.ssh/azure-portfolio.pub`

Check whether the public key already exists.

```powershell
Test-Path "$HOME/.ssh/azure-portfolio.pub"
```

If a suitable key pair does not already exist, generate one using OpenSSH.

```powershell
ssh-keygen -t rsa -b 4096 -f "$HOME/.ssh/azure-portfolio"
```

Do not overwrite an existing private key.

The Terraform configuration uses the public key to configure the `azureadmin` account.

Password authentication is disabled, and no public IP address is assigned directly to the virtual machine.

The private SSH key must remain outside the repository.

## 7. Validate Regional Availability

Before deployment, investigate virtual machine availability, regional quota and subscription restrictions.

Check the required virtual machine SKU.

```powershell
az vm list-skus --location swedencentral --size Standard_B2ls_v2 --all --output table
```

Check regional compute quotas.

```powershell
az vm list-usage --location swedencentral --output table
```

Sweden Central was the successfully validated region for this project.

Resource availability and quota checks do not guarantee that a subscription is permitted to deploy every resource type in a region.

See the troubleshooting documentation for details of the regional restrictions encountered during implementation.

## 8. Initialise Terraform

```powershell
terraform init
```

This downloads the required provider dependencies and prepares the Terraform working directory.

## 9. Validate the Configuration

```powershell
terraform fmt -check
terraform validate
```

These commands check Terraform formatting and configuration validity.

Successful configuration validation does not guarantee successful Azure resource deployment.

## 10. Review the Deployment Plan

```powershell
terraform plan -out=tfplan
```

Review the proposed infrastructure changes before proceeding.

The successfully validated initial deployment produced:

- 15 resources and associations to add.
- 0 resources to change.
- 0 resources to destroy.

Confirm the target subscription, deployment region, networking configuration and estimated costs before applying the plan.

Saved Terraform plan files may contain sensitive information and must not be committed to Git.

## 11. Deploy the Infrastructure

**Warning:** This step creates billable Azure resources.

Only proceed after reviewing the execution plan and confirming that the deployment is authorised.

```powershell
terraform apply tfplan
```

The deployment provisions the following infrastructure:

- Azure Resource Group.
- Virtual Network and private subnet.
- Network Security Group.
- NAT Gateway and associated public IP.
- Network Interface.
- Ubuntu Linux Virtual Machine.
- Log Analytics Workspace.
- Azure Monitor Agent.
- Data Collection Rule.
- Required resource associations.

## 12. Verify Terraform Outputs

```powershell
terraform output
```

The configuration provides the following outputs:

| Output | Purpose |
|---|---|
| resource_group_name | Identifies the deployed resource group |
| vm_name | Identifies the Linux virtual machine |
| vm_private_ip | Displays the virtual machine's private IP |
| log_analytics_workspace_id | Identifies the Log Analytics resource |

## 13. Validate the Deployment

Following deployment, verify:

- Successful resource provisioning.
- Virtual machine running status.
- Private network interface configuration.
- Outbound internet connectivity through the NAT Gateway.
- Azure Monitor Agent provisioning status.
- Data Collection Rule association.
- Heartbeat records in Log Analytics.
- CPU, memory and disk performance records.

Azure Run Command can be used for virtual machine validation without exposing SSH publicly.

Deployment screenshots are available in the [evidence directory](../evidence/).

The infrastructure design is available in the [architecture directory](../architecture/).

## 14. Destroy the Infrastructure

**Warning:** This step permanently removes the Terraform-managed infrastructure.

Review the destruction plan before proceeding.

```powershell
terraform plan -destroy
```

Once destruction is authorised:

```powershell
terraform destroy
```

Review the proposed changes and confirm the destruction when prompted.

Verify that Terraform no longer manages any deployed resources.

```powershell
terraform state list
```

An empty result indicates that no resources remain in the current Terraform state.

Check the Azure subscription for remaining resources.

```powershell
az resource list --output table

az group list --output table
```

Azure may create supporting resources automatically, including Network Watcher resources.

Review any remaining resources individually and obtain appropriate approval before removing them. Do not delete unrelated infrastructure.

## 15. Security and Cost Considerations

- Never commit Terraform state or backup state files.
- Never commit actual Terraform variable files containing deployment-specific information.
- Never commit private SSH keys or credentials.
- Retain the Terraform dependency lock file.
- Configure Azure budget alerts separately.
- Review estimated costs before deployment.
- Monitor resource usage during testing.
- Destroy temporary infrastructure when validation is complete.
- Allow for delays in Azure billing information.

## 16. Deployment Status

The original project deployment was successfully completed in Sweden Central on 1 December 2026.

All 15 Terraform-managed resources and associations were subsequently destroyed.

An additional Azure-created Network Watcher resource group was removed separately.

Following successful deployment and validation, the infrastructure was intentionally decommissioned to prevent unnecessary ongoing cloud costs.