#!/bin/bash
# net.sh list | toggle on|off | up UUID | down UUID | hotspot | settings
#   list -> N|enabled|connectivity   C|kind|active|uuid|hex(name)   H|uuid|hex(ssid)|hex(password)|active   AP|yes
tohex() { printf '%s' "$1" | od -An -tx1 | tr -d ' \n'; }
get() { timeout 3 nmcli --escape no -s -g "$1" connection show uuid "$2" 2>/dev/null; }
wifidev() { nmcli -t -f DEVICE,TYPE device 2>/dev/null | awk -F: '$2=="wifi"{print $1; exit}'; }
result() { if out=$("$@" 2>&1); then echo ok; else echo "fail|$(printf '%s' "$out" | tail -n1)"; fi; }

. "$(dirname "$0")/psk.sh"

case $1 in
  list)
    command -v nmcli >/dev/null || { echo missing; exit 0; }
    echo "N|$(timeout 3 nmcli networking)|$(timeout 3 nmcli networking connectivity)"
    timeout 5 nmcli -t --escape no -f UUID,TYPE,ACTIVE,NAME connection show 2>/dev/null | while IFS=: read -r uuid type active name; do
      case $type in
        802-3-ethernet) kind=wired ;;
        vpn|wireguard) kind=vpn ;;
        bluetooth) kind=bt ;;
        802-11-wireless)
          if [ "$(get 802-11-wireless.mode "$uuid")" = ap ]; then
            echo "H|$uuid|$(tohex "$(get 802-11-wireless.ssid "$uuid")")|$(tohex "$(get 802-11-wireless-security.psk "$uuid")")|$active"
            continue
          fi
          kind=wifi; [ "$active" = yes ] || continue ;;
        *) continue ;;
      esac
      echo "C|$kind|$active|$uuid|$(tohex "$name")"
    done
    ifc=$(wifidev); [ -n "$ifc" ] && [ "$(nmcli -g WIFI-PROPERTIES.AP device show "$ifc" 2>/dev/null)" = yes ] && echo "AP|yes" ;;
  toggle) nmcli networking "$2" ;;
  up) result nmcli -w 30 connection up uuid "$2" ;;
  hotup) nmcli radio wifi on; sleep 2; result nmcli -w 30 connection up uuid "$2" ;;
  down) result nmcli -w 15 connection down uuid "$2" ;;
  hotspot) nmcli radio wifi on; sleep 2; ifc=$(wifidev); result nmcli -w 30 device wifi hotspot ifname "$ifc" ;;
  password)
    pw=$(kdialog --title "Hotspot" --password "New hotspot password (8 to 63 characters)") || exit 0
    [ ${#pw} -ge 8 ] && [ ${#pw} -le 63 ] || { say "The password needs 8 to 63 characters"; exit 0; }
    if set_psk "$2" "$pw"; then say "Hotspot password changed. Restart the hotspot to use it."; else say "Could not change the password"; fi ;;
  rename)
    name=$(kdialog --title "Hotspot" --inputbox "Hotspot name" "$(get 802-11-wireless.ssid "$2")") || exit 0
    [ -n "$name" ] && nmcli connection modify uuid "$2" 802-11-wireless.ssid "$name" ;;
  settings)
    kcm=$(kcmshell6 --list 2>/dev/null | awk '{print $1}' | grep -m1 -x 'kcm_networkmanagement')
    if [ -n "$kcm" ]; then setsid -f kcmshell6 "$kcm" >/dev/null 2>&1
    elif command -v nm-connection-editor >/dev/null; then setsid -f nm-connection-editor >/dev/null 2>&1
    else setsid -f systemsettings >/dev/null 2>&1
    fi ;;
esac
