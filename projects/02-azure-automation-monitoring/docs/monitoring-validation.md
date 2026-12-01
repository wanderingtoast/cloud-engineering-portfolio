# Azure Infrastructure — Monitoring Validation

## 1. Overview

This document describes the monitoring architecture, configuration and functional validation of the Azure Infrastructure Automation & Monitoring project.

The objective was to demonstrate that the deployed Linux virtual machine could successfully transmit heartbeat and performance data to a centralised Azure Log Analytics Workspace.

Monitoring was successfully validated on 1 December 2026 in the Sweden Central Azure region.

## 2. Monitoring Architecture

The monitoring solution consists of four primary components:

| Component | Responsibility |
|---|---|
| Azure Monitor Agent (AMA) | Collects and transmits monitoring data |
| Data Collection Rule (DCR) | Defines performance collection requirements and destinations |
| Data Collection Rule Association (DCRA) | Associates the collection rule with the virtual machine |
| Log Analytics Workspace | Stores monitoring records and supports KQL queries |

Azure Monitor Agent operates as an extension on the Linux virtual machine.

The Data Collection Rule defines the performance counters, sampling frequency and destination. The Data Collection Rule Association applies this configuration to the target virtual machine.

Monitoring data is transmitted by the agent to the Log Analytics Workspace using the outbound connectivity provided by the NAT Gateway.

The Data Collection Rule defines collection behaviour rather than acting as a network transit component.

![Azure Infrastructure Architecture](../architecture/azure-architecture.png)

## 3. Log Analytics Workspace Configuration

| Setting | Configuration |
|---|---|
| Workspace name | law-portfolio-monitoring-lab |
| Azure region | Sweden Central |
| Pricing tier | PerGB2018 |
| Data retention | 30 days |
| Daily ingestion quota | 0.5 GB |
| Resource management | Terraform |

The workspace uses consumption-based pricing.

The daily ingestion quota was configured to support cost management during the project. This quota does not represent a guaranteed overall spending limit.

## 4. Azure Monitor Agent Configuration

Azure Monitor Agent was deployed using the Terraform Azure virtual machine extension resource.

| Setting | Configuration |
|---|---|
| Extension name | AzureMonitorLinuxAgent |
| Publisher | Microsoft.Azure.Monitor |
| Extension type | AzureMonitorLinuxAgent |
| Configured type handler version | 1.0 |
| Automatic minor version upgrade | Enabled |
| Authentication | System-assigned managed identity |
| Target virtual machine | vm-portfolio-lab |
| Operating system | Ubuntu 24.04 LTS |

The configured type handler version is the version specified in Terraform and does not necessarily represent the exact installed extension version.

The virtual machine's system-assigned managed identity was used by the monitoring agent, avoiding the need to configure application credentials manually.

Successful extension provisioning was confirmed following deployment.

[View Azure Monitor Agent deployment evidence](../evidence/04-azure-monitor-agent.png)

## 5. Data Collection Rule Configuration

| Setting | Configuration |
|---|---|
| DCR name | dcr-portfolio-monitoring-lab |
| Operating system kind | Linux |
| Performance data source | linux-performance |
| Sampling frequency | 60 seconds |
| Data stream | Microsoft-Perf |
| Destination name | log-analytics |
| Destination resource | Log Analytics Workspace |

### Configured Performance Counters

The following counter specifiers were defined in Terraform:

```hcl
counter_specifiers = [
  "Processor(*)\\% Processor Time",
  "Memory(*)\\% Used Memory",
  "Logical Disk(*)\\% Free Space"
]
```

These counters provide visibility into CPU utilisation, memory utilisation and available logical disk space.

[View Data Collection Rule evidence](../evidence/05-azure-data-collection-rule.png)

## 6. Data Collection Rule Association

The Data Collection Rule was associated with the Linux virtual machine using Terraform.

| Setting | Configuration |
|---|---|
| Association name | dcra-portfolio-monitoring-lab |
| Target resource | vm-portfolio-lab |
| Associated rule | dcr-portfolio-monitoring-lab |

The association was independently confirmed using the Azure Resource Manager REST API through Azure CLI.

This verification established that the intended monitoring configuration was associated with the target virtual machine.

## 7. Monitoring Validation Methodology

Monitoring validation was performed at multiple levels:

1. Confirm successful virtual machine provisioning.
2. Verify outbound internet connectivity.
3. Confirm Azure Monitor Agent provisioning.
4. Verify the Data Collection Rule association.
5. Query heartbeat records.
6. Query CPU, memory and logical disk performance records.
7. Capture supporting evidence of successful data ingestion.

Azure REST API requests and Azure Portal Log Analytics queries were used during the validation process.

Functional validation was necessary because successful infrastructure provisioning alone does not guarantee successful monitoring data collection.

## 8. Heartbeat Validation

### Objective

Confirm that Azure Monitor Agent was successfully communicating with the Log Analytics Workspace.

### Executed KQL Query

```kusto
Heartbeat
| where TimeGenerated > ago(30m)
| summarize Heartbeats=count(), LastHeartbeat=max(TimeGenerated) by Computer
```

### Query Explanation

- `Heartbeat` selects the heartbeat records.
- `where TimeGenerated > ago(30m)` restricts the query to records generated during the previous 30 minutes.
- `count()` calculates the number of heartbeat records.
- `max(TimeGenerated)` identifies the latest recorded heartbeat.
- `by Computer` groups the results by monitored computer.

### Verified Results

| Field | Result |
|---|---|
| Computer | vm-portfolio-lab |
| Heartbeats | 30 |
| Validation date | 1 December 2026 |
| Latest heartbeat (UTC) | 12:12:32.371 |
| Query time window | 30 minutes |

### Outcome

Heartbeat records were successfully received from the Linux virtual machine.

The results confirmed that Azure Monitor Agent was operational and communicating with the Log Analytics Workspace during the validation period.

### Supporting Evidence

![Heartbeat validation results](../evidence/06-azure-log-analytics-heartbeat.png)

## 9. Performance Data Validation

### Objective

Confirm that the configured CPU, memory and logical disk performance counters were successfully collected and transmitted to Log Analytics.

### Executed KQL Query

```kusto
Perf
| where TimeGenerated > ago(30m)
| summarize Samples=count(), LatestSample=max(TimeGenerated) by Computer, ObjectName, CounterName
```

### Query Explanation

- `Perf` selects collected performance records.
- `where TimeGenerated > ago(30m)` restricts the query to the previous 30 minutes.
- `count()` calculates the number of collected samples.
- `max(TimeGenerated)` identifies the latest recorded sample.
- `by Computer, ObjectName, CounterName` groups the results by computer and performance counter category.

### Verified Results

| Computer | ObjectName | CounterName | Samples |
|---|---|---|---:|
| vm-portfolio-lab | Logical Disk | % Free Space | 261 |
| vm-portfolio-lab | Processor | % Processor Time | 87 |
| vm-portfolio-lab | Memory | % Used Memory | 29 |
| | | Total | 377 |

The latest recorded sample for all three performance counter categories was:

**1 December 2026, 12:14:00 UTC**

### Outcome

All three configured performance counter categories successfully produced records in the Log Analytics Workspace.

A total of 377 performance records were returned during the 30-minute query window.

The recorded sample counts represent the number of collected performance records, not resource utilisation percentages.

Different sample counts can occur because performance counters may collect data from multiple processor or logical disk instances. The validation query aggregates these instances by counter category.

### Supporting Evidence

![Performance data validation results](../evidence/07-azure-log-analytics-performance.png)

## 10. Monitoring Troubleshooting

During implementation, the monitoring extension configuration was reviewed to ensure compatibility with the virtual machine's system-assigned managed identity.

User-assigned identity settings were removed from the extension configuration.

Certain Azure CLI monitoring commands also required additional extensions. Azure REST API requests were used as an alternative to installing these dependencies.

This approach enabled independent verification of the Data Collection Rule association and monitoring data ingestion.

Further details are available in the [technical troubleshooting documentation](troubleshooting.md).

## 11. Monitoring Validation Summary

| Validation check | Result |
|---|---|
| Log Analytics Workspace provisioning | Passed |
| Azure Monitor Agent provisioning | Passed |
| System-assigned managed identity configuration | Passed |
| Data Collection Rule association | Passed |
| Outbound network connectivity | Passed |
| Heartbeat data ingestion | Passed |
| CPU performance data ingestion | Passed |
| Memory performance data ingestion | Passed |
| Logical disk performance data ingestion | Passed |

## 12. Validation Scope

The monitoring validation focused on confirming agent connectivity and successful performance data ingestion.

The project did not implement or validate:

- Automated performance alert rules.
- Action Groups and incident notifications.
- Custom monitoring dashboards.
- Long-term performance baselines.
- Production availability or service-level objectives.

These capabilities represent potential future enhancements.

## 13. Conclusion

The monitoring solution successfully demonstrated centralised infrastructure observability using Azure Monitor Agent, Data Collection Rules, Log Analytics and Kusto Query Language.

The collection of 30 heartbeat records and 377 performance samples provided functional evidence that the monitoring configuration was operational during the validation period.

Following successful validation, the infrastructure was intentionally decommissioned to prevent unnecessary ongoing cloud costs.

The retained architecture documentation, Terraform configuration and monitoring evidence provide a record of the completed implementation.