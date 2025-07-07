# DNS Client System - Usage Guide

## Overview

This DNS client system provides comprehensive DNS resolution capabilities with multiple protocol support while integrating seamlessly with existing system infrastructure like systemd-resolved and NetworkManager.

## Your Current System

Based on the system analysis:
- ✅ **systemd-resolved**: Active and managing DNS
- ✅ **NetworkManager**: Active and managing network configuration
- ✅ **Current DNS**: 10.104.88.8, 10.104.88.9 (your network's DNS servers)
- ✅ **Available Tools**: dig, nslookup, curl, wget, openssl, socat, nc
- 🔄 **Integration Strategy**: Proxy mode on port 5354

## Quick Start

### 1. Test Direct DNS Queries (No Installation Required)

```bash
# Test different protocols
./dns-query google.com                    # Default: UDP to 1.1.1.1
./dns-query google.com 8.8.8.8 tcp        # TCP query
./dns-query google.com cloudflare tls     # DNS over TLS
./dns-query google.com google https       # DNS over HTTPS

# Different record types
./dns-query google.com 1.1.1.1 udp AAAA   # IPv6 address
./dns-query mail.google.com 9.9.9.9 tcp MX # Mail servers
```

### 2. Check System Status

```bash
./dns-config status                        # Show current DNS configuration
./dns-config test-protocols               # Test connectivity to various servers
```

### 3. System Integration (Optional)

If you want to replace your system's DNS resolution with encrypted DNS:

```bash
# Setup DNS proxy (runs on port 5354)
sudo ./dns-config setup-proxy

# Configure systemd-resolved to use the proxy
sudo ./dns-config integrate-systemd

# Start the DNS proxy service
sudo systemctl start dns-proxy

# Check status
sudo systemctl status dns-proxy
./dns-config status
```

## Components Explained

### 1. `dns-query` - Direct DNS Query Tool
- **Purpose**: Bypass system resolver for direct DNS queries
- **Protocols**: UDP, TCP, DoT (DNS over TLS), DoH (DNS over HTTPS)
- **Use Cases**: Testing, debugging, manual DNS queries

```bash
# Basic usage
./dns-query <domain> [server] [protocol] [type]

# Examples
./dns-query example.com                   # Quick A record lookup
./dns-query example.com 1.1.1.1 tls      # Encrypted query
./dns-query example.com --json            # JSON output
./dns-query example.com --verbose         # Detailed output
```

### 2. `dns-proxy` - DNS Proxy Daemon
- **Purpose**: Act as local DNS resolver with upstream encryption
- **Integration**: Works with systemd-resolved on port 5354
- **Features**: Load balancing, caching, failover

```bash
# Manual operation
sudo ./dns-proxy start                    # Start proxy daemon
sudo ./dns-proxy stop                     # Stop proxy daemon
sudo ./dns-proxy status                   # Check status

# Systemd integration (after setup)
sudo systemctl start dns-proxy           # Start service
sudo systemctl enable dns-proxy          # Auto-start on boot
```

### 3. `dns-config` - Configuration and Integration
- **Purpose**: System integration and configuration management
- **Features**: Auto-detection, safe configuration, easy removal

```bash
./dns-config status                       # System status
./dns-config setup-proxy                 # Install systemd service
./dns-config integrate-systemd           # Configure systemd-resolved
./dns-config set-upstream 1.1.1.1 tls    # Add upstream server
./dns-config uninstall                   # Remove integration
```

## Integration Strategies

### Strategy 1: Proxy Mode (Recommended for your system)
- DNS proxy runs on port 5354
- systemd-resolved forwards queries to proxy
- Proxy uses DoT/DoH to upstream servers
- Safe, reversible, works with NetworkManager

```bash
sudo ./dns-config setup-proxy
sudo ./dns-config integrate-systemd
sudo systemctl start dns-proxy
```

### Strategy 2: Direct Mode (For minimal systems)
- DNS proxy runs on port 53
- Replaces system resolver entirely
- Suitable for containers, embedded systems

```bash
sudo ./dns-config integrate-resolv
# Edit proxy config to listen on port 53
sudo ./dns-proxy start
```

### Strategy 3: Tool-Only Mode (No system integration)
- Use dns-query for manual DNS queries
- No changes to system configuration
- Perfect for testing and debugging

```bash
# Just use the tools directly
./dns-query example.com 1.1.1.1 tls
```

## Configuration

### Proxy Configuration (`/etc/dns-client/proxy.conf`)
```ini
listen_port=5354
upstream_servers=1.1.1.1:853:tls,8.8.8.8:443:https,9.9.9.9:53:udp
fallback_server=9.9.9.9:53:udp
cache_size=1000
log_level=info
```

### systemd-resolved Integration (`/etc/systemd/resolved.conf.d/dns-client.conf`)
```ini
[Resolve]
DNS=127.0.0.1:5354
FallbackDNS=1.1.1.1 8.8.8.8
DNSOverTLS=yes
Cache=yes
```

## Recommended Setup for Your System

Given your current configuration (systemd-resolved + NetworkManager), I recommend:

1. **Start with testing**: Use `dns-query` to test different protocols
2. **If satisfied**: Set up proxy mode integration
3. **Gradual adoption**: Start with proxy, then integrate with systemd-resolved

```bash
# Step 1: Test protocols
./dns-config test-protocols

# Step 2: Setup proxy integration
sudo ./dns-config setup-proxy
sudo ./dns-config integrate-systemd

# Step 3: Start and verify
sudo systemctl start dns-proxy
./dns-config status

# Step 4: Test system integration
nslookup google.com  # Should now use encrypted DNS
```

## Troubleshooting

### Common Issues

1. **Port conflicts**: Use `ss -tuln | grep :5354` to check if port is free
2. **Permission errors**: Most operations require sudo
3. **systemd-resolved conflicts**: Check with `systemctl status systemd-resolved`

### Reverting Changes

```bash
# Stop proxy
sudo systemctl stop dns-proxy
sudo systemctl disable dns-proxy

# Remove integration
sudo ./dns-config uninstall

# Restart systemd-resolved
sudo systemctl restart systemd-resolved
```

## Advanced Usage

### Custom Upstream Servers
```bash
# Add Quad9 with DoT
sudo ./dns-config set-upstream 9.9.9.9 tls

# Add custom DoH endpoint
sudo ./dns-config set-upstream your-server.com https
```

### Performance Testing
```bash
# Test response times
time ./dns-query google.com 1.1.1.1 udp
time ./dns-query google.com 1.1.1.1 tls
time ./dns-query google.com 1.1.1.1 https
```

### Debugging
```bash
# Verbose output
./dns-query google.com 1.1.1.1 tls --verbose --debug

# Check proxy logs
sudo journalctl -u dns-proxy -f

# Monitor DNS traffic
sudo tcpdump -i any port 53 or port 853 or port 443
```

## Security Considerations

- **Encryption**: DoT and DoH provide encryption in transit
- **DNS over HTTPS**: Harder to block/monitor than DoT
- **Fallback**: System maintains fallback to regular DNS
- **Caching**: Local caching improves performance and privacy

## Compatibility

- ✅ **systemd-resolved systems** (like yours)
- ✅ **NetworkManager systems**
- ✅ **Traditional resolv.conf systems**
- ✅ **Minimal systems** (with dns-minimal)
- ✅ **Container environments**
- ✅ **Embedded systems** (busybox compatible)

This system provides a robust, flexible DNS client that works across a wide range of environments while respecting existing system configurations.
