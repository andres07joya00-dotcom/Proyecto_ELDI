# Matriz LED RGB con FPGA y control de texto por UART

**Versión 1.0.0** · [Descargas](https://github.com/andres07joya00-dotcom/Proyecto_ELDI/releases/tag/v1.0.0) · [Validación](docs/validation/README.md)

Controlador de una matriz WS2812B de **8 x 32 pixeles**, implementado en Verilog. Muestra texto desplazable, permite seleccionar ocho colores mediante interruptores y recibe hasta 32 caracteres por UART.

Proyecto academico de Electronica Digital de la Escuela Colombiana de Ingenieria Julio Garavito, desarrollado en 2026-2.

- **Hardware:** Basys 3 y Nexys 4 DDR; los autores reportan pruebas fisicas en ambas tarjetas.
- **Montaje reportado:** fuente externa de **5 V - 5 A** y adaptacion de nivel con 74HCT245.
- **Simulacion:** Icarus Verilog; GTKWave es opcional para ver ondas.
- **Interfaz:** reloj de 100 MHz; UART a 115200 baudios, 8N1; salida GRB de 24 bits.
- **Licencia:** [MIT](LICENSE).

## Descargar

Puedes usar **Code > Download ZIP** o clonar el repositorio:

```bash
git clone https://github.com/andres07joya00-dotcom/Proyecto_ELDI.git
cd Proyecto_ELDI
```

Las descargas de una rama contienen su estado actual. Para citar o reproducir una entrega concreta, registra el commit utilizado o descarga una version etiquetada.

## Simular sin tener una FPGA

Requisitos: Python 3 e Icarus Verilog con los ejecutables `iverilog` y `vvp` en PATH. El desarrollo original utilizo Icarus Verilog 12.0; el flujo automatico registra las versiones de su entorno. En Ubuntu/WSL:

```bash
sudo apt update
sudo apt install iverilog gtkwave python3
python3 scripts/simulate.py --checks
python3 scripts/simulate.py --all
```

En Windows, con Python e Icarus instalados, usa `python` en lugar de `python3`. No se requiere Bash para ejecutar el script.

- `--checks`: comprobaciones automaticas de mapeo, seleccion/retencion de color y recepcion UART; devuelve un error si un resultado no coincide.
- `--all`: compila y ejecuta los **40 escenarios originales**. Estos generan ondas para analisis visual; terminar la simulacion no certifica su correccion funcional.
- Todas las salidas se generan en `build/sim/`, fuera del codigo fuente.

Ejemplo de un solo escenario:

```bash
python3 scripts/simulate.py --test tb_main --case 3
gtkwave build/sim/tb_main_3/Main_3_bit_uno.vcd
```

Consulta [las pruebas y sus alcances](docs/simulation.md) y [la arquitectura](docs/architecture.md).

## Implementar en una tarjeta

La evidencia de implementación incluida se generó con **Vivado 2025.2.1** para Nexys 4 DDR. Usa una instalacion con soporte para Artix-7. Desde la raiz del repositorio, ejecuta **solo el comando de tu tarjeta**:

```bash
vivado -mode batch -source scripts/build.tcl -tclargs basys3
vivado -mode batch -source scripts/build.tcl -tclargs nexys4ddr
```

El script utiliza el mismo RTL de `rtl/` que las simulaciones, selecciona el dispositivo y carga un unico archivo de constraints. Guarda el bitstream y los reportes en `build/fpga/<tarjeta>/`. Si una instalacion de Vivado no incluye ese dispositivo, la construccion se detendra.

La guia de [hardware y conexiones](docs/hardware.md) incluye los pines de ambas tarjetas y los datos de montaje que deben acompanar una reproduccion fisica. El ZIP aportado por el autor confirma síntesis, implementación y generación del bitstream de Nexys 4 DDR para el mismo RTL. El script nuevo reproduce el flujo por Tcl; su ejecución independiente todavía no está documentada. Consulta el [alcance de la validación](docs/validation/README.md).

## Carpetas

| Ruta | Contenido |
|---|---|
| `rtl/` | Unica copia de los ocho modulos sintetizables |
| `sim/unit/` | Bancos de prueba originales de cada modulo |
| `sim/integration/` | Banco de prueba del sistema completo |
| `sim/checks/` | Comprobaciones automaticas adicionales |
| `constraints/` | Un XDC para Basys 3 y otro para Nexys 4 DDR |
| `scripts/` | Ejecucion de simulaciones y construccion en Vivado |
| `examples/initial/` | Pruebas iniciales, separadas del controlador final |
| `docs/` | Guias, informe, resultados y esquematicos |
| `.github/workflows/` | Simulacion automatica en GitHub Actions |

Los VCD y VVP antiguos permanecen en el historial Git. La version actual los regenera en `build/`; por eso no se incluyen en las descargas nuevas.

## Documentacion

- [Informe final](docs/INFORME_FINAL.pdf).
- [Resultados originales de simulacion](docs/RESULTADOS_DE_SIMULACIÓN.pdf).
- [Ondas documentadas](docs/Ondas/).
- [Esquematicos editables](docs/esquematicos/).
- [Pruebas iniciales](examples/initial/README.md).
- [Declaracion de uso de IA](DECLARACION_DE_IA.md).
- [Como contribuir](CONTRIBUTING.md).
- [Evidencia de validación](docs/validation/README.md).
- [Notas de v1.0.0](docs/releases/v1.0.0.md).
- [Pasos para preparar una version](docs/releasing.md).

## Autoria y licencia

Desarrollado por los dos estudiantes colaboradores del repositorio. Las contribuciones y su historial se conservan en Git.

El codigo y la documentacion original del proyecto se comparten bajo la [licencia MIT](LICENSE). Los nombres, marcas y materiales externos que se citen conservan sus respectivas condiciones.
