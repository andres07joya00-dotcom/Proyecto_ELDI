# Arquitectura y funcionamiento

Dividimos el controlador en módulos para trabajar por separado la temporización, el recorrido de la matriz, los caracteres, el desplazamiento, el color y la recepción UART. Aquí explicamos cómo se conectan y qué hace cada uno.

## Funcionalidades

- Control de los 256 píxeles de la matriz.
- Mapeo de coordenadas con recorrido en zigzag por columnas.
- Caracteres de 8 × 8 píxeles.
- Desplazamiento horizontal del texto.
- Selección de ocho colores mediante tres interruptores.
- Registro de hasta 32 caracteres en la integración principal.
- Recepción de letras, números y símbolos mediante UART.
- Edición del texto mediante Backspace y Delete.
- Simulaciones independientes de los módulos y pruebas de integración.
- Documentación del diseño, esquemáticos y resultados de simulación.

## Arquitectura

El módulo superior es `main`, definido en `rtl/main.v`.

```mermaid
flowchart LR
    RX[Entrada UART] --> U[uart_rx] --> F[uart_frase]
    F -->|Texto| D[desplazamiento]
    T[contadores] -->|Índice de píxel| M[mapeo_matriz]
    M -->|Columna| D
    D -->|Código de carácter| R[rom_caracteres]
    M -->|Fila| R
    D -->|Bit del glifo| P[Salida en main]
    R -->|Píxeles de la fila| P
    S[Interruptores] --> C[selector_color] --> P
    T -->|Tiempos y bits| P
    P -->|Datos_LED| A[74HCT245] --> LED[Matriz WS2812B]
```

| Instancia | Módulo | Función |
|---|---|---|
| `u_cont` | `contadores` | Genera los tiempos e índices de transmisión y las banderas de finalización. |
| `u_map` | `mapeo_matriz` | Obtiene las coordenadas del píxel considerando el recorrido en zigzag. |
| `u_scroll` | `desplazamiento` | Determina el carácter y la columna del glifo que se están mostrando. |
| `u_rom` | `rom_caracteres` | Entrega el patrón de ocho píxeles de la fila seleccionada. |
| `u_color` | `selector_color` | Selecciona y registra el color según los interruptores. |
| `u_frase` | `uart_frase` | Traduce los bytes recibidos y actualiza el registro de texto. |
| `u_frase.u_rx` | `uart_rx` | Recibe los ocho bits de cada byte UART y genera `Dato_valido`. |

A partir de la información de la ROM, `main` determina si el píxel debe encenderse, selecciona su color y transmite sus 24 bits desde el más significativo hasta el menos significativo.

La máquina de estados alterna entre:

- **REINICIO**, durante el cual la salida permanece en nivel bajo.
- **ENVÍO**, durante el cual se transmiten los datos de los 256 píxeles.

## Parámetros de funcionamiento

Los tiempos siguientes corresponden a un reloj de 100 MHz.

| Parámetro | Valor |
|---|---|
| Período de reloj | 10 ns |
| Resolución | 8 filas × 32 columnas |
| Píxeles por cuadro | 256 |
| Bits por píxel | 24 |
| Orden de color | GRB |
| Período de un bit | 125 ciclos, equivalentes a 1,25 µs |
| Nivel alto para un bit cero | 25 ciclos, equivalentes a 250 ns |
| Nivel alto para un bit uno | 88 ciclos, equivalentes a 880 ns |
| Tiempo de reinicio | 28000 ciclos, equivalentes a 280 µs |
| Transmisión de un cuadro | 7,68 ms |
| Ciclo de transmisión y reinicio | Aproximadamente 7,96 ms |
| Capacidad de la frase en `main` | 32 caracteres |
| Ancho del código de carácter | 6 bits |
| Velocidad UART nominal | 115200 baudios |
| Configuración UART | 8 bits de datos, sin paridad y un bit de parada |
| Ciclos de reloj por bit UART | 868 |
| Cuadros por paso en el diseño principal | 12 |

Cada celda de texto ocupa ocho columnas de glifo y una columna de separación. El módulo de desplazamiento antepone cuatro espacios, equivalentes a 36 columnas, para introducir el texto progresivamente en la matriz.

La frase inicial contiene `HOLA`, seguida de espacios hasta completar las 32 posiciones.

## Entradas y salida principales

| Señal | Dirección | Descripción |
|---|---|---|
| `CLK` | Entrada | Reloj de 100 MHz. |
| `Interruptores[2:0]` | Entrada | Selección del color. |
| `UART_RX` | Entrada | Recepción serial del texto. |
| `Datos_LED` | Salida | Señal serial dirigida a la matriz. |

### Selección de colores

El parámetro de brillo utilizado en `main` es `8'h40`.

| Interruptores | Color | Valor GRB |
|---|---|---|
| `000` | Verde | `400000` |
| `001` | Rojo | `004000` |
| `010` | Azul | `000040` |
| `011` | Amarillo | `404000` |
| `100` | Cian | `400040` |
| `101` | Magenta | `004040` |
| `110` | Blanco | `404040` |
| `111` | Naranja | `104000` |

La entrada de los interruptores atraviesa dos etapas de sincronización. El registro `Color` se actualiza durante REINICIO y conserva su valor durante ENVÍO.

## Recepción y edición del texto

La comunicación UART utiliza bytes ASCII. Las letras mayúsculas y minúsculas se traducen al mismo código interno.

| Entrada | Código interno |
|---|---|
| `A`–`Z` o `a`–`z` | 0–25 |
| Espacio | 26 |
| `-` | 27 |
| `.` | 28 |
| `!` | 29 |
| `?` | 30 |
| `:` | 31 |
| `0`–`9` | 32–41 |
| `@` | 42, corazón |
| `(` | 43, carita feliz |
| `)` | 44, carita triste |
| `*` | 45, estrella |
| `~` | 46, nota musical |
| `>` | 47, flecha derecha |
| `<` | 48, flecha izquierda |
| `+` | 49, sol |

Los símbolos gráficos se seleccionan mediante los caracteres ASCII indicados en la tabla.

Cada carácter válido se incorpora por el extremo derecho del registro de frase y desplaza las posiciones anteriores hacia la izquierda. El registro conserva una capacidad fija de 32 caracteres.

Backspace, con código hexadecimal `08`, y Delete, con código `7F`, eliminan el carácter situado en el extremo derecho e introducen un espacio por el extremo izquierdo.

Los bytes que no tienen traducción ni corresponden a una operación de borrado conservan el contenido del registro. Por ejemplo, `#` se utiliza en los testbench para comprobar este comportamiento.

`uart_frase` actualiza el texto cuando recibe un byte válido, independientemente del valor de `Estado`.

