#!/bin/bash
set -e

echo "🔒 Initializing firewall..."

# Flush existing rules
iptables -F OUTPUT 2>/dev/null || true

# Allow loopback (localhost)
iptables -A OUTPUT -o lo -j ACCEPT

# Allow DNS
iptables -A OUTPUT -p udp --dport 53 -j ACCEPT
iptables -A OUTPUT -p tcp --dport 53 -j ACCEPT

# Allow established connections
iptables -A OUTPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# === WHITELIST ===

# Claude API (Anthropic)
iptables -A OUTPUT -d api.anthropic.com -j ACCEPT
iptables -A OUTPUT -d statsig.anthropic.com -j ACCEPT
iptables -A OUTPUT -d sentry.io -j ACCEPT

# GitHub
iptables -A OUTPUT -d github.com -j ACCEPT
iptables -A OUTPUT -d raw.githubusercontent.com -j ACCEPT
iptables -A OUTPUT -d objects.githubusercontent.com -j ACCEPT

# Go modules
iptables -A OUTPUT -d proxy.golang.org -j ACCEPT
iptables -A OUTPUT -d sum.golang.org -j ACCEPT
iptables -A OUTPUT -d storage.googleapis.com -j ACCEPT

# npm (pra Claude Code updates)
iptables -A OUTPUT -d registry.npmjs.org -j ACCEPT

# Docker internal network (pra PostgreSQL, etc)
iptables -A OUTPUT -d 172.16.0.0/12 -j ACCEPT
iptables -A OUTPUT -d 10.0.0.0/8 -j ACCEPT

# === BLOCK EVERYTHING ELSE ===
iptables -A OUTPUT -j DROP

echo "✅ Firewall active — only whitelisted domains allowed"
echo "   Allowed: Claude API, GitHub, Go proxy, npm, Docker network"
