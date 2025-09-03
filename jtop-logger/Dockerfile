FROM nvcr.io/nvidia/l4t-base:r36.2.0

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1

ARG WDIR=/system-metrics/jtop-logger
ARG JTOP_LOG_DIR

# Set working directory
WORKDIR ${WDIR}

# System deps
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        python3 python3-pip && \
    apt-get clean

# Python deps
COPY requirements.txt requirements.txt
RUN pip3 install --upgrade pip
RUN pip3 install -r requirements.txt
RUN rm requirements.txt

COPY ./jtop-logger.py ${WDIR}/

# Create output directory
RUN mkdir -p ${JTOP_LOG_DIR}

CMD [ "python3", "jtop-logger.py" ]
