# Publicar una versión

La versión actual se registra en `VERSION`. Las notas correspondientes se guardan en `docs/releases/vX.Y.Z.md`.

1. Actualizar VERSION, CHANGELOG y las notas de la entrega.
2. Revisar la documentación de hardware y las evidencias con sus alcances.
3. Ejecutar `python3 scripts/simulate.py --checks --all` desde una copia limpia.
4. Integrar los cambios aprobados en main.

Tras un push a main, GitHub Actions ejecuta las simulaciones. Si finalizan correctamente, el trabajo `release` crea la etiqueta y la publicación indicadas por VERSION cuando aún no existen. Adjunta las evidencias de validación seleccionadas; GitHub añade los ZIP/TAR.GZ de código fuente. Una publicación existente se conserva sin sustituir archivos.

Los bitstreams deben identificar tarjeta, dispositivo, versión de Vivado y fuentes de origen. Un archivo de Nexys 4 DDR no debe presentarse como un bitstream de Basys 3.

Los VCD/VVP se regeneran; no se incluyen en el código fuente. Las versiones anteriores continúan en el historial Git. Para repetir una entrega se debe registrar su commit completo.
