#!/usr/bin/env bats

load test_helper

# ── validate_port ──

@test "validate_port: valid port 1" {
    run validate_port 1
    [ "$status" -eq 0 ]
}

@test "validate_port: valid port 22" {
    run validate_port 22
    [ "$status" -eq 0 ]
}

@test "validate_port: valid port 80" {
    run validate_port 80
    [ "$status" -eq 0 ]
}

@test "validate_port: valid port 443" {
    run validate_port 443
    [ "$status" -eq 0 ]
}

@test "validate_port: valid port 8080" {
    run validate_port 8080
    [ "$status" -eq 0 ]
}

@test "validate_port: valid port 65535" {
    run validate_port 65535
    [ "$status" -eq 0 ]
}

@test "validate_port: rejects 0" {
    run validate_port 0
    [ "$status" -eq 1 ]
}

@test "validate_port: rejects 65536" {
    run validate_port 65536
    [ "$status" -eq 1 ]
}

@test "validate_port: rejects negative" {
    run validate_port -1
    [ "$status" -eq 1 ]
}

@test "validate_port: rejects non-numeric" {
    run validate_port abc
    [ "$status" -eq 1 ]
}

@test "validate_port: rejects empty" {
    run validate_port ""
    [ "$status" -eq 1 ]
}

@test "validate_port: rejects mixed alphanumeric" {
    run validate_port 80a
    [ "$status" -eq 1 ]
}

# ── validate_ip ──

@test "validate_ip: valid 192.168.1.1" {
    run validate_ip "192.168.1.1"
    [ "$status" -eq 0 ]
}

@test "validate_ip: valid 0.0.0.0" {
    run validate_ip "0.0.0.0"
    [ "$status" -eq 0 ]
}

@test "validate_ip: valid 255.255.255.255" {
    run validate_ip "255.255.255.255"
    [ "$status" -eq 0 ]
}

@test "validate_ip: valid 127.0.0.1" {
    run validate_ip "127.0.0.1"
    [ "$status" -eq 0 ]
}

@test "validate_ip: valid 10.0.0.1" {
    run validate_ip "10.0.0.1"
    [ "$status" -eq 0 ]
}

@test "validate_ip: rejects octet > 255" {
    run validate_ip "256.1.1.1"
    [ "$status" -eq 1 ]
}

@test "validate_ip: rejects leading zeros (octal ambiguity)" {
    run validate_ip "192.168.01.1"
    [ "$status" -eq 1 ]
}

@test "validate_ip: rejects too few octets" {
    run validate_ip "192.168.1"
    [ "$status" -eq 1 ]
}

@test "validate_ip: rejects too many octets" {
    run validate_ip "192.168.1.1.1"
    [ "$status" -eq 1 ]
}

@test "validate_ip: rejects letters" {
    run validate_ip "abc.def.ghi.jkl"
    [ "$status" -eq 1 ]
}

@test "validate_ip: rejects empty" {
    run validate_ip ""
    [ "$status" -eq 1 ]
}

# ── validate_ip6 ──

@test "validate_ip6: valid ::1" {
    run validate_ip6 "::1"
    [ "$status" -eq 0 ]
}

@test "validate_ip6: valid full address" {
    run validate_ip6 "2001:0db8:85a3:0000:0000:8a2e:0370:7334"
    [ "$status" -eq 0 ]
}

@test "validate_ip6: valid shortened" {
    run validate_ip6 "2001:db8::1"
    [ "$status" -eq 0 ]
}

@test "validate_ip6: valid bracketed" {
    run validate_ip6 "[::1]"
    [ "$status" -eq 0 ]
}

@test "validate_ip6: valid bracketed full" {
    run validate_ip6 "[2001:db8::1]"
    [ "$status" -eq 0 ]
}

@test "validate_ip6: rejects double :: twice" {
    run validate_ip6 "2001::db8::1"
    [ "$status" -eq 1 ]
}

@test "validate_ip6: rejects plain hostname" {
    run validate_ip6 "example.com"
    [ "$status" -eq 1 ]
}

@test "validate_ip6: rejects empty" {
    run validate_ip6 ""
    [ "$status" -eq 1 ]
}

# ── validate_hostname ──

@test "validate_hostname: valid simple hostname" {
    run validate_hostname "myserver"
    [ "$status" -eq 0 ]
}

@test "validate_hostname: valid FQDN" {
    run validate_hostname "server.example.com"
    [ "$status" -eq 0 ]
}

@test "validate_hostname: valid with hyphens" {
    run validate_hostname "my-server-01"
    [ "$status" -eq 0 ]
}

@test "validate_hostname: valid IP address passthrough" {
    run validate_hostname "192.168.1.1"
    [ "$status" -eq 0 ]
}

@test "validate_hostname: valid bracketed IPv6" {
    run validate_hostname "[::1]"
    [ "$status" -eq 0 ]
}

@test "validate_hostname: valid bare IPv6" {
    run validate_hostname "::1"
    [ "$status" -eq 0 ]
}

@test "validate_hostname: rejects starting with hyphen" {
    run validate_hostname "-invalid"
    [ "$status" -eq 1 ]
}

@test "validate_hostname: rejects empty" {
    run validate_hostname ""
    [ "$status" -eq 1 ]
}

@test "validate_hostname: rejects special characters" {
    run validate_hostname "host;rm -rf /"
    [ "$status" -eq 1 ]
}

@test "validate_hostname: rejects spaces" {
    run validate_hostname "my server"
    [ "$status" -eq 1 ]
}

# ── validate_profile_name ──

@test "validate_profile_name: valid simple" {
    run validate_profile_name "mytunnel"
    [ "$status" -eq 0 ]
}

@test "validate_profile_name: valid with hyphens and underscores" {
    run validate_profile_name "my-tunnel_01"
    [ "$status" -eq 0 ]
}

@test "validate_profile_name: valid single char" {
    run validate_profile_name "a"
    [ "$status" -eq 0 ]
}

@test "validate_profile_name: valid 64 chars" {
    local name=$(printf 'a%.0s' {1..64})
    run validate_profile_name "$name"
    [ "$status" -eq 0 ]
}

@test "validate_profile_name: rejects 65 chars" {
    local name=$(printf 'a%.0s' {1..65})
    run validate_profile_name "$name"
    [ "$status" -eq 1 ]
}

@test "validate_profile_name: rejects starting with hyphen" {
    run validate_profile_name "-invalid"
    [ "$status" -eq 1 ]
}

@test "validate_profile_name: rejects starting with underscore" {
    run validate_profile_name "_invalid"
    [ "$status" -eq 1 ]
}

@test "validate_profile_name: rejects spaces" {
    run validate_profile_name "my tunnel"
    [ "$status" -eq 1 ]
}

@test "validate_profile_name: rejects special chars" {
    run validate_profile_name "tunnel@home"
    [ "$status" -eq 1 ]
}

@test "validate_profile_name: rejects empty" {
    run validate_profile_name ""
    [ "$status" -eq 1 ]
}

@test "validate_profile_name: rejects dots" {
    run validate_profile_name "my.tunnel"
    [ "$status" -eq 1 ]
}
