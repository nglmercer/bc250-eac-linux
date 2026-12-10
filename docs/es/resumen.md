# Resumen en español

El objetivo del proyecto es conseguir que un ASRock/AMD BC-250 cumpla los requisitos de Easy Anti-Cheat Linux v2 para ejecutar Fortnite por la vía oficial de Epic en Linux.

## Estado actual

La placa de referencia tiene:

- BIOS AMI P3.00;
- CachyOS en modo UEFI;
- Limine como cargador normal;
- ningún TPM visible;
- Secure Boot no soportado/desactivado;
- IOMMU desactivado;
- kernel sin lockdown integrity ni firma obligatoria de módulos en el arranque normal.

## Conclusión principal

Comprar un TPM no basta. El header `TPMS1` existe y es LPC de 18 pines/2.0 mm, pero el firmware stock no parece incluir toda la cadena necesaria de TPM/TCG/measured boot ni Secure Boot. Hay cadenas de texto relacionadas con fTPM, TPM LPC/SPI y Secure Boot, pero no una implementación completa claramente visible en el inventario de módulos.

## Orden correcto de trabajo

1. Programador SPI externo y backup verificado.
2. Validar IOMMU.
3. Validar hardware TPM LPC compatible.
4. Inventariar módulos UEFI/TCG/Secure Boot.
5. Prototipar measured boot.
6. Prototipar Secure Boot real con enrolamiento de llaves.
7. Configurar `linux-cachyos-eac` con `eac-setup`.
8. Solo entonces probar Fortnite.
9. Dejar para el final los desbloqueos de núcleos/CU/overclock.

## Riesgo importante

Los desbloqueos de rendimiento que dependen de kernels custom, DKMS o manipulación de registros pueden no funcionar en el arranque EAC porque ese arranque exige kernel/módulos firmados y lockdown. La idea práctica es tener una entrada normal experimental y otra entrada EAC firmada y bloqueada.
