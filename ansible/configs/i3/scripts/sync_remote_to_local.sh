#!/usr/bin/env bash

# When we dock our system after coming back from working in the field, we should sync our systems

rsync \
    -arv \
    --no-group \
--progress \
    jared@192.168.1.3:/home/jared/Documents/sync_station/* \
    $HOME/Projects/
