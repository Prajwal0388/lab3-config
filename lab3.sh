#!/bin/bash

VERBOSE_FLAG=""
if [[ "$1" == "-verbose" ]]; then
  VERBOSE_FLAG="-verbose"
fi

# Send script and run on server1
scp configure-host.sh remoteadmin@server1-mgmt:/root/
ssh remoteadmin@server1-mgmt -- "/root/configure-host.sh $VERBOSE_FLAG -name loghost -ip 192.168.16.3 -hostentry webhost 192.168.16.4"

# Send script and run on server2
scp configure-host.sh remoteadmin@server2-mgmt:/root/
ssh remoteadmin@server2-mgmt -- "/root/configure-host.sh $VERBOSE_FLAG -name webhost -ip 192.168.16.4 -hostentry loghost 192.168.16.3"

# Update host entries on local VM
sudo ./configure-host.sh $VERBOSE_FLAG -hostentry loghost 192.168.16.3
sudo ./configure-host.sh $VERBOSE_FLAG -hostentry webhost 192.168.16.4

