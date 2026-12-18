# Programs
ASM = nasm
QEMU = qemu-system-x86_64

# Directories
SRC_DIR = src
BUILD_DIR = build

# other
BUILD_NAME = northstar.img

# tasks
.PHONY: run

$(BUILD_DIR)/$(BUILD_NAME): $(BUILD_DIR)/$(BUILD_NAME):
	cp $(BUILD_DIR)/main.bin $(BUILD_DIR)/$(BUILD_NAME)
	truncate -s 1440k $(BUILD_DIR)/$(BUILD_NAME)

$(BUILD_DIR)/main.bin: $(BUILD_DIR)/main.asm:
	$(ASM) $(BUILD_DIR)/main.asm -f bin -o $(BUILD_DIR)/main.bin:

clean:
	rm -f $(BUILD_DIR)/$(BUILD_NAME)
	rm -rf $(BUILD_DIR)

run:
	$(QEMU) -fda $(BUILD_DIR)/$(BUILD_NAME)
