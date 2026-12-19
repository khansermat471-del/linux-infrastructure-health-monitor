
# System Architecture

## 1. Design Overview

The Linux Infrastructure Health Monitor is a single-host,
Bash-based monitoring tool inspired by the operational
requirements of trading infrastructure.

The system separates configuration, metric collection,
health classification, report generation and scheduling.

## 2. Architecture Flow

```mermaid
flowchart TD
    A[Cron or Manual Execution] --> B[monitor.sh]
    C[thresholds.conf] --> B
    B --> D[System Metric Collection]
    D --> E[Health Classification]
    E --> F[Report Generation]
    F --> G[Terminal Output]
    F --> H[Persistent Log via Redirection]
```

## 3. System Components

| Component | Data Source | Purpose |
|---|---|---|
| System Information | hostname, uname, uptime, nproc | Host identification |
| CPU Monitoring | /proc/stat | CPU utilization |
| Load Monitoring | /proc/loadavg | System workload |
| Memory Monitoring | free -m | Memory utilization |
| Disk Monitoring | df -h / | Root filesystem capacity |
| Process Monitoring | ps, pgrep | Process diagnostics |
| Service Monitoring | systemctl | Service availability |
| Configuration | thresholds.conf | Threshold management |
| Automation | Cron | Scheduled execution |

## 4. CPU Utilization

CPU utilization is calculated using two snapshots of
/proc/stat collected one second apart.

    Total Delta = Total2 - Total1
    Idle Delta  = Idle2 - Idle1
    Busy Delta  = Total Delta - Idle Delta

    CPU Usage = (Busy Delta * 100) / Total Delta

Idle time includes idle and I/O wait counters.
Guest counters are excluded to avoid double counting.

## 5. Memory Utilization

Memory utilization is estimated using total and
available memory.

    Used Memory = Total Memory - Available Memory

    Memory Usage = (Used Memory * 100) / Total Memory

Available memory accounts for reclaimable memory,
making it more useful than free memory alone.

## 6. Health Classification

Default resource thresholds:

| Status                        |  Utilization 
               
| NORMAL                        | Below 80% 
| WARNING                       | 80% to below 90% 
| CRITICAL                      | 90% or above 

Critical thresholds are evaluated before warning
thresholds to ensure correct classification.

## 7. Configuration Management

Thresholds are stored separately in:

    config/thresholds.conf

The script dynamically determines its project directory,
allowing execution from different working directories.

## 8. Process and Service Monitoring

The monitor collects:

- SSH process presence
- Zombie process count
- Uninterruptible process count
- Top five CPU-consuming processes
- Top five memory-consuming processes
- SSH service status
- System logging service status

Process presence does not guarantee application health.

## 9. Logging and Automation

Cron executes the monitoring script every five minutes.

Standard output and standard error are appended to:

    logs/health.log

Runtime logs are excluded from version control.

## 10. Error Handling

The script terminates with exit status 1 when its
configuration cannot be loaded.

CPU and memory calculations include division-by-zero
protection. Disk classification checks numeric input.

## 11. Design Limitations

- Single-host architecture
- Integer-based utilization calculations
- Root filesystem monitoring only
- Process CPU values represent lifetime averages
- No centralized metrics storage
- No external alerting
- No automatic log rotation
- Incomplete metric collection error handling

## 12. Future Development

- Reusable monitoring functions
- Automated regression testing
- Multi-filesystem monitoring
- Structured logging
- Log rotation
- Centralized monitoring and alerting

