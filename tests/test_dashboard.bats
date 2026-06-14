#!/usr/bin/env bats

load test_helper

# ── _sparkline ──

@test "_sparkline: empty input produces no output" {
    run _sparkline
    [ "$output" = "" ]
}

@test "_sparkline: all zeros produce lowest bars" {
    run _sparkline 0 0 0
    [ "$output" = "▁▁▁" ]
}

@test "_sparkline: single max value" {
    run _sparkline 100
    [ "$output" = "█" ]
}

@test "_sparkline: equal values all produce max bar" {
    run _sparkline 50 50 50
    [ "$output" = "███" ]
}

@test "_sparkline: ascending values produce ascending bars" {
    result=$(_sparkline 0 25 50 75 100)
    first_char="${result:0:1}"
    last_char="${result:4:1}"
    [ "$first_char" = "▁" ]
    [ "$last_char" = "█" ]
}

@test "_sparkline: two values, min and max" {
    run _sparkline 0 100
    [ "$output" = "▁█" ]
}

@test "_sparkline: produces correct length" {
    result=$(_sparkline 1 2 3 4 5)
    # Each sparkline char is 3 bytes in UTF-8
    char_count=$(echo -n "$result" | wc -m)
    [ "$char_count" -eq 5 ]
}

# ── _dash_box_top ──

@test "_dash_box_top: width 4 produces ╔══╗" {
    run _dash_box_top 4
    [ "$output" = "╔══╗" ]
}

@test "_dash_box_top: width 6 produces ╔════╗" {
    run _dash_box_top 6
    [ "$output" = "╔════╗" ]
}

@test "_dash_box_top: width 2 produces ╔╗" {
    run _dash_box_top 2
    [ "$output" = "╔╗" ]
}

# ── _dash_box_bottom ──

@test "_dash_box_bottom: width 4 produces ╚══╝" {
    run _dash_box_bottom 4
    [ "$output" = "╚══╝" ]
}

@test "_dash_box_bottom: width 6 produces ╚════╝" {
    run _dash_box_bottom 6
    [ "$output" = "╚════╝" ]
}

# ── _dash_box_mid ──

@test "_dash_box_mid: width 4 produces ╠══╣" {
    run _dash_box_mid 4
    [ "$output" = "╠══╣" ]
}

@test "_dash_box_mid: width 6 produces ╠════╣" {
    run _dash_box_mid 6
    [ "$output" = "╠════╣" ]
}

# ── _get_ns_timestamp ──

@test "_get_ns_timestamp: returns a numeric value" {
    run _get_ns_timestamp
    [[ "$output" =~ ^[0-9]+$ ]]
}

@test "_get_ns_timestamp: returns a value > 0" {
    result=$(_get_ns_timestamp)
    [ "$result" -gt 0 ]
}

@test "_get_ns_timestamp: two calls produce increasing values" {
    ts1=$(_get_ns_timestamp)
    ts2=$(_get_ns_timestamp)
    [ "$ts2" -ge "$ts1" ]
}
