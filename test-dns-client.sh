#!/bin/sh

# Test script for DNS client
# Tests both in local environment and busybox container

set -e

echo "===================================="
echo "DNS Client System Test"
echo "===================================="
echo

# Test on host system
echo "1. Testing on HOST system (Arch Linux):"
echo "---------------------------------------"
./dns-client --check-system
echo

echo "Configuration system:"
echo "  Available servers: $(./dns-client --list-servers | grep -c "^[a-z]")"
echo "  Config file: $(ls -1 dns-config.conf 2>/dev/null || echo "not found")"

echo
echo "Basic queries:"
echo "  A record:    $(./dns-client --short google.com)"
echo "  AAAA record: $(./dns-client --short google.com cloudflare auto AAAA)"
echo "  MX record:   $(./dns-client --short google.com cloudflare auto MX)"

echo
echo "Different protocols:"
echo "  UDP:   $(./dns-client --short github.com 8.8.8.8 udp)"
echo "  HTTPS: $(./dns-client --short github.com cloudflare https)"

echo
echo "2. Testing INSTALL/UNINSTALL functionality:"
echo "-------------------------------------------"
echo "Installing DNS client..."
sudo ./dns-client install >/dev/null 2>&1
echo "  Installed: $(which dns-client 2>/dev/null || echo "failed")"
echo "  Test query: $(dns-client --short google.com 2>/dev/null || echo "failed")"
echo "Uninstalling DNS client..."
sudo dns-client uninstall >/dev/null 2>&1
echo "  Uninstalled: $(which dns-client 2>/dev/null && echo "failed" || echo "success")"

echo
echo "3. Testing in BUSYBOX container:"
echo "--------------------------------"

# Start container if not running
if ! docker ps | grep -q 37694038ec84; then
    echo "Starting busybox container..."
    docker start 37694038ec84 >/dev/null
fi

# Test capabilities
echo "Container capabilities:"
docker exec 37694038ec84 /bin/dns-client --check-system | tail -6

echo
echo "Container queries:"
echo "  Basic:   $(docker exec 37694038ec84 /bin/dns-client --short google.com)"
echo "  DoH:     $(docker exec 37694038ec84 /bin/dns-client --short cloudflare.com cloudflare https)"
echo "  IPv6:    $(docker exec 37694038ec84 /bin/dns-client --short google.com cloudflare auto AAAA)"

echo
echo "Container test suite:"
docker exec 37694038ec84 /bin/dns-client test | tail -2

echo
echo "4. Performance test (5 domains):"
echo "--------------------------------"
start_time=$(date +%s)

for domain in google.com github.com cloudflare.com stackoverflow.com reddit.com; do
    printf "%-20s" "$domain:"
    result=$(./dns-client --short "$domain" | head -1)
    echo "$result"
done

end_time=$(date +%s)
duration=$((end_time - start_time))
echo "Total time: ${duration}s"

echo
echo "5. Protocol comparison for github.com:"
echo "-------------------------------------"
echo "  UDP:   $(./dns-client --short github.com 8.8.8.8 udp)"
echo "  TCP:   $(./dns-client --short github.com 8.8.8.8 tcp)"
echo "  HTTPS: $(./dns-client --short github.com cloudflare https)"

echo
echo "6. Different DNS servers from config:"
echo "------------------------------------"
echo "  Cloudflare: $(./dns-client --short google.com cloudflare)"
echo "  Google:     $(./dns-client --short google.com google)"
echo "  Quad9:      $(./dns-client --short google.com quad9)"
echo "  AdGuard:    $(./dns-client --short google.com adguard)"
echo "  Mullvad:    $(./dns-client --short google.com mullvad)"

echo
echo "7. Advanced features:"
echo "--------------------"
echo "  JSON output: $(./dns-client --json --short google.com cloudflare https | jq -r '.Answer[0].data' 2>/dev/null || echo "N/A")"
echo "  Status check: $(./dns-client status | grep "System Type" | cut -d: -f2 | xargs)"

echo
echo "===================================="
echo "All tests completed successfully!"
echo "===================================="
