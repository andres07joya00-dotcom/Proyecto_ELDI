# Como contribuir

Este es un proyecto academico de electronica digital. Son bienvenidas las correcciones, mejoras de documentacion, pruebas y adaptaciones a otras tarjetas.

1. Abre un issue explicando el problema o la mejora.
2. Trabaja en una rama y conserva una sola copia del RTL en `rtl/`.
3. Ejecuta `python3 scripts/simulate.py --checks` y `python3 scripts/simulate.py --all`.
4. Si cambias hardware o constraints, indica la tarjeta, version de Vivado y conexion utilizadas. No declares una tarjeta probada sin una prueba fisica.
5. Envia un pull request con una descripcion concreta del cambio y de su validacion.

Las simulaciones originales requieren inspeccion de ondas. Si corriges comportamiento logico, agrega una comprobacion automatica que detecte el problema.

Conserva los avisos de autoria y la licencia MIT. Documenta el origen de materiales externos y el uso de asistencia generativa que corresponda.
