#!/bin/bash

# copy envs to system
printenv | sed 's/^\(.*\)$/\1/' >> /etc/environment
exec "$@"

# set timezone
export DEBCONF_NONINTERACTIVE_SEEN=true DEBIAN_FRONTEND=noninteractive
dpkg-reconfigure tzdata

chmod 777 $OUTPUT_DIR

cron -f -l 2
