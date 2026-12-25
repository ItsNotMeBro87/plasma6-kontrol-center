#!/bin/bash
# kdeconnect.sh list | ring ID | sms ID | browse ID | pick ID | folder ID | send ID URL... | settings
S=org.kde.kdeconnect; P=/modules/kdeconnect/devices
command -v kdeconnect-cli >/dev/null || { echo missing; exit 0; }
prop() { timeout 2 busctl --user get-property $S "$1" "$2" "$3" 2>/dev/null | cut -d' ' -f2- | tr -d '"'; }

share() {   # $1 device, $2 file, folder or URL. A folder is zipped first.
  local t=$2
  if [ -d "$t" ]; then
    local out="${XDG_CACHE_HOME:-$HOME/.cache}/kontrol-center"; mkdir -p "$out"
    local z="$out/$(basename "$t").zip"; rm -f "$z"
    (cd "$(dirname "$t")" && if command -v zip >/dev/null; then zip -qr "$z" "$(basename "$t")"; else bsdtar -a -cf "$z" "$(basename "$t")"; fi) || return
    t=$z
  fi
  kdeconnect-cli -d "$1" --share "$t"
}

case $1 in
  list)
    kdeconnect-cli -a --id-name-only 2>/dev/null | while read -r id name; do
      [ -n "$id" ] || continue
      plugins=$(timeout 2 busctl --user call $S $P/$id $S.device loadedPlugins 2>/dev/null)
      bat=-1; chg=false; sig=-1
      case $plugins in *kdeconnect_battery*) bat=$(prop $P/$id/battery $S.device.battery charge); chg=$(prop $P/$id/battery $S.device.battery isCharging) ;; esac
      case $plugins in *kdeconnect_connectivity_report*) sig=$(prop $P/$id/connectivity_report $S.device.connectivity_report cellularNetworkStrength) ;; esac
      printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "$name" "$(prop $P/$id $S.device type)" "${bat:--1}" "$chg" "${sig:--1}" "$(echo "$plugins" | grep -oE 'kdeconnect_(share|findmyphone|sftp|sms)' | tr '\n' ' ')"
    done ;;
  ring) kdeconnect-cli -d "$2" --ring ;;
  sms) setsid -f kdeconnect-sms --device "$2" >/dev/null 2>&1 ;;
  browse)
    busctl --user call $S $P/$2/sftp $S.device.sftp startBrowsing >/dev/null 2>&1 || {
      busctl --user call $S $P/$2/sftp $S.device.sftp mountAndWait >/dev/null 2>&1
      m=$(busctl --user call $S $P/$2/sftp $S.device.sftp mountPoint 2>/dev/null | cut -d'"' -f2)
      [ -n "$m" ] && xdg-open "$m"; } ;;
  pick) kdialog --getopenfilename "$HOME" --multiple --separate-output | while read -r f; do share "$2" "$f"; done ;;
  folder) d=$(kdialog --getexistingdirectory "$HOME") && share "$2" "$d" ;;
  send)
    id=$2; shift 2
    for u in "$@"; do
      case $u in file://*) u=${u#file://}; u=$(printf '%b' "${u//%/\\x}") ;; esac
      share "$id" "$u"
    done ;;
  settings)
    # the settings module is missing or named differently on some versions: ask the system before opening it
    kcm=$(kcmshell6 --list 2>/dev/null | grep -i 'kdeconnect' | awk '{print $1}' | head -n1)
    if [ -n "$kcm" ]; then setsid -f kcmshell6 "$kcm" >/dev/null 2>&1
    elif command -v kdeconnect-app >/dev/null; then setsid -f kdeconnect-app >/dev/null 2>&1
    elif command -v kdeconnect-settings >/dev/null; then setsid -f kdeconnect-settings >/dev/null 2>&1
    else notify-send "Kontrol Center" "KDE Connect settings were not found"
    fi ;;
esac
