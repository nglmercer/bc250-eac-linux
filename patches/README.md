# Patch policy

This directory is reserved for **local, reproducible patch artifacts**. Complete firmware images must not be committed here.

## What may be committed

- xdelta patches or source-level patches produced from a documented input image;
- scripts that transform a user-supplied local image;
- expected input/output SHA-256 and MD5 hashes;
- module lists, dependency maps, IFR analysis JSON derived from firmware structure;
- open-source DXE driver binaries/source where licensing permits and provenance is clear.

## What must not be committed

- complete stock BIOS images;
- complete modified BIOS images derived from proprietary firmware;
- donor firmware images;
- personal firmware dumps containing machine-specific NVRAM data;
- Secure Boot private keys;
- efivar dumps containing boot entries, disk identifiers, serial numbers, or other machine-specific data.

## Patch release format

Every future patch must document:

```text
input file:
input SHA-256:
input MD5:
patch file:
patch SHA-256:
output file:
output SHA-256:
output MD5:
base firmware version:
hardware tested on:
tester/date:
recovery method available:
known limitations:
```

## Safety gate

A patch is not “tested” unless all of these are true:

1. input hash was verified before patching;
2. output hash was verified after patching;
3. an external backup existed before flashing;
4. the board completed cold boot and warm reboot;
5. the patch's intended validation evidence was captured;
6. rollback was performed or demonstrated at least once during development.

## Inspiration

`RescueMei/BC250-DXEv3-BIOSMOD` demonstrates a practical model: users place a known-good input ROM locally, apply an xdelta patch, and verify the output hash. That model avoids redistributing complete proprietary images while keeping results reproducible.
