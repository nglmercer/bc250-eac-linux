# BC-250 EAC Linux Enablement

Research and implementation plan for making an ASRock/AMD **BC-250** board pass the security requirements of **Easy Anti-Cheat Linux v2**, with the practical goal of running **Fortnite on Linux** through Epic's official Linux/Proton path.

This is **not** a BIOS redistribution repository. Firmware images belong to their respective vendors and must be supplied locally by each user. This project focuses on reproducible audits, local patch tooling, hardware notes, validation procedures, and community coordination.

Hay un [resumen técnico en español](docs/es/resumen.md).

> [!WARNING]
> BC-250 firmware work can permanently brick the board. Do not flash anything without a verified backup and an external SPI recovery path such as a CH347/CH341A programmer. Nothing here is endorsed by AMD, ASRock, Epic Games, or CachyOS.

## Current conclusion

A stock BC-250 is **not currently ready** for EAC Linux v2:

| Requirement | Current BC-250 state | Blocking work |
|---|---|---|
| UEFI boot | Already supported | None |
| TPM 2.0 | No device detected; board has an 18-pin LPC `TPMS1` header but no module | Buy/verify a compatible LPC TPM module **and** make firmware measure/expose it |
| Secure Boot | Firmware reports unsupported/disabled | Port or enable a complete UEFI Secure Boot key/verification chain |
| Measured boot | Not available without working TPM + TCG firmware modules | Port/enable TCG PEI/DXE support |
| IOMMU | Present in firmware but disabled on the test system; community reports conflict | Validate enablement and stability per kernel |
| Distro-signed kernel | CachyOS provides `linux-cachyos-eac` | Install/configure only after firmware prerequisites work |
| EAC boot manager | CachyOS provides signed systemd-boot path | Can coexist with Limine as a separate firmware boot entry |

The most important finding so far is that **a hardware TPM module alone is probably not enough**. The inspected P3.00/P5.00 firmware contains user-interface strings related to AMD fTPM and LPC/SPI TPM routing, but the module inventory does not show an obvious complete TPM/TCG/Secure Boot implementation. That means the difficult work is firmware integration, not just buying the TPM.

## Repository contents

- [`docs/roadmap.md`](docs/roadmap.md) — phased implementation plan.
- [`docs/eac-requirements.md`](docs/eac-requirements.md) — requirement matrix and validation commands.
- [`docs/current-system-audit.md`](docs/current-system-audit.md) — audit of the reference BC-250/CachyOS machine.
- [`docs/firmware-inventory.md`](docs/firmware-inventory.md) — initial UEFI/IFR firmware findings.
- [`docs/tpm-hardware.md`](docs/tpm-hardware.md) — TPM header, module selection, and hardware safety notes.
- [`docs/references.md`](docs/references.md) — upstream documentation and community research links.
- [`scripts/audit-eac.sh`](scripts/audit-eac.sh) — read-only local EAC readiness audit.
- [`scripts/verify-firmware-image.sh`](scripts/verify-firmware-image.sh) — validates firmware image size/type/hash before any further use.
- [`patches/README.md`](patches/README.md) — patch distribution policy and future local patch pipeline.

## Quick audit

```bash
./scripts/audit-eac.sh
```

The script is read-only. It reports TPM, IOMMU, Secure Boot, lockdown, bootloader, kernel, and CachyOS EAC package state without changing the system.

## Firmware image safety

Do **not** use the P3.00 `.ROM` files currently present in `MrrZed0/bc-250-bios`: they are small HTML documents, not 16 MiB firmware images. Before using any image, run:

```bash
./scripts/verify-firmware-image.sh /path/to/image.rom
```

A valid BC-250 firmware image is exactly **16,777,216 bytes**. The known-good community P3.00 Chipset Menu image currently has this SHA-256:

```text
48fbe5d366e6a56e2fdffdca848426216ba1f083610dab63db89d2f4e6c940b5
```

## Development principles

1. **Recovery before experimentation.** No flash without a known-good backup and external programmer.
2. **No proprietary firmware in git.** Use hashes, deltas, and user-supplied local images.
3. **Measure first.** Every feature starts with an audit and ends with reproducible validation evidence.
4. **Security chain before performance.** Fortnite/EAC depends on TPM, measured boot, Secure Boot, and IOMMU—not on CPU core or CU unlocks.
5. **No anti-cheat bypass.** This project enables documented platform-security features; it does not hide, forge, weaken, or circumvent anti-cheat measurements.

## Spanish / resumen corto

El objetivo es preparar el BC-250 para Fortnite en Linux con EAC v2. El bloqueo principal no es el rendimiento: son **TPM 2.0 + measured boot + Secure Boot + IOMMU**. La placa tiene un header TPM LPC de 18 pines, pero el firmware stock no parece incluir la cadena completa de TPM/TCG/Secure Boot. El plan está en [`docs/roadmap.md`](docs/roadmap.md).
