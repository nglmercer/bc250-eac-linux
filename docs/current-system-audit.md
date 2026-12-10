# Reference system audit — 2026-12-10

This audit was collected from the project owner's BC-250 running CachyOS. It is a point-in-time baseline, not a universal result for every board.

## Hardware and firmware identity

```text
sys_vendor:    Default string
product_name:  AMD BC-250
board_vendor:  ASRock
board_name:    AMD BC-250
bios_vendor:   American Megatrends Inc.
bios_version:  P3.00
bios_date:     12/09/2021
CPU:           AMD BC-250, 6 enabled cores / 12 threads
GPU:           AMD/ATI Cyan Skillfish [BC-250] [1002:13fe]
```

## Operating system baseline

```text
Distribution:  CachyOS Linux
Kernel:        7.3.6-3-cachyos
Boot mode:     UEFI
Boot loader:   Limine 11.4.1
```

Relevant kernel configuration:

```text
CONFIG_BPF_LSM=y
CONFIG_SECURITY_LOCKDOWN_LSM=y
CONFIG_MODULE_SIG=y
CONFIG_AMD_IOMMU=y
CONFIG_KEXEC=y
CONFIG_KEXEC_FILE=y
```

The kernel command line already contains:

```text
sysctl.kernel.kexec_load_disabled=1
```

## Security requirement state

| Check | Observed value | Meaning |
|---|---|---|
| Lockdown | `[none] integrity confidentiality` | no integrity lockdown active |
| Secure Boot | `disabled (unsupported)` in `bootctl` | firmware does not currently provide a working Secure Boot path |
| TPM2 Support | `no` in `bootctl` | no usable TPM 2.0 device |
| `/dev/tpm*` | absent | kernel has no TPM device |
| `/sys/class/tpm` | empty | no TPM exposed |
| IOMMU groups | `0` | IOMMU absent/inactive in this boot |
| ACPI IVRS/DMAR | not present in firmware check used by `eac-setup` | firmware did not expose an enabled IOMMU table |
| `linux-cachyos-eac` | not installed | OS EAC boot entry not configured |
| `systemd-boot-cachyos-signed` | not installed | no CachyOS-signed systemd-boot path configured |
| `sbctl` | not installed | setup tools missing |
| `cachyos-settings` | `1:1.4.5-1` | new enough for current `eac-setup` implementation |

`eac-setup` and `eac-status` are already present at `/usr/bin/eac-setup` and `/usr/bin/eac-status`.

## Firmware variable observations

The `AmdSetup` UEFI variable exists:

```text
/sys/firmware/efi/efivars/AmdSetup-3a997502-647a-4c82-998e-52ef9486a247
length: 2233 bytes including 4-byte efivarfs attributes
AmdSetup.IOMMU byte: 0x0f (Auto)
```

The normal AMI `Setup` variable was not present in efivarfs in this boot. In the stock IFR, the visible CPU-configuration IOMMU setting defaults to `Disabled`; this is consistent with the missing IVRS/IOMMU groups.

## Immediate blockers in priority order

1. **No working Secure Boot implementation in the installed firmware path.**
2. **No TPM device.** Even if a compatible LPC module is installed, firmware must initialize and measure it.
3. **IOMMU disabled.** This may be a setting, but it requires validation because older BC-250 documentation reports instability.
4. **No EAC boot chain.** Limine can remain the normal boot manager, but the EAC path needs the separate CachyOS-signed systemd-boot firmware entry.

## What should not be prioritized yet

The following are useful performance/research topics but are not prerequisites for Fortnite/EAC:

- 8-core CPU unlock;
- 40-CU GPU unlock;
- GPU frequency/voltage governor work;
- custom kernel patches.

Some of those conflict with EAC's signed-module and lockdown requirements. They should be treated as optional parallel work or firmware-level experiments after the security boot chain is stable.
