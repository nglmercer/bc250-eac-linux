#!/usr/bin/env bash
# Read-only Easy Anti-Cheat Linux v2 readiness audit for the BC-250.
# This script does not change firmware, packages, boot entries, or kernel settings.

set -u

pass=0
fail=0
warn=0

say_ok() { printf '[ OK ] %s\n' "$*"; pass=$((pass + 1)); }
say_fail() { printf '[FAIL] %s\n' "$*"; fail=$((fail + 1)); }
say_warn() { printf '[WARN] %s\n' "$*"; warn=$((warn + 1)); }
say_info() { printf '[INFO] %s\n' "$*"; }

have_cmd() { command -v "$1" >/dev/null 2>&1; }

efi_var_byte() {
    local name=$1 file="/sys/firmware/efi/efivars/$1-8be4df61-93ca-11d2-aa0d-00e098032b8c"
    [ -r "$file" ] || return 1
    tail -c +5 "$file" 2>/dev/null | od -An -tu1 2>/dev/null | tr -d ' \n'
}

print_header() {
    printf 'BC-250 EAC Linux readiness audit\n'
    printf '================================\n\n'
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        say_info "distribution: ${NAME:-unknown} ${VERSION:-}"
    fi
    say_info "kernel: $(uname -r)"
    say_info "board: $(cat /sys/class/dmi/id/board_vendor 2>/dev/null) $(cat /sys/class/dmi/id/board_name 2>/dev/null)"
    say_info "firmware: $(cat /sys/class/dmi/id/bios_vendor 2>/dev/null) $(cat /sys/class/dmi/id/bios_version 2>/dev/null) $(cat /sys/class/dmi/id/bios_date 2>/dev/null)"
    printf '\n'
}

check_uefi() {
    printf '%s\n' '-- Boot mode --'
    if [ -d /sys/firmware/efi ]; then
        say_ok 'system booted in UEFI mode'
    else
        say_fail 'system is not booted in UEFI mode'
    fi
}

check_tpm() {
    printf '\n%s\n' '-- TPM 2.0 and measured boot --'
    if [ "$(cat /sys/class/tpm/tpm0/tpm_version_major 2>/dev/null)" = 2 ]; then
        say_ok 'TPM 2.0 device is present'
    else
        say_fail 'no TPM 2.0 device is visible to Linux'
    fi

    if [ -d /sys/class/tpm/tpm0/pcr-sha256 ]; then
        say_ok 'SHA-256 PCR bank is active'
    else
        say_fail 'SHA-256 PCR bank is not active or no TPM exists'
    fi

    if [ -r /sys/kernel/security/tpm0/binary_bios_measurements ] || [ -r /sys/kernel/security/tpm0/binary_bios_measurements_events ]; then
        say_ok 'a BIOS measurements/event-log path is visible'
    else
        say_warn 'no TPM BIOS measurement log is visible (or securityfs is not mounted/readable)'
    fi
}

check_iommu() {
    printf '\n%s\n' '-- IOMMU --'
    if [ -e /sys/firmware/acpi/tables/IVRS ] || [ -e /sys/firmware/acpi/tables/DMAR ]; then
        say_ok 'firmware exposes an IOMMU ACPI table (IVRS or DMAR)'
    else
        say_fail 'firmware does not expose IVRS/DMAR in this boot'
    fi

    local groups=0
    if [ -d /sys/kernel/iommu_groups ]; then
        groups=$(find /sys/kernel/iommu_groups -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l)
    fi
    if [ "$groups" -gt 0 ]; then
        say_ok "Linux created $groups IOMMU groups"
    else
        say_fail 'Linux created no IOMMU groups'
    fi

    if tr ' ' '\n' < /proc/cmdline | grep -qx 'iommu.passthrough=0'; then
        say_ok 'iommu.passthrough=0 is present'
    else
        say_warn 'iommu.passthrough=0 is not present in the current boot command line'
    fi
}

check_secure_boot() {
    printf '\n%s\n' '-- Secure Boot and lockdown --'
    local sb setupmode
    sb=$(efi_var_byte SecureBoot || true)
    setupmode=$(efi_var_byte SetupMode || true)

    case "$sb" in
        1) say_ok 'SecureBoot variable reports enabled' ;;
        0) say_fail 'SecureBoot variable reports disabled' ;;
        *) say_fail 'SecureBoot variable is absent/unreadable (firmware likely lacks support)' ;;
    esac

    case "$setupmode" in
        0) say_ok 'SetupMode variable reports disabled/user mode' ;;
        1) say_warn 'SetupMode variable reports enabled/setup mode' ;;
        *) say_warn 'SetupMode variable is absent/unreadable' ;;
    esac

    if [ -r /sys/kernel/security/lockdown ]; then
        local lockdown
        lockdown=$(cat /sys/kernel/security/lockdown)
        say_info "lockdown state: $lockdown"
        if printf '%s' "$lockdown" | grep -q '\[integrity\]'; then
            say_ok 'kernel lockdown is in integrity mode'
        else
            say_fail 'kernel lockdown is not in integrity mode'
        fi
    else
        say_warn 'lockdown state is not readable'
    fi

    if [ -r /sys/kernel/security/lsm ]; then
        local lsm
        lsm=$(cat /sys/kernel/security/lsm)
        say_info "LSM order: $lsm"
        if printf '%s' "$lsm" | tr ',' '\n' | grep -qx bpf; then
            say_ok 'BPF LSM is active'
        else
            say_fail 'BPF LSM is not active'
        fi
    fi

    if [ "$(cat /sys/module/module/parameters/sig_enforce 2>/dev/null)" = Y ]; then
        say_ok 'kernel module signature enforcement is active'
    else
        say_fail 'kernel module signature enforcement is not active'
    fi
}

check_cmdline() {
    printf '\n%s\n' '-- EAC kernel command-line requirements --'
    local opt missing=0
    for opt in \
        lockdown=integrity \
        lsm=landlock,lockdown,yama,integrity,bpf \
        iommu.passthrough=0 \
        module.sig_enforce=1 \
        sysctl.kernel.kexec_load_disabled=1; do
        if tr ' ' '\n' < /proc/cmdline | grep -qx "$opt"; then
            say_ok "$opt"
        else
            say_warn "$opt is missing in the current boot"
            missing=$((missing + 1))
        fi
    done
    if [ "$missing" -gt 0 ]; then
        say_info 'missing options are normal in a non-EAC boot; CachyOS adds them to the dedicated EAC entry'
    fi
}

check_boot_chain() {
    printf '\n%s\n' '-- Boot chain and CachyOS EAC packages --'
    if have_cmd bootctl; then
        bootctl status 2>/dev/null | sed -n '/Current Boot Loader:/,/^$/p' | sed 's/^/[INFO] /' | head -20
        bootctl status 2>/dev/null | grep -i 'Secure Boot' | sed 's/^/[INFO] bootctl: /' || true
    fi

    if have_cmd eac-setup; then
        say_ok 'eac-setup is installed'
    else
        say_warn 'eac-setup is not installed'
    fi

    if have_cmd pacman; then
        local pkg
        for pkg in cachyos-settings linux-cachyos-eac systemd-boot-cachyos-signed cachyos-eac-signing-key sbctl sbsigntools tpm2-tools; do
            if pacman -Q "$pkg" >/dev/null 2>&1; then
                say_ok "package installed: $pkg $(pacman -Q "$pkg" 2>/dev/null | awk '{print $2}')"
            else
                say_warn "package missing: $pkg"
            fi
        done
    fi
}

print_summary() {
    printf '\n%s\n' '-- Summary --'
    printf 'passes: %d, warnings: %d, failures/blockers: %d\n' "$pass" "$warn" "$fail"
    if [ "$fail" -gt 0 ]; then
        printf 'The machine is not ready for EAC Linux v2 yet. See docs/eac-requirements.md and docs/roadmap.md.\n'
    else
        printf 'No blocker was detected by this script. Still run sudo eac-status inside the CachyOS EAC boot entry.\n'
    fi
}

print_header
check_uefi
check_tpm
check_iommu
check_secure_boot
check_cmdline
check_boot_chain
print_summary
