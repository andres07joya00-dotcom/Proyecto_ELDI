# Matriz LED RGB con FPGA y control de texto por UART

**Versión 1.0.0** · [Descargar](https://github.com/andres07joya00-dotcom/RGB-LED-Matrix-Scrolling-Display-with-UART-Text-Control/releases/tag/v1.0.0) · [Resultados de las pruebas](docs/validation/README.md)

Desarrollamos este proyecto para Electrónica Digital en la Escuela Colombiana de Ingeniería Julio Garavito, durante el segundo semestre de 2026. La idea fue llevar a una matriz LED el desplazamiento de texto que vemos en letreros informativos, usando una FPGA y Verilog.

El controlador maneja una matriz WS2812B de **8 × 32 píxeles**, permite seleccionar ocho colores con tres interruptores y recibe texto por UART. El registro conserva hasta 32 caracteres.

## Qué utilizamos

Para reproducir el proyecto, empieza por la [guía del montaje y los pines](docs/hardware.md). Para seguir una letra desde el puerto UART hasta la matriz, consulta el [recorrido de la señal](docs/architecture.md#arquitectura).

- **Tarjetas:** probamos el montaje en Basys 3 y Nexys 4 DDR.
- **Alimentación:** fuente externa de **5 V - 5 A**.
- **Adaptación de nivel:** 74HCT245 entre la FPGA y la entrada de datos de la matriz.
- **Implementación:** Vivado 2025.2.1. Los reportes que guardamos corresponden a Nexys 4 DDR.
- **Simulación:** Icarus Verilog y GTKWave.
- **Comunicación:** UART a 115200 baudios, 8N1; salida de 24 bits por píxel en orden GRB.
- **Reloj:** 100 MHz.

## Descargar el proyecto

Puedes descargar la [versión 1.0.0](https://github.com/andres07joya00-dotcom/RGB-LED-Matrix-Scrolling-Display-with-UART-Text-Control/releases/tag/v1.0.0) o clonar el repositorio:

```bash
git clone https://github.com/andres07joya00-dotcom/RGB-LED-Matrix-Scrolling-Display-with-UART-Text-Control.git
cd RGB-LED-Matrix-Scrolling-Display-with-UART-Text-Control
```

## Ejecutar las simulaciones

Necesitas Python 3 e Icarus Verilog, con `iverilog` y `vvp` disponibles en la terminal. GTKWave sirve para abrir las ondas. En Ubuntu o WSL:

```bash
sudo apt update
sudo apt install iverilog gtkwave python3
python3 scripts/simulate.py --checks --all
```

En Windows puedes usar `python` en lugar de `python3`, con Icarus instalado y agregado al PATH.

Organizamos las pruebas en dos grupos:

- **`--all`:** ejecuta los 40 escenarios que preparamos durante el proyecto y genera los archivos de ondas para revisarlos en GTKWave.
- **`--checks`:** comprueba automáticamente el mapeo, la selección y retención del color y la recepción UART. Si algún resultado no coincide, la ejecución termina con un error.

Los resultados quedan en `build/sim/`. Para ejecutar un solo caso, por ejemplo el pulso de un bit uno:

```bash
python3 scripts/simulate.py --test tb_main --case 3
gtkwave build/sim/tb_main_3/Main_3_bit_uno.vcd
```

En [simulaciones](docs/simulation.md) explicamos cada grupo de pruebas. En [arquitectura](docs/architecture.md) están los módulos, las señales y los tiempos utilizados.

## Implementar en la FPGA

Usa Vivado con soporte para Artix-7 y ejecuta el comando correspondiente a tu tarjeta:

```bash
# Basys 3
vivado -mode batch -source scripts/build.tcl -tclargs basys3

# Nexys 4 DDR
vivado -mode batch -source scripts/build.tcl -tclargs nexys4ddr
```

El script toma los módulos de `rtl/`, selecciona el dispositivo y carga el archivo de constraints de la tarjeta. El bitstream y los reportes quedan en `build/fpga/<tarjeta>/`.

Con el proyecto de Vivado se confirmó la síntesis, la implementación y la generación de `main.bit` para Nexys 4 DDR. Comparamos sus ocho módulos con los del repositorio y coincidieron al retirar comentarios y espacios. El script Tcl se añadió después para facilitar la construcción desde la terminal; todavía no tenemos registrada una ejecución independiente de ese script.

Consulta las [conexiones del montaje](docs/hardware.md) y los [resultados de Vivado](docs/validation/README.md).

## Organización

| Carpeta | Contenido |
|---|---|
| `rtl/` | Los ocho módulos del controlador |
| `sim/unit/` | Pruebas de cada módulo |
| `sim/integration/` | Pruebas del sistema completo |
| `sim/checks/` | Comprobaciones automáticas |
| `constraints/` | Archivos XDC de Basys 3 y Nexys 4 DDR |
| `scripts/` | Ejecución de simulaciones y construcción en Vivado |
| `examples/initial/` | Pruebas con las que comenzamos el desarrollo |
| `docs/` | Guías, informe, resultados y esquemáticos |
| `.github/workflows/` | Simulación y publicación en GitHub Actions |

Los archivos VCD y VVP se regeneran al ejecutar las pruebas. Así podemos compartir el código sin incluir todos los resultados de simulación en la descarga.

## Documentación

- [Informe final](docs/INFORME_FINAL.pdf).
- [Resultados de simulación](docs/RESULTADOS_DE_SIMULACIÓN.pdf).
- [Capturas de las ondas](docs/Ondas/).
- [Esquemáticos](docs/esquematicos/).
- [Pruebas iniciales](examples/initial/README.md).
- [Resultados de Vivado](docs/validation/README.md).
- [Notas de la versión 1.0.0](docs/releases/v1.0.0.md).
- [Uso de inteligencia artificial](DECLARACION_DE_IA.md).
- [Cómo contribuir](CONTRIBUTING.md).

## Equipo y licencia

Somos [Andrés Felipe Joya Ruiz](https://github.com/andres07joya00-dotcom) y [Miguel Ángel Bohórquez Hernández](https://github.com/Duperlo72). Desarrollamos juntos el controlador como proyecto de Electrónica Digital. Puedes [consultar los créditos](AUTHORS.md) o [citar el proyecto](CITATION.cff).

Compartimos el código y nuestra documentación bajo la [licencia MIT](LICENSE). Los materiales externos conservan sus condiciones de uso.
