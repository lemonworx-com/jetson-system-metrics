FROM grafana/grafana:latest

ARG WDIR=/system-metrics/grafana

# Set working directory
WORKDIR ${WDIR}

# Copy provisioning sources
COPY ./provisioning/datasources   /etc/grafana/provisioning/datasources
COPY ./provisioning/dashboards    /etc/grafana/provisioning/dashboards

# Copy dashboard configs
COPY ./dashboards ${WDIR}/dashboards

# Copy grafana configs
COPY ./grafana.ini /etc/grafana/grafana.ini