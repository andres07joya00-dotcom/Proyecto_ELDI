# Publicar una versión

Guardamos el número de versión en `VERSION` y sus notas en `docs/releases/vX.Y.Z.md`.

Para preparar una nueva entrega:

1. Actualiza `VERSION`, `CHANGELOG.md` y las notas correspondientes.
2. Revisa las conexiones y los resultados de las pruebas que vas a incluir.
3. Ejecuta `python3 scripts/simulate.py --checks --all` desde una copia limpia.
4. Integra los cambios en `main`.

Después de un push a `main`, GitHub Actions ejecuta las simulaciones. Si terminan correctamente, el trabajo `release` publica la versión indicada cuando todavía no existe. GitHub añade las descargas ZIP y TAR.GZ del código, y el flujo adjunta los reportes seleccionados.

Para compartir un bitstream, indica la tarjeta, el dispositivo y la versión de Vivado con los que se generó. Cada tarjeta necesita su propia implementación.

Los VCD y VVP se regeneran con los bancos de prueba. Para repetir una entrega concreta, descarga su etiqueta de versión o registra el commit utilizado.
