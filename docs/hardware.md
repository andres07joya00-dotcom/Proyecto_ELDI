# Hardware y reproduccion fisica

Los autores reportan haber probado el controlador en Basys 3 y Nexys 4 DDR. El RTL funciona con reloj de 100 MHz y una matriz WS2812B de 8 x 32 pixeles cableada en zigzag por columnas.

## Montaje reportado por los autores

| Elemento | Dato confirmado |
|---|---|
| Fuente de la matriz | 5 V - 5 A |
| Adaptacion de nivel | 74HCT245 |
| Herramienta de implementacion | Vivado 2025.2.1, confirmado en los reportes aportados |
| Tarjetas probadas | Basys 3 y Nexys 4 DDR |

## Pines

| Senal | Basys 3 | Nexys 4 DDR |
|---|---|---|
| CLK | W5 | E3 |
| Interruptores[0] | V17 | J15 |
| Interruptores[1] | V16 | L16 |
| Interruptores[2] | W16 | M13 |
| UART_RX | B18 | C4 |
| Datos_LED (JA1) | J1 | C17 |

Cada tarjeta tiene su propio XDC. No se deben agregar los dos al mismo proyecto.

El antiguo archivo `Constraints Nexys 4DDR/Nexys4DDR_WS2812.xdc` asignaba `Datos_LED` a K1, mientras que `FPGA/Constraints/Constraints_Nexys4ddr.xdc` usaba C17. Esta version conserva **C17**, que corresponde a JA1 en el [Master XDC de Digilent](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-4-DDR-Master.xdc). No se conserva la asignacion alternativa K1.

Referencia para [Basys 3](https://github.com/Digilent/digilent-xdc/blob/master/Basys-3-Master.xdc).

## Conexion y uso

1. Alimenta la matriz con una fuente externa de 5 V adecuada a su modelo y al consumo del montaje. Documenta tension, corriente nominal y forma de conexion.
2. Comparte GND entre la fuente, la matriz y la tarjeta.
3. Conecta la salida JA1 a DIN de la matriz a traves del adaptador de nivel 74HCT245 utilizado en el montaje. Confirma sus conexiones en el informe y la ficha del componente.
4. Utiliza el puente USB-UART de la tarjeta, configurado a **115200 baudios, 8 bits, sin paridad y 1 bit de parada**.
5. Carga el bitstream de la tarjeta correspondiente y envia texto ASCII. La frase inicial es HOLA seguida de espacios.
6. Prueba los tres interruptores para seleccionar los ocho colores.

La salida de la FPGA utiliza LVCMOS33. La alimentacion de la matriz y el nivel logico de DIN deben respetar las fichas del hardware concreto; no se debe usar el pin de senal como alimentacion de los LED.

## Conexion de referencia del 74HCT245

Para el SN74HCT245 de 20 pines con el pinout N/PDIP descrito por Texas Instruments, un canal A hacia B se puede conectar asi:

| Pin | Senal | Conexion de referencia |
|---|---|---|
| 20 | VCC | 5 V |
| 10 | GND | Tierra comun |
| 1 | DIR | 5 V, direccion A hacia B |
| 19 | OE activo bajo | GND, salidas habilitadas |
| 2 | A1 | Datos_LED desde JA1 de la FPGA |
| 18 | B1 | DIN de la matriz |

Referencia: [hoja de datos de Texas Instruments, configuracion de pines y funciones](https://www.ti.com/lit/ds/symlink/sn74hct245.pdf). Confirma el encapsulado de tu componente; la variante LCCC usa otra disposicion. Fija las entradas no utilizadas a un nivel definido y deja sin conectar sus salidas. La fuente de 5 V alimenta la matriz y el adaptador; las tierras se comparten con la FPGA.

Esta tabla describe una conexion de referencia; no reemplaza la confirmacion del cableado exacto utilizado en las pruebas originales.

## Construccion

```bash
vivado -mode batch -source scripts/build.tcl -tclargs basys3
# O, para la otra tarjeta:
vivado -mode batch -source scripts/build.tcl -tclargs nexys4ddr
```

Dispositivos seleccionados por el script:

| Tarjeta | Dispositivo |
|---|---|
| Basys 3 | xc7a35tcpg236-1 |
| Nexys 4 DDR | xc7a100tcsg324-1 |

Revisa la etiqueta de tu tarjeta y la instalacion de Vivado. El resultado se guarda en `build/fpga/<tarjeta>/` junto con los reportes. La implementación aportada confirma generación de bitstream para Nexys 4 DDR con Vivado 2025.2.1 y coincide con el RTL actual al retirar comentarios y formato. La ejecución independiente de este script y un reporte de implementación para Basys 3 no se incluyen en esa evidencia; las pruebas físicas en ambas tarjetas son las reportadas por el autor.

## Evidencia de la versión 1.0.0

El autor confirma una fuente de **5 V - 5 A**, adaptación con **74HCT245** y funcionamiento físico en ambas tarjetas. El [informe original](INFORME_FINAL.pdf) documenta el montaje; la [validación de implementación](validation/README.md) añade reportes y huellas SHA-256 del ZIP y del bitstream de Nexys.

Para identificar por completo una réplica conviene registrar también la revisión de la matriz y el cableado exacto empleado. La fuente indicada describe el montaje probado, no un presupuesto de consumo para cualquier brillo o panel.
