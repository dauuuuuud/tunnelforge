#!/usr/bin/env bats

load test_helper

# ── config_get ──

@test "config_get: returns existing value" {
    CONFIG[SSH_DEFAULT_PORT]="22"
    run config_get SSH_DEFAULT_PORT
    [ "$output" = "22" ]
}

@test "config_get: returns default when key missing" {
    unset 'CONFIG[NONEXISTENT_KEY]' 2>/dev/null || true
    run config_get NONEXISTENT_KEY "fallback"
    [ "$output" = "fallback" ]
}

@test "config_get: returns empty when key missing and no default" {
    unset 'CONFIG[NONEXISTENT_KEY]' 2>/dev/null || true
    run config_get NONEXISTENT_KEY
    [ "$output" = "" ]
}

@test "config_get: returns value even when default provided" {
    CONFIG[LOG_LEVEL]="debug"
    run config_get LOG_LEVEL "info"
    [ "$output" = "debug" ]
}

@test "config_get: returns value with spaces" {
    CONFIG[TEST_KEY]="hello world"
    run config_get TEST_KEY
    [ "$output" = "hello world" ]
}

# ── config_set ──

@test "config_set: sets a new key" {
    config_set "NEW_KEY" "new_value"
    run config_get "NEW_KEY"
    [ "$output" = "new_value" ]
}

@test "config_set: overwrites existing key" {
    CONFIG[LOG_LEVEL]="info"
    config_set "LOG_LEVEL" "debug"
    run config_get "LOG_LEVEL"
    [ "$output" = "debug" ]
}

@test "config_set: handles empty value" {
    config_set "EMPTY_KEY" ""
    result="${CONFIG[EMPTY_KEY]}"
    [ "$result" = "" ]
}

@test "config_set: handles value with special characters" {
    config_set "SPECIAL_KEY" "value=with=equals"
    run config_get "SPECIAL_KEY"
    [ "$output" = "value=with=equals" ]
}

@test "config_set then config_get roundtrip" {
    config_set "ROUNDTRIP" "test_value_123"
    run config_get "ROUNDTRIP"
    [ "$output" = "test_value_123" ]
}
