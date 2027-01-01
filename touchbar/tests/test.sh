#!/bin/sh
# Runs the script against a fake /sys: bound, never answering, other device.
set -eu
script=$(dirname "$0")/../kintsugios-t2-touchbar
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
make() {
  rm -rf "$tmp/sys"; d=$tmp/sys/bus/usb/devices
  mkdir -p "$d/5-6" "$d/5-6:2.0" "$d/5-6:2.1" "$tmp/sys/bus/usb/drivers/appletbdrm"
  echo 05ac >"$d/5-6/idVendor"; echo "$1" >"$d/5-6/idProduct"
  echo 03 >"$d/5-6:2.0/bInterfaceClass"; echo 10 >"$d/5-6:2.1/bInterfaceClass"
  : >"$tmp/sys/bus/usb/drivers/appletbdrm/bind"
}
run() { SYSFS=$tmp/sys ATTEMPTS=2 DELAY=0 sh "$script"; }
bound() { cat "$tmp/sys/bus/usb/drivers/appletbdrm/bind"; }
make 8302; mkdir "$tmp/sys/bus/usb/devices/5-6:2.1/driver"
run; [ -z "$(bound)" ]
make 8302; if run; then exit 1; fi; [ "$(bound)" = 5-6:2.1 ]
make 9999; if run; then exit 1; fi; [ -z "$(bound)" ]
echo "all tests passed"
