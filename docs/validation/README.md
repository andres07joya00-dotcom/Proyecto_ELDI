# Resultados de Vivado — v1.0.0

Conservamos el proyecto de implementación en `project_2.zip`, con sus fuentes, constraints, reportes y el archivo `main.bit`. Aquí dejamos los resultados principales, algunos reportes completos y extractos del registro de ejecución.

## Qué se comprobó

| Elemento | Resultado |
|---|---|
| Herramienta | Vivado 2025.2.1, build 6403652 |
| Dispositivo | xc7a100tcsg324-1, Nexys 4 DDR |
| Reloj | 100 MHz |
| Implementación | Ruteo completo |
| Errores de ruteo | 0 |
| Setup WNS / TNS | 1,175 ns / 0 ns |
| Hold WHS / THS | 0,144 ns / 0 ns |
| Generación de bitstream | Bitgen Completed Successfully |
| Fecha de los reportes | 15 de noviembre de 2026 |
| Fuente utilizada | 5 V - 5 A |
| Adaptador de nivel | 74HCT245 |

Se confirmó la generación correcta del bitstream para Nexys 4 DDR. También comparamos los ocho módulos del proyecto de Vivado con `rtl/`: todos coincidieron al retirar comentarios y espacios.

## Archivos disponibles

- [Manifiesto y hashes de los archivos](nexys4ddr/manifest.json).
- [Reporte DRC](nexys4ddr/drc.rpt).
- [Estado de ruteo](nexys4ddr/route_status.rpt).
- [Extracto del resumen temporal](nexys4ddr/timing_summary_excerpt.txt).
- [Extracto del registro de bitstream](nexys4ddr/bitstream_log_excerpt.txt).

El SHA-256 del bitstream guardado en el ZIP es `ec746ab888ebcc09ca7bde9df0bbd3d0f47276839426c2a7c3fe2f36877ae467`. Para generar un archivo para tu tarjeta, utiliza las fuentes y los constraints correspondientes.

## Avisos que dejó Vivado

El bitstream se generó con estos avisos:

- **CFGBVS-1:** faltan las propiedades de tensión del banco de configuración.
- **TIMING-18:** cuatro entradas y una salida no tienen definidos retardos externos.

Los márgenes de la tabla corresponden a las restricciones que sí estaban definidas. Estos avisos quedan registrados en los reportes.

## Pruebas del montaje

Probamos el funcionamiento físico en Basys 3 y Nexys 4 DDR. Los reportes de esta carpeta corresponden a Nexys; no guardamos aquí un reporte equivalente de Basys 3.

El script `scripts/build.tcl` se añadió después para facilitar la construcción desde la terminal. Todavía no tenemos registrada una ejecución independiente de ese script.

Para las simulaciones usamos 40 escenarios con revisión de ondas en GTKWave y comprobaciones automáticas de mapeo, colores y UART. Los comandos están en la [guía de simulación](../simulation.md).
