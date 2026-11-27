define Device/unionman_um002
  $(call Device/tclinux-ubi)
  DEVICE_VENDOR := Unionman
  DEVICE_MODEL := UM002-2+5G
  DEVICE_DTS := en7528_unionman_um002
  DEVICE_ALT0_VENDOR := China Mobile
  DEVICE_ALT0_MODEL := UM002-2+5G
  # stock tclinux slot is 25MB
  FACTORY_SIZE := 25m
  TRX_LOADADDR := 0x80002000
  KERNEL := kernel-bin | append-dtb | tclinux-free-bootbase-jump | lzma | \
	kernel-trx
  DEVICE_PACKAGES := kmod-mt7603 kmod-mt7615e kmod-mt7663-firmware-ap
endef
TARGET_DEVICES += unionman_um002
