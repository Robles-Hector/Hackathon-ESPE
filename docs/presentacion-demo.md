# Guía de Presentación y Demostración — Alerta Niño (Sprint 3 / Entrega Final)

## 1. Estructura recomendada del pitch (5 minutos)

### Minuto 0:00 – 1:00 | El problema (Ecuador y Fenómeno de El Niño)
- Durante eventos del Fenómeno de El Niño, lluvias intensas y acumuladas en Ecuador generan inundaciones urbanas y rurales, desbordamientos de ríos/quebradas y deslizamientos.
- Muchas comunidades acceden únicamente a un porcentaje de lluvia aislado ("80% de probabilidad de lluvia"), sin contexto preventivo ni distinción entre pronóstico y alerta oficial.

### Minuto 1:00 – 2:00 | La solución: Alerta Niño
- Aplicación móvil en **Flutter** que integra **Open-Meteo** en tiempo real para Ecuador (`America/Guayaquil`), con geolocalización GPS y selección manual de 13 localidades.
- Transforma variables meteorológicas en un **indicador experimental explicable** (Verde / Amarillo / Naranja + estado `Sin información suficiente`) y **recomendaciones preventivas Antes / Durante / Después**.
- Mantiene **separadas las alertas oficiales** (INAMHI y SNGR) del cálculo experimental para evitar falsas alarmas.

### Minuto 2:00 – 3:45 | Demostración en vivo (recorrido guiado)
1. **Pantalla Inicio**:
   - Mostrar consulta actual en **Sangolquí (ESPE)** o **Quito** (temperatura, humedad, precipitación, viento, hora de actualización y fuente Open-Meteo).
   - Abrir el selector de ubicación y cambiar a una ciudad costera (ej. **Guayaquil** o **Babahoyo**) para demostrar el cambio dinámico del indicador experimental y sus factores explicados.
2. **Pantalla Pronóstico**:
   - Mostrar el resumen de los próximos 3 días y el detalle horario (`24 h` / `3 días`) con milímetros de lluvia y probabilidad.
3. **Pantalla Mapa (OpenStreetMap)**:
   - Mostrar la ubicación actual con halo del color del indicador experimental y la capa activable **"Zonas ref. El Niño"** (aclarando que son zonas referenciales históricas y mostrando el botón directo al **Mapa oficial SNGR**).
   - Tocar una ciudad costera (ej. Guayaquil o Babahoyo) o cualquier punto del mapa de Ecuador para demostrar la consulta instantánea a Open-Meteo por coordenadas.
4. **Pantalla Alertas y Prevención**:
   - Mostrar la separación explícita entre **Alertas oficiales (INAMHI / SNGR)** (con enlaces directos clickeables) y el **Indicador experimental**.
   - Desplegar la guía comunitaria **Antes / Durante / Después** y el acceso informativo al **ECU 911**.
5. **Resiliencia ante errores** (opcional si hay tiempo):
   - Desactivar brevemente internet (modo avión) y actualizar para mostrar que la app no se bloquea, muestra un aviso claro y pasa el indicador a **`Sin información suficiente`**.

### Minuto 3:45 – 4:30 | Ingeniería, Scrum y Calidad
- Trabajo organizado con **Scrum** (Product Backlog priorizado HU01–HU11, Sprints cortos, Definition of Done) y **GitHub Flow** (ramas por funcionalidad, Conventional Commits y Pull Requests hacia `main`).
- Pruebas unitarias en Dart/Flutter (`MockClient`, casos límite del `RiskCalculator`) + script de validación en vivo en 5 ciudades ecuatorianas.

### Minuto 4:30 – 5:00 | Escalabilidad e impacto
- Próximos pasos: mapa interactivo de zonas vulnerables (HU07–HU08), backend FastAPI para conectar boletines oficiales INAMHI/SNGR, calibración de umbrales con históricos hidrológicos y reportes comunitarios.

---

## 2. Preguntas frecuentes del jurado (y cómo responderlas)

1. **¿Open-Meteo predice inundaciones?**
   > No. Por eso nuestro diseño separa explícitamente el pronóstico meteorológico de un indicador experimental de condiciones favorables para anegamientos/inundaciones, y reserva el nivel Rojo exclusivamente para alertas oficiales de INAMHI o SNGR.
2. **¿Qué pasa si un usuario no tiene GPS o no quiere dar permisos?**
   > La aplicación funciona inmediatamente mediante un selector manual de localidades ecuatorianas (Quito, Sangolquí/ESPE, Guayaquil, Esmeraldas, Portoviejo, Chone, Babahoyo, Milagro, Machala, Santo Domingo, Cuenca, entre otras).
3. **¿Por qué no inventan alertas oficiales para la demo?**
   > En gestión de desastres la confiabilidad es prioritaria. Simular alertas oficiales o mostrar un estado "Verde" cuando falla internet sería peligroso para la comunidad. Preferimos ser transparentes y mostrar los portales oficiales y el estado `Sin información suficiente`.
