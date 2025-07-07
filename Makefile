# DNS Client System Makefile

PREFIX ?= /usr/local
BINDIR = $(PREFIX)/bin
SYSCONFDIR = /etc
SYSTEMDDIR = /etc/systemd/system

# Scripts
SCRIPTS = dns-proxy dns-query dns-config dns-simple

.PHONY: help install uninstall test status clean

help:
	@echo "DNS Client System - Available targets:"
	@echo ""
	@echo "  install      Install DNS client system"
	@echo "  uninstall    Remove DNS client system"
	@echo "  status       Show current DNS status"
	@echo "  test         Test DNS protocols"
	@echo "  setup        Setup proxy integration with systemd"
	@echo "  clean        Clean temporary files"
	@echo ""
	@echo "Quick Start:"
	@echo "  make install    # Install scripts"
	@echo "  sudo make setup # Setup system integration"

install:
	@echo "Installing DNS client system..."
	install -d $(DESTDIR)$(BINDIR)
	install -m 755 $(SCRIPTS) $(DESTDIR)$(BINDIR)/
	@echo "Scripts installed to $(BINDIR)"
	@echo ""
	@echo "Next steps:"
	@echo "  sudo $(BINDIR)/dns-config setup-proxy"
	@echo "  sudo $(BINDIR)/dns-config integrate-systemd"

uninstall:
	@echo "Removing DNS client system..."
	rm -f $(addprefix $(DESTDIR)$(BINDIR)/,$(SCRIPTS))
	@echo "Scripts removed from $(BINDIR)"
	@echo ""
	@echo "To remove system integration:"
	@echo "  sudo dns-config uninstall  # (if still available)"

status:
	@./dns-config status

test:
	@echo "Testing DNS protocols..."
	@./dns-config test-protocols

setup: install
	@echo "Setting up DNS proxy integration..."
	sudo $(BINDIR)/dns-config setup-proxy
	sudo $(BINDIR)/dns-config integrate-systemd
	@echo ""
	@echo "DNS client system setup complete!"
	@echo "Start the proxy: sudo systemctl start dns-proxy"

clean:
	@echo "Cleaning temporary files..."
	rm -f /tmp/dns-proxy-*
	@echo "Clean complete"

# Development targets
dev-test:
	@echo "Testing local scripts..."
	./dns-query google.com 1.1.1.1 udp
	./dns-query google.com 8.8.8.8 tls
	./dns-query google.com cloudflare https

dev-status:
	@echo "Current system status:"
	./dns-config status

# Installation verification
verify:
	@echo "Verifying installation..."
	@for script in $(SCRIPTS); do \
		if command -v $$script >/dev/null 2>&1; then \
			echo "✓ $$script found"; \
		else \
			echo "✗ $$script missing"; \
		fi; \
	done
