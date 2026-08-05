#!/usr/bin/env bash

doris_component_script() {
    local component="$1"
    local action="$2"
    printf '%s/bin/%s_%s.sh\n' "$(doris_component_home "$component")" "$action" "$component"
}

doris_start_component() {
    local component="$1"
    shift
    local start_script

    start_script="$(doris_component_script "$component" start)"
    if [[ ! -x "$start_script" ]]; then
        echo "missing executable: $start_script" >&2
        return 1
    fi

    echo "Starting Doris $(printf '%s' "$component" | tr '[:lower:]' '[:upper:]')"
    if [[ "$#" -eq 0 ]]; then
        "$start_script" --daemon
    else
        "$start_script" "$@"
    fi
}

doris_stop_component() {
    local component="$1"
    shift
    local stop_script

    stop_script="$(doris_component_script "$component" stop)"
    if [[ ! -x "$stop_script" ]]; then
        echo "missing executable: $stop_script" >&2
        return 1
    fi

    echo "Stopping Doris $(printf '%s' "$component" | tr '[:lower:]' '[:upper:]')"
    "$stop_script" "$@"
}

doris_component_pids() {
    local component="$1"
    local home_dir
    local pid_file

    home_dir="$(doris_component_home "$component")"
    pid_file="$home_dir/bin/${component}.pid"

    {
        if [[ -f "$pid_file" ]]; then
            local pid
            pid="$(cat "$pid_file" 2>/dev/null || true)"
            if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
                printf '%s\n' "$pid"
            fi
        fi

        if command -v pgrep >/dev/null 2>&1; then
            case "$component" in
                fe) pgrep -f 'org.apache.doris.DorisFE' 2>/dev/null || true ;;
                be) pgrep -f "$home_dir/lib/doris_be" 2>/dev/null || true ;;
            esac
        fi
    } | awk '!seen[$0]++'
}

doris_port_state() {
    local port="$1"

    if command -v lsof >/dev/null 2>&1; then
        if lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1; then
            printf 'listening'
        else
            printf 'closed'
        fi
    else
        printf 'unknown'
    fi
}

doris_status_component() {
    local component="$1"
    local conf_file
    local pids
    local primary_port
    local primary_name
    local port_state

    conf_file="$(doris_component_home "$component")/conf/${component}.conf"
    pids="$(doris_component_pids "$component" | paste -sd, -)"

    case "$component" in
        fe)
            primary_name='query'
            primary_port="$(doris_conf_get "$conf_file" query_port '9030')"
            ;;
        be)
            primary_name='heartbeat'
            primary_port="$(doris_conf_get "$conf_file" heartbeat_service_port '9050')"
            ;;
    esac

    port_state="$(doris_port_state "$primary_port")"

    if [[ -n "$pids" || "$port_state" == 'listening' ]]; then
        if [[ -z "$pids" ]]; then
            pids='untracked'
        fi
        printf 'Doris %-2s running  pid=%s  %s=%s (%s)\n' \
            "$(printf '%s' "$component" | tr '[:lower:]' '[:upper:]')" "$pids" \
            "$primary_name" "$primary_port" "$port_state"
    else
        printf 'Doris %-2s stopped  %s=%s (%s)\n' \
            "$(printf '%s' "$component" | tr '[:lower:]' '[:upper:]')" \
            "$primary_name" "$primary_port" "$port_state"
    fi
}
