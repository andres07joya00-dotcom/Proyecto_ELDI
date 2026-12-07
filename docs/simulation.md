# Simulaciones

Ejecuta los comandos desde la raiz del repositorio. Requisitos: Python 3, `iverilog` y `vvp`. GTKWave solo se necesita para abrir las ondas.

```bash
python3 scripts/simulate.py --list
python3 scripts/simulate.py --checks
python3 scripts/simulate.py --all
```

## Escenarios originales: 40

| Banco | PRUEBA | Fuente del banco |
|---|---|---|
| tb_contadores | 0-6 | sim/unit/tb_contadores.v |
| tb_mapeo_matriz | 0-3 | sim/unit/tb_mapeo_matriz.v |
| tb_rom_caracteres | 0-6 | sim/unit/tb_rom_caracteres.v |
| tb_desplazamiento | 0-3 | sim/unit/tb_desplazamiento.v |
| tb_selector_color | 0-2 | sim/unit/tb_selector_color.v |
| tb_uart_rx | 0-2 | sim/unit/tb_uart_rx.v |
| tb_uart_frase | 0-5 | sim/unit/tb_uart_frase.v |
| tb_main | 0-5 | sim/integration/tb_main.v |

Los bancos originales aplican estimulos y generan VCD. Su revision funcional se realiza comparando las ondas con los [resultados originales](RESULTADOS_DE_SIMULACIÓN.pdf). Una compilacion y ejecucion exitosas indican que el escenario pudo ejecutarse, no que sus formas de onda se hayan verificado automaticamente.

El banco integrado ajusta `Cuadros_por_paso=1` para acelerar la observacion; el RTL de funcionamiento conserva 12.

## Comprobaciones automaticas adicionales

`sim/checks/tb_checks.v` verifica:

1. Las 256 coordenadas del recorrido en zigzag de la matriz.
2. Los ocho colores con brillo 0x40, su actualizacion en reinicio y su retencion durante envio.
3. Recepcion UART de 0xA5, rechazo de un inicio corto y recepcion consecutiva de 0x3C y 0xC3.

Estas comprobaciones usan `$fatal` para devolver un error ante resultados inesperados. No sustituyen la comprobacion temporal del protocolo WS2812B, una validacion completa de todos los glifos, los reportes de Vivado ni las pruebas de hardware.

## Salidas

Cada escenario se ejecuta dentro de `build/sim/<banco>_<caso>/`. Alli quedan el ejecutable VVP y el VCD. El resumen y las versiones de herramientas se guardan en `build/sim/results.json`.

```bash
python3 scripts/simulate.py --test tb_uart_rx --case 2
gtkwave build/sim/tb_uart_rx_2/U_rx_2_dos_bytes.vcd
```

El script funciona con rutas absolutas y puede invocarse desde otra carpeta. Los ejemplos anteriores parten de la raiz solo para que las rutas sean mas cortas.

## Escala temporal

Los bancos originales declaran `timescale 1ns/1ps`; los VCD se expresan en picosegundos. Un reloj de 100 MHz tiene periodo de 10 ns, equivalente a 10000 ps. Las ventanas que comienzan despues de cero conservan el tiempo absoluto de la simulacion.
