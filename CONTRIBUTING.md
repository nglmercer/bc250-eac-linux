# Contributing

Contributions are welcome, but BC-250 firmware work has a high bricking risk. Please optimize for reproducible evidence rather than hype.

## Useful contributions

- validation results from real hardware;
- TPM module pinout/schematic verification;
- firmware module dependency analysis;
- corrections to requirement interpretation;
- CachyOS/Fedora/Ubuntu EAC setup evidence;
- patch tooling that operates on user-supplied local images;
- recovery documentation and failure analysis.

## Rules

- Do not submit complete proprietary firmware images.
- Do not submit private keys or machine-identifying firmware variable dumps.
- Do not submit anti-cheat bypasses, measurement forgery, or evasion techniques.
- Mark unverified work as unverified.
- Include exact input/output hashes for firmware-related research.
- Include kernel version, firmware version, boot manager, and whether the test was cold boot or warm reboot.

## Suggested evidence format

```text
board revision/photo reference:
firmware input hash:
patch/build hash:
TPM module model:
kernel:
boot manager:
test date:
result:
logs sanitized: yes/no
external recovery available: yes/no
```
