# set_psk UUID PASSWORD: the password goes to nmcli on standard input (printf is built into bash), never on a command line
set_psk() {
  printf 'set 802-11-wireless-security.psk %s\nsave persistent\nyes\nquit\n' "$2" | timeout 15 nmcli connection edit uuid "$1" >/dev/null 2>&1
  [ "$(nmcli --escape no -s -g 802-11-wireless-security.psk connection show uuid "$1" 2>/dev/null)" = "$2" ]
}
say() { notify-send "Kontrol Center" "$1" 2>/dev/null; }
