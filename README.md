# Javier Mineros — Base de datos PostgreSQL

Proyecto académico: diseño, normalización e implementación de una base de datos relacional para una tienda online de minerales y piedras en bruto.

## Caso de uso

Javier Mineros es una tienda en línea que comercializa minerales en estado natural (cuarzos, amatistas, piritas, geodas, meteoritos, entre otros) a coleccionistas, decoradores y aficionados a la mineralogía. El sistema debe permitir:

- Mantener un catálogo de productos clasificados por categoría mineral.
- Registrar clientes con sus datos de contacto y envío.
- Procesar pedidos que pueden contener varios productos con distintas cantidades.
- Soportar diferentes métodos de pago (tarjeta, transferencia, PayPal, criptomonedas, etc.).
- Llevar un control de estado del pedido (pendiente, pagado, enviado, entregado, cancelado).

## Modelo entidad-relación

El modelo se compone de seis entidades:

| Entidad | Función |
|---|---|
| `categorias` | Tipos de minerales que agrupan al catálogo. |
| `productos` | Artículos individuales en venta. |
| `clientes` | Personas registradas que compran. |
| `metodos_pago` | Formas de pago disponibles en la tienda. |
| `pedidos` | Órdenes de compra emitidas por un cliente. |
| `detalle_pedido` | Entidad débil que resuelve la relación N:M entre pedidos y productos. |

### Cardinalidades

- `categorias` 1 — N `productos`
- `clientes` 1 — N `pedidos`
- `metodos_pago` 1 — N `pedidos`
- `pedidos` 1 — N `detalle_pedido`
- `productos` 1 — N `detalle_pedido`

El diagrama MER se encuentra en `/docs/mer.png` (o `/docs/mer.drawio` si se edita en draw.io).

## Normalización (3FN)

- **1FN**: todos los atributos contienen valores atómicos. No hay listas de productos en un solo campo ni teléfonos múltiples concatenados.
- **2FN**: la única tabla con clave primaria compuesta es `detalle_pedido` (`id_pedido` + `id_producto`); sus atributos no clave (`cantidad`, `precio_unitario`) dependen de la PK completa.
- **3FN**: no existen dependencias transitivas. Los datos del cliente y de la categoría no se duplican en otras tablas; se referencian mediante claves foráneas. El `precio_unitario` en `detalle_pedido` se conserva como dato histórico de la venta, no como redundancia derivable.

## Estructura del repositorio

```
javier-mineros/
├── README.md
├── javier_mineros.sql        # Script DDL + DML completo
└── docs/
    ├── mer.png               # Diagrama entidad-relación
    └── informe.pdf           # Documento entregable
```

## Requisitos

- PostgreSQL 14 o superior
- pgAdmin 4 (recomendado como interfaz)
- Git (para clonar el repositorio)

## Instrucciones de ejecución

1. **Clonar el repositorio**

   ```bash
   git clone https://github.com/javierarturogarcia-max/postgresql.git
   cd postgresql
   ```

2. **Crear la base de datos** desde pgAdmin o desde la terminal:

   ```sql
   CREATE DATABASE javier_mineros;
   ```

3. **Ejecutar el script**:
   - Desde pgAdmin: abrir `javier_mineros.sql` con el Query Tool sobre la base recién creada y pulsar Run.
   - Desde la terminal:

     ```bash
     psql -U postgres -d javier_mineros -f javier_mineros.sql
     ```

4. **Verificar las inserciones**:

   ```sql
   SELECT 'categorias' AS tabla, COUNT(*) FROM categorias
   UNION ALL SELECT 'productos',      COUNT(*) FROM productos
   UNION ALL SELECT 'clientes',       COUNT(*) FROM clientes
   UNION ALL SELECT 'metodos_pago',   COUNT(*) FROM metodos_pago
   UNION ALL SELECT 'pedidos',        COUNT(*) FROM pedidos
   UNION ALL SELECT 'detalle_pedido', COUNT(*) FROM detalle_pedido;
   ```

   Cada tabla principal debe mostrar al menos 10 registros.

## Consultas de ejemplo

```sql
-- Total facturado por categoría
SELECT c.nombre AS categoria, SUM(dp.cantidad * dp.precio_unitario) AS facturado
FROM categorias c
JOIN productos p USING (id_categoria)
JOIN detalle_pedido dp USING (id_producto)
GROUP BY c.nombre
ORDER BY facturado DESC;

-- Clientes con mayor gasto
SELECT cl.nombre || ' ' || cl.apellido AS cliente, SUM(pe.total) AS total_gastado
FROM clientes cl
JOIN pedidos pe USING (id_cliente)
WHERE pe.estado <> 'cancelado'
GROUP BY cl.id_cliente, cl.nombre, cl.apellido
ORDER BY total_gastado DESC;
```

## Autor

Javier Arturo García Mineros — Capacitación KODIGO, Módulo 5: Base de Datos. Docente: Vic Flores.
