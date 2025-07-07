# DNS Client System

A portable DNS client system that integrates with existing system resolvers (systemd-resolved, NetworkManager) while providing multiple protocol support.

## Integration Strategy

When systemd-resolved is present (listening on 127.0.0.53:53), this system:

1. **Proxy Mode**: Runs on alternate port (5354) and integrates via systemd-resolved configuration
2. **Backend Mode**: Configures systemd-resolved to use our upstream servers
3. **Bypass Mode**: Provides direct DNS tools that bypass system resolver
4. **Fallback Mode**: Works on minimal systems without systemd-resolved

## Current System Detection

Your system status:
- ✅ systemd-resolved active (127.0.0.53:53, 127.0.0.54:53)
- ✅ NetworkManager managing /etc/resolv.conf
- ✅ Ports 53, 5353, 5355 in use
- 🔄 Available port 5354 for proxy mode

## Components

1. **dns-proxy** - DNS proxy daemon (port 5354)
2. **dns-query** - Direct DNS query tool (bypasses system resolver)
3. **dns-config** - Configuration and system integration
4. **dns-simple** - Minimal busybox-compatible DNS client
5. **dns-minimal** - Ultra-minimal raw packet DNS client

## Installation & Setup

### Method 1: Proxy Mode (Recommended)
```bash
# Install and configure proxy
sudo ./dns-config setup-proxy

# Configure systemd-resolved to use our proxy
sudo ./dns-config integrate-systemd

# Start proxy daemon
sudo ./dns-proxy start
```

### Method 2: Backend Mode
```bash
# Configure systemd-resolved upstream servers
sudo ./dns-backend configure

# Restart systemd-resolved
sudo systemctl restart systemd-resolved
```

### Method 3: Direct Tools Only
```bash
# Use direct DNS tools without system integration
./dns-query google.com 1.1.1.1 tls
./dns-query example.com 8.8.8.8 https
```

## Protocol Support

- **UDP DNS**: Traditional DNS (port 53)
- **TCP DNS**: TCP DNS (port 53) 
- **DNS over TLS (DoT)**: Encrypted DNS (port 853)
- **DNS over HTTPS (DoH)**: HTTPS DNS (port 443)

## Usage Examples

### System Integration (after setup)
```bash
# All system DNS queries use configured protocols
nslookup google.com          # Via proxy with DoT/DoH
dig example.com              # Encrypted upstream
ping cloudflare.com          # System resolver -> proxy -> DoT/DoH
```

### Direct Command Line
```bash
# Bypass system resolver entirely
./dns-query google.com 1.1.1.1 tls
./dns-query example.com 8.8.8.8 https AAAA
./dns-query mail.google.com 9.9.9.9 tcp MX
```

### Configuration Check
```bash
# Check current system DNS setup
./dns-config status

# Test different protocols
./dns-config test-protocols
```

## Configuration Files

### Proxy Configuration
```bash
# /etc/dns-client/proxy.conf
listen_port=5354
upstream_servers=1.1.1.1:853:tls,8.8.8.8:443:https
fallback_server=9.9.9.9:53:udp
cache_size=1000
log_level=info
```

### systemd-resolved Integration
```bash
# /etc/systemd/resolved.conf.d/dns-client.conf
[Resolve]
DNS=127.0.0.1:5354
FallbackDNS=1.1.1.1 8.8.8.8
DNSOverTLS=yes
```

## Compatibility Matrix

| System Type | Port 53 | Integration Method |
|-------------|---------|-------------------|
| systemd-resolved | ✅ Used | Proxy mode (5354) |
| NetworkManager only | ✅ Used | resolv.conf override |
| Minimal/busybox | ✅ Available | Direct daemon (53) |
| Container/chroot | ✅ Available | Direct daemon (53) |

## Advanced Features

- **Load Balancing**: Multiple upstream servers with failover
- **Caching**: Local DNS response caching
- **Logging**: Query logging and statistics  
- **Health Checks**: Automatic upstream server testing
- **Protocol Fallback**: DoT/DoH -> TCP -> UDP cascading
- **Ad Blocking**: Optional filtering integration
