# Linux Infrastructure Health Monitor

> Reliability is engineered, not assumed.

## Overview

A Bash-based Linux infrastructure monitoring tool designed to identify resource bottlenecks and detect operational failures.

Inspired by the reliability requirements of trading infrastructure.

## Features

- CPU utilization and load average monitoring
- Memory utilization monitoring
- Root filesystem capacity monitoring
- Zombie and D-state process detection
- Top five CPU and memory-consuming processes
- SSH and system logging service monitoring
- Configurable health thresholds
- Persistent logging
- Automated execution using Cron
- Dynamic configuration paths

## Repository Structure

```text
linux-infrastructure-health-monitor/
├── config/
│   └── thresholds.conf
├── docs/
│   ├── architecture.md
│   └── testing.md
├── scripts/
│   └── monitor.sh
├── tests/
│   ├── test_cpu.sh
│   ├── test_disk.sh
│   └── test_memory.sh
├── .gitignore
└── README.md
```

## Getting Started

```bash
git clone https://github.com/khansermat471-del/linux-infrastructure-health-monitor.git
cd linux-infrastructure-health-monitor
mkdir -p logs
bash scripts/monitor.sh
```

## Configuration

Thresholds are defined in `config/thresholds.conf`.

| Resource | Warning | Critical |
|----------|---------|----------|
| CPU      | 80%     | 90%      |
| Memory   | 80%     | 90%      |
| Disk     | 80%     | 90%      |

## Logging

```bash
bash scripts/monitor.sh | tee -a logs/health.log
```

## Automation

The monitor supports scheduled execution every five minutes using Cron.

## Documentation

- [System Architecture](docs/architecture.md)
- [Testing and Validation](docs/testing.md)

## Engineering Philosophy

- Detect problems before they escalate.
- Automate repetitive operational tasks.
- Make failures observable.
- Prioritize simplicity and maintainability.

## Current Limitations

- Single-host monitoring
- Manual classification tests
- No centralized metrics storage
- No external alerting
- No automatic log rotation

## Author

**Sermat Khan**

Linux Systems and Infrastructure Engineering

