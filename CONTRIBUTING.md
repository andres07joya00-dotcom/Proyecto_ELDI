# Cómo contribuir

Compartimos este proyecto para que otras personas puedan estudiarlo, reproducirlo y proponer mejoras. Puedes ayudar con correcciones, documentación, nuevas pruebas o adaptaciones a otras tarjetas.

1. Abre un issue y explica qué encontraste o qué te gustaría mejorar.
2. Trabaja en una rama. Los módulos del controlador están en `rtl/`.
3. Ejecuta `python3 scripts/simulate.py --checks --all`.
4. Si cambias conexiones o constraints, indica la tarjeta y la versión de Vivado utilizadas y cómo realizaste la prueba.
5. Envía un pull request con una explicación del cambio y sus resultados.

Para revisar los escenarios originales usamos las ondas de GTKWave. Si corriges un comportamiento del circuito, incluye una comprobación automática que permita detectar el problema.

Conserva la licencia MIT y los avisos de autoría. Si incorporas material externo o utilizas asistencia de IA, indica cómo lo hiciste.
