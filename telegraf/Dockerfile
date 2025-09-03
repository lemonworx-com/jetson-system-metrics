FROM telegraf:1.35.2-alpine

COPY ./telegraf.conf        /etc/telegraf/

COPY ./influxdb2.conf       /etc/telegraf/telegraf.d/
COPY ./linux.conf           /etc/telegraf/telegraf.d/
COPY ./temperature.conf     /etc/telegraf/telegraf.d/
