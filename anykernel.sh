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

fk_feat_legacy_timestamp=0
fk_feat_legacy_ir=0
fk_feat_dma_buf_env=0
fk_feat_sdcardfs=0

if [ "$cache_mounted" -eq 1 ] && [ -f /cache/fk_feat ]; then
  if fk_feat_has "selinux_mode"; then
    val="$(fk_feat_get selinux_mode)"
    case "$val" in
      1)
        log_feat "SELinux mode: always enforcing"
        patch_cmdline "selinux_mode" "selinux_mode=1"
        ;;
      2)
        log_feat "SELinux mode: always permissive"
        patch_cmdline "selinux_mode" "selinux_mode=2"
        ;;
      0)
        log_feat "SELinux mode: default"
        patch_cmdline "selinux_mode" "selinux_mode=0"
        ;;
    esac
  fi

  if fk_feat_has "uname_bpf_spoof"; then
    val="$(fk_feat_get uname_bpf_spoof)"
    [ -z "$val" ] && val=2
    log_feat "BPF spoof: mode $val"
    patch_cmdline "uname_bpf_spoof" "uname_bpf_spoof=$val"
  fi

  if fk_feat_has "init_protection"; then
    val="$(fk_feat_get init_protection)"
    [ -z "$val" ] && val=1
    if [ "$val" = "0" ]; then
      log_feat "Init protection: disabled"
    else
      log_feat "Init protection: enabled"
    fi
    patch_cmdline "init_protection" "init_protection=$val"
  fi

  if fk_feat_has "init_debug"; then
    val="$(fk_feat_get init_debug)"
    [ -z "$val" ] && val=1
    if [ "$val" = "1" ]; then
      log_feat "InitDebug: enabled"
    else
      log_feat "InitDebug: disabled"
    fi
    patch_cmdline "init_debug" "init_debug=$val"
  fi

  if fk_feat_has "warm_reboot"; then
    val="$(fk_feat_get warm_reboot)"
    [ -z "$val" ] && val=1
    if [ "$val" = "1" ]; then
      log_feat "Warm reboot: forced"
    else
      log_feat "Warm reboot: default"
    fi
    patch_cmdline "warm_reboot" "warm_reboot=$val"
  fi

  if fk_feat_has "legacy_timestamp_source"; then
    val="$(fk_feat_get legacy_timestamp_source)"
    [ -z "$val" ] && val=1
    log_feat "Legacy timestamp source: mode $val"
    patch_cmdline "legacy_timestamp_source" "legacy_timestamp_source=$val"
    fk_feat_legacy_timestamp=1
  fi

  if fk_feat_has "no_msm_perf_boost"; then
    val="$(fk_feat_get no_msm_perf_boost)"
    [ -z "$val" ] && val=1
    if [ "$val" = "1" ]; then
      log_feat "MSM performance boost: disabled"
    else
      log_feat "MSM performance boost: enabled"
    fi
    patch_cmdline "no_msm_perf_boost" "no_msm_perf_boost=$val"
  fi

  if fk_feat_has "legacy_ir_hal"; then
    val="$(fk_feat_get legacy_ir_hal)"
    [ -z "$val" ] && val=1
    if [ "$val" = "1" ]; then
      log_feat "IR HAL: legacy spidev (fk_feat)"
    else
      log_feat "IR HAL: LIRC-based (fk_feat)"
    fi
    patch_cmdline "legacy_ir_hal" "legacy_ir_hal=$val"
    fk_feat_legacy_ir=1
  fi

  if fk_feat_has "dma_buf_env"; then
    val="$(fk_feat_get dma_buf_env)"
    [ -z "$val" ] && val=1
    if [ "$val" = "1" ]; then
      log_feat "DMA-BUF heaps: enabled (fk_feat)"
    else
      log_feat "DMA-BUF heaps: hidden (fk_feat)"
    fi
    patch_cmdline "dma_buf_env" "dma_buf_env=$val"
    fk_feat_dma_buf_env=1
  fi

  if fk_feat_has "sdcardfs"; then
    val="$(fk_feat_get sdcardfs)"
    [ -z "$val" ] && val=1
    if [ "$val" = "1" ]; then
      log_feat "SDCARD_FS: enabled (fk_feat)"
    else
      log_feat "SDCARD_FS: disabled (fk_feat)"
    fi
    patch_cmdline "sdcardfs" "sdcardfs=$val"
    fk_feat_sdcardfs=1
  fi
fi

if [ ! -e /vendor/etc/fstab.qcom ] && [ ! -e /vendor/bin/hw ] && [ ! -f /vendor/build.prop ]; then
  mount -o ro /vendor 2>/dev/null || \
    mount -o ro /dev/block/mapper/vendor /vendor 2>/dev/null || \
    mount -o ro /dev/block/by-name/vendor /vendor 2>/dev/null
fi

fstab_has_first_stage() {
  [ -f "$1" ] && \
    grep -v '^[[:space:]]*#' "$1" | grep "first_stage_mount" | grep -E -q '(/system|/vendor)'
}

init_two_stage=0
if fstab_has_first_stage /vendor/etc/fstab.qcom; then
  init_two_stage=1
elif [ -f "$SPLITIMG/ramdisk.cpio" ]; then
  for fstab_path in system/etc/fstab.qcom \
                    vendor/etc/fstab.qcom \
                    first_stage_ramdisk/system/etc/fstab.qcom \
                    first_stage_ramdisk/vendor/etc/fstab.qcom \
                    first_stage_ramdisk/fstab.qcom; do
    if magiskboot cpio "$SPLITIMG/ramdisk.cpio" "exists $fstab_path" >/dev/null 2>&1; then
      rm -f "$AKHOME/rfstab"
      if magiskboot cpio "$SPLITIMG/ramdisk.cpio" "extract $fstab_path $AKHOME/rfstab" >/dev/null 2>&1 && \
         fstab_has_first_stage "$AKHOME/rfstab"; then
        init_two_stage=1
        break
      fi
    fi
  done
  rm -f "$AKHOME/rfstab"
fi

if [ "$init_two_stage" -eq 1 ]; then
  log_rom "Two-stage init detected"
  patch_cmdline "tsinit" "tsinit"
elif [ -f "$SPLITIMG/ramdisk.cpio" ] || [ -f /vendor/etc/fstab.qcom ]; then
  log_rom "Legacy init detected"
else
  log_warn "Init type: skipping detection, no ramdisk or vendor fstab"
fi

if [ "$fk_feat_legacy_ir" -eq 0 ]; then
  if [ -d /vendor/bin/hw ]; then
    if [ -f /vendor/bin/hw/android.hardware.ir-service.lineage ]; then
      log_feat "IR HAL: LIRC-based"
    else
      log_feat "IR HAL: legacy spidev"
      patch_cmdline "legacy_ir_hal" "legacy_ir_hal=1"
    fi
  else
    log_warn "IR HAL: skipping detection, vendor not mounted"
  fi
fi

sys_prop=""
for p in /system/system/build.prop /system/build.prop /system_root/system/build.prop /system_root/build.prop; do
  if [ -f "$p" ]; then
    sys_prop="$p"
    break
  fi
done

android_ver=""
if [ -n "$sys_prop" ]; then
  android_ver=$(file_getprop "$sys_prop" ro.build.version.release)
  android_ver=${android_ver%%.*}
fi

if [ "$fk_feat_legacy_timestamp" -eq 0 ]; then
  if [ -n "$sys_prop" ]; then
    if [ "$android_ver" -le 11 ] 2>/dev/null; then
      patch_cmdline "legacy_timestamp_source" "legacy_timestamp_source=1"
      log_feat "Legacy timestamp source: enabled"
    else
      patch_cmdline "legacy_timestamp_source" "legacy_timestamp_source=0"
      log_feat "Legacy timestamp source: not needed"
    fi
  fi
fi

if [ "$fk_feat_sdcardfs" -eq 0 ]; then
  if [ -n "$sys_prop" ]; then
    if [ "$android_ver" -lt 13 ] 2>/dev/null; then
      log_feat "SDCARD_FS: enabled"
      patch_cmdline "sdcardfs" "sdcardfs=1"
    else
      log_feat "SDCARD_FS: disabled"
      patch_cmdline "sdcardfs" "sdcardfs=0"
    fi
  else
    log_warn "SDCARD_FS: disabled, system build.prop not found"
    patch_cmdline "sdcardfs" "sdcardfs=0"
  fi
fi

if [ "$fk_feat_dma_buf_env" -eq 0 ]; then
  if [ -d /vendor/etc ]; then
    dma_buf_ok=1
    dma_buf_reason=""

    for qlib in /vendor/lib/libqcodec2.so /vendor/lib64/libqcodec2.so; do
      if [ -f "$qlib" ] && ! strings "$qlib" 2>/dev/null | grep -q "C2StoreDmaBufUsageStruct"; then
        dma_buf_ok=0
        dma_buf_reason="ION-only vendor Codec2"
        break
      fi
    done

    # Skip vendor_sepolicy.cil, which inherits platform dmabuf type attributes
    if [ "$dma_buf_ok" -eq 1 ]; then
      if [ ! -f /vendor/etc/selinux/vendor_file_contexts ] || \
         ! grep -q "/dev/dma_heap" /vendor/etc/selinux/vendor_file_contexts 2>/dev/null; then
        dma_buf_ok=0
        dma_buf_reason="vendor lacks DMA-BUF file_contexts"
      fi
    fi

    if [ "$dma_buf_ok" -eq 1 ]; then
      if ! grep -q "/dev/dma_heap" /vendor/etc/ueventd.rc /vendor/ueventd*.rc 2>/dev/null; then
        dma_buf_ok=0
        dma_buf_reason="vendor lacks DMA-BUF ueventd rules"
      fi
    fi

    if [ "$dma_buf_ok" -eq 1 ]; then
      log_feat "DMA-BUF heaps: enabled"
      patch_cmdline "dma_buf_env" "dma_buf_env=1"
    else
      log_feat "DMA-BUF heaps: hidden ($dma_buf_reason)"
      patch_cmdline "dma_buf_env" "dma_buf_env=0"
    fi
  else
    log_warn "DMA-BUF heaps: hidden, vendor not mounted"
    patch_cmdline "dma_buf_env" "dma_buf_env=0"
  fi
fi

[ -f "$AKHOME/dtb" ] && [ -f "$SPLITIMG/kernel_dtb" ] && cp -f "$AKHOME/dtb" "$SPLITIMG/kernel_dtb"

flash_boot;
flash_generic dtbo;
## end boot install
