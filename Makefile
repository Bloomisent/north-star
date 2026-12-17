NASM = nasm
CXX = g++
LD = ld
OBJCOPY = objcopy

BUILD = build
BOOT = boot/bios

CXXFLAGS = -m64 \
           -ffreestanding \
           -fno-exceptions \
           -fno-rtti \
           -fno-stack-protector \
           -fno-pic \
           -fno-pie \
           -mno-red-zone \
           -mno-mmx \
           -mno-sse \
           -mno-sse2 \
           -mcmodel=small \
           -O2 \
           -Wall \
           -Wextra

.PHONY: all clean run

all: $(BUILD)/north-star.img
OBJS := $(BUILD)/entry.o $(BUILD)/functions.o $(BUILD)/main.o

$(BUILD):
	mkdir -p $(BUILD)

$(BUILD)/stage1.bin: $(BOOT)/stage1.asm | $(BUILD)
	$(NASM) -f bin $< -o $@

$(BUILD)/stage2.bin: $(BOOT)/stage2/stage2.asm | $(BUILD)
	$(NASM) -f bin $< -o $@

$(BUILD)/entry.o: kernel/arch/x86_64/entry.asm | $(BUILD)
	$(NASM) -f elf64 $< -o $@

$(BUILD)/functions.o: kernel/asm/functions.asm | $(BUILD)
	$(NASM) -f elf64 $< -o $@

$(BUILD)/main.o: kernel/src/main.cpp | $(BUILD)
	$(CXX) $(CXXFLAGS) -c $< -o $@

$(BUILD)/kernel.elf: $(BUILD)/entry.o $(BUILD)/functions.o $(BUILD)/main.o linker/kernel.ld
	$(LD) -m elf_x86_64 -nostdlib \
		-T linker/kernel.ld \
		-o $@ \
		$(OBJS)

$(BUILD)/kernel.bin: $(BUILD)/kernel.elf
	$(OBJCOPY) -O binary $< $@
	test $$(stat -c%s $@) -le 6656

$(BUILD)/north-star.img: $(BUILD)/stage1.bin $(BUILD)/stage2.bin $(BUILD)/kernel.bin
	dd if=/dev/zero of=$@ bs=512 count=2880 status=none
	dd if=$(BUILD)/stage1.bin of=$@ conv=notrunc status=none
	dd if=$(BUILD)/stage2.bin of=$@ bs=512 seek=1 conv=notrunc status=none
	dd if=$(BUILD)/kernel.bin of=$@ bs=512 seek=5 conv=notrunc status=none

run: $(BUILD)/north-star.img
	qemu-system-x86_64 \
		-drive format=raw,file=$(BUILD)/north-star.img,if=floppy \
		-boot a

clean:
	rm -f $(BUILD)/*.bin $(BUILD)/*.img $(BUILD)/*.o $(BUILD)/*.elf
