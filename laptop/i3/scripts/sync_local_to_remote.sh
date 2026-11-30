#!/usr/bin/env bash

# When the power off option is selected, we should sync with our virtual machine inside of our network so we can securely access it

rsync -arv --progress $HOME/Projects/* jared@192.168.1.3:/home/jared/Documents/sync_station
