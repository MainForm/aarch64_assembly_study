# target board configuration
ARCH	:= armv8-a
MCPU	:= cortex-a72

# toolchain configuration
TOOLCHAIN_PREFIX        := aarch64-none-elf
AS					  	:= $(TOOLCHAIN_PREFIX)-gcc
LD					 	:= $(TOOLCHAIN_PREFIX)-gcc
GDB					 	:= $(TOOLCHAIN_PREFIX)-gdb
OBJCOPY 				:= $(TOOLCHAIN_PREFIX)-objcopy

# project configuration
BUILD_DIR := build
SRC_DIR := src

ELF_FILE 	:= firmware.elf
TARGET		:= image

# assembly source files
AS_FLAGS := -march=$(ARCH) -mcpu=$(MCPU) -g
AS_SRCS := $(shell find $(SRC_DIR) -name '*.S')
AS_OBJS := $(AS_SRCS:$(SRC_DIR)/%.S=$(BUILD_DIR)/%.os)

# include directories
INCLUDE_DIRS := -Iinclude

# linker flags
LD_FILE := -T aarch64_virt.ld
LD_FLAGS := $(LD_FILE) -fno-builtin -nostartfiles -nostdlib -nodefaultlibs -static -g

# QEMU configuration
QEMU := qemu-system-aarch64
QEMU_MACHINE_NAME := virt
QEMU_RAM_SIZE := 2G
QEMU_KERNEL := $(BUILD_DIR)/$(TARGET)
QEMU_FLAG := -nographic
QEMU_DEBUG_FLAG := -S -gdb tcp::9874,ipv4


.PHONY: all clean build

all: $(TARGET)

$(TARGET): $(ELF_FILE)
	$(OBJCOPY) -O binary $(BUILD_DIR)/$< $(BUILD_DIR)/$@

$(ELF_FILE): $(AS_OBJS)
	$(LD) $(LD_FLAGS) -o $(BUILD_DIR)/$(ELF_FILE) $^

$(AS_OBJS): $(BUILD_DIR)/%.os: $(SRC_DIR)/%.S
	@mkdir -p $(dir $@)
	$(AS) $(INCLUDE_DIRS) $(AS_FLAGS) -o $@ -c $<

clean:
	rm -rf $(BUILD_DIR)

qemu_run: $(TARGET)
	$(QEMU) -M $(QEMU_MACHINE_NAME) -cpu $(MCPU) -m $(QEMU_RAM_SIZE) -kernel $(QEMU_KERNEL) $(QEMU_FLAG)

qemu_debug: $(TARGET)
	$(QEMU) -M $(QEMU_MACHINE_NAME) -cpu $(MCPU) -m $(QEMU_RAM_SIZE) -kernel $(QEMU_KERNEL) $(QEMU_FLAG) $(QEMU_DEBUG_FLAG)

gdb:
	$(GDB) 	-ex "file $(QEMU_KERNEL)" 				\
			-ex "target remote localhost:9874"		\
			-ex "layout asm"						\
			-ex "layout reg"						\
			-ex "break _start"