USE [restaurante_desterrados]
GO

-- 🔹 VISTA PARA FACTURA COMPLETA
CREATE OR ALTER VIEW vista_factura_completa AS
SELECT 
    o.id AS id_orden,
    o.fecha,
    o.hora,
    c.nit AS nit_cliente,
    c.nombre + ' ' + c.apellido AS nombre_cliente,
    c.telefono AS telefono_cliente,
    e.nit AS nit_empleado,
    e.nombre + ' ' + e.apellido AS nombre_empleado,
    m.numero_mesa AS mesa,
    p.nombre AS plato,
    p.descripcion,
    cat.nombre AS categoria,
    d.cantidad,
    d.precio_unitario,
    d.subtotal,
    f.total AS total_factura,
    f.metodo_pago,
    f.fecha_emision
FROM ordenes o
INNER JOIN clientes c ON o.nit_cliente = c.nit
INNER JOIN empleados e ON o.nit_empleado = e.nit
INNER JOIN mesas m ON o.id_mesa = m.id
INNER JOIN detalle_orden d ON o.id = d.id_orden
INNER JOIN platos p ON d.id_plato = p.id
INNER JOIN categorias_platos cat ON p.categoria_id = cat.id
LEFT JOIN facturas f ON o.id = f.id_orden
GO

-- 🔹 VISTA PARA INVENTARIO CON ALERTAS
CREATE OR ALTER VIEW vista_inventario_alerta AS
SELECT 
    i.id,
    ing.nombre AS ingrediente,
    i.cantidad_actual,
    i.stock_minimo,
    i.stock_maximo,
    ing.unidad_medida,
    CASE 
        WHEN i.cantidad_actual <= i.stock_minimo THEN 'CRÍTICO'
        WHEN i.cantidad_actual <= (i.stock_minimo * 1.5) THEN 'BAJO'
        ELSE 'NORMAL'
    END AS estado_stock,
    i.ubicacion_almacen,
    i.fecha_ultima_actualizacion
FROM inventario i
INNER JOIN ingredientes ing ON i.ingrediente_id = ing.id
GO

-- 🔹 PROCEDIMIENTO PARA GENERAR FACTURA
CREATE OR ALTER PROCEDURE sp_generar_factura
    @id_orden INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Encabezado de la factura
    SELECT 
        o.id AS 'Número Factura',
        o.fecha AS 'Fecha',
        o.hora AS 'Hora',
        c.nombre + ' ' + c.apellido AS 'Cliente',
        c.nit AS 'NIT',
        c.telefono AS 'Teléfono',
        e.nombre + ' ' + e.apellido AS 'Mesero',
        m.numero_mesa AS 'Mesa',
        o.observaciones AS 'Observaciones'
    FROM ordenes o
    INNER JOIN clientes c ON o.nit_cliente = c.nit
    INNER JOIN empleados e ON o.nit_empleado = e.nit
    INNER JOIN mesas m ON o.id_mesa = m.id
    WHERE o.id = @id_orden;

    -- Detalle de la factura
    SELECT 
        p.nombre AS 'Plato',
        p.descripcion AS 'Descripción',
        cp.nombre AS 'Categoría',
        d.cantidad AS 'Cantidad',
        FORMAT(d.precio_unitario, 'C', 'es-CO') AS 'Precio Unitario',
        FORMAT(d.subtotal, 'C', 'es-CO') AS 'Subtotal'
    FROM detalle_orden d
    INNER JOIN platos p ON d.id_plato = p.id
    INNER JOIN categorias_platos cp ON p.categoria_id = cp.id
    WHERE d.id_orden = @id_orden;

    -- Total de la factura
    SELECT 
        FORMAT(SUM(d.subtotal), 'C', 'es-CO') AS 'Subtotal',
        FORMAT(SUM(d.subtotal) * 0.19, 'C', 'es-CO') AS 'IVA (19%)',
        FORMAT(SUM(d.subtotal) * 1.19, 'C', 'es-CO') AS 'Total'
    FROM detalle_orden d
    WHERE d.id_orden = @id_orden;
END
GO

-- 🔹 PROCEDIMIENTO PARA REGISTRAR NUEVA ORDEN
CREATE OR ALTER PROCEDURE sp_registrar_orden
    @nit_empleado VARCHAR(15),
    @nit_cliente VARCHAR(15),
    @id_mesa INT,
    @observaciones TEXT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @nueva_orden_id INT;
    
    -- Verificar si la mesa está disponible
    IF NOT EXISTS (SELECT 1 FROM mesas WHERE id = @id_mesa AND estado = 'Disponible')
    BEGIN
        RAISERROR('La mesa seleccionada no está disponible', 16, 1);
        RETURN;
    END
    
    -- Insertar nueva orden
    INSERT INTO ordenes (nit_empleado, nit_cliente, id_mesa, observaciones)
    VALUES (@nit_empleado, @nit_cliente, @id_mesa, @observaciones);
    
    SET @nueva_orden_id = SCOPE_IDENTITY();
    
    -- Actualizar estado de la mesa
    UPDATE mesas SET estado = 'Ocupada' WHERE id = @id_mesa;
    
    SELECT @nueva_orden_id AS nueva_orden_id;
END
GO

-- 🔹 PROCEDIMIENTO PARA AGREGAR PLATO A ORDEN
CREATE OR ALTER PROCEDURE sp_agregar_plato_orden
    @id_orden INT,
    @id_plato INT,
    @cantidad INT = 1,
    @observaciones VARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @precio FLOAT;
    
    -- Obtener precio del plato
    SELECT @precio = precio FROM platos WHERE id = @id_plato;
    
    IF @precio IS NULL
    BEGIN
        RAISERROR('El plato especificado no existe', 16, 1);
        RETURN;
    END
    
    -- Insertar detalle
    INSERT INTO detalle_orden (id_orden, id_plato, cantidad, precio_unitario, subtotal, observaciones)
    VALUES (@id_orden, @id_plato, @cantidad, @precio, @precio * @cantidad, @observaciones);
    
    PRINT 'Plato agregado a la orden exitosamente';
END
GO

-- 🔹 PROCEDIMIENTO PARA CONTROL DE INVENTARIO
CREATE OR ALTER PROCEDURE sp_actualizar_inventario
    @ingrediente_id INT,
    @cantidad FLOAT,
    @tipo_movimiento VARCHAR(20), -- 'Compra' o 'Consumo'
    @responsable VARCHAR(15),
    @observaciones VARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @nueva_cantidad FLOAT;
    
    -- Calcular nueva cantidad
    IF @tipo_movimiento = 'Compra'
        SET @nueva_cantidad = @cantidad;
    ELSE IF @tipo_movimiento = 'Consumo'
        SET @nueva_cantidad = -@cantidad;
    ELSE
    BEGIN
        RAISERROR('Tipo de movimiento no válido. Use "Compra" o "Consumo"', 16, 1);
        RETURN;
    END
    
    -- Actualizar inventario
    UPDATE inventario 
    SET cantidad_actual = cantidad_actual + @nueva_cantidad,
        fecha_ultima_actualizacion = GETDATE()
    WHERE ingrediente_id = @ingrediente_id;
    
    -- Registrar movimiento
    INSERT INTO movimientos_inventario (ingrediente_id, tipo_movimiento, cantidad, responsable, observaciones)
    VALUES (@ingrediente_id, @tipo_movimiento, @cantidad, @responsable, @observaciones);
    
    PRINT 'Inventario actualizado exitosamente';
END
GO

-- 🔹 PROCEDIMIENTO PARA CONSULTAR TURNOS DE EMPLEADOS
CREATE OR ALTER PROCEDURE sp_consultar_turnos
    @fecha DATE = NULL,
    @nit_empleado VARCHAR(15) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @fecha IS NULL SET @fecha = CAST(GETDATE() AS DATE);
    
    SELECT 
        t.id,
        e.nit,
        e.nombre + ' ' + e.apellido AS empleado,
        e.cargo,
        t.fecha,
        t.hora_inicio,
        t.hora_fin,
        t.tipo_turno
    FROM turnos t
    INNER JOIN empleados e ON t.nit_empleado = e.nit
    WHERE (@fecha IS NULL OR t.fecha = @fecha)
      AND (@nit_empleado IS NULL OR t.nit_empleado = @nit_empleado)
    ORDER BY t.hora_inicio;
END
GO

-- 🔹 PROCEDIMIENTO PARA REPORTE DE VENTAS
CREATE OR ALTER PROCEDURE sp_reporte_ventas
    @fecha_inicio DATE = NULL,
    @fecha_fin DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @fecha_inicio IS NULL SET @fecha_inicio = DATEADD(DAY, -30, GETDATE());
    IF @fecha_fin IS NULL SET @fecha_fin = GETDATE();
    
    -- Resumen de ventas
    SELECT 
        COUNT(DISTINCT o.id) AS total_ordenes,
        COUNT(d.id_detalle) AS total_platos_vendidos,
        SUM(d.subtotal) AS ventas_brutas,
        SUM(d.subtotal) * 0.19 AS iva_recaudado,
        SUM(d.subtotal) * 1.19 AS ventas_netas,
        AVG(f.total) AS ticket_promedio
    FROM ordenes o
    INNER JOIN detalle_orden d ON o.id = d.id_orden
    INNER JOIN facturas f ON o.id = f.id_orden
    WHERE o.fecha BETWEEN @fecha_inicio AND @fecha_fin;
    
    -- Ventas por categoría
    SELECT 
        cp.nombre AS categoria,
        COUNT(d.id_detalle) AS cantidad_vendida,
        SUM(d.subtotal) AS total_ventas
    FROM detalle_orden d
    INNER JOIN platos p ON d.id_plato = p.id
    INNER JOIN categorias_platos cp ON p.categoria_id = cp.id
    INNER JOIN ordenes o ON d.id_orden = o.id
    WHERE o.fecha BETWEEN @fecha_inicio AND @fecha_fin
    GROUP BY cp.nombre
    ORDER BY total_ventas DESC;
    
    -- Top 5 platos más vendidos
    SELECT TOP 5
        p.nombre AS plato,
        cp.nombre AS categoria,
        SUM(d.cantidad) AS total_vendido,
        SUM(d.subtotal) AS total_ventas
    FROM detalle_orden d
    INNER JOIN platos p ON d.id_plato = p.id
    INNER JOIN categorias_platos cp ON p.categoria_id = cp.id
    INNER JOIN ordenes o ON d.id_orden = o.id
    WHERE o.fecha BETWEEN @fecha_inicio AND @fecha_fin
    GROUP BY p.nombre, cp.nombre
    ORDER BY total_vendido DESC;
END
GO

-- 🔹 CONSULTAS DE EJEMPLO

PRINT '=== CONSULTAS DE EJEMPLO ==='

-- 1. Consultar factura completa
PRINT '1. Factura completa para orden 1:'
SELECT * FROM vista_factura_completa WHERE id_orden = 1;

-- 2. Ver inventario con alertas
PRINT '2. Inventario con alertas:'
SELECT * FROM vista_inventario_alerta WHERE estado_stock != 'NORMAL';

-- 3. Platos por categoría
PRINT '3. Platos por categoría:'
SELECT 
    cp.nombre AS categoria,
    COUNT(p.id) AS cantidad_platos,
    FORMAT(AVG(p.precio), 'C', 'es-CO') AS precio_promedio
FROM platos p
INNER JOIN categorias_platos cp ON p.categoria_id = cp.id
WHERE p.activo = 1
GROUP BY cp.nombre;

-- 4. Órdenes pendientes (CORREGIDO)
PRINT '4. Órdenes pendientes:'
SELECT 
    o.id,
    o.fecha,
    o.hora,
    c.nombre + ' ' + c.apellido AS cliente,
    m.numero_mesa AS mesa,
    COUNT(d.id_detalle) AS cantidad_platos
FROM ordenes o
INNER JOIN clientes c ON o.nit_cliente = c.nit
INNER JOIN mesas m ON o.id_mesa = m.id
INNER JOIN detalle_orden d ON o.id = d.id_orden
WHERE o.estado = 'Pendiente'
GROUP BY o.id, o.fecha, o.hora, c.nombre, c.apellido, m.numero_mesa;

-- 5. Empleados activos con sus turnos actuales (CORREGIDO)
PRINT '5. Empleados activos con turnos:'
SELECT 
    e.nit,
    e.nombre + ' ' + e.apellido AS empleado,
    e.cargo,
    FORMAT(e.salario, 'C', 'es-CO') AS salario,
    t.tipo_turno,
    t.hora_inicio,
    t.hora_fin
FROM empleados e
LEFT JOIN turnos t ON e.nit = t.nit_empleado AND t.fecha = CAST(GETDATE() AS DATE)
WHERE e.activo = 1;

-- 6. Mesas y su estado actual
PRINT '6. Estado de mesas:'
SELECT 
    numero_mesa AS mesa,
    capacidad,
    estado,
    ubicacion
FROM mesas
ORDER BY numero_mesa;

-- 7. Clientes frecuentes
PRINT '7. Clientes frecuentes:'
SELECT 
    c.nit,
    c.nombre + ' ' + c.apellido AS cliente,
    COUNT(o.id) AS total_ordenes,
    FORMAT(SUM(f.total), 'C', 'es-CO') AS total_gastado
FROM clientes c
LEFT JOIN ordenes o ON c.nit = o.nit_cliente
LEFT JOIN facturas f ON o.id = f.id_orden
GROUP BY c.nit, c.nombre, c.apellido
ORDER BY total_ordenes DESC;

-- 8. Plato más vendido
PRINT '8. Platos más vendidos:'
SELECT TOP 5
    p.nombre AS plato,
    cp.nombre AS categoria,
    SUM(d.cantidad) AS total_vendido,
    FORMAT(SUM(d.subtotal), 'C', 'es-CO') AS total_ventas
FROM detalle_orden d
INNER JOIN platos p ON d.id_plato = p.id
INNER JOIN categorias_platos cp ON p.categoria_id = cp.id
GROUP BY p.nombre, cp.nombre
ORDER BY total_vendido DESC;


--Consultas individuales 

SELECT COUNT(*) AS total_clientes FROM clientes;
SELECT COUNT(*) AS total_ordenes FROM ordenes;
SELECT COUNT(*) AS total_platos FROM platos;

SELECT * FROM clientes;
EXEC sp_generar_factura 1;

