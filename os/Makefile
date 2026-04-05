
#Stuff to custom delete, etc
export FILE = RNDM_GARBAGE

export TOOLS = makefunctions
export SRC = ../os
export BUILD = ../build

#Flags
QEMU_FLAGS = -serial stdio
ASM_FLAGS = -f bin

BUILD_REQ = $(BUILD)/kernel

ASM = nasm
LINK = ld

IMG_BIN = output
IMG = floppy.img

$(BUILD)/%: $(SRC)/%.asm
	$(ASM) $(ASM_FLAGS) $< -o $@

$(BUILD)/$(IMG): $(BUILD_REQ)
	cat $(BUILD_REQ) > $(BUILD)/$(IMG_BIN)

	truncate -s 1440k $(BUILD)/$(IMG)
	dd if=$(BUILD)/$(IMG_BIN) of=$(BUILD)/$(IMG) 

run: $(BUILD)/$(IMG)
	qemu-system-x86_64 -drive if=floppy,file=$(BUILD)/$(IMG),format=raw $(QEMU_FLAGS)

#Call like this: make rmb FILE=<filename in build>
rmb:
	rm -f build/$(FILE)

clean:
	rm -rf $(BUILD)/*