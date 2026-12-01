# Azure Infrastructure — Cost Management

## 1. Overview

Cost management was considered throughout the design, deployment, validation and decommissioning of the Azure Infrastructure Automation & Monitoring project.

The objective was to demonstrate practical cloud infrastructure capabilities while maintaining financial awareness and avoiding unnecessary ongoing resource consumption.

The project was implemented using an Azure Free Trial subscription.

## 2. Cost Management Objectives

- Establish a defined monthly budget.
- Investigate infrastructure pricing before deployment.
- Select resources appropriate for a non-production environment.
- Configure monitoring data ingestion controls.
- Limit the duration of infrastructure deployment.
- Avoid unnecessary subscription upgrades.
- Remove temporary infrastructure following validation.
- Independently verify resource cleanup.

## 3. Azure Budget Configuration

A monthly Azure budget of £10 was configured separately from the Terraform infrastructure.

| Budget threshold | Alert amount |
|---|---:|
| 50% | £5 |
| 80% | £8 |
| 100% | £10 |

Budget alerts provide visibility into spending against the configured budget.

Azure budgets do not automatically stop resource consumption or guarantee that expenditure remains below the configured threshold.

## 4. Terraform Budget Reference

The Terraform configuration includes a monthly budget reference variable:

```hcl
variable "monthly_budget_gbp" {
  description = "Monthly budget reference in GBP. Does not enforce a spending limit."
  type        = number
  default     = 10
}
```

This variable documents the intended financial constraint of the project.

It does not create an Azure budget, configure billing alerts or enforce a spending limit.

The actual Azure budget was configured separately.

## 5. Resource Selection and Cost Awareness

Infrastructure resources were selected to support the technical requirements of the project without unnecessary capacity.

| Resource | Selected configuration |
|---|---|
| Virtual machine | Standard_B2ls_v2 |
| CPU | 2 vCPUs |
| Memory | 4 GiB |
| Operating system | Ubuntu 24.04 LTS |
| OS disk | 32 GB Standard SSD |
| NAT Gateway | Standard SKU |
| Public IP | Standard static IPv4 |
| Log Analytics Workspace | PerGB2018 |
| Log retention | 30 days |
| Daily ingestion quota | 0.5 GB |

The selected virtual machine provided sufficient capacity for the infrastructure monitoring objectives.

The NAT Gateway introduced additional costs but supported the architectural requirement for explicit outbound connectivity without assigning a public IP directly to the virtual machine.

## 6. Estimated Infrastructure Pricing

The following pricing estimates were recorded during the project planning process.

| Resource | Estimated unit cost |
|---|---:|
| Linux virtual machine | £0.0329 per hour |
| NAT Gateway | £0.03432 per hour |
| NAT Gateway data processing | £0.03432 per GB |
| Standard public IP | £0.0038 per hour |
| Standard SSD OS disk | £1.83 per month |
| Log Analytics ingestion | £2.2799 per GB |

These figures represent planning estimates for the selected infrastructure configuration rather than confirmed billing charges.

Azure pricing may vary according to region, subscription type, usage, applicable discounts and pricing changes.

## 7. Estimated Deployment Cost

A four-hour deployment scenario was evaluated before infrastructure provisioning.

### Estimation Assumptions

- Four hours of infrastructure operation.
- 0.5 GB of Log Analytics data ingestion.
- 1 GB of NAT Gateway data processing.
- Proportional OS disk cost based on a 730-hour billing month.

| Resource | Estimated cost |
|---|---:|
| Virtual machine | £0.1316 |
| NAT Gateway | £0.1373 |
| NAT Gateway data processing | £0.0343 |
| Standard public IP | £0.0152 |
| Standard SSD OS disk | £0.0100 |
| Log Analytics ingestion | £1.1400 |
| Total estimated cost | £1.47 |

The estimated deployment cost was below the configured monthly budget of £10.

The four-hour scenario was used for financial planning and does not represent the actual infrastructure deployment duration.

Additional charges, applicable discounts and other billing adjustments were not included in this estimate.

## 8. Monitoring Cost Controls

The Log Analytics Workspace was configured with the following settings:

```hcl
sku               = "PerGB2018"
retention_in_days = 30
daily_quota_gb    = 0.5
```

Performance data collection was configured at 60-second intervals.

The Data Collection Rule focused on three performance counter categories:

- CPU utilisation.
- Memory utilisation.
- Logical disk free space.

The daily ingestion quota was configured to help manage monitoring data consumption.

The quota does not guarantee a fixed daily charge or an overall spending limit.

Monitoring data volumes and retention requirements should be reviewed when designing larger or longer-running environments.

## 9. Subscription and Regional Cost Considerations

During implementation, regional deployment restrictions and Azure Free Trial subscription limitations were encountered.

Upgrading the subscription was considered but was not necessary to achieve the project objectives.

Alternative regions and virtual machine configurations were investigated instead.

The infrastructure was successfully deployed in Sweden Central following regional availability checks, quota checks, ARM template validation and Terraform plan review.

This approach demonstrated the importance of considering financial constraints alongside technical requirements.

Further details are available in the [technical troubleshooting documentation](troubleshooting.md).

## 10. Infrastructure Lifecycle Management

Following successful infrastructure and monitoring validation, the deployed resources were intentionally decommissioned.

Terraform destruction successfully removed all 15 managed resources and associations.

An additional Azure-created Network Watcher resource group was identified during post-destruction verification.

This resource group was reviewed and removed separately following approval.

Final verification confirmed:

- Empty Terraform resource state.
- No remaining Azure resource groups in the checked subscription.
- No remaining resources in the Azure resource listing.

[View infrastructure cleanup evidence](../evidence/08-azure-infrastructure-cleanup.png)

## 11. Billing Verification

Azure Cost Management was reviewed following infrastructure cleanup.

At the time of inspection, the subscription overview displayed incurred costs of $0.00, and no accumulated December costs had yet been reported.

Azure billing information may be delayed.

Consequently, the displayed amount was not treated as confirmation that the deployment incurred no charges.

The estimated deployment cost and the actual billing amount are separate financial measurements.

## 12. Cost Management Lessons Learned

The project demonstrated several important cloud cost management principles:

- Cloud resource pricing should be investigated before deployment.
- Infrastructure should be sized according to workload requirements.
- Network services can introduce hourly and data processing charges.
- Monitoring data ingestion can represent a significant proportion of estimated infrastructure costs.
- Budget alerts provide spending visibility rather than guaranteed spending limits.
- Subscription upgrades should be evaluated against technical and financial requirements.
- Temporary infrastructure should be decommissioned when validation is complete.
- Independent resource verification is necessary after Terraform destruction.
- Billing information may not immediately reflect resource consumption.

## 13. Potential Future Enhancements

Future implementations could incorporate additional cost management capabilities, including:

- Terraform-managed Azure budget configuration.
- Automated resource lifecycle management.
- Scheduled shutdown of suitable non-production workloads.
- Automated cost reporting.
- Tag-based cost allocation.
- Monitoring ingestion optimisation.

These capabilities were not implemented as part of the current project.

## 14. Conclusion

Cost awareness was incorporated throughout the infrastructure lifecycle, from resource selection and deployment planning to monitoring configuration and final resource cleanup.

The project demonstrated a practical approach to balancing cloud infrastructure requirements with financial constraints.

Following successful deployment and validation, all project infrastructure was intentionally decommissioned to prevent unnecessary ongoing cloud costs.