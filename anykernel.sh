# AnyKernel3 Ramdisk Mod Script
# osm0sis @ xda-developers

properties() { '
kernel.string=Zenith GKI 6.12 for obsidian (KernelSU + SUSFS)
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=obsidian
device.name2=
device.name3=
device.name4=
device.name5=
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; }

boot_attributes() { :; }

BLOCK=boot;
IS_SLOT_DEVICE=1;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

. tools/ak3-core.sh;

ui_print " " "#### #### #  # ### ##### #  #" "   # #    ## #  #    #   #  #" "  #  ###  # ##  #    #   ####" " #   #    #  #  #    #   #  #" "#### #### #  # ###   #   #  #" " " "Kernel by: Ripp3r" "Telegram: @ancient_modder" " ";

split_boot;
flash_boot;
[ "$(blockdev --getsize64 /dev/block/mapper/system_dlkm$SLOT)" = "$(wc -c < $AKHOME/system_dlkm.img)" ] && truncate -s $(($(wc -c < $AKHOME/system_dlkm.img) + 4096)) $AKHOME/system_dlkm.img;
flash_generic system_dlkm;
