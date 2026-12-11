# Migrar una app a la mecánica con CLAUDE.md

> Se hace una sola vez por repo, como primer paso del primer chat en que se retoma la app (si el repo no tiene `CLAUDE.md`). No se borra nada: todo se mueve.

1. Copiar `plantilla/CLAUDE.md` del repo home a la raíz del repo y poner el nombre de la app.
2. Si el repo no tiene DESARROLLO.md: crearlo con `plantilla/DESARROLLO.md`. Si tiene:
   - Pasar el "Historial" (y todo lo terminado que ya no sea vigente) a `CHANGELOG.md`, **tal cual**, lo más nuevo arriba.
   - Las lecciones técnicas copiadas de la plantilla vieja (entorno de Claude, Firebase, PWA, fechas, PDF, etc.) se quitan: ya están en `plantilla/GUIA-TECNICA.md` del repo home. Si la app tiene alguna que no esté ahí, sumarla a la guía antes de quitarla.
   - Dejar el resto con la estructura nueva (ficha, etapa, pendientes en orden, decisiones vigentes, datos técnicos de la app), completando la fila "Guías del repo home que aplican".
   - Si tiene `DESARROLLO-TECNICO.md`, queda como está (se consulta por tema).
3. Revisar que nada se perdió: lo que salió de DESARROLLO.md tiene que estar en CHANGELOG.md, DESARROLLO-TECNICO.md o GUIA-TECNICA.md.
4. Subir con `[skip release]` (solo documentos) y seguir con la tarea del chat.
