ARTIFACT_VERSION ?= 1.0.0
DIST_DIR ?= dist
VENDOR_DIR ?= vendor
TEMPLATE_DIR := build-support/artifacts

BLE_BUNDLE := $(DIST_DIR)/ScannerBLE.artifactbundle
CMD_BUNDLE := $(DIST_DIR)/ScannerCMD.artifactbundle

BLE_VARIANTS := \
macos-arm64/libinateck_scanner_ble.dylib \
macos-x86_64/libinateck_scanner_ble.dylib \
linux-x86_64/libinateck_scanner_ble.so \
linux-aarch64/libinateck_scanner_ble.so \
linux-armv7/libinateck_scanner_ble.so \
linux-i686/libinateck_scanner_ble.so \
windows-x86_64/inateck_scanner_ble.dll \
windows-i686/inateck_scanner_ble.dll

CMD_VARIANTS := \
macos-arm64/libinateck_scanner_cmd.dylib \
macos-x86_64/libinateck_scanner_cmd.dylib \
linux-x86_64/libinateck_scanner_cmd.so \
linux-aarch64/libinateck_scanner_cmd.so \
linux-armv7/libinateck_scanner_cmd.so \
linux-i686/libinateck_scanner_cmd.so \
windows-x86_64/inateck_scanner_cmd.dll \
windows-i686/inateck_scanner_cmd.dll

.PHONY: all artifacts clean verify-ble verify-cmd

all: artifacts

artifacts: $(BLE_BUNDLE)/info.json $(CMD_BUNDLE)/info.json

$(BLE_BUNDLE)/info.json: $(TEMPLATE_DIR)/ScannerBLE.info.json | $(BLE_BUNDLE)
	ARTIFACT_VERSION=$(ARTIFACT_VERSION) python - <<'PY'
	from pathlib import Path
	import os
	source = Path("$<").read_text()
	out = source.replace("${VERSION}", os.environ["ARTIFACT_VERSION"])
	Path("$@").write_text(out)
	PY

$(CMD_BUNDLE)/info.json: $(TEMPLATE_DIR)/ScannerCMD.info.json | $(CMD_BUNDLE)
	ARTIFACT_VERSION=$(ARTIFACT_VERSION) python - <<'PY'
	from pathlib import Path
	import os
	source = Path("$<").read_text()
	out = source.replace("${VERSION}", os.environ["ARTIFACT_VERSION"])
	Path("$@").write_text(out)
	PY

$(BLE_BUNDLE): verify-ble
	mkdir -p "$@"
	@for file in $(BLE_VARIANTS); do \
	src="$(VENDOR_DIR)/ble/$$file"; \
	dest="$@/$$file"; \
	mkdir -p "$$(dirname "$$dest")"; \
	cp "$$src" "$$dest"; \
	done

$(CMD_BUNDLE): verify-cmd
	mkdir -p "$@"
	@for file in $(CMD_VARIANTS); do \
	src="$(VENDOR_DIR)/cmd/$$file"; \
	dest="$@/$$file"; \
	mkdir -p "$$(dirname "$$dest")"; \
	cp "$$src" "$$dest"; \
	done

verify-ble:
	@missing=0; \
	for file in $(BLE_VARIANTS); do \
	if [ ! -f "$(VENDOR_DIR)/ble/$$file" ]; then \
	echo "Missing BLE binary: $(VENDOR_DIR)/ble/$$file" >&2; \
	missing=1; \
	fi; \
	done; \
	if [ $$missing -ne 0 ]; then \
	echo "Place BLE binaries under $(VENDOR_DIR)/ble following the platform layout before building artifacts." >&2; \
	exit 1; \
	fi

verify-cmd:
	@missing=0; \
	for file in $(CMD_VARIANTS); do \
	if [ ! -f "$(VENDOR_DIR)/cmd/$$file" ]; then \
	echo "Missing CMD binary: $(VENDOR_DIR)/cmd/$$file" >&2; \
	missing=1; \
	fi; \
	done; \
	if [ $$missing -ne 0 ]; then \
	echo "Place CMD binaries under $(VENDOR_DIR)/cmd following the platform layout before building artifacts." >&2; \
	exit 1; \
	fi

clean:
	rm -rf $(DIST_DIR)
