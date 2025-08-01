#!/bin/bash

# Ignore specific signals
trap '' TERM HUP INT

VERBOSE=false
HOSTNAME_SET=false
IP_SET=false
HOSTENTRY_SET=false

# Function to log and optionally echo
log_msg() {
  local msg="$1"
  logger "$msg"
  $VERBOSE && echo "$msg"
}

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    -verbose)
      VERBOSE=true
      ;;
    -name)
      NEW_NAME="$2"
      HOSTNAME_SET=true
      shift
      ;;
    -ip)
      NEW_IP="$2"
      IP_SET=true
      shift
      ;;
    -hostentry)
      ENTRY_NAME="$2"
      ENTRY_IP="$3"
      HOSTENTRY_SET=true
      shift 2
      ;;
    *)
      echo "Unknown argument: $1"
      exit 1
      ;;
  esac
  shift
done

#Setting hostname 
if $HOSTNAME_SET; then
  CURRENT_HOSTNAME=$(hostname)
  if [[ "$CURRENT_HOSTNAME" != "$NEW_NAME" ]]; then
    echo "$NEW_NAME" > /etc/hostname
    hostnamectl set-hostname "$NEW_NAME"
    sed -i "s/127.0.1.1.*/127.0.1.1\t$NEW_NAME/" /etc/hosts
    log_msg "Hostname changed from $CURRENT_HOSTNAME to $NEW_NAME"
  else
    $VERBOSE && echo "Hostname already set to $NEW_NAME"
  fi
fi

#Setting IP address 
if $IP_SET; then
  NETPLAN_FILE=$(find /etc/netplan -name '*.yaml')
  CURRENT_IP=$(ip -4 addr show | grep -oP 'inet \K[\d.]+')
  if [[ "$CURRENT_IP" != "$NEW_IP" ]]; then
    sed -i "s/address: .*/address: [$NEW_IP]\/24/" "$NETPLAN_FILE"
    netplan apply
    sed -i "/127.0.1.1/c\\$NEW_IP\t$(hostname)" /etc/hosts
    log_msg "IP address changed to $NEW_IP"
  else
    $VERBOSE && echo "IP already set to $NEW_IP"
  fi
fi

#Setting Host Entry

if $HOSTENTRY_SET; then
  grep -q "$ENTRY_IP[[:space:]]\+$ENTRY_NAME" /etc/hosts
  if [[ $? -ne 0 ]]; then
    echo "$ENTRY_IP $ENTRY_NAME" >> /etc/hosts
    log_msg "Added host entry: $ENTRY_NAME -> $ENTRY_IP"
  else
    $VERBOSE && echo "Host entry for $ENTRY_NAME already exists"
  fi
fi

