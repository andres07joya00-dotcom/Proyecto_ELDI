# Hardware y reproducción física

Probamos el controlador en Basys 3 y Nexys 4 DDR. El RTL funciona con reloj de 100 MHz y una matriz WS2812B de 8 x 32 píxeles cableada en zigzag por columnas.

## Montaje utilizado

| Elemento | Utilizamos |
|---|---|
| Fuente de la matriz | 5 V - 5 A |
| Adaptación de nivel | 74HCT245 |
| Herramienta de implementación | Vivado 2025.2.1 |
| Tarjetas | Basys 3 y Nexys 4 DDR |

## Pines

| Señal | Basys 3 | Nexys 4 DDR |
|---|---|---|
| CLK | W5 | E3 |
| Interruptores[0] | V17 | J15 |
| Interruptores[1] | V16 | L16 |
| Interruptores[2] | W16 | M13 |
| UART_RX | B18 | C4 |
| Datos_LED (JA1) | J1 | C17 |

Cada tarjeta tiene su propio XDC. No se deben agregar los dos al mismo proyecto.

En Nexys 4 DDR, JA1 corresponde al pin **C17**, según el [Master XDC de Digilent](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-4-DDR-Master.xdc).

Referencia para [Basys 3](https://github.com/Digilent/digilent-xdc/blob/master/Basys-3-Master.xdc).

## Conexión y uso

1. Alimenta la matriz con una fuente externa de 5 V. En nuestro montaje utilizamos una fuente de 5 A.
2. Comparte GND entre la fuente, la matriz y la tarjeta.
3. Conecta la salida JA1 a DIN de la matriz a traves del adaptador de nivel 74HCT245 utilizado en el montaje. Confirma sus conexiones en el informe y la ficha del componente.
4. Utiliza el puente USB-UART de la tarjeta, configurado a **115200 baudios, 8 bits, sin paridad y 1 bit de parada**.
5. Carga el bitstream de la tarjeta correspondiente y envia texto ASCII. La frase inicial es HOLA seguida de espacios.
6. Prueba los tres interruptores para seleccionar los ocho colores.

La salida de la FPGA utiliza LVCMOS33. La alimentacion de la matriz y el nivel lógico de DIN deben respetar las fichas del hardware concreto; no se debe usar el pin de señal como alimentacion de los LED.

## Conexión de referencia del 74HCT245

Para el SN74HCT245 de 20 pines con el pinout N/PDIP descrito por Texas Instruments, un canal A hacia B se puede conectar así:

| Pin | Señal | Conexión de referencia |
|---|---|---|
| 20 | VCC | 5 V |
| 10 | GND | Tierra común |
| 1 | DIR | 5 V, dirección A hacia B |
| 19 | OE activo bajo | GND, salidas habilitadas |
| 2 | A1 | Datos_LED desde JA1 de la FPGA |
| 18 | B1 | DIN de la matriz |

Referencia: [hoja de datos de Texas Instruments, configuración de pines y funciones](https://www.ti.com/lit/ds/symlink/sn74hct245.pdf). Confirma el encapsulado de tu componente; la variante LCCC usa otra disposicion. Fija las entradas no utilizadas a un nivel definido y deja sin conectar sus salidas. La fuente de 5 V alimenta la matriz y el adaptador; las tierras se comparten con la FPGA.

La tabla usa el canal A1-B1 como referencia. Si usas otro canal o encapsulado, revisa sus pines en la hoja de datos.

## Construcción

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

Revisa la etiqueta de tu tarjeta y la instalación de Vivado. El resultado se guarda en `build/fpga/<tarjeta>/` junto con los reportes. Con el proyecto de Vivado se generó el bitstream para Nexys 4 DDR y se comprobó que sus módulos coinciden con el RTL actual, dejando de lado comentarios y formato. Probamos físicamente las dos tarjetas; los reportes que conservamos aquí corresponden a Nexys. El script Tcl se añadió después y su ejecución independiente todavía no está registrada.

## Evidencia de la versión 1.0.0

Utilizamos una fuente de **5 V - 5 A** y un **74HCT245** para adaptar el nivel lógico. El montaje funcionó en ambas tarjetas. El [informe original](INFORME_FINAL.pdf) documenta el montaje; en los [resultados de Vivado](validation/README.md) guardamos los reportes y los hashes SHA-256 del ZIP y del bitstream de Nexys.

Si haces una réplica, registra el modelo de tu matriz y sus conexiones. Revisa el consumo del panel si cambias el brillo o utilizas una matriz diferente.
