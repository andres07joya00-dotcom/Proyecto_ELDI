# Simulaciones

Preparamos pruebas para revisar cada módulo y el sistema completo. Para ejecutarlas necesitas Python 3 e Icarus Verilog. Usamos GTKWave para abrir las ondas.

Desde la raíz del repositorio:

```bash
python3 scripts/simulate.py --list
python3 scripts/simulate.py --checks
python3 scripts/simulate.py --all
```

## Los 40 escenarios del proyecto

| Banco | Valores de PRUEBA | Archivo |
|---|---|---|
| tb_contadores | 0–6 | sim/unit/tb_contadores.v |
| tb_mapeo_matriz | 0–3 | sim/unit/tb_mapeo_matriz.v |
| tb_rom_caracteres | 0–6 | sim/unit/tb_rom_caracteres.v |
| tb_desplazamiento | 0–3 | sim/unit/tb_desplazamiento.v |
| tb_selector_color | 0–2 | sim/unit/tb_selector_color.v |
| tb_uart_rx | 0–2 | sim/unit/tb_uart_rx.v |
| tb_uart_frase | 0–5 | sim/unit/tb_uart_frase.v |
| tb_main | 0–5 | sim/integration/tb_main.v |

Estos bancos aplican las entradas de cada caso y generan archivos VCD. Revisamos sus señales en GTKWave y las comparamos con los [resultados de simulación](RESULTADOS_DE_SIMULACIÓN.pdf).

En el banco integrado usamos `Cuadros_por_paso=1` para observar el desplazamiento en menos tiempo. El controlador conserva 12 cuadros por paso para el funcionamiento del montaje.

## Comprobaciones automáticas

Añadimos `sim/checks/tb_checks.v` para comprobar:

1. Las 256 coordenadas del recorrido en zigzag.
2. Los ocho colores con brillo `0x40`, su actualización durante el reinicio y su retención durante el envío.
3. La recepción UART de `0xA5`, el rechazo de un inicio corto y la recepción consecutiva de `0x3C` y `0xC3`.

Si un resultado no coincide, el banco detiene la ejecución con `$fatal`. La revisión de los demás comportamientos sigue haciéndose con las ondas, los reportes de Vivado y las pruebas del montaje.

## Dónde quedan los resultados

Cada caso genera sus archivos en `build/sim/<banco>_<caso>/`. Allí quedan el ejecutable VVP y las ondas VCD. En `build/sim/results.json` se guardan el resumen y las versiones de las herramientas.

Por ejemplo:

```bash
python3 scripts/simulate.py --test tb_uart_rx --case 2
gtkwave build/sim/tb_uart_rx_2/U_rx_2_dos_bytes.vcd
```

El script también funciona si lo invocas desde otra carpeta, porque obtiene las rutas a partir de su propia ubicación.

## Escala de tiempo

Los bancos usan `timescale 1ns/1ps`. Los VCD se expresan en picosegundos: un período de 10 ns equivale a 10000 ps.

Cuando seleccionamos una ventana que empieza después de cero, se conserva el tiempo absoluto de la simulación.
