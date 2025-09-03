# jetson-system-metrics

Collection of re-usable docker containers for collecting and displaying system metrics

Uses Telegraf, InfluxDB2 and Grafana to collect, store and display metrics respectively
Uses jtop to independently log all available data to a file

## Setup

### Clean all previous data

```sh
cd outputs
sudo clear-data.sh --delete
```

### Update Usernames, Passwords & Tokens

```sh
nano .env
nano grafana/provisioning/datasources/influxdb2.yaml
```

## Build & Run

```sh
docker compose build
docker compose up
```