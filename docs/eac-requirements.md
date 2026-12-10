# EAC Linux v2 requirements on the BC-250

Epic's EAC Linux v2 model relies on platform security rather than a Linux kernel driver. The exact enforcement can evolve while Fortnite is in beta, so this document separates the currently documented requirements from validation evidence collected on the BC-250.

## Requirement matrix

| Requirement | Linux/firmware evidence | Reference BC-250 result | Status |
|---|---|---|---|
| UEFI mode | `/sys/firmware/efi` exists | yes | pass |
| TPM 2.0 device | `/sys/class/tpm/tpm0/tpm_version_major` is `2` | no TPM device | blocker |
| SHA-256 PCR bank | `/sys/class/tpm/tpm0/pcr-sha256` exists | absent | blocker |
| Measured boot event log | TPM event log available through kernel/securityfs | absent | blocker |
| Secure Boot enabled | `bootctl status` / `sbctl status` | `disabled (unsupported)` | blocker |
| Setup Mode disabled | `sbctl status` | cannot evaluate without Secure Boot support | blocker |
| Distro-recognized boot signature | EAC CA / distro CA chain, not arbitrary self-signing | not configured | blocked by firmware |
| IOMMU enabled in firmware | ACPI `IVRS`/`DMAR`, `/sys/kernel/iommu_groups` | no IVRS/groups in current boot | blocker, probably configurable |
| Kernel lockdown integrity | `/sys/kernel/security/lockdown` contains `[integrity]` | currently `[none]` | OS-side, blocked by Secure Boot |
| BPF LSM active | `bpf` in `/sys/kernel/security/lsm` | kernel supports it; EAC entry not configured | OS-side |
| Module signatures enforced | `/sys/module/module/parameters/sig_enforce` is `Y` | not in current normal boot | OS-side |
| kexec loading disabled | `sysctl.kernel.kexec_load_disabled=1` on cmdline/sysctl | already present in reference cmdline | partial pass |
| Boot manager verifies and measures | systemd-boot path signed by CachyOS EAC CA | current normal boot uses Limine | OS-side, solvable |
| Fortnite/EAC userspace | Epic launcher + EAC service | not tested | final validation only |

## Important interpretation

### Secure Boot is not only a menu toggle

A working implementation needs several pieces to agree:

1. authenticated UEFI variable support for `PK`, `KEK`, `db`, `dbx` and `SecureBoot`;
2. firmware image verification policy;
3. a setup or enrollment path for keys;
4. signed shim/boot manager/kernel chain;
5. correct measurement of the Secure Boot policy into the TPM.

Exposing a hidden “Secure Boot” string in an IFR menu is not evidence that all of that exists.

### TPM presence is not only hardware

The BC-250 has an 18-pin LPC header (`TPMS1`), but a discrete TPM can only help if firmware:

1. routes or probes the LPC device;
2. initializes it in PEI/DXE;
3. exposes TPM 2.0 ACPI objects;
4. measures the boot chain into PCRs;
5. activates a SHA-256 PCR bank.

A module visible in Linux as `/dev/tpm0` without correct measurement is still not enough.

### IOMMU is required but historically controversial on BC-250

Older community documentation said IOMMU was broken and should be disabled. Newer reverse-engineering notes report that enabling both SVM and IOMMU produces a valid IVRS table and IOMMU groups. Treat this as **unresolved until tested per kernel/firmware combination**. EAC wants IOMMU enabled and passthrough disabled.

### CachyOS-specific path

CachyOS already provides:

- `linux-cachyos-eac`
- `systemd-boot-cachyos-signed`
- `cachyos-eac-signing-key`
- `eac-setup` and `eac-status` through `cachyos-settings`

The reference machine already has `eac-setup` and `cachyos-settings 1:1.4.5-1`, but not the EAC kernel/signing packages. This part should be straightforward **after** firmware gains TPM, measured boot, Secure Boot and IOMMU.

## Validation commands

Use the read-only audit script first:

```bash
./scripts/audit-eac.sh
```

Manual checks:

```bash
# TPM
cat /sys/class/tpm/tpm0/tpm_version_major 2>/dev/null
ls /sys/class/tpm/tpm0/pcr-sha256 2>/dev/null

# IOMMU firmware exposure
ls /sys/firmware/acpi/tables/IVRS /sys/firmware/acpi/tables/DMAR 2>/dev/null
ls /sys/kernel/iommu_groups 2>/dev/null | wc -l

# Secure Boot / lockdown
bootctl status 2>/dev/null | grep -i 'secure boot'
cat /sys/kernel/security/lockdown 2>/dev/null
cat /sys/kernel/security/lsm 2>/dev/null

# Module signature enforcement
cat /sys/module/module/parameters/sig_enforce 2>/dev/null

# CachyOS EAC packages
pacman -Q linux-cachyos-eac systemd-boot-cachyos-signed cachyos-eac-signing-key 2>/dev/null
```

On a fully configured machine, run CachyOS's own verifier as root:

```bash
sudo eac-status
```

## Final acceptance criteria

The project should not be considered complete when Fortnite merely launches once. Minimum acceptance evidence:

1. `sudo eac-status` passes in the dedicated CachyOS EAC boot entry.
2. `/sys/class/tpm/tpm0` exists with an active SHA-256 PCR bank.
3. ACPI exposes `IVRS`, Linux creates IOMMU groups, and `iommu.passthrough=0` is active.
4. Secure Boot is enabled, Setup Mode is disabled, and the CachyOS EAC CA verifies the boot chain.
5. Lockdown is `[integrity]`, BPF LSM is active, and module signature enforcement is on.
6. Fortnite starts through Epic's official launcher path and reaches gameplay without EAC integrity errors.
7. A normal non-EAC boot entry still works for experimentation and recovery.
