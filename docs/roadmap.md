# Roadmap: BC-250 to EAC Linux v2 / Fortnite

This roadmap is ordered by dependency. The key principle is simple: **do not spend time on performance unlocks until the security boot chain is proven**.

## Milestone 0 — Recovery and reproducibility gate

**Goal:** make it impossible for a failed experiment to become a permanent brick.

### Tasks

- [ ] Acquire a CH347/CH341A or equivalent SPI programmer.
- [ ] Verify the BC-250 `J4004` SPI header wiring with a multimeter before connecting anything.
- [ ] Dump the current firmware twice externally.
- [ ] Confirm both dumps are identical and store copies offline.
- [ ] Confirm the dump size is exactly 16,777,216 bytes.
- [ ] Record the current bootable configuration and CMOS-clear procedure.
- [ ] Optionally add UART/debug logging if a serious firmware porting effort begins.

### Exit criteria

- Two identical known-good backups exist.
- The owner knows how to reflash externally.
- No one touches internal flashing as the first recovery plan.

---

## Milestone 1 — Public audit and patch infrastructure

**Goal:** replace unsafe ROM redistribution with local, verifiable tooling.

### Tasks

- [x] Create a clean repository without proprietary firmware images.
- [x] Add a firmware validator that rejects HTML/non-16-MiB files.
- [x] Add a read-only Linux EAC readiness audit.
- [ ] Add a firmware inventory extractor or document the exact use of `bc250-bios-compare`.
- [ ] Add a reproducible xdelta workflow modeled after `RescueMei/BC250-DXEv3-BIOSMOD`.
- [ ] Add CI checks for shell scripts and documentation links.
- [ ] Add GitHub issue templates for hardware results, firmware results, and validation logs.

### Exit criteria

- A user can audit Linux and validate a locally supplied image without downloading any ROM from this repository.
- No file in the repository is a proprietary BIOS image or a corrupt HTML file masquerading as one.

---

## Milestone 2 — IOMMU validation

**Goal:** determine whether the BC-250 can expose a stable AMD-Vi/IOMMU implementation suitable for EAC.

### Why first

Unlike TPM and Secure Boot, IOMMU probably requires configuration/validation rather than a large firmware port.

### Tasks

- [ ] Enter firmware setup and enable SVM/IOMMU using the normal BIOS UI.
- [ ] Boot with an unmodified kernel first; capture whether the machine remains stable.
- [ ] Verify `/sys/firmware/acpi/tables/IVRS` exists.
- [ ] Verify `/sys/kernel/iommu_groups` contains groups.
- [ ] Check for the AMD IOMMU PCI device and relevant kernel messages.
- [ ] Test display stability, gaming workload, suspend/resume, and repeated reboots.
- [ ] Document exact kernel/firmware versions and any failure signatures.
- [ ] If the normal menu cannot be used, evaluate writing the UEFI setup variable only with external recovery available.

### Exit criteria

- IVRS exists, Linux creates IOMMU groups, and the system survives a documented stress test matrix.
- If instability is reproducible, document whether it is kernel-version-specific, firmware-specific, or hardware-specific.

---

## Milestone 3 — Discrete TPM hardware validation

**Goal:** answer the narrow hardware question: can a compatible LPC TPM 2.0 module be electrically and physically provisioned on `TPMS1`?

### Tasks

- [ ] Identify a correct ASRock-compatible 18-pin/18-1-pin 2.0 mm LPC TPM 2.0 module.
- [ ] Cross-check the module schematic against the BC-250 `TPMS1` pinout.
- [ ] Avoid SPI-only, 14-pin, 2.54 mm, or incorrectly keyed modules.
- [ ] Connect the module without flashing firmware.
- [ ] Record whether Linux sees `/dev/tpm0` on stock firmware.
- [ ] Record whether any TPM-related ACPI object appears.
- [ ] If nothing appears, use LPC analysis or firmware tracing to determine whether the bus/device is even probed.

### Exit criteria

One of two reproducible answers:

1. **Detected:** Linux sees a TPM 2.0 device; proceed to measurement validation; or
2. **Not detected:** hardware alone is insufficient; firmware support is confirmed as the critical-path item.

---

## Milestone 4 — Firmware security-chain inventory

**Goal:** establish exactly what is missing inside P3.00/P5.00 before attempting a port.

### Tasks

- [ ] Build a complete module inventory for the verified P3.00 and P5.00 images.
- [ ] Map file GUIDs, module names, section types, dependencies, and compressed/nested volumes.
- [ ] Search for TPM/TCG/Secure Boot implementations by GUID and protocol usage, not just strings.
- [ ] Determine whether authenticated variable support exists in the NVRAM/SMM implementation.
- [ ] Determine whether any TPM ACPI table/device template exists but is disabled.
- [ ] Compare against a donor AMI/AMD firmware image with working fTPM/dTPM and Secure Boot.
- [ ] Publish only analysis metadata and hashes, not donor firmware.

### Candidate donor families to evaluate locally

- ASRock AMD AMI firmware with TPM2-S support and similar Aptio/AGESA generation;
- ASRock 4700S firmware images, only as a module/dependency reference even though full images reportedly do not boot;
- EDK2 SecurityPkg reference modules for understanding the standard architecture.

### Exit criteria

A written dependency list answers these questions:

- Which modules are absent?
- Which existing modules already satisfy dependencies?
- Which modules are AMI-specific and cannot be replaced naively?
- Is a port realistically possible without breaking PSP/SMM/NVRAM behavior?

---

## Milestone 5 — TPM measured-boot firmware prototype

**Goal:** expose a working TPM 2.0 and correct measured boot in Linux.

### Possible implementation routes

#### Route A — donor AMI modules

Port matching proprietary modules from a compatible donor image into a user-supplied local BC-250 image.

Pros: closest to the original AMI implementation.  
Cons: proprietary redistribution is not acceptable; high dependency risk; legal/technical complexity.

#### Route B — open EDK2/PI modules

Build or adapt open TPM/TCG modules and integrate them locally.

Pros: source available and reviewable.  
Cons: AMI-specific protocol mismatch, hardware initialization complexity, significant engineering effort.

#### Route C — collaborate with existing community work

Coordinate with `jwagnervaz`, `RescueMei`, and BC-250 community firmware researchers. Community reporting suggests Secure Boot work exists privately or in progress.

Pros: avoids duplicating the hardest reverse engineering.  
Cons: depends on publication/cooperation and independent verification.

### Minimum validation

- [ ] `/sys/class/tpm/tpm0/tpm_version_major` returns `2`.
- [ ] SHA-256 PCR bank exists.
- [ ] TPM event log exists and changes when boot components change.
- [ ] `tpm2_getcap` and `tpm2_pcrread` work.
- [ ] The board still passes cold boot, warm reboot, CMOS clear, and recovery tests.

---

## Milestone 6 — Secure Boot firmware prototype

**Goal:** implement and validate a real UEFI Secure Boot chain, not merely a menu label.

### Required behavior

- authenticated variable support for `PK`, `KEK`, `db`, `dbx`, `SecureBoot`;
- a safe Setup Mode / User Mode transition;
- enrollment of user keys, Microsoft keys, and the CachyOS EAC CA;
- verification of EFI boot applications;
- correct failure for unsigned test binaries;
- correct measurement of Secure Boot policy into TPM PCR 7.

### Validation matrix

| Test | Expected result |
|---|---|
| unsigned EFI shell/bootloader with Secure Boot on | rejected |
| signed CachyOS systemd-boot | boots |
| signed `linux-cachyos-eac` kernel | boots |
| Secure Boot disabled | normal boot entries still work |
| Setup Mode | keys can be enrolled/replaced |
| User Mode | keys cannot be modified without authorization |
| Linux `bootctl`/`sbctl` | Secure Boot supported/enabled, Setup Mode disabled |

### Hard stop rule

Do not enroll production keys or enable Secure Boot permanently until an unsigned-binary negative test and an external-recovery test have both been performed.

---

## Milestone 7 — CachyOS EAC OS integration

**Goal:** configure the operating-system half using CachyOS's supported path.

### Tasks

- [ ] Update the system fully.
- [ ] Confirm TPM 2.0 and IVRS are visible before starting.
- [ ] Put firmware Secure Boot into Setup Mode.
- [ ] Run `sudo eac-setup` and inspect every prompt before accepting.
- [ ] Enroll sbctl keys, Microsoft keys as appropriate, and the CachyOS EAC CA.
- [ ] Install `linux-cachyos-eac` and `systemd-boot-cachyos-signed`.
- [ ] Keep Limine as the normal boot path if desired.
- [ ] Use the separate `CachyOS EAC` firmware boot entry for the EAC kernel.
- [ ] Enable Secure Boot.
- [ ] Boot using `sudo eac-setup boot`.
- [ ] Run `sudo eac-status` in the EAC entry.

### Exit criteria

`sudo eac-status` passes all checks in the EAC boot entry while normal non-EAC boot remains available.

---

## Milestone 8 — Fortnite validation

**Goal:** validate the real user-facing objective only after platform security passes.

### Tasks

- [ ] Install Epic Games Launcher through Epic's official Linux path.
- [ ] Install Fortnite beta for Linux.
- [ ] Allow Epic's EAC systemd service to install/run through the documented flow.
- [ ] Test startup, lobby entry, match entry, and a complete game session.
- [ ] Capture logs for any integrity failure without attempting to bypass it.
- [ ] Document performance separately from anti-cheat compatibility.

### Exit criteria

Fortnite reaches gameplay using the official EAC path with no integrity workaround.

---

## Milestone 9 — Optional performance and firmware features

These are explicitly **not** part of the critical path.

### Optional candidates

- 8-core CPU enablement through the reversible Linux method or DXE integration;
- firmware-level ACPI patching;
- firmware-level SMU governor work;
- 40-CU experimentation;
- fan-curve improvements;
- sleep/S3/S4 fixes;
- PCIe/ReBAR/bifurcation experiments.

### EAC compatibility warning

The CachyOS EAC kernel enforces signed modules and lockdown. Out-of-tree kernel patches, DKMS modules, `/dev/mem` register manipulation, or custom unsigned kernels may fail in the EAC boot entry. Features implemented in firmware before OS boot may be more compatible, but they still need validation and must not weaken or falsify measured boot.

A practical model may be:

- **EAC boot entry:** signed, locked down, officially compatible;
- **normal boot entry:** experimental unlocks and kernel patches.

---

## Milestone 10 — Release engineering

**Goal:** make successful work reproducible without distributing proprietary firmware.

### Release contents

- shell/Python audit tools;
- firmware inventory reports;
- xdelta patches against exact input hashes, where legally and technically appropriate;
- build recipes for open DXE components;
- validation logs with identifying serials removed;
- clear rollback instructions.

### Release rules

1. Never commit `.ROM`, full BIOS dumps, donor images, keys, or personal efivar dumps.
2. Always publish input/output hashes for generated patches.
3. Never mark a patch as tested without hardware evidence.
4. Always label experimental firmware as capable of bricking the board.
5. Keep recovery documentation next to every flashing instruction.
