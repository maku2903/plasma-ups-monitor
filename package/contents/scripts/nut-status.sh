#!/usr/bin/env sh
set -eu

UPS_NAME="${1:-eaton@localhost}"
LAST_ONBATT_FILE="/var/lib/ups/last-onbatt-epoch"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/plasma-ups-monitor"
LOCAL_LAST_ONBATT_FILE="${STATE_DIR}/last-onbatt-epoch"
LOCAL_PREV_ONBATT_FILE="${STATE_DIR}/previous-onbatt"

json_escape() {
    printf '%s\n' "$1" | awk '{
        if (NR > 1) printf "\\n"
        gsub(/\\/, "\\\\\\\\")
        gsub(/"/, "\\\"")
        gsub(/\b/, "\\b")
        gsub(/\f/, "\\f")
        gsub(/\t/, "\\t")
        gsub(/\r/, "\\r")
        printf "%s", $0
    }'
}

json_number_or_null() {
    printf '%s\n' "${1-}" | LC_ALL=C awk '
        /^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)([eE][+-]?[0-9]+)?$/ {
            number = sprintf("%.15g", $0 + 0)
        }
        END {
            printf "%s", number ~ /^-?[0-9]/ ? number : "null"
        }
    '
}

read_first_existing_timestamp() {
    for candidate in "$LOCAL_LAST_ONBATT_FILE" "$LAST_ONBATT_FILE"; do
        if [ -r "$candidate" ]; then
            timestamp="$(tr -cd '0-9' < "$candidate" | head -c 16)"
            if [ -n "$timestamp" ]; then
                printf '%s' "$timestamp"
                return 0
            fi
        fi
    done
    return 1
}

if ! output="$(upsc "$UPS_NAME" 2>&1)"; then
    err="$(json_escape "$output")"
    printf '{'
    printf '"ok":false,'
    printf '"upsName":"%s",' "$(json_escape "$UPS_NAME")"
    printf '"error":"%s"' "$err"
    printf '}\n'
    exit 0
fi

get_value() {
    printf '%s\n' "$output" | awk -v prefix="$1: " 'index($0, prefix) == 1 {
        print substr($0, length(prefix) + 1)
        exit
    }'
}

status="$(get_value 'ups.status')"
model="$(get_value 'ups.model')"
charge="$(get_value 'battery.charge')"
watts="$(get_value 'ups.realpower')"
input_voltage="$(get_value 'input.voltage')"
voltage="$(json_number_or_null "$(get_value 'output.voltage')")"
output_voltage_nominal=false
runtime="$(get_value 'battery.runtime')"
load="$(get_value 'ups.load')"
alarm="$(get_value 'ups.alarm')"
battery_status="$(get_value 'battery.status')"
charger_status="$(get_value 'battery.charger.status')"
test_result="$(get_value 'ups.test.result')"
last_onbatt=""
last_onbatt_epoch=""
previous_onbatt=false

if [ "$voltage" = null ]; then
    voltage="$(json_number_or_null "$(get_value 'output.voltage.nominal')")"
    if [ "$voltage" != null ]; then
        output_voltage_nominal=true
    fi
fi

on_battery=false
case "$status" in
    *OB*)
        on_battery=true
        ;;
esac

mkdir -p "$STATE_DIR"

if [ -r "$LOCAL_PREV_ONBATT_FILE" ] && [ "$(cat "$LOCAL_PREV_ONBATT_FILE" 2>/dev/null)" = "true" ]; then
    previous_onbatt=true
fi

if [ "$on_battery" = true ] && [ "$previous_onbatt" != true ]; then
    date +%s > "$LOCAL_LAST_ONBATT_FILE"
fi

if [ "$on_battery" = true ]; then
    printf 'true' > "$LOCAL_PREV_ONBATT_FILE"
else
    printf 'false' > "$LOCAL_PREV_ONBATT_FILE"
fi

if last_onbatt_epoch="$(read_first_existing_timestamp)"; then
    last_onbatt="$(date -d "@$last_onbatt_epoch" '+%Y-%m-%d %H:%M:%S' 2>/dev/null || true)"
fi

printf '{'
printf '"ok":true,'
printf '"upsName":"%s",' "$(json_escape "$UPS_NAME")"
printf '"model":"%s",' "$(json_escape "$model")"
printf '"status":"%s",' "$(json_escape "$status")"
printf '"onBattery":%s,' "$on_battery"
printf '"batteryPercent":'
json_number_or_null "$charge"
printf ','
printf '"powerWatts":'
json_number_or_null "$watts"
printf ','
printf '"inputVoltage":'
json_number_or_null "$input_voltage"
printf ','
printf '"outputVoltage":%s,' "$voltage"
printf '"outputVoltageIsNominal":%s,' "$output_voltage_nominal"
printf '"runtimeSeconds":'
json_number_or_null "$runtime"
printf ','
printf '"loadPercent":'
json_number_or_null "$load"
printf ','
printf '"alarm":"%s",' "$(json_escape "$alarm")"
printf '"batteryStatus":"%s",' "$(json_escape "$battery_status")"
printf '"chargerStatus":"%s",' "$(json_escape "$charger_status")"
printf '"testResult":"%s",' "$(json_escape "$test_result")"
printf '"lastPowerLoss":"%s",' "$(json_escape "$last_onbatt")"
printf '"error":""'
printf '}\n'
