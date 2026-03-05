#!/bin/bash
set -e

echo "🔒 Initializing firewall..."

iptables -F OUTPUT 2>/dev/null || true
iptables -A OUTPUT -o lo -j ACCEPT
iptables -A OUTPUT -p udp --dport 53 -j ACCEPT
iptables -A OUTPUT -p tcp --dport 53 -j ACCEPT
iptables -A OUTPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# Claude API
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

# npm
iptables -A OUTPUT -d registry.npmjs.org -j ACCEPT

# Docker internal
iptables -A OUTPUT -d 172.16.0.0/12 -j ACCEPT
iptables -A OUTPUT -d 10.0.0.0/8 -j ACCEPT

iptables -A OUTPUT -j DROP

echo "✅ Firewall active — only whitelisted domains allowed"
