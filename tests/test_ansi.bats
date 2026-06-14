#!/usr/bin/env bats

load test_helper

# ── _strip_ansi_v ──

@test "_strip_ansi_v: strips color codes" {
    local result=""
    _strip_ansi_v result $'\033[0;31mhello\033[0m'
    [ "$result" = "hello" ]
}

@test "_strip_ansi_v: preserves plain text" {
    local result=""
    _strip_ansi_v result "no ansi here"
    [ "$result" = "no ansi here" ]
}

@test "_strip_ansi_v: strips bold codes" {
    local result=""
    _strip_ansi_v result $'\033[1mBOLD\033[0m text'
    [ "$result" = "BOLD text" ]
}

@test "_strip_ansi_v: strips multiple sequences" {
    local result=""
    _strip_ansi_v result $'\033[31mred\033[0m and \033[32mgreen\033[0m'
    [ "$result" = "red and green" ]
}

@test "_strip_ansi_v: handles empty string" {
    local result=""
    _strip_ansi_v result ""
    [ "$result" = "" ]
}

@test "_strip_ansi_v: strips complex color like 1;31m" {
    local result=""
    _strip_ansi_v result $'\033[1;31mERROR\033[0m'
    [ "$result" = "ERROR" ]
}

@test "_strip_ansi_v: strips background colors" {
    local result=""
    _strip_ansi_v result $'\033[41mhighlight\033[0m'
    [ "$result" = "highlight" ]
}

@test "_strip_ansi_v: handles ESC( sequences" {
    local result=""
    _strip_ansi_v result $'\033(Btext'
    [ "$result" = "text" ]
}

# ── _strip_ansi (wrapper) ──

@test "_strip_ansi: strips ANSI from input" {
    run _strip_ansi $'\033[0;34mblue\033[0m'
    [ "$output" = "blue" ]
}

@test "_strip_ansi: returns plain text unchanged" {
    run _strip_ansi "plain"
    [ "$output" = "plain" ]
}

@test "_strip_ansi: handles empty input" {
    run _strip_ansi ""
    [ "$output" = "" ]
}
