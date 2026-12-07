# Validación de v1.0.0

La evidencia fue aportada por el autor en `project_2.zip`. El proyecto Vivado incluye fuentes, constraints, reportes de síntesis/implementación y `main.bit`. Los archivos de esta carpeta conservan reportes seleccionados y extractos identificados; no se distribuye el proyecto completo generado por Vivado dentro de las fuentes.

## Resultados comprobados

| Elemento | Resultado |
|---|---|
| Herramienta | Vivado 2025.2.1, build 6403652 |
| Dispositivo | xc7a100tcsg324-1, Nexys 4 DDR |
| Reloj | 100 MHz |
| Estado de implementación | Ruteo completo |
| Errores de ruteo | 0 |
| Setup WNS / TNS | 1,175 ns / 0 ns |
| Hold WHS / THS | 0,144 ns / 0 ns |
| Generación de bitstream | Bitgen Completed Successfully |
| Fecha de los reportes originales | 15 de noviembre de 2026 |
| Fuente confirmada por el autor | 5 V - 5 A |
| Adaptador de nivel confirmado | 74HCT245 |

Se compararon los ocho módulos del ZIP con `rtl/`, retirando comentarios y espacios. Los ocho coincidieron. El procedimiento verifica correspondencia del texto de las fuentes; no constituye una prueba formal de equivalencia.

## Archivos

- [Manifiesto y hashes](nexys4ddr/manifest.json).
- [DRC del proyecto aportado](nexys4ddr/drc.rpt).
- [Estado de ruteo](nexys4ddr/route_status.rpt).
- [Extracto del resumen temporal](nexys4ddr/timing_summary_excerpt.txt).
- [Extracto del registro de bitstream](nexys4ddr/bitstream_log_excerpt.txt).

El bitstream original tiene SHA-256 `ec746ab888ebcc09ca7bde9df0bbd3d0f47276839426c2a7c3fe2f36877ae467`. Se conserva en el ZIP de origen; los usuarios pueden reconstruir un bitstream específico para su tarjeta desde las fuentes. No se publica ese archivo como si fuera válido para Basys 3.

## Alcance y advertencias existentes

Los reportes muestran una advertencia **CFGBVS-1** por propiedades de tensión de configuración no especificadas y cinco advertencias **TIMING-18** por retardos externos de entrada/salida no definidos. No impidieron la generación del bitstream. La frase del reporte «All user specified timing constraints are met» se refiere a las restricciones definidas y no certifica esas interfaces externas sin restricciones.

El autor reporta funcionamiento físico en Basys 3 y Nexys 4 DDR. El ZIP documenta implementación para **Nexys 4 DDR**; no contiene un reporte equivalente de Basys 3. Tampoco acredita una ejecución del nuevo `scripts/build.tcl`, aunque utiliza el mismo RTL.

Las simulaciones automáticas comprueban mapeo, colores/retención y UART. Los 40 escenarios originales se compilan y ejecutan y siguen requiriendo inspección de ondas. Esta documentación describe las pruebas realizadas y sus límites; no promete funcionamiento en cualquier montaje.
