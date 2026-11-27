APP_NAME := roku-subsonic
BUILD_DIR := build
ZIP := $(BUILD_DIR)/$(APP_NAME).zip

.PHONY: package clean
package:
	mkdir -p $(BUILD_DIR)
	rm -f $(ZIP)
	zip -r $(ZIP) manifest source components images -x "*.DS_Store" "*.gitkeep"
	@echo "Packaged $(ZIP)"

clean:
	rm -rf $(BUILD_DIR)