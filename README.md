Linux Infrastructure Health Monitor
Reliability is engineered, not assumed.

Overview

A Bash-based infrastructure monitoring tool designed to collect system health metrics, identify resource bottlenecks and detect operational failures.

Inspired by the reliability requirements of trading infrastructure, this project demonstrates Linux system administration, shell scripting, process diagnostics and operational automation.

Features
- System information collection
- CPU utilization and load averages
- Memory and root filesystem monitoring
- Zombie and uninterruptible process detection
- Top five CPU and memory-consuming processes
- SSH and system logging service monitoring
- Configurable thresholds
- Persistent logging and Cron automation
- Dynamic configuration paths

Architecture

linux-infrastructure-health-monitor/
├── config/thresholds.conf
├── scripts/monitor.sh
├── tests/
├── docs/
├── logs/
├── reports/
├── .gitignore
└── README.md

Getting Started

git clone https://github.com/khansermat471-del/linux-infrastructure-health-monitor.git
cd linux-infrastructure-health-monitor
mkdir -p logs
bash scripts/monitor.sh

Configuration
Resource	Warning	Critical
CPU         80%     	90%
Memory	    80%     	90%
Disk    	80%     	90%

Logging

bash scripts/monitor.sh | tee -a logs/health.log

Automation

Scheduled execution every five minutes using Cron.

Testing

Manual validation covers threshold boundaries, invalid disk inputs, missing configuration, path portability and scheduled execution.

Engineering Philosophy

Detect problems before they escalate. Automate repetitive operational tasks. Make failures observable. Prioritize simplicity, reliability and maintainability.

Limitations and Future Improvements

Single-host monitoring, manual classification tests, no external alerting or centralized metrics storage. Log rotation and comprehensive automated testing remain future improvements.

Author

Sermat Khan

Linux Systems and Infrastructure Engineering
