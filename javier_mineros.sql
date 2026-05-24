-- =====================================================================
-- BASE DE DATOS: javier_mineros
-- Tienda online de minerales y piedras en bruto
-- Motor: PostgreSQL 14+
-- Autor: Javier Arturo García Mineros (KODIGO - Módulo 5: Base de Datos)
-- =====================================================================

-- ---------------------------------------------------------------------
-- LIMPIEZA: eliminar tablas previas (orden inverso por dependencias)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS detalle_pedido CASCADE;
DROP TABLE IF EXISTS pedidos        CASCADE;
DROP TABLE IF EXISTS productos      CASCADE;
DROP TABLE IF EXISTS clientes       CASCADE;
DROP TABLE IF EXISTS metodos_pago   CASCADE;
DROP TABLE IF EXISTS categorias     CASCADE;

-- =====================================================================
-- DDL: Definición de tablas
-- =====================================================================

-- Tabla: categorias --------------------------------------------------
CREATE TABLE categorias (
    id_categoria  SERIAL       PRIMARY KEY,
    nombre        VARCHAR(50)  NOT NULL UNIQUE,
    descripcion   TEXT
);

-- Tabla: metodos_pago ------------------------------------------------
CREATE TABLE metodos_pago (
    id_metodo_pago SERIAL      PRIMARY KEY,
    nombre         VARCHAR(40) NOT NULL UNIQUE,
    activo         BOOLEAN     NOT NULL DEFAULT TRUE
);

-- Tabla: clientes ----------------------------------------------------
CREATE TABLE clientes (
    id_cliente     SERIAL        PRIMARY KEY,
    nombre         VARCHAR(60)   NOT NULL,
    apellido       VARCHAR(60)   NOT NULL,
    correo         VARCHAR(120)  NOT NULL UNIQUE,
    telefono       VARCHAR(20),
    direccion      VARCHAR(200),
    fecha_registro DATE          NOT NULL DEFAULT CURRENT_DATE
);

-- Tabla: productos ---------------------------------------------------
CREATE TABLE productos (
    id_producto  SERIAL         PRIMARY KEY,
    id_categoria INT            NOT NULL,
    nombre       VARCHAR(100)   NOT NULL,
    descripcion  TEXT,
    precio       NUMERIC(10,2)  NOT NULL CHECK (precio >= 0),
    stock        INT            NOT NULL DEFAULT 0 CHECK (stock >= 0),
    peso_gramos  NUMERIC(8,2),
    origen       VARCHAR(80),
    CONSTRAINT fk_productos_categoria
        FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
);

-- Tabla: pedidos -----------------------------------------------------
CREATE TABLE pedidos (
    id_pedido      SERIAL         PRIMARY KEY,
    id_cliente     INT            NOT NULL,
    id_metodo_pago INT            NOT NULL,
    fecha_pedido   TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    estado         VARCHAR(20)    NOT NULL DEFAULT 'pendiente'
        CHECK (estado IN ('pendiente','pagado','enviado','entregado','cancelado')),
    total          NUMERIC(12,2)  NOT NULL DEFAULT 0 CHECK (total >= 0),
    CONSTRAINT fk_pedidos_cliente
        FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    CONSTRAINT fk_pedidos_metodo_pago
        FOREIGN KEY (id_metodo_pago) REFERENCES metodos_pago(id_metodo_pago)
);

-- Tabla: detalle_pedido (entidad débil que resuelve M:N) -------------
CREATE TABLE detalle_pedido (
    id_pedido       INT            NOT NULL,
    id_producto     INT            NOT NULL,
    cantidad        INT            NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(10,2)  NOT NULL CHECK (precio_unitario >= 0),
    PRIMARY KEY (id_pedido, id_producto),
    CONSTRAINT fk_detalle_pedido
        FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido) ON DELETE CASCADE,
    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (id_producto) REFERENCES productos(id_producto)
);

-- Índices auxiliares para consultas frecuentes -----------------------
CREATE INDEX idx_productos_categoria ON productos(id_categoria);
CREATE INDEX idx_pedidos_cliente     ON pedidos(id_cliente);
CREATE INDEX idx_pedidos_fecha       ON pedidos(fecha_pedido);

-- =====================================================================
-- DML: Inserción del set de datos inicial (10+ registros por tabla)
-- =====================================================================

-- categorias ---------------------------------------------------------
INSERT INTO categorias (nombre, descripcion) VALUES
('Cuarzos',          'Minerales del grupo del cuarzo: cristal de roca, amatista, citrino.'),
('Agatas',           'Variedades microcristalinas de cuarzo con bandas de colores.'),
('Metales nativos',  'Metales en estado puro: oro, plata, cobre nativo.'),
('Piritas',          'Sulfuros de hierro con brillo metálico dorado.'),
('Geodas',           'Cavidades minerales con cristales en su interior.'),
('Turmalinas',       'Ciclosilicatos de boro en varias coloraciones.'),
('Fluoritas',        'Fluoruro de calcio en cubos y octaedros translúcidos.'),
('Obsidianas',       'Vidrios volcánicos naturales.'),
('Calcitas',         'Carbonatos de calcio en formas cristalinas variadas.'),
('Meteoritos',       'Fragmentos rocosos de origen extraterrestre.');

-- metodos_pago -------------------------------------------------------
INSERT INTO metodos_pago (nombre, activo) VALUES
('Tarjeta de credito',     TRUE),
('Tarjeta de debito',      TRUE),
('Transferencia bancaria', TRUE),
('PayPal',                 TRUE),
('Efectivo contra entrega',TRUE),
('Criptomoneda BTC',       TRUE),
('Cheque',                 FALSE),
('Wompi',                  TRUE),
('Tigo Money',             TRUE),
('Yappy',                  FALSE);

-- clientes -----------------------------------------------------------
INSERT INTO clientes (nombre, apellido, correo, telefono, direccion, fecha_registro) VALUES
('Maria',    'Hernandez', 'maria.hernandez@correo.com',    '7012-3456', 'Col. Escalon, San Salvador',  '2024-08-10'),
('Carlos',   'Perez',     'carlos.perez@correo.com',       '7234-5678', 'Santa Tecla, La Libertad',    '2024-08-22'),
('Ana',      'Ramirez',   'ana.ramirez@correo.com',        '7345-6789', 'Soyapango, San Salvador',     '2024-09-01'),
('Jose',     'Martinez',  'jose.martinez@correo.com',      '7456-7890', 'Centro de San Miguel',        '2024-09-12'),
('Luisa',    'Castro',    'luisa.castro@correo.com',       '7567-8901', 'Antiguo Cuscatlan',           '2024-10-03'),
('Roberto',  'Mejia',     'roberto.mejia@correo.com',      '7678-9012', 'Mejicanos, San Salvador',     '2024-10-18'),
('Sandra',   'Flores',    'sandra.flores@correo.com',      '7789-0123', 'Santa Ana centro',            '2024-11-05'),
('Diego',    'Vasquez',   'diego.vasquez@correo.com',      '7890-1234', 'Apopa, San Salvador',         '2024-11-20'),
('Patricia', 'Alvarado',  'patricia.alvarado@correo.com',  '7901-2345', 'Sonsonate centro',            '2025-01-08'),
('Fernando', 'Guerrero',  'fernando.guerrero@correo.com',  '7012-3457', 'Ciudad Delgado',              '2025-02-14');

-- productos ----------------------------------------------------------
INSERT INTO productos (id_categoria, nombre, descripcion, precio, stock, peso_gramos, origen) VALUES
(1,  'Punta de cuarzo cristal',    'Punta natural pulida de cuarzo transparente.',     12.50, 35,  80.50, 'Brasil'),
(1,  'Amatista drusa',             'Drusa con cristales violetas intensos.',           28.75, 18, 250.00, 'Uruguay'),
(2,  'Agata azul pulida',          'Seccion pulida con bandas azuladas.',               9.90, 50,  60.20, 'Argentina'),
(3,  'Pepita de cobre nativo',     'Cobre puro extraido de mina.',                     45.00,  7, 120.00, 'Michigan, EE.UU.'),
(4,  'Pirita cubica',              'Cubos perfectos de pirita natural.',                8.50, 60,  95.00, 'Navajun, Espana'),
(5,  'Geoda de cuarzo blanco',     'Geoda partida con interior cristalino.',           35.00, 12, 480.00, 'Mexico'),
(6,  'Turmalina negra chorlo',     'Cristal prismatico de turmalina negra.',           14.20, 25,  70.00, 'Madagascar'),
(7,  'Cubo de fluorita verde',     'Cubo natural translucido.',                        11.00, 40,  85.00, 'China'),
(8,  'Obsidiana copo de nieve',    'Obsidiana con inclusiones blancas.',                6.75, 80,  50.00, 'Mexico'),
(10, 'Meteorito Campo del Cielo',  'Fragmento metalico de meteorito.',                 75.00,  5,  30.00, 'Argentina');

-- pedidos ------------------------------------------------------------
-- Los totales aquí coinciden con la suma de cantidad * precio_unitario en detalle_pedido
INSERT INTO pedidos (id_cliente, id_metodo_pago, fecha_pedido, estado, total) VALUES
(1,  1, '2025-03-02 10:14:00', 'entregado', 41.25),
(2,  4, '2025-03-05 16:30:00', 'entregado', 28.75),
(3,  3, '2025-03-10 09:05:00', 'enviado',   39.30),
(4,  2, '2025-03-15 12:45:00', 'pagado',    75.00),
(5,  5, '2025-03-22 18:20:00', 'entregado', 20.95),
(6,  1, '2025-04-01 11:00:00', 'cancelado', 35.00),
(7,  8, '2025-04-08 14:32:00', 'entregado', 23.75),
(8,  4, '2025-04-15 17:10:00', 'enviado',   45.00),
(9,  3, '2025-04-22 09:55:00', 'pendiente', 53.95),
(10, 1, '2025-05-01 13:25:00', 'pagado',    21.00);

-- detalle_pedido (18 renglones distribuidos en los 10 pedidos) --------
INSERT INTO detalle_pedido (id_pedido, id_producto, cantidad, precio_unitario) VALUES
(1,  1, 1, 12.50),
(1,  2, 1, 28.75),
(2,  2, 1, 28.75),
(3,  3, 2,  9.90),
(3,  5, 1,  8.50),
(3,  8, 1, 11.00),
(4, 10, 1, 75.00),
(5,  7, 1, 14.20),
(5,  9, 1,  6.75),
(6,  6, 1, 35.00),
(7,  5, 2,  8.50),
(7,  9, 1,  6.75),
(8,  4, 1, 45.00),
(9,  2, 1, 28.75),
(9,  7, 1, 14.20),
(9,  8, 1, 11.00),
(10, 1, 1, 12.50),
(10, 5, 1,  8.50);

-- =====================================================================
-- CONSULTAS DE VERIFICACIÓN (opcionales)
-- =====================================================================
-- SELECT c.nombre AS categoria, COUNT(p.id_producto) AS productos
-- FROM categorias c LEFT JOIN productos p USING (id_categoria)
-- GROUP BY c.nombre ORDER BY productos DESC;

-- SELECT cl.nombre || ' ' || cl.apellido AS cliente,
--        COUNT(pe.id_pedido) AS pedidos, SUM(pe.total) AS gastado
-- FROM clientes cl LEFT JOIN pedidos pe USING (id_cliente)
-- GROUP BY cl.id_cliente ORDER BY gastado DESC NULLS LAST;
