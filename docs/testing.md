# Testing and Validation

## 1. Testing Objective

Verify monitoring functionality, threshold classification,
configuration portability and scheduled execution.

## 2. Test Environment

- Operating System: Ubuntu Server
- Virtualization: Oracle VirtualBox
- Interpreter: Bash
- Service Manager: systemd
- Scheduler: Cron

## 3. CPU Classification Tests

| Input | Expected | Result |
|---|---|---|
| 79% | NORMAL | PASS |
| 80% | WARNING | PASS |
| 85% | WARNING | PASS |
| 89% | WARNING | PASS |
| 90% | CRITICAL | PASS |

## 4. Memory Classification Tests

| Input | Expected | Result |
|---|---|---|
| 79% | NORMAL | PASS |
| 80% | WARNING | PASS |
| 85% | WARNING | PASS |
| 89% | WARNING | PASS |
| 90% | CRITICAL | PASS |

## 5. Disk Classification Tests

| Input | Expected | Result |
|---|---|---|
| 79% | NORMAL | PASS |
| 80% | WARNING | PASS |
| 85% | WARNING | PASS |
| 89% | WARNING | PASS |
| 90% | CRITICAL | PASS |
| Non-numeric input | UNKNOWN | PASS |
| Empty input | UNKNOWN | PASS |

## 6. Operational Validation

| Test                           |     Result 
|
| Bash syntax validation         | PASS 
| Normal system execution        | PASS 
| Dynamic configuration path     | PASS 
| Execution from /tmp            | PASS     
| Missing configuration handling | PASS 
| Cron scheduled execution       | PASS 
| Persistent log generation      | PASS 
| Runtime log exclusion from Git | PASS 

## 7. Failure Injection

A temporary copy of the monitoring script was executed
without its configuration file.

Expected behavior:
- Configuration loading error
- Script termination
- Exit status 1

Observed exit status: 1

Result: PASS

## 8. Running Classification Tests

Execute from the project root:

    bash tests/test_cpu.sh
    bash tests/test_memory.sh
    bash tests/test_disk.sh

Modify the simulated utilization value in each test
script to reproduce the documented test cases.

## 9. Testing Limitations

Classification tests were performed manually using
isolated test scripts and simulated utilization values.

These tests do not directly validate the accuracy of
live metric collection or provide automated regression
coverage.

Results reflect validation performed in the local
Ubuntu virtual machine.

## 10. Future Testing Improvements

- Automated test assertions
- Shared classification functions
- Controlled resource stress testing
- Integration testing
- Continuous integration using GitHub Actions

