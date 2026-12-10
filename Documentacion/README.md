# Documentación – MetaU

Documentos de análisis, diseño, planificación y diagramas del proyecto MetaU.

## Documentos del proyecto

| Archivo | Descripción |
|---------|-------------|
| [0. Manual_Flujo_Trabajo_Git_(Acordado_por_el_equipo).pdf](0.%20Manual_Flujo_Trabajo_Git_(Acordado_por_el_equipo).pdf) | Acuerdos del equipo sobre ramas, commits y Pull Requests |
| [1. Story_Points_y_Asignacion_de_Responsabilidades.xlsx](1.%20Story_Points_y_Asignacion_de_Responsabilidades.xlsx) | Estimaciones y distribución de trabajo |
| [2. Primer_Sprint-Proyecto_Nuevo_Avatar.pdf](2.%20Primer_Sprint-Proyecto_Nuevo_Avatar.pdf) | Requisitos y alcance del primer sprint |
| [3. Segundo_y_Tercer_Sprint-Proyecto_Nuevo_Avatar_V2.pdf](3.%20Segundo_y_Tercer_Sprint-Proyecto_Nuevo_Avatar_V2.pdf) | Requisitos de sprints posteriores (Sprint 2 y 3) |
| [4. Documento_Analisis_y_Diseno_Meta_U.pdf](4.%20Documento_Analisis_y_Diseno_Meta_U.pdf) | Documento consolidado de análisis y diseño del sistema MetaU |

## Diagramas Generales

La carpeta [Diagramas Generales/](Diagramas%20Generales/) contiene los diagramas del sistema:

| Carpeta / Archivo | Contenido |
|-------------------|-----------|
| [Diagrama de Arquitectura de MetaU.png](Diagramas%20Generales/Diagrama%20de%20Arquitectura%20de%20MetaU.png) | Vista general de la arquitectura |
| [Diagrama_Arquitectura_APIGateway.png](Diagramas%20Generales/Diagrama_Arquitectura_APIGateway.png) | Arquitectura del API Gateway (YARP + validación JWT) ([fuente .drawio](Diagramas%20Generales/Diagrama_Arquitectura_APIGateway.drawio)) |
| [Bases de Datos/](Diagramas%20Generales/Bases%20de%20Datos/) | Diagramas entidad-relación de las bases de datos |
| [Casos de Uso/](Diagramas%20Generales/Casos%20de%20Uso/) | Diagramas de contexto, 22 microservicios, [Sitio Web Administrativo](Diagramas%20Generales/Casos%20de%20Uso/Diagrama_Casos_de_Uso_Administrador.drawio.png), [API Gateway](Diagramas%20Generales/Casos%20de%20Uso/Diagrama_Casos_Uso_APIGateway.drawio.png) y [App Móvil](Diagramas%20Generales/Casos%20de%20Uso/Diagrama_Casos_Uso_AppMovil.drawio.png) |
| [Clases/](Diagramas%20Generales/Clases/) | Diagramas de clases |

### Organización de Clases

Dentro de [Diagramas Generales/Clases/](Diagramas%20Generales/Clases/) se encuentran:

- `Microservicios/` — diagramas de clases de cada microservicio
- `Website/` — [Diagrama de clases del Sitio Web Administrativo](Diagramas%20Generales/Clases/Website/DiagramaClases_SitioWeb_Administrativo.drawio.png)
- `App Movil/` — [Diagrama de clases de la App Móvil](Diagramas%20Generales/Clases/App%20Movil/DiagramaClases_AppMovil.drawio.png)

## Relación con el resto del proyecto

| Recurso | Ubicación |
|---------|-----------|
| Documentación general del proyecto | [../README.md](../README.md) |
| Detalle de microservicios | [../Backend/README.md](../Backend/README.md) |
| Documentación del API Gateway | [../Backend/ApiGateway/README.md](../Backend/ApiGateway/README.md) |
| Scripts SQL y diagramas ER por base de datos | [../Scripts SQL/README.md](../Scripts%20SQL/README.md) |
| Evidencia de pruebas técnicas | [../Pruebas Tecnicas/README.md](../Pruebas%20Tecnicas/README.md) |
| Frontend (Sitio Web Administrativo y App Móvil) | [../Frontend/README.md](../Frontend/README.md) · [SitioWeb](../Frontend/SitioWeb/README.md) · [AppMovil](../Frontend/AppMovil/README.md) |

---

La documentación y los diagramas reflejan el cierre consolidado de los tres sprints del proyecto (Backend, Sitio Web Administrativo, API Gateway y App Móvil).
