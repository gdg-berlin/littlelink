# --- Configuration Variables ---
CSS_FILES = reset style brands custom
CSS_DIR = css
CONTENT_FILES = index.html
BUNDLE_OUT = $(CSS_DIR)/bundle.min.css

PURGECSS := $(shell command -v purgecss 2>/dev/null || echo "npx --yes purgecss")
CLEANCSS := $(shell command -v cleancss 2>/dev/null || echo "npx --yes clean-css-cli")

# --- Targets ---

# Default target: runs optimization
all: optimize-css

# Optional target to install global npm dependencies
install-deps:
	@echo "Installing global npm dependencies (purgecss and clean-css-cli)..."
	@npm install -g purgecss clean-css-cli

# Main optimization target: concatenates, purges, minifies, and cleans up
optimize-css: purge minify clean

# Step 1: Concatenate in cascade order and purge unused CSS
purge:
	@echo "Starting CSS Purge..."
	@cat $(addprefix $(CSS_DIR)/,$(addsuffix .css,$(CSS_FILES))) > $(CSS_DIR)/bundle.raw.css
	@$(PURGECSS) --css $(CSS_DIR)/bundle.raw.css --content $(CONTENT_FILES) --output $(CSS_DIR)/bundle.purged.css

# Step 2: Minify and deduplicate into a single bundle
minify:
	@echo "Starting CSS Minification..."
	@$(CLEANCSS) -O2 -o $(BUNDLE_OUT) $(CSS_DIR)/bundle.purged.css
	@printf '\n' >> $(BUNDLE_OUT)

# Step 3: Cleanup intermediate files
clean:
	@echo "Cleaning up intermediate files..."
	@rm -f $(CSS_DIR)/bundle.raw.css $(CSS_DIR)/bundle.purged.css

.PHONY: all install-deps optimize-css purge minify clean
