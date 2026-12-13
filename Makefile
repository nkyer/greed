PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin

USER_BINDIR ?= $(HOME)/.local/bin
USER_BIN := $(USER_BINDIR)/greed
STATE_DIR ?= $(or $(XDG_STATE_HOME),$(HOME)/.local/state)/greed
AUTOSTART_FILE ?= $(HOME)/.config/umbriel/config/autostart.toml

.PHONY: install uninstall user-install user-uninstall

# System-wide install. Afterwards run `greed fix` as your user
# to add greed to the Umbriel autostart.
install:
	install -Dm755 greed $(DESTDIR)$(BINDIR)/greed
	@echo ":: run 'greed fix' as your user to add greed to the Umbriel autostart"

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/greed

# Per-user install into ~/.local/bin, then set up autostart via `greed fix`.
user-install:
	@command -v python3 >/dev/null || { echo "error: python3 is required" >&2; exit 1; }
	@command -v umbriel >/dev/null || { echo "error: umbriel was not found in PATH" >&2; exit 1; }
	install -Dm755 greed $(USER_BIN)
	@echo "installed $(USER_BIN)"
	$(USER_BIN) fix

user-uninstall:
	-$(USER_BIN) off >/dev/null 2>&1
	-pkill -f '$(USER_BINDIR)/[g]reed' 2>/dev/null
	@if [ -f "$(AUTOSTART_FILE)" ] && grep -qF '"$(USER_BIN)"' "$(AUTOSTART_FILE)"; then \
		cp "$(AUTOSTART_FILE)" "$(AUTOSTART_FILE).bak"; \
		grep -vF '"$(USER_BIN)"' "$(AUTOSTART_FILE).bak" > "$(AUTOSTART_FILE)" || true; \
		echo "removed autostart entry (backup: $(AUTOSTART_FILE).bak)"; \
	fi
	rm -f $(USER_BIN)
	rm -rf $(STATE_DIR)
	@echo "uninstalled"
