# Security and safety policy

## Scope

This repository documents and tools firmware/security enablement for the ASRock AMD BC-250. It is intended to enable documented platform features required by Linux security software, not to weaken or bypass anti-cheat protection.

## Hard safety rules

1. Never flash a firmware image that has not passed size/type/hash validation.
2. Never flash without a known-good full backup and an external recovery programmer.
3. Never commit private keys, personal firmware dumps, or complete proprietary firmware images.
4. Never publish a patched image as “tested” without hardware validation evidence.
5. Never publish instructions for bypassing, forging, or weakening anti-cheat measurements.

## Reporting issues

For project bugs or research corrections, open a GitHub issue. Do not attach complete firmware dumps or secrets. Sanitize serial numbers, disk UUIDs, boot entries, and network identifiers before posting logs.

If you believe a project artifact creates a security risk, report it privately to the repository owner first when possible.

## Legal/provenance note

Firmware images remain the property of their vendors. This repository uses hashes, metadata, analysis results, and user-supplied local files rather than redistributing complete proprietary firmware.
