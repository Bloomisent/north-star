# Programs
ASM = nasm
QEMU = qemu-system-x86_64

# Directories
SRC_DIR = src
BUILD_DIR = build

OBJS = objects

# other
BUILD_NAME = northstar.img

# tasks
.PHONY: run

$(BUILD_DIR)/$(BUILD_NAME): $(BUILD_DIR)/$(OBJS)/boot/main.bin
	cp $(BUILD_DIR)/$(OBJS)/boot/main.bin $(BUILD_DIR)/$(BUILD_NAME)
	truncate -s 1440k $(BUILD_DIR)/$(BUILD_NAME)

$(BUILD_DIR)/$(OBJS)/boot/main.bin: $(SRC_DIR)/boot/main.asm
	$(ASM) $(SRC_DIR)/boot/main.asm -f bin -o $(BUILD_DIR)/$(OBJS)/boot/main.bin:

clean:
	rm -f $(BUILD_DIR)/$(BUILD_NAME)
	rm -rf $(BUILD_DIR)/$(OBJS)

run:
	$(QEMU) -fda $(BUILD_DIR)/$(BUILD_NAME)
