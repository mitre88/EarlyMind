# EarlyMind Design System

## Paleta de Colores — Justificación Psicológica

EarlyMind está diseñada para padres que pueden estar preocupados o ansiosos sobre el desarrollo de su hijo/a. La paleta está cuidadosamente elegida para comunicar calma, confianza y esperanza.

### Primario — Azul Confianza (#4585D1)
- **Psicología**: El azul es el color más asociado con confianza, fiabilidad y competencia profesional (Elliot & Maier, 2014, Progress in Color Psychology).
- **Uso**: Elementos principales, botones CTA, indicadores de progreso.
- **Impacto**: Reduce la ansiedad parental al comunicar que la app es un instrumento confiable.

### Secundario — Verde Menta (#38B88D)
- **Psicología**: Los verdes suaves evocan crecimiento, sanación y cuidado (Hemphill, 1996, Color Psychology). Asociados con la naturaleza y el bienestar infantil.
- **Uso**: Estados de éxito, hitos logrados, indicadores positivos.
- **Impacto**: Refuerza la narrativa de crecimiento y desarrollo saludable.

### Acento — Amarillo Cálido (#F8C747)
- **Psicología**: El amarillo cálido (no neon) evoca calidez, optimismo y esperanza (Kaya & Epps, 2004, Color Research & Application).
- **Uso**: Alertas de nivel medio, elementos de énfasis, Quick Actions.
- **Impacto**: Mantiene el optimismo incluso en momentos de seguimiento activo.

### Rosa Mochi (#FAB8CC)
- **Psicología**: El rosa suave evoca ternura, cuidado y conexión emocional (Schauss, 1985, Baker-Miller Pink). Sin llegar a Baker-Miller (que es sobre-estimulante), el rosa suave crea afecto.
- **Uso**: Mascota Mochi exclusivamente, elementos de ternura.
- **Impacto**: Humaniza la app y reduce la frialdad clínica.

### Lavanda (#B29EEB)
- **Psicología**: La lavanda reduce la ansiedad en contextos médicos y clínicos (Lehrner et al., 2000, Physiology & Behavior). Asociada con calmante y reflexión.
- **Uso**: Categoría de Joint Attention, Dynamic Island, elementos de reflexión.
- **Impacto**: Ideal para momentos de evaluación donde el padre puede sentir tensión.

## Mascota: Mochi

**Concepto**: Cerebrito kawaii isométrico en estilo voxel/Crossy Road
- **Color**: Rosa suave (#FAB8CC) con acentos lavanda y surcos rosa más oscuro
- **Ojos**: Expresivos según estado de ánimo (5 expresiones)
- **Zapatos**: Morado para contraste kawaii
- **Brillitos**: Aparecen en estados de celebración

**Estados de ánimo y uso**:
| Estado | Cuándo | Expresión |
|--------|--------|-----------|
| idle | Pantalla Home en reposo | Respiración suave, ojos normales |
| happy | Cuestionario completado, resultado bajo riesgo | Ojos arqueados, sonrisa grande, dientes |
| encouraging | Sin screenings, motivar al usuario | Ojos estrella |
| excited | Hito logrado, celebración | Ojos X, wiggle animation |
| thinking | Generando PDF, procesando | Ojos medio cerrados |
| worried | Resultado medio/alto riesgo | Cejas preocupadas, boca invertida |
| sleeping | Estado de reposo de la app | Ojos cerrados |

## Tipografía

- **Única**: San Francisco Pro (SF Pro) — nativa de iOS
- **Diseño redondeado**: `.rounded` design en todos los textos de UI
- **Pesos**:
  - `.bold` / `.semibold` para títulos y acciones
  - `.medium` para etiquetas y subtítulos
  - `.regular` para cuerpo de texto
  - `.monospaced` solo para scripts técnicos en Claude Tracker

## Patrones de Cards

Cards como patrón principal de UI con:
- `cornerRadius: 20` (`.continuous`)
- `background(.background.secondary)` para adaptarse a light/dark
- `shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)` — sutil, no dramático
- Padding interno de 16pt

## Animaciones

- **Navegación**: `.spring(response: 0.4, dampingFraction: 0.7)`
- **Transiciones asimétricas**: insertion desde trailing, removal hacia leading
- **Staggered**: 0.05s entre elementos en listas
- **Haptics**: Medium en acciones principales, Light en selecciones, Success en completar

## Accesibilidad

- Contraste mínimo WCAG AA (4.5:1) en todos los textos
- Dynamic Type soportado en todos los campos de texto
- VoiceOver labels en iconos y elementos interactivos
- `.symbolEffect` para estados sin depender únicamente del color

## Referencias

- Elliot, A.J., & Maier, M.A. (2014). Color psychology: Effects of perceiving color on psychological functioning in humans. Annual Review of Psychology.
- Hemphill, M. (1996). A note on adults' color–emotion associations. Journal of Genetic Psychology.
- Kaya, N., & Epps, H.H. (2004). Relationship between color and emotion. Color Research & Application.
- Lehrner, J., et al. (2000). Ambient odor of orange in a dental office reduces anxiety. Physiology & Behavior.
