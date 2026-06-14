#!/usr/bin/env bats

load test_helper

# ── _get_log_level_num ──

@test "_get_log_level_num: debug = 0" {
    run _get_log_level_num debug
    [ "$output" = "0" ]
}

@test "_get_log_level_num: info = 1" {
    run _get_log_level_num info
    [ "$output" = "1" ]
}

@test "_get_log_level_num: success = 2" {
    run _get_log_level_num success
    [ "$output" = "2" ]
}

@test "_get_log_level_num: warn = 3" {
    run _get_log_level_num warn
    [ "$output" = "3" ]
}

@test "_get_log_level_num: error = 4" {
    run _get_log_level_num error
    [ "$output" = "4" ]
}

@test "_get_log_level_num: unknown defaults to 1" {
    run _get_log_level_num unknown_level
    [ "$output" = "1" ]
}

@test "_get_log_level_num: empty defaults to info (1)" {
    run _get_log_level_num ""
    [ "$output" = "1" ]
}

# ── _should_log ──

@test "_should_log: error logs when level is info" {
    CONFIG[LOG_LEVEL]="info"
    run _should_log error
    [ "$status" -eq 0 ]
}

@test "_should_log: warn logs when level is info" {
    CONFIG[LOG_LEVEL]="info"
    run _should_log warn
    [ "$status" -eq 0 ]
}

@test "_should_log: info logs when level is info" {
    CONFIG[LOG_LEVEL]="info"
    run _should_log info
    [ "$status" -eq 0 ]
}

@test "_should_log: debug does NOT log when level is info" {
    CONFIG[LOG_LEVEL]="info"
    run _should_log debug
    [ "$status" -eq 1 ]
}

@test "_should_log: debug logs when level is debug" {
    CONFIG[LOG_LEVEL]="debug"
    run _should_log debug
    [ "$status" -eq 0 ]
}

@test "_should_log: info does NOT log when level is error" {
    CONFIG[LOG_LEVEL]="error"
    run _should_log info
    [ "$status" -eq 1 ]
}

@test "_should_log: error logs when level is error" {
    CONFIG[LOG_LEVEL]="error"
    run _should_log error
    [ "$status" -eq 0 ]
}

# ── log_json ──

@test "log_json: produces valid JSON structure" {
    run log_json "info" "test message"
    [[ "$output" == '{"timestamp":"'*'","level":"info","app":"tunnelforge","message":"test message"}' ]]
}

@test "log_json: escapes double quotes in message" {
    run log_json "warn" 'say "hello"'
    [[ "$output" == *'"message":"say \"hello\""'* ]]
}

@test "log_json: escapes backslashes" {
    run log_json "error" 'path\\to\\file'
    [[ "$output" == *'path\\\\to\\\\file'* ]]
}

@test "log_json: handles empty message" {
    run log_json "debug" ""
    [[ "$output" == '{"timestamp":"'*'","level":"debug","app":"tunnelforge","message":""}' ]]
}

@test "log_json: preserves level field" {
    run log_json "error" "something broke"
    [[ "$output" == *'"level":"error"'* ]]
}

@test "log_json: timestamp is ISO 8601 UTC" {
    run log_json "info" "test"
    # Match pattern: YYYY-MM-DDTHH:MM:SSZ
    [[ "$output" =~ \"timestamp\":\"[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z\" ]]
}
