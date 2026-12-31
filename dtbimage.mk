# The bootloader takes one dtb: the SoC tree with the board overlay applied.
CAMELLIA_DTS_ROOT := $(TARGET_KERNEL_SOURCE)/kernel_device_modules-6.6
CAMELLIA_DTS_DIR := $(CAMELLIA_DTS_ROOT)/arch/arm64/boot/dts
CAMELLIA_DTB_OUT := $(TARGET_OUT_INTERMEDIATES)/CAMELLIA_DTB_OBJ
CAMELLIA_DTS_CPP := $(TARGET_KERNEL_CLANG_PATH)/bin/clang -E -nostdinc -undef -D__DTS__ -x assembler-with-cpp \
    -I $(CAMELLIA_DTS_ROOT)/include \
    -I $(TARGET_KERNEL_SOURCE)/include \
    -I $(TARGET_KERNEL_SOURCE)/scripts/dtc/include-prefixes \
    -I $(CAMELLIA_DTS_DIR) \
    -I $(CAMELLIA_DTS_DIR)/mediatek
CAMELLIA_FDTOVERLAY := $(HOST_OUT_EXECUTABLES)/fdtoverlay

$(INSTALLED_DTBIMAGE_TARGET): $(DTC) $(CAMELLIA_FDTOVERLAY) $(wildcard $(CAMELLIA_DTS_DIR)/mediatek/*.dts*)
	@echo "Building dtb.img"
	$(hide) rm -rf $(CAMELLIA_DTB_OUT) && mkdir -p $(CAMELLIA_DTB_OUT)
	$(hide) for tree in mt6833 camellia; do \
		$(CAMELLIA_DTS_CPP) $(CAMELLIA_DTS_DIR)/mediatek/$$tree.dts -o $(CAMELLIA_DTB_OUT)/$$tree.dts && \
		$(DTC) -q -@ -I dts -O dtb -o $(CAMELLIA_DTB_OUT)/$$tree.dtb $(CAMELLIA_DTB_OUT)/$$tree.dts || exit 1; \
	done
	$(hide) $(CAMELLIA_FDTOVERLAY) -i $(CAMELLIA_DTB_OUT)/mt6833.dtb -o $@ $(CAMELLIA_DTB_OUT)/camellia.dtb
