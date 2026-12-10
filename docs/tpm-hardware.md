# TPM hardware notes for the BC-250

## Board header

Community reverse engineering identifies the BC-250 `TPMS1` connector as an **18-pin, 2.0 mm-pitch ASRock-style TPM/LPC header**:

```text
 PCICLK -- [  1   2 ] -- GND
  FRAME -- [  3   4 ] -- SMB_CLK_MAIN
PCIRST# -- [  5   6 ] -- SMB_DATA_MAIN
   LAD3 -- [  7   8 ] -- LAD2
     3V -- [  9  10 ] -- LAD1
   LAD0 -- [ 11  12 ] -- GND
           [     14 ] -- S_PWRDWN#
   3VSB -- [ 15  16 ] -- SERIRQ#
    GND -- [ 17  18 ] -- GND
```

Important properties:

- interface: **LPC**, not SPI;
- pitch: **2.0 mm**, not the more common 2.54 mm;
- pin 9 is a switched 3.3 V rail useful for power-state detection projects;
- the board does not include a TPM chip.

## Candidate modules

The closest candidate family is an ASRock-compatible **18-pin / 18-1-pin LPC TPM 2.0** module using an Infineon SLB9665-class chip. Possibilities to evaluate:

1. official ASRock `TPM2-S` / Infineon-compatible module, if the pinout matches exactly;
2. the open-hardware `zanechua/asrock-tpm` 18-pin design;
3. a generic “ASRock 18-1 pin 2.0 mm LPC TPM 2.0 SLB9665” module, only after comparing the schematic and missing-pin position.

Do **not** buy a random TPM module. Modules can be SPI instead of LPC, 14-pin instead of 18-pin, 2.54 mm instead of 2.0 mm, or use a different keying/missing-pin location.

## Before purchasing

Verify all of these against the actual module schematic or high-resolution photos:

- [ ] LPC interface, not SPI-only
- [ ] TPM 2.0, not TPM 1.2
- [ ] 18-pin or correct 18-1-pin ASRock layout
- [ ] 2.0 mm pitch
- [ ] same orientation/keying as `TPMS1`
- [ ] 3.3 V supply expectation
- [ ] LAD0–LAD3, FRAME, PCIRST#, SERIRQ, PCICLK mapped to the same positions
- [ ] return policy if firmware does not detect it

## Hardware bring-up procedure

Do not connect the first module directly to the only working board without basic checks:

1. Inspect module pinout and compare it against `TPMS1`.
2. Verify there are no solder bridges or orientation ambiguity.
3. Measure power-pin resistance to ground if possible.
4. Connect only with the board fully unpowered.
5. First boot: do not flash anything; only check whether firmware/Linux detects a TPM.
6. Record boot behavior, POST time, and whether the board still reaches BIOS setup.
7. If the module is not detected, capture evidence before assuming the module is bad—the missing piece may be firmware TCG support.

## Linux evidence of success

A detected TPM is only the first milestone:

```bash
ls -l /dev/tpm* /dev/tpmrm*
cat /sys/class/tpm/tpm0/tpm_version_major
ls /sys/class/tpm/tpm0/pcr-sha256
sudo tpm2_getcap properties-fixed | head
```

For EAC, measured boot also has to work. Presence of `/dev/tpm0` without valid boot measurements is not success.

## Recovery hardware is also required

The TPM work is inseparable from firmware work. Before any firmware experiment, obtain at least one recovery path:

- CH347 SPI programmer, preferred in current community docs; or
- CH341A programmer with correct 3.3 V operation; or
- another known-good SPI programmer compatible with `flashrom`.

The BC-250 BIOS flash chip is documented as a Winbond 25Q128-class 16 MiB SPI device, and the board has a dedicated SPI header (`J4004`):

```text
[ GND SCLK MOSI UNK ]
[ VCC  CS  MISO     ]
```

Always dump twice and compare hashes before writing.
