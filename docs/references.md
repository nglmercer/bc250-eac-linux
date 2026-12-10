# References and upstream research

## EAC / Fortnite

- Epic Online Services — **EAC Linux v2 Brings Fortnite to Linux in Beta**  
  <https://onlineservices.epicgames.com/news/eac-linux-v2-brings-fortnite-to-linux-in-beta>
- Epic Online Services — **Awesome Gaming on Linux Without Cheating / EAC Linux v2 introduction**  
  <https://onlineservices.epicgames.com/news/introducing-easy-anti-cheat-linux-v2>
- CachyOS Wiki — **Easy Anti-Cheat (Linux v2)**  
  <https://wiki.cachyos.org/configuration/easy_anti_cheat/>

## BC-250 documentation and firmware research

- `elektricM/amd-bc250-docs` — community documentation  
  <https://elektricm.github.io/amd-bc250-docs/>
- `mothenjoyer69/bc250-documentation` — original hardware/pinout notes  
  <https://github.com/mothenjoyer69/bc250-documentation>
- `TuxThePenguin0/bc250-bios` — original P3.00 stock and Chipset Menu firmware source  
  <https://gitlab.com/TuxThePenguin0/bc250-bios/>
- `MTSistemi/bc250-bios-compare` — BC-250 UEFI/IFR parser and hidden-entry inventory  
  <https://github.com/MTSistemi/bc250-bios-compare>
- `lorek123/bc250-notes` — IOMMU, ACPI, SMU reverse-engineering notes  
  <https://github.com/lorek123/bc250-notes>
- `katzzero/bc250-unofficial-community-guide` — broad community timeline and research index  
  <https://github.com/katzzero/bc250-unofficial-community-guide>

## Firmware patching / DXE ecosystem

- `RescueMei/BC250-DXEv3-BIOSMOD` — DXE v3 BIOS patch distribution model  
  <https://github.com/RescueMei/BC250-DXEv3-BIOSMOD>
- `RescueMei/BC250-DXEv3-Menu-Driver`  
  <https://github.com/RescueMei/BC250-DXEv3-Menu-Driver>
- `RescueMei/BC250-DXEv3-Core-Unlock`  
  <https://github.com/RescueMei/BC250-DXEv3-Core-Unlock>
- `GabriWar/bc250-core-cu-unlock` — Linux-side core/CU unlock research  
  <https://github.com/GabriWar/bc250-core-cu-unlock>

## TPM hardware

- `zanechua/asrock-tpm` — open-hardware ASRock 14/18-pin TPM module notes  
  <https://github.com/zanechua/asrock-tpm>

## Firmware/security implementation references

- EDK2 `SecurityPkg/Tcg/Tcg2Dxe` reference implementation  
  <https://github.com/tianocore/edk2/tree/master/SecurityPkg/Tcg/Tcg2Dxe>
- EDK2 Trusted Boot Chain documentation  
  <https://tianocore-docs.github.io/edk2-TrustedBootChain/>
- UEFITool  
  <https://github.com/LongSoft/UEFITool>
- IFRExtractor-RS  
  <https://github.com/LongSoft/IFRExtractor-RS>

## Cautionary source

- `MrrZed0/bc-250-bios` — not recommended as a source for P3.00 images because the P3.00 `.ROM` files inspected there are HTML documents rather than firmware.  
  <https://github.com/MrrZed0/bc-250-bios>
