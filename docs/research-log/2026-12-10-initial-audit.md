# Research log — initial audit, 2026-12-10

## Scope

Initial repository, firmware, hardware, and OS review for the goal:

> Run Fortnite on a BC-250 through Epic's official Linux/EAC v2 path.

No firmware was written and no system setting was changed.

## Repository audit: `MrrZed0/bc-250-bios`

A clone was made only for inspection. File types and hashes were checked locally.

Findings:

```text
BC250_3.00.ROM              34,236 bytes      HTML document
BC250_3.00_CHIPSETMENU.ROM  34,368 bytes      HTML document
Robin5.00                   16,777,216 bytes  data, matches known stock P5.00 SHA-256
AfuEfix64.efi                  569,072 bytes  PE32+ EFI executable
```

The two P3.00 files therefore cannot be valid BC-250 firmware images. They should be treated as corrupt mirror artifacts.

## Known-good image validation

A valid community P3.00 Chipset Menu image was obtained from an independent mirror and matched the published hash:

```text
size:    16,777,216 bytes
sha256:  48fbe5d366e6a56e2fdffdca848426216ba1f083610dab63db89d2f4e6c940b5
```

The `Robin5.00` stock image matched:

```text
sha256:  0d6f136cb120cf3b2de26d5c4d7f255604fdbf4b9442af5ba55419b95b89aa82
```

## Static firmware analysis

Using `MTSistemi/bc250-bios-compare` plus additional inventory scripts:

- 7 form sets were parsed in each image;
- `AMD CBS` contains 1,193 entries, 651 conditionally hidden;
- main `Setup` contains 283 entries, 204 conditionally hidden;
- IOMMU entries exist in both `AmdSetup` and main `Setup`;
- TPM/fTPM/LPC/SPI TPM strings exist;
- Secure Boot strings exist;
- no obviously named `Tcg2Dxe`, `Tcg2Pei`, `Tpm2*`, `AuthVariable*`, or `SecureBoot*` module appeared in the 233-entry named-module inventory.

This suggests the hardest missing component is a complete firmware implementation, not merely hidden UI exposure.

## Live system audit

Reference machine:

```text
board:      ASRock AMD BC-250
BIOS:       AMI P3.00, 2021-12-09
CPU:        AMD BC-250, 6 cores / 12 threads enabled
GPU:        Cyan Skillfish [1002:13fe]
OS:         CachyOS Linux
kernel:     7.3.6-3-cachyos
boot mode:  UEFI
bootloader: Limine 11.4.1
```

Security state:

```text
Secure Boot: disabled (unsupported)
TPM2 Support: no
/dev/tpm*: absent
lockdown: [none]
IOMMU groups: 0
```

Useful OS fact:

```text
eac-setup: present
eac-status: present
cachyos-settings: 1:1.4.5-1
linux-cachyos-eac: not installed
systemd-boot-cachyos-signed: not installed
```

## Interpretation

The critical path is:

```text
TPM hardware validation
  -> firmware TCG/measured-boot support
  -> firmware Secure Boot/authenticated-variable support
  -> CachyOS signed EAC boot chain
  -> Epic/Fortnite validation
```

IOMMU is also required and may be solvable through configuration, but its stability needs independent validation because community documentation is inconsistent.

## Decision

Create a clean public project rather than republishing the cloned mirror. The project will not contain proprietary firmware images or corrupt ROM artifacts.
