BUILD_MAKEFILE := $(notdir $(firstword $(MAKEFILE_LIST)))
ARCHIVE := $(OBJDIR)/$(EXEC).zip
SHA256 ?= sha256sum

.PHONY: all release-notes
all: $(ARCHIVE)
	$(print_release_notes)

$(ARCHIVE): $(OBJDIR)/$(EXEC)
	zip -q -j - "$<" > "$@.tmp" && mv "$@.tmp" "$@"

release-notes:
	@set -eu; \
	git symbolic-ref --quiet HEAD >/dev/null || { echo "Check out the build branch before generating release notes." >&2; exit 1; }; \
	if ! git diff --quiet HEAD -- .; then \
		echo "Commit the srcCxx changes before generating release notes." >&2; exit 1; \
	fi; \
	$(MAKE) -B -j1 -f "$(BUILD_MAKEFILE)" "$(ARCHIVE)" >&2
	$(print_release_notes)

define print_release_notes
	@set -eu; \
	branch=$$(git symbolic-ref --quiet --short HEAD || echo 'detached HEAD'); \
	commit=$$(git rev-parse HEAD); \
	state=''; \
	if ! git diff --quiet "$$commit" -- .; then state=' (uncommitted srcCxx changes)'; fi; \
	digest=$$($(SHA256) "$(OBJDIR)/$(EXEC)"); \
	printf '%s\n' '### `$(EXEC)`' '' \
		"- **Date: $$(date +%d-%m-%Y)**" \
		"- Build branch: \`$$branch\`" "- Build commit: \`$$commit\`$$state" \
		"- Executable SHA-256 (not the ZIP): \`$${digest%% *}\`" \
		"- Build files: [Building configuration (Makefile, CMake, etc...) at the recorded commit](https://github.com/omg-dds/dds-rtps/blob/$$commit/srcCxx/$(BUILD_MAKEFILE))" \
		'Build command:' '```console' 'dds-rtps/srcCxx$$ make -f $(BUILD_MAKEFILE)' '```'
endef