# Loki, Promtail and Grafana Log Aggregation

## 1. Overview

This document explains how to configure, start, verify and troubleshoot the log aggregation stack used in this DevOps assessment.

The implementation uses:

- **Loki 3.5.0:** Stores and queries application logs.
- **Promtail 3.5.0:** Collects NGINX logs from the Nomad allocation and forwards them to Loki.
- **Grafana 11.6.0:** Provides a graphical interface for searching and viewing logs.

### Logging Architecture

```text
Nomad NGINX Service
        |
        | stdout / stderr
        v
Nomad Allocation Log Files
        |
        v
     Promtail
        |
        | HTTP push
        v
       Loki
        |
        | LogQL queries
        v
      Grafana
```

## 2. Prerequisites

Before starting the monitoring stack, ensure that:

1. Docker Desktop is running.
2. Docker is accessible from Ubuntu WSL.
3. The NGINX application is deployed through Nomad.
4. The Nomad allocation is running.
5. The monitoring configuration files exist in the `monitoring/` directory.

The monitoring directory contains:

```text
monitoring/
├── docker-compose.yaml
├── loki-config.yaml
├── promtail-config.yaml
└── loki_setup.md
```

## 3. Start the Monitoring Stack

Run all commands from the project root directory.

### Step 1: Validate the Docker Compose configuration

```bash
docker compose -f monitoring/docker-compose.yaml config
```

**Purpose:** Checks the Compose configuration for syntax and configuration errors.

**Expected result:** Docker Compose displays the resolved configuration without errors.

### Step 2: Start Loki, Promtail and Grafana

```bash
docker compose -f monitoring/docker-compose.yaml up -d
```

**Purpose:** Downloads the required images if necessary and starts the three monitoring services in the background.

**Expected result:** All three containers should start successfully.

### Step 3: Verify the containers

```bash
docker compose -f monitoring/docker-compose.yaml ps
```

**Expected result:**

The output should show:

| Container | Image | Expected status |
|---|---|---|
| devops-loki | grafana/loki:3.5.0 | Up |
| devops-promtail | grafana/promtail:3.5.0 | Up |
| devops-grafana | grafana/grafana:11.6.0 | Up |

### Step 4: Inspect Promtail logs

```bash
docker logs devops-promtail --tail 30
```

**Purpose:** Checks whether Promtail has discovered and started reading the Nomad allocation log files.

Look for messages indicating that Promtail has started tailing the NGINX stdout and stderr log files.

## 4. Promtail Log Collection Configuration

Promtail collects the NGINX logs from the Nomad client allocation log directory.

The implementation uses the Nomad allocation's log files:

- `nginx.stdout.0`
- `nginx.stderr.0`

The Promtail configuration attaches the following labels:

| Label | Description |
|---|---|
| `job` | Identifies the NGINX logging job. |
| `container` | Identifies the NGINX container. |
| `service` | Identifies the Nomad service (`nginx-app`). |
| `nomad_alloc_id` | Identifies the active Nomad allocation. |
| `stream` | Identifies whether the log originated from stdout or stderr. |

These labels make it possible to filter logs by application, service, allocation and output stream.

## 5. Verify Loki Log Ingestion

Loki provides an HTTP API that can be used to verify that logs are being received.

### Step 1: Query all NGINX logs

Run:

```bash
START=$(date -u -d '1 hour ago' +%s)
END=$(date -u +%s)

curl -sG 'http://127.0.0.1:3100/loki/api/v1/query_range' \
  --data-urlencode 'query={job="nginx"}' \
  --data-urlencode "start=${START}" \
  --data-urlencode "end=${END}" \
  --data-urlencode 'limit=20' | python3 -m json.tool
```

**Expected result:**

Loki should return a successful response containing log streams and labels such as:

- `job="nginx"`
- `container="nginx"`
- `service="nginx-app"`
- `nomad_alloc_id`
- `stream="stdout"` or `stream="stderr"`

### Step 2: Generate an HTTP 404 log entry

To test whether NGINX access logs are collected, request a URL that does not exist.

First, obtain the current Nomad allocation's dynamic HTTP port:

```bash
nomad alloc status <ALLOCATION_ID>
```

Replace `<ALLOCATION_ID>` with the active allocation ID.

Find the allocated HTTP port in the network information.

Then run:

```bash
curl -i http://127.0.0.1:<NOMAD_DYNAMIC_PORT>/task6-test-missing
```

Replace `<NOMAD_DYNAMIC_PORT>` with the actual port.

**Expected result:**

```text
HTTP/1.1 404 Not Found
```

This deliberately generates an NGINX HTTP 404 access-log entry.

### Step 3: Query only HTTP 404 entries

Run:

```bash
START=$(date -u -d '1 hour ago' +%s)
END=$(date -u +%s)

curl -sG 'http://127.0.0.1:3100/loki/api/v1/query_range' \
  --data-urlencode 'query={job="nginx", stream="stdout"} |= " 404 "' \
  --data-urlencode "start=${START}" \
  --data-urlencode "end=${END}" \
  --data-urlencode 'limit=20' | python3 -m json.tool
```

**Verified result:**

The query successfully returned two matching NGINX access-log entries:

```text
GET /task6-test-missing HTTP/1.1" 404 153
GET /task6-test-missing HTTP/1.1" 404 153
```

This confirms that:

1. NGINX generated the access logs.
2. Promtail collected the Nomad allocation logs.
3. Promtail forwarded the logs to Loki.
4. Loki stored and successfully queried the entries.

## 6. Configure Grafana

### Step 1: Open Grafana

Open the following address in your browser:

```text
http://localhost:3000
```

### Step 2: Log in

For this local demonstration environment, the configured credentials are:

```text
Username: admin
Password: admin
```

Change the default password if Grafana prompts you.

### Step 3: Add Loki as a data source

1. Open **Connections** in the Grafana sidebar.
2. Select **Data sources**.
3. Click **Add data source**.
4. Search for and select **Loki**.
5. In the connection URL field, enter:

```text
http://loki:3100
```

6. Click **Save & test**.

**Expected result:**

```text
Data source successfully connected.
```

The hostname `loki` is used because Grafana and Loki communicate through the Docker Compose network.

### Step 4: Query logs using Grafana Explore

1. Open **Explore** in the Grafana sidebar.
2. Select Loki as the data source.
3. Select **Code** mode in the query editor.
4. Enter this LogQL query:

```logql
{job="nginx", stream="stdout"} |= " 404 "
```

5. Set the time range to **Last 1 hour**.
6. Click **Run query**.

**Verified result:**

Grafana displayed the two NGINX HTTP 404 access-log entries generated during testing.

### Screenshot Evidence

The Grafana Explore screenshot is saved in the project at:

```text
docs/screenshots/grafana-loki-explore.png
```

This screenshot demonstrates the successful query and the returned HTTP 404 log entries.

## 7. Troubleshooting

### Problem 1: Docker container log directory was unavailable

**Problem:** The expected Docker container log directory was not accessible from the WSL environment.

**Resolution:** The implementation uses the Nomad allocation's stdout and stderr log files instead.

### Problem 2: Nomad allocation log directory

**Problem:** The active Nomad allocation log directory had to be identified before configuring Promtail.

**Resolution:** The allocation log directory was located under the Nomad client's temporary data directory. The relevant directory was mounted into Promtail as read-only.

### Problem 3: Grafana could not connect using localhost

**Problem:** Using `localhost:3100` in Grafana would refer to the Grafana container itself rather than the Loki service.

**Resolution:** The Loki data source was configured with the Docker Compose service hostname:

```text
http://loki:3100
```

### Problem 4: Loki log query endpoint

**Problem:** A log-stream query requires a time range.

**Resolution:** The `/loki/api/v1/query_range` API was used with start and end timestamps to retrieve log entries.

## 8. Known Limitations

1. The current Promtail configuration references a specific Nomad client data directory.
2. The current Promtail labels reference a specific Nomad allocation ID.
3. If Nomad recreates the allocation or its data directory changes, the Promtail mount and scrape configuration must be updated.
4. Grafana uses demonstration credentials and local storage. These settings are not suitable for production without additional security and persistence considerations.
5. This is a single-node demonstration environment using filesystem storage and in-memory ring coordination.

## 9. Stop the Monitoring Stack

To stop the monitoring services while retaining their persistent Docker volumes, run:

```bash
docker compose -f monitoring/docker-compose.yaml down
```

To start them again:

```bash
docker compose -f monitoring/docker-compose.yaml up -d
```

To remove the stack and its persistent volumes, use:

```bash
docker compose -f monitoring/docker-compose.yaml down -v
```

**Warning:** The `-v` option deletes the monitoring stack's stored data, including Loki and Grafana data.
