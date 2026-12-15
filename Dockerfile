FROM python:slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends openssh-client \
 && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir --upgrade pip \
 && pip install --no-cache-dir ansible

ENV ANSIBLE_FORCE_COLOR=1
WORKDIR /ansible
