# Preparar una version descargable

Antes de crear una etiqueta `v1.0.0`:

- [ ] Ejecutar las comprobaciones automaticas y los 40 escenarios desde una copia limpia.
- [ ] Revisar las ondas de los casos relevantes y registrar las versiones de herramientas.
- [ ] Construir con Vivado para Basys 3 y Nexys 4 DDR; guardar los reportes.
- [ ] Completar los datos pendientes de la guia de hardware y comprobar el montaje documentado.
- [ ] Revisar README, enlaces, autoria y licencia.
- [ ] Incorporar los cambios aprobados en la rama principal.

Despues, crear una release asociada a una etiqueta. GitHub genera los archivos de codigo fuente ZIP y TAR.GZ. Se pueden adjuntar por separado bitstreams validados, reportes y un paquete opcional de ondas.

Un bitstream debe indicar la tarjeta/dispositivo, version de Vivado y commit del que procede. No distribuir el mismo bitstream como si sirviera para las dos tarjetas.

Los VCD y VVP se regeneran y no se incluyen en el codigo fuente. Si se quieren conservar como evidencia, se pueden adjuntar a una release junto con el commit de origen. Los archivos antiguos siguen en el historial Git; esta reorganizacion no lo reescribe.

Para repetir exactamente una entrega, registrar su commit completo. Una rama puede seguir cambiando despues de descargarla.
