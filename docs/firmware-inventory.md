# BC-250 firmware inventory notes

This document records the initial static firmware review performed for the EAC/Linux plan. It is not a complete reverse-engineering proof; it is a reproducible starting point.

## Images inspected

| Image | Type | Size | SHA-256 |
|---|---:|---:|---|
| `BC250_3.00_CHIPSETMENU.ROM` | community-modified P3.00 | 16,777,216 | `48fbe5d366e6a56e2fdffdca848426216ba1f083610dab63db89d2f4e6c940b5` |
| `Robin5.00` | stock P5.00 | 16,777,216 | `0d6f136cb120cf3b2de26d5c4d7f255604fdbf4b9442af5ba55419b95b89aa82` |

The images were inspected with the open-source `MTSistemi/bc250-bios-compare` parser plus additional string/module inventory scripts. No image was flashed.

## Corrupt mirror warning

The files named `BC250_3.00.ROM` and `BC250_3.00_CHIPSETMENU.ROM` in `MrrZed0/bc-250-bios` are not valid ROMs:

- `BC250_3.00.ROM`: 34,236 bytes, starts as HTML;
- `BC250_3.00_CHIPSETMENU.ROM`: 34,368 bytes, starts as HTML.

They appear to be saved web pages rather than firmware. They must not be flashed or republished as `.ROM` files. The `Robin5.00` file in the same repository does match the known stock P5.00 hash above, but that is a different issue.

## IFR/menu observations

Both inspected images expose seven high-level form sets, including:

- `AMD CBS` — 1,193 entries, 651 conditionally hidden;
- main `Setup` — 283 entries, 204 conditionally hidden;
- recovery, HTTP boot, Realtek network, NVMe and SIO form sets.

Relevant IOMMU entries exist:

- `AmdSetup` offset `0x264`: `IOMMU`, options `Disabled`, `Enabled`, `Auto`, default `Auto`;
- main `Setup` offset `0xD2`: `IOMMU`, options `Disabled`/`Enabled`, default `Disabled` in the stock variables;
- related IOMMU page-table and clock-gating controls in `AMD CBS`.

This supports the theory that IOMMU can be enabled through firmware configuration, but it does not prove stability on every kernel.

## TPM-related strings

The decompressed firmware contains visible strings such as:

- `AMD fTPM configuration`
- `AMD fTPM Settings`
- `AMD fTPM switch`
- `AMD CPU fTPM`
- `AMD CPU fTPM Disabled`
- `Erase fTPM NV for factory reset`
- `Route to LPC TPM`
- `Route to SPI TPM`
- help text mentioning `OnBoard SPI TPM2.0`

These strings are important evidence that the AMI/ASRock code base was derived from a platform template with TPM support. However, these strings were **not** found as active entries in the parsed Setup/AMD CBS IFR trees.

## Secure Boot strings

The images also contain strings including:

- `SecureBoot`
- `SecureBootSetup`
- `Secure Boot Violation`
- `Invalid signature detected. Check Secure Boot Policy in Setup`

Again, these are evidence of platform-template remnants or partial integration, not proof of a functional Secure Boot implementation.

## UEFI module inventory concern

A scan of 233 named firmware modules did **not** show obvious module names such as:

- `Tcg2Dxe`
- `Tcg2Pei`
- `TcgDxe` / `TcgPei`
- `Tpm2*`
- `AuthVariable*`
- `SecureBoot*`

`SecurityStubDxe` is present, but by itself it is not a complete Secure Boot, authenticated-variable, TPM initialization, or measured-boot chain.

This is a negative-result inventory, not absolute proof: a vendor can use different module names or fold functionality into other binaries. It is nevertheless a strong indication that simply exposing hidden setup text will not provide EAC-grade TPM measured boot and Secure Boot.

## Research implications

1. A discrete TPM module on `TPMS1` is necessary for the hardware path but probably insufficient by itself.
2. The correct first firmware milestone is an **inventory/dependency map** of existing modules, not random menu unlocking.
3. A donor-module or open-EDK2 port must include the complete chain: TPM hardware access, TPM ACPI exposure, TCG measurement PEI/DXE, authenticated variables, image verification, key enrollment UI/protocols.
4. Community reports say `jwagnervaz` has Secure Boot CA 2023 working at BIOS level, but no public reproducible artifact was found during this initial pass. Coordinating with that work is likely more productive than duplicating it.

## Useful analysis tools

- `MTSistemi/bc250-bios-compare` — reads BC-250 IFR menus, hidden entries, variables, and image differences.
- `RescueMei/BC250-DXEv3-BIOSMOD` — xdelta-based local patching model and DXE driver ecosystem for core/SMU/ACPI/menu work.
- `UEFITool` / `UEFIPatch` / `IFRExtractor-RS` — general firmware analysis.
- EDK2 SecurityPkg — reference implementation for TPM 2.0 measured boot (`Tcg2Dxe`, `Tcg2Pei`) and Secure Boot concepts.

## Evidence to collect next

For each firmware image or candidate patch, record:

```text
image file name:
image SHA-256:
source:
base version:
module list hash:
does it expose TPM ACPI object? yes/no/unknown
does Linux see /dev/tpm0? yes/no
are SHA-256 PCRs active? yes/no
is a TPM event log present? yes/no
does UEFI report Secure Boot support? yes/no
can PK/KEK/db be enrolled? yes/no
does a signed test EFI binary boot? yes/no
does an unsigned test EFI binary fail? yes/no
```

That matrix is more meaningful than “Secure Boot menu appears”.
