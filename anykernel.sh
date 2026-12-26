### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

### AnyKernel setup
# global properties
properties() { '
kernel.string=FloppyKernel v3.0b for Redmi Note 8/8T by @Flopster101
do.devicecheck=1
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=ginkgo
device.name2=willow
supported.versions=11.0-17.0
supported.patchlevels=
supported.vendorpatchlevels=
'; } # end properties


### AnyKernel install
## boot files attributes
boot_attributes() {
set_perm_recursive 0 0 755 644 $RAMDISK/*;
set_perm_recursive 0 0 750 750 $RAMDISK/init* $RAMDISK/sbin;
} # end attributes

# boot shell variables
BLOCK=boot;
IS_SLOT_DEVICE=auto;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

# import functions/variables and setup patching - see for reference (DO NOT REMOVE)
. tools/ak3-core.sh;

printed_blank=0
print_blank_once() {
  if [ "$printed_blank" -eq 0 ]; then
    ui_print ""
    printed_blank=1
  fi
}
log_rom()  { print_blank_once; ui_print "[ROM] $1"; }
log_feat() { print_blank_once; ui_print "[FK]  $1"; }
log_part() { print_blank_once; ui_print "[DTB] $1"; }
log_warn() { print_blank_once; ui_print "[!]   $1"; }

cache_mounted=0;
if mountpoint -q /cache 2>/dev/null; then
  cache_mounted=1;
else
  if mount /cache 2>/dev/null; then
    cache_mounted=1;
  fi
fi

fk_feat_has() {
  [ "$cache_mounted" -eq 1 ] && [ -f /cache/fk_feat ] && grep -q "$1" /cache/fk_feat 2>/dev/null
}

fk_feat_get() {
  [ "$cache_mounted" -eq 1 ] && [ -f /cache/fk_feat ] && grep -o "$1=[0-9]*" /cache/fk_feat 2>/dev/null | head -n1 | cut -d= -f2
}

# boot install
split_boot;

flash_boot;
flash_generic dtbo;
## end boot install
