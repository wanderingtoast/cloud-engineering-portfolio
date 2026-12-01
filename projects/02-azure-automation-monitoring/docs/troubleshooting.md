# Azure Infrastructure — Technical Troubleshooting

## 1. Overview

During the implementation of the Azure Infrastructure Automation & Monitoring project, several technical and subscription-related challenges were encountered.

This document records the investigation, resolution and validation processes used to achieve a successful infrastructure deployment.

The troubleshooting approach focused on identifying underlying causes, evaluating alternatives, minimising unnecessary costs and maintaining the security of the infrastructure.

## 2. Troubleshooting Methodology

A structured troubleshooting approach was followed:

1. Identify the error or unexpected behaviour.
2. Review the available diagnostic information.
3. Investigate resource availability and configuration requirements.
4. Identify potential causes.
5. Evaluate alternative solutions.
6. Implement controlled configuration changes.
7. Validate the resolution.
8. Document the outcome.

## 3. Virtual Machine Availability — UK South

### Problem

The initial virtual machine configuration used the Standard_B1s SKU in the UK South region.

Regional availability restrictions prevented the intended deployment from proceeding.

### Investigation

Azure CLI was used to investigate:

- Virtual machine SKU availability.
- Regional compute quotas.
- Subscription-level restrictions.
- Alternative virtual machine sizes.
- Alternative Azure regions.

### Resolution

The Standard_B2ls_v2 virtual machine size was selected as an alternative.

This configuration provided:

- 2 virtual CPUs.
- 4 GiB of memory.
- Sufficient capacity for the Ubuntu Linux monitoring environment.

West Europe was investigated as an alternative deployment region.

### Lesson Learned

Virtual machine availability varies across Azure regions and subscriptions. Infrastructure configurations should remain flexible enough to accommodate alternative resource sizes and locations.

## 4. Regional Deployment Failure — West Europe

### Problem

Preliminary availability and quota checks indicated that the selected virtual machine size was available in West Europe.

However, the Terraform deployment encountered the following Azure error:

- HTTP status: 403 Forbidden.
- Error code: `RequestDisallowedByAzure`.

Azure rejected multiple resource creation requests because of regional restrictions affecting the subscription.

### Investigation

The deployment failure was investigated by reviewing:

- Terraform error messages.
- Azure resource deployment responses.
- Regional resource availability.
- Subscription restrictions.
- Resource provider availability.
- Compute quota information.

The investigation established that advertised SKU availability and sufficient quota did not guarantee permission to deploy resources in the selected region.

### Impact

The deployment was incomplete.

The resource group was successfully created, but five resource creation requests were rejected.

### Resolution

The partially deployed infrastructure was removed using Terraform.

Post-cleanup checks confirmed that no resources remained in the Terraform state.

An alternative deployment region was investigated before attempting another deployment.

### Lesson Learned

A successful Terraform plan does not guarantee that Azure will accept every resource creation request.

Subscription-level restrictions must be considered alongside configuration validity, regional availability and resource quotas.

## 5. Azure Free Trial Subscription Limitations

### Problem

The Azure Free Trial subscription restricted access to certain quota-related support options.

This limited the available routes for resolving the deployment restrictions.

### Investigation

Available subscription support and quota management options were reviewed.

Upgrading the subscription was considered but was not necessary for the objectives of the project.

### Resolution

Rather than introducing additional financial commitments, the investigation focused on identifying a region that supported the required infrastructure within the existing subscription.

### Lesson Learned

Cloud engineering decisions should consider financial constraints and subscription capabilities alongside technical requirements.

## 6. Successful Regional Validation — Sweden Central

### Investigation

Sweden Central was evaluated using a combination of:

- Virtual machine SKU availability checks.
- Regional compute quota checks.
- Resource provider checks.
- Azure Resource Manager template validation.
- Terraform execution plan review.

A temporary ARM template was used to validate the affected resource types before attempting another full deployment.

The validation completed successfully without creating infrastructure.

### Resolution

The Terraform configuration was updated to use Sweden Central.

A revised Terraform execution plan was generated and reviewed.

The plan identified:

- 15 resources and associations to add.
- 0 resources to change.
- 0 resources to destroy.

### Validation

The Terraform deployment completed successfully, provisioning all 15 planned resources and associations.

The virtual machine reached a running state, and the infrastructure was subsequently validated.

### Lesson Learned

Combining multiple validation methods can reduce deployment uncertainty.

However, successful ARM template validation and Terraform planning do not eliminate every possible deployment failure.

## 7. Private Virtual Machine Outbound Connectivity

### Challenge

The virtual machine was designed without a directly assigned public IP address.

Outbound internet connectivity was still required for external communication and Azure monitoring services.

### Resolution

The network configuration implemented:

- Disabled default subnet outbound access.
- A Standard NAT Gateway.
- A static public IPv4 address associated with the NAT Gateway.
- NAT Gateway association with the private subnet.
- Explicit Terraform dependencies for the required NAT Gateway associations.

### Validation

Azure Run Command was used to perform connectivity checks from the virtual machine without exposing SSH publicly.

An external HTTPS request returned HTTP 200.

The observed outbound public IP address matched the NAT Gateway's assigned public IP address.

### Lesson Learned

Private virtual machines can access external services through explicit outbound connectivity without requiring directly assigned public IP addresses.

Terraform dependency management is also important when infrastructure components must be configured in a particular order.

## 8. Azure Monitor Agent Managed Identity Configuration

### Problem

The monitoring extension configuration initially included identity settings intended for a user-assigned managed identity.

The virtual machine was configured with a system-assigned managed identity instead.

### Resolution

The incompatible user-assigned identity settings were removed from the monitoring extension configuration.

Azure Monitor Agent was configured to use the virtual machine's system-assigned managed identity.

### Validation

The Azure Monitor Agent extension successfully provisioned.

The Data Collection Rule association was confirmed, and monitoring records were received in the Log Analytics Workspace.

### Lesson Learned

Authentication settings must align with the identity type configured on the underlying Azure resource.

Managed identities reduce the need to manage application credentials manually.

## 9. Azure CLI Extension Dependencies

### Challenge

Certain Azure CLI monitoring commands prompted the installation of additional extensions.

These included:

- `monitor-control-service`
- `log-analytics`

### Resolution

Rather than installing additional CLI extensions, Azure REST API requests were executed using `az rest`.

This provided an alternative method for:

- Confirming the Data Collection Rule association.
- Querying the Log Analytics Workspace.
- Verifying monitoring data ingestion.

### Validation

The Data Collection Rule association was confirmed through Azure Resource Manager.

Heartbeat and performance records were successfully retrieved from Log Analytics.

### Lesson Learned

Azure REST APIs provide an alternative diagnostic and management interface when specific Azure CLI commands require additional dependencies.

## 10. Monitoring Data Validation

### Challenge

Successful resource provisioning alone was insufficient to demonstrate that the monitoring solution was operational.

Actual monitoring data needed to be verified.

### Investigation

Kusto Query Language (KQL) was used to inspect the Heartbeat and Perf tables within the Log Analytics Workspace.

### Validation Results

| Monitoring data | Records received |
|---|---:|
| Heartbeat | 30 |
| CPU performance | 87 |
| Memory performance | 29 |
| Disk performance | 261 |
| Total performance samples | 377 |

These results confirmed successful monitoring data ingestion.

The recorded figures represent collected samples rather than resource utilisation percentages.

### Lesson Learned

Infrastructure validation should include functional testing rather than relying exclusively on successful deployment status.

## 11. Infrastructure Cleanup and Residual Resources

### Challenge

Following successful validation, all 15 Terraform-managed resources and associations were destroyed.

However, Azure had automatically created an additional Network Watcher resource group.

This resource group was not managed by the project's Terraform configuration.

### Investigation

Post-destruction verification included:

- Terraform state inspection.
- Azure resource listing.
- Azure resource group listing.

### Resolution

The remaining Network Watcher resource group was reviewed and removed separately following approval.

### Validation

Final verification confirmed:

- Empty Terraform resource state.
- No remaining Azure resource groups in the checked subscription.
- No remaining resources in the Azure resource listing.

### Lesson Learned

Terraform destruction removes resources managed by the relevant Terraform state.

Cloud platforms may automatically create supporting resources outside that state, making independent post-destruction verification essential.

## 12. Troubleshooting Summary

| Challenge | Resolution | Outcome |
|---|---|---|
| UK South VM availability | Investigated alternative SKU and region | Alternative configuration identified |
| West Europe deployment restrictions | Removed partial deployment and investigated alternatives | Regional issue identified |
| Free Trial support limitations | Retained existing subscription | Additional financial commitments avoided |
| Regional deployment uncertainty | ARM validation and Terraform plan review | Successful Sweden Central deployment |
| Private VM outbound connectivity | Explicit NAT Gateway configuration | Connectivity verified |
| Managed identity configuration | Aligned monitoring extension with system-assigned identity | Monitoring agent operational |
| Azure CLI extension dependencies | Used Azure REST APIs | Monitoring verification completed |
| Monitoring functionality | Validated actual log ingestion | Heartbeat and performance data confirmed |
| Residual Azure resources | Independent cleanup verification | Remaining resources removed |

## 13. Supporting Evidence

- [Azure resource deployment](../evidence/01-azure-resource-group-deployment.png)
- [Running virtual machine](../evidence/02-azure-virtual-machine-running.png)
- [NAT Gateway configuration](../evidence/03-azure-nat-gateway.png)
- [Azure Monitor Agent](../evidence/04-azure-monitor-agent.png)
- [Data Collection Rule](../evidence/05-azure-data-collection-rule.png)
- [Heartbeat verification](../evidence/06-azure-log-analytics-heartbeat.png)
- [Performance data verification](../evidence/07-azure-log-analytics-performance.png)
- [Infrastructure cleanup](../evidence/08-azure-infrastructure-cleanup.png)

## 14. Conclusion

The project demonstrated a structured approach to cloud infrastructure troubleshooting, including regional availability investigation, subscription constraint management, infrastructure configuration, network connectivity testing, monitoring validation and resource lifecycle management.

Through controlled configuration changes and systematic verification, the infrastructure was successfully deployed, validated and intentionally decommissioned.

The experience reinforced the importance of evidence-based troubleshooting, infrastructure reproducibility, security awareness and responsible cloud cost management.