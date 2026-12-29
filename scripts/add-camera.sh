#!/usr/bin/env bash
# Add (or replace, by name) one camera in the TV's list. The address stays on the TV only.
#
#   TV=192.168.x.y:5555 scripts/add-camera.sh "Front gate" "rtsp://USER:PASS@IP:554/PATH"
#   TV=192.168.x.y:5555 scripts/add-camera.sh "Console" "hdmi://1"
#   TV=192.168.x.y:5555 scripts/add-camera.sh --clear
set -euo pipefail
: "${TV:?set TV=<tv-ip>:5555}"
# adb hands its arguments to a shell on the TV, so quote them: camera addresses often
# contain & and passwords can contain any character.
quote() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"; }
SVC="am broadcast -n com.camfloat.hdmi/.ControlReceiver -a com.camfloat.hdmi"
if [ "${1:-}" = "--clear" ]; then
  adb -s "$TV" shell "$SVC.CLEAR_CAMERAS" >/dev/null
  echo "Camera list cleared."
  exit 0
fi
NAME="${1:?camera name}"
URL="${2:?camera url (rtsp://... or hdmi://N)}"
adb -s "$TV" shell "$SVC.ADD_CAMERA --es name $(quote "$NAME") --es url $(quote "$URL")" >/dev/null
echo "Added \"$NAME\"."
