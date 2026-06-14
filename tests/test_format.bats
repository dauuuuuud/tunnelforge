#!/usr/bin/env bats

load test_helper

# ── format_bytes ──

@test "format_bytes: 0 bytes" {
    run format_bytes 0
    [ "$output" = "0 B" ]
}

@test "format_bytes: 512 bytes" {
    run format_bytes 512
    [ "$output" = "512 B" ]
}

@test "format_bytes: 1023 bytes" {
    run format_bytes 1023
    [ "$output" = "1023 B" ]
}

@test "format_bytes: 1024 bytes = 1.0 KB" {
    run format_bytes 1024
    [ "$output" = "1.0 KB" ]
}

@test "format_bytes: 1536 bytes = 1.5 KB" {
    run format_bytes 1536
    [ "$output" = "1.5 KB" ]
}

@test "format_bytes: 1048576 bytes = 1.0 MB" {
    run format_bytes 1048576
    [ "$output" = "1.0 MB" ]
}

@test "format_bytes: 1572864 bytes = 1.5 MB" {
    run format_bytes 1572864
    [ "$output" = "1.5 MB" ]
}

@test "format_bytes: 1073741824 bytes = 1.00 GB" {
    run format_bytes 1073741824
    [ "$output" = "1.00 GB" ]
}

@test "format_bytes: 2147483648 bytes = 2.00 GB" {
    run format_bytes 2147483648
    [ "$output" = "2.00 GB" ]
}

@test "format_bytes: non-numeric defaults to 0" {
    run format_bytes "abc"
    [ "$output" = "0 B" ]
}

@test "format_bytes: empty defaults to 0" {
    run format_bytes ""
    [ "$output" = "0 B" ]
}

# ── format_duration ──

@test "format_duration: 0 seconds" {
    run format_duration 0
    [ "$output" = "0s" ]
}

@test "format_duration: 30 seconds" {
    run format_duration 30
    [ "$output" = "30s" ]
}

@test "format_duration: 59 seconds" {
    run format_duration 59
    [ "$output" = "59s" ]
}

@test "format_duration: 60 seconds = 1m 0s" {
    run format_duration 60
    [ "$output" = "1m 0s" ]
}

@test "format_duration: 90 seconds = 1m 30s" {
    run format_duration 90
    [ "$output" = "1m 30s" ]
}

@test "format_duration: 3600 seconds = 1h 0m 0s" {
    run format_duration 3600
    [ "$output" = "1h 0m 0s" ]
}

@test "format_duration: 3661 seconds = 1h 1m 1s" {
    run format_duration 3661
    [ "$output" = "1h 1m 1s" ]
}

@test "format_duration: 86400 seconds = 1d 0h 0m" {
    run format_duration 86400
    [ "$output" = "1d 0h 0m" ]
}

@test "format_duration: 90061 seconds = 1d 1h 1m" {
    run format_duration 90061
    [ "$output" = "1d 1h 1m" ]
}

@test "format_duration: non-numeric defaults to 0s" {
    run format_duration "abc"
    [ "$output" = "0s" ]
}

@test "format_duration: empty defaults to 0s" {
    run format_duration ""
    [ "$output" = "0s" ]
}
