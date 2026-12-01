# Azure Infrastructure Automation & Monitoring

## Project Overview

This project demonstrates the automated provisioning, security, networking and monitoring of Microsoft Azure infrastructure using Terraform.

The solution deploys a private Ubuntu Linux virtual machine within an Azure Virtual Network, using a Network Security Group for network traffic filtering and a NAT Gateway for outbound internet connectivity without assigning a public IP address directly to the virtual machine.

Azure Monitor Agent, Data Collection Rules and a Log Analytics Workspace provide centralised infrastructure monitoring and performance data collection.

The infrastructure was successfully deployed, tested and validated in the Sweden Central Azure region. Following verification, all deployed infrastructure was destroyed to prevent unnecessary ongoing cloud costs.

## Project Objectives

- Automate Azure infrastructure provisioning using Terraform.
- Implement private virtual machine networking.
- Configure outbound internet connectivity through a NAT Gateway.
- Implement subnet-level network security.
- Configure system-assigned managed identity authentication.
- Implement centralised infrastructure monitoring.
- Validate heartbeat and CPU, memory and disk performance data.
- Troubleshoot Azure regional deployment restrictions.
- Practise cloud cost management and infrastructure lifecycle management.

## Architecture

![Azure Infrastructure Architecture](architecture/azure-architecture.png)

[View editable architecture diagram](architecture/azure-architecture.drawio)

## Technologies Used

- Microsoft Azure
- Terraform
- Azure CLI
- Ubuntu 24.04 LTS
- Azure Monitor Agent
- Azure Log Analytics
- Kusto Query Language (KQL)
- PowerShell
- Git and GitHub
- Draw.io

## Infrastructure Components

| Component | Configuration |
|---|---|
| Azure Region | Sweden Central |
| Resource Group | rg-portfolio-monitoring-lab |
| Virtual Network | 10.20.0.0/16 |
| Private Subnet | 10.20.1.0/24 |
| Virtual Machine | Standard_B2ls_v2 |
| Operating System | Ubuntu 24.04 LTS |
| CPU | 2 vCPUs |
| Memory | 4 GiB |
| OS Disk | 32 GB Standard SSD |
| Network Interface | Dynamic private IP |
| Network Security Group | Subnet-level association |
| NAT Gateway | Standard SKU |
| Public IP | Static IPv4 assigned to NAT Gateway |
| Managed Identity | System-assigned |
| Log Analytics Workspace | PerGB2018 |
| Log Retention | 30 days |
| Daily Ingestion Quota | 0.5 GB |
| Performance Sampling | 60 seconds |

## Security and Networking

The infrastructure was designed to provide outbound connectivity while avoiding direct public exposure of the virtual machine.

Key security and networking configurations include:

- No public IP address assigned directly to the virtual machine.
- Password-based SSH authentication disabled.
- SSH public key authentication configured.
- Network Security Group associated with the private subnet using Azure's default security rules.
- Default subnet outbound access disabled.
- Explicit outbound connectivity provided through a NAT Gateway.
- System-assigned managed identity used by Azure Monitor Agent.
- Azure Run Command used for remote validation without exposing SSH publicly.

Outbound internet connectivity was successfully verified from the virtual machine. The observed external IP address matched the NAT Gateway's assigned public IP.

## Terraform Implementation

The infrastructure was organised into separate Terraform configuration files to improve readability and maintainability.

| File | Responsibility |
|---|---|
| main.tf | Core infrastructure configuration |
| network.tf | Virtual network, subnet, NSG and NAT Gateway |
| compute.tf | Network interface and Linux virtual machine |
| monitoring.tf | Monitoring agent, workspace and data collection |
| variables.tf | Configurable infrastructure parameters |
| outputs.tf | Infrastructure output values |
| providers.tf | Azure provider configuration |
| versions.tf | Terraform and provider version requirements |
| .terraform.lock.hcl | Provider dependency locking |

The successful deployment provisioned 15 Terraform-managed resources and associations.

## Deployment Challenges and Troubleshooting

Several Azure deployment restrictions were encountered during implementation.

### Challenge 1 — Virtual Machine Availability

The initial virtual machine configuration encountered regional availability restrictions in UK South.

Alternative virtual machine sizes and Azure regions were investigated using Azure CLI availability and quota checks.

### Challenge 2 — Regional Deployment Restrictions

Although preliminary checks indicated availability in West Europe, the deployment encountered an HTTP 403 `RequestDisallowedByAzure` error.

The region was not accepting the attempted resource deployments for the subscription.

The partially created infrastructure was removed before investigating an alternative region.

### Challenge 3 — Subscription Limitations

The Azure Free Trial subscription limited access to certain quota support options.

Rather than upgrading the subscription or introducing unnecessary costs, an alternative deployment region was investigated.

### Resolution

Sweden Central was selected following:

- Virtual machine SKU availability checks.
- Regional quota checks.
- Azure resource provider checks.
- ARM template validation for the affected resource types.
- Terraform configuration updates.
- Review of the Terraform execution plan.

The revised Terraform deployment completed successfully, creating all 15 planned resources and associations.

This experience demonstrated the importance of distinguishing advertised resource availability from actual subscription-level deployment permissions.

## Monitoring Implementation

Azure Monitor Agent was installed as a Linux virtual machine extension.

A Data Collection Rule was associated with the virtual machine to collect performance data at 60-second intervals.

The configured performance counters included:

- CPU utilisation.
- Memory utilisation.
- Logical disk free space.

The monitoring agent used the virtual machine's system-assigned managed identity.

Heartbeat records and performance data were successfully delivered to the Log Analytics Workspace.

## Monitoring Validation

Kusto Query Language (KQL) was used to verify that monitoring data was being received.

### Heartbeat Verification
Heartbeat
| where TimeGenerated > ago(30m)
| summarize Heartbeats=count(), LastHeartbeat=max(TimeGenerated) by Computer

### Performance Data Verification

Perf
| where TimeGenerated > ago(30m)
| summarize Samples=count(), LatestSample=max(TimeGenerated) by Computer, ObjectName, CounterName
### Verified Results

| Monitoring Data | Records Received |
|---|---:|
| Heartbeat | 30 |
| CPU performance | 87 |
| Memory performance | 29 |
| Disk performance | 261 |
| Total performance samples | 377 |

These results confirmed that the monitoring agent was operational and that performance data was successfully reaching the configured Log Analytics Workspace.

The figures represent collected records, not resource utilisation percentages.

## Deployment Evidence

The following screenshots document the successful infrastructure deployment, monitoring validation and cleanup.

| Evidence | Screenshot |
|---|---|
| Azure resource group deployment | [View evidence](evidence/01-azure-resource-group-deployment.png) |
| Running Linux virtual machine | [View evidence](evidence/02-azure-virtual-machine-running.png) |
| NAT Gateway configuration | [View evidence](evidence/03-azure-nat-gateway.png) |
| Azure Monitor Agent | [View evidence](evidence/04-azure-monitor-agent.png) |
| Data Collection Rule | [View evidence](evidence/05-azure-data-collection-rule.png) |
| Heartbeat verification | [View evidence](evidence/06-azure-log-analytics-heartbeat.png) |
| Performance data verification | [View evidence](evidence/07-azure-log-analytics-performance.png) |
| Infrastructure cleanup | [View evidence](evidence/08-azure-infrastructure-cleanup.png) |

Sensitive identifiers and public IP information were redacted from the relevant screenshots.

## Cost Management

Cost management was considered throughout the infrastructure lifecycle.

The following measures were implemented:

- A monthly Azure budget of £10.
- Budget alerts at 50%, 80% and 100%.
- Selection of a small virtual machine suitable for a learning environment.
- Log Analytics daily ingestion quota of 0.5 GB.
- Limited infrastructure deployment duration.
- Complete infrastructure destruction following validation.

The estimated infrastructure cost for a four-hour deployment was approximately £1.47, based on the selected resources and assumed data usage.

This was an estimate rather than a confirmed billing total. Azure billing information may be delayed, and budget alerts and ingestion quotas do not provide a guaranteed overall spending cap.

## Infrastructure Destruction and Cleanup

Following successful deployment and monitoring validation, Terraform was used to destroy the infrastructure.

All 15 Terraform-managed resources and associations were successfully removed.

An additional Azure-created Network Watcher resource group was identified and removed separately.

Post-cleanup verification confirmed:

- Empty Terraform resource state.
- No remaining Azure resource groups in the checked subscription.
- No remaining resources in the Azure resource listing.

The project infrastructure is no longer running.

## Lessons Learned

This project provided practical experience in:

- Designing and deploying Azure infrastructure using Terraform.
- Investigating regional resource availability and subscription restrictions.
- Interpreting Azure deployment errors.
- Validating cloud infrastructure before deployment.
- Implementing private networking and explicit outbound connectivity.
- Configuring managed identity authentication.
- Implementing infrastructure monitoring and log collection.
- Using KQL to validate monitoring results.
- Managing cloud costs and infrastructure lifecycles.
- Maintaining technical documentation and deployment evidence.

## Technical Documentation

The following documents provide detailed guidance on infrastructure deployment, technical troubleshooting, operational monitoring and cost management.

| Document | Description |
|---|---|
| [Deployment Guide](docs/deployment-guide.md) | Prerequisites, Terraform deployment, validation and cleanup. |
| [Technical Troubleshooting](docs/troubleshooting.md) | Deployment challenges, diagnostic methods and resolutions. |
| [Monitoring Validation](docs/monitoring-validation.md) | Azure Monitor configuration, KQL queries and verified results. |
| [Cost Management](docs/cost-management.md) | Pricing estimates, budget controls and infrastructure lifecycle management. |

## Project Status

**Completed — Successfully deployed, validated and decommissioned.**

This project was designed and implemented as a non-production cloud engineering lab to demonstrate practical skills in infrastructure automation, secure networking, monitoring, troubleshooting and cost management.