# Bitácora de Cambios - Base de Datos Odoo

Todos los cambios que se realicen en la base de datos de Odoo se documentarán en este archivo para mantener un registro de las modificaciones efectuadas.

## 2026-11-22 — Gestión operativa mediante servidor MCP (`Infratec`)
- **Proyectos y Tareas (`project.task`):** Creación de 11 tareas técnicas en los proyectos `Obra HVAC Cuartos Limpios - Clínica Santa Clara`, `Modernización Eléctrica VFD - Autopartes Qro`, `Póliza Cuartos Fríos - Frutícola del Bajío` y `Servicio externo`, más redistribución de las 3 tareas existentes entre los 4 usuarios del equipo (`Luis Alberto Arias`, `David Ceballos`, `Ana Sofía Ruiz`, `Jesús Ávila`).
- **Registro de Horas (`account.analytic.line`):** Creación de 8 bloques de trabajo asignados a los empleados técnicos y administrativos de `hr.employee` (`Marco Rivas`, `Sofía Garza`, `José Pérez`, `Ricardo Morales`, `Luis Hernández`, `Elena Domínguez`).
- **CRM (`crm.lead`):** Creación de 8 nuevas oportunidades distribuidas en las etapas `Nuevo`, `Calificado` y `Propuesta` (`IDs 33–40`), asignadas equitativamente entre los 4 vendedores.
- **Compras (`purchase.order` / `purchase.order.line`):** Normalización de cantidades y costos en `P00001` y `P00002`, y creación de 26 líneas de productos/refacciones con IVA 16% para completar `P00003` a `P00010` con los 4 proveedores registrados.
- **Facturación (`account.move` / `account.move.line`):** Corrección de importes en `INV/2026/00001` (`$1,696.50 MXN`), generación de 6 nuevas facturas de clientes (`out_invoice` `IDs 2–7` ligadas a `S00013`–`S00018`) y 6 facturas de proveedores (`in_invoice` `IDs 8–13` ligadas a `P00001`–`P00006`).
