#!/usr/bin/env bash
set -euo pipefail

root=$(dirname -- "$(dirname -- "$(readlink -f -- "$0")")")
cd -- "$root/src"
python="$root/.venv/bin/python"
action=${1:-}
scope=${2:-demo}
ctl=(systemctl --user)
fail() { echo "$*" >&2; exit 1; }

case "$scope" in
    server|receiver) roles=("$scope") ;;
    demo) roles=(server receiver) ;;
    *) fail "Use server, receiver or demo." ;;
esac
case "$action" in
    start|stop|restart|enable|disable|status) ;;
    *) fail "Usage: manage.sh start|stop|restart|enable|disable|status [server|receiver|demo]" ;;
esac

if [[ $action == start || $action == restart || $action == enable ]]; then
    [[ -x "$python" ]] || fail "Set up .venv first. See README.md."
    "$python" -B - "${roles[@]}" <<'PY'
import sys
from hotel_b.config import endpoint
try:
    for role in sys.argv[1:]:
        endpoint(role)
except ValueError as exc:
    raise SystemExit(str(exc)) from None
PY
fi

# A transient user service runs only for this session. Install a permanent
# user unit only when enabling automatic startup on a deployment machine.
install_unit() {
    local file="$root/runtime/$unit"
    local dir=${PWD//%/%%} exe=${python//%/%%}
    [[ $root != *$'\n'* && $root != *'"'* && $root != *'\'* ]] || fail "Unsupported project path."
    mkdir -p -- "$root/runtime"
    cat > "$file" <<EOF
[Unit]
Description=Hotel B $role

[Service]
WorkingDirectory=$dir
ExecStart=":$exe" -B -m $module
Restart=on-failure
RestartSec=3
UMask=0077

[Install]
WantedBy=default.target
EOF
    systemd-analyze --user verify "$file"
    "${ctl[@]}" enable "$file"
    "${ctl[@]}" daemon-reload
}

for role in "${roles[@]}"; do
    unit="hotel-b-$role.service"
    module=hotel_b
    if [[ $role == receiver ]]; then module=hotel_b.receiver; fi
    current=$("${ctl[@]}" show -p WorkingDirectory --value "$unit")
    [[ -z "$current" || "$current" == "$PWD" ]] || fail "$unit belongs to $current"
    case "$action" in
        status)
            "${ctl[@]}" show "$unit" -p Id -p ActiveState -p UnitFileState -p MainPID
            continue ;;
        disable)
            if "${ctl[@]}" is-enabled --quiet "$unit" 2>/dev/null; then
                "${ctl[@]}" disable --now "$unit"
            fi
            continue ;;
        stop|restart|enable)
            if [[ -n "$current" ]]; then "${ctl[@]}" stop "$unit"; fi
            if [[ $action == stop ]]; then continue; fi ;;
    esac
    if [[ $action == enable ]]; then install_unit; fi
    if "${ctl[@]}" is-active --quiet "$unit"; then
        echo "$unit is running."
    elif "${ctl[@]}" is-enabled --quiet "$unit" 2>/dev/null; then
        "${ctl[@]}" start "$unit"
    else
        systemd-run --user --collect --unit="$unit" --working-directory="$PWD" \
            --property=Restart=on-failure --property=RestartSec=3 --property=UMask=0077 \
            "$python" -B -m "$module"
    fi
done

if [[ $action == enable ]]; then
    loginctl enable-linger "$(id -un)"
fi

if [[ $scope != receiver && ($action == start || $action == restart || $action == enable) ]]; then
    "$python" -B - "${3:-}" <<'PY'
import sys
import time
import webbrowser
from urllib.request import build_opener, ProxyHandler
from hotel_b.config import local_url

url = local_url()
client = build_opener(ProxyHandler({}))
for _ in range(30):
    try:
        with client.open(url + "/health", timeout=1) as response:
            if response.status == 200:
                print(url)
                if sys.argv[1] == "desktop":
                    webbrowser.open(url)
                break
    except OSError:
        pass
    time.sleep(0.2)
else:
    raise SystemExit("Check config/config.ini and journalctl --user -u hotel-b-server.service")
PY
fi
