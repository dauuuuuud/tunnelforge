#!/usr/bin/env bash
# test_helper.bash — source tunnelforge functions for unit testing
# Extracts pure functions without triggering side effects (traps, mktemp, etc.)

# Prevent the script from running its top-level side effects
# by sourcing only the function definitions we need.

export TERM=dumb
export NO_COLOR=1

# Minimal stubs for globals the functions depend on
declare -gA CONFIG=(
    [SSH_DEFAULT_USER]="root"
    [SSH_DEFAULT_PORT]="22"
    [SSH_DEFAULT_KEY]=""
    [LOG_LEVEL]="info"
    [LOG_JSON]="false"
)

declare -gA LOG_LEVELS=( [debug]=0 [info]=1 [success]=2 [warn]=3 [error]=4 )

readonly SPARK_CHARS=( "▁" "▂" "▃" "▄" "▅" "▆" "▇" "█" )

# Color vars (empty, as NO_COLOR is set)
RED='' GREEN='' YELLOW='' BLUE='' MAGENTA='' CYAN='' WHITE=''
BOLD='' BOLD_RED='' BOLD_GREEN='' BOLD_YELLOW='' BOLD_BLUE=''
BOLD_MAGENTA='' BOLD_CYAN='' BOLD_WHITE=''
BG_RED='' BG_GREEN='' BG_YELLOW='' BG_BLUE=''
DIM='' UNDERLINE='' REVERSE='' RESET=''
IS_TTY=false
APP_NAME_LOWER="tunnelforge"

# Temporary dirs for tests
TEST_TMP_DIR=$(mktemp -d "/tmp/tunnelforge-test.XXXXXX")
LOG_DIR="${TEST_TMP_DIR}/logs"
INSTALL_DIR="${TEST_TMP_DIR}/opt"
CONFIG_DIR="${TEST_TMP_DIR}/config"
PROFILES_DIR="${TEST_TMP_DIR}/profiles"
PID_DIR="${TEST_TMP_DIR}/pids"
DATA_DIR="${TEST_TMP_DIR}/data"
BACKUP_DIR="${TEST_TMP_DIR}/backups"
SSH_CONTROL_DIR="${TEST_TMP_DIR}/sockets"
BW_HISTORY_DIR="${TEST_TMP_DIR}/data/bandwidth"
RECONNECT_LOG_DIR="${TEST_TMP_DIR}/data/reconnects"
MAIN_CONFIG="${CONFIG_DIR}/tunnelforge.conf"

mkdir -p "$LOG_DIR" "$CONFIG_DIR" "$PROFILES_DIR" "$PID_DIR" \
         "$DATA_DIR" "$BACKUP_DIR" "$SSH_CONTROL_DIR" \
         "$BW_HISTORY_DIR" "$RECONNECT_LOG_DIR"

TMP_DIR="${TEST_TMP_DIR}/tmp"
mkdir -p "$TMP_DIR"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Extract and source individual functions from tunnelforge.sh
# We use sed to extract function bodies to avoid top-level side effects
_source_function() {
    local func_name="$1"
    local script="${SCRIPT_DIR}/tunnelforge.sh"
    # Use awk to extract the function definition
    eval "$(awk -v fname="$func_name" '
        $0 ~ "^"fname"\\(\\)" { found=1; depth=0 }
        found {
            for (i=1; i<=length($0); i++) {
                c = substr($0,i,1)
                if (c == "{") depth++
                if (c == "}") depth--
            }
            lines = lines $0 "\n"
            if (depth == 0 && found) { print lines; exit }
        }
    ' "$script")"
}

# Source all utility functions we want to test
_source_function validate_port
_source_function validate_ip
_source_function validate_ip6
_source_function validate_hostname
_source_function validate_profile_name
_source_function format_bytes
_source_function format_duration
_source_function _get_log_level_num
_source_function _should_log
_source_function log_json
_source_function config_get
_source_function config_set
_source_function _strip_ansi_v
_source_function _strip_ansi
_source_function _sparkline
_source_function _dash_box_top
_source_function _dash_box_bottom
_source_function _dash_box_mid
_source_function _get_ns_timestamp

# Cleanup on exit
_test_cleanup() {
    rm -rf "$TEST_TMP_DIR"
}
trap _test_cleanup EXIT
