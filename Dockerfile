FROM python:slim

RUN pip install --no-cache-dir --upgrade pip \
 && pip install --no-cache-dir ansible

ENV ANSIBLE_FORCE_COLOR=1
WORKDIR /ansible
