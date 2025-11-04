USE [restaurante_desterrados]
GO

-- 🔹 INSERTAR CATEGORÍAS DE PLATOS
INSERT INTO [dbo].[categorias_platos] ([nombre], [descripcion]) VALUES
(N'Entradas', N'Platos para comenzar la comida'),
(N'Platos Fuertes', N'Platos principales del menú'),
(N'Ensaladas', N'Ensaladas frescas y saludables'),
(N'Postres', N'Dulces y postres deliciosos'),
(N'Bebidas', N'Bebidas y jugos naturales'),
(N'Sopas', N'Sopas y cremas calientes')
GO

-- 🔹 INSERTAR INGREDIENTES
INSERT INTO [dbo].[ingredientes] ([nombre], [unidad_medida], [costo_unitario], [proveedor]) VALUES
(N'Arroz', N'kg', 2500, N'Distribuidora Alimentos SAS'),
(N'Lentejas', N'kg', 3200, N'Distribuidora Alimentos SAS'),
(N'Papa', N'kg', 1800, N'Campo Fresco Ltda'),
(N'Zanahoria', N'kg', 2200, N'Campo Fresco Ltda'),
(N'Pasta Spaghetti', N'kg', 4500, N'Importaciones Italianas'),
(N'Carne Molida', N'kg', 15000, N'Carnes Premium'),
(N'Tomate', N'kg', 2800, N'Campo Fresco Ltda'),
(N'Cebolla', N'kg', 2000, N'Campo Fresco Ltda'),
(N'Ajo', N'kg', 12000, N'Especias del Valle'),
(N'Yuca', N'kg', 1600, N'Campo Fresco Ltda'),
(N'Fruta Mixta', N'kg', 4800, N'Frutas Tropicales'),
(N'Pan para Torta', N'unidad', 8000, N'Panadería Dulce'),
(N'Jugo Hit Mango', N'litro', 2800, N'Bebidas y Más'),
(N'Lechuga', N'kg', 3200, N'Verduras Frescas'),
(N'Queso', N'kg', 18000, N'Lácteos San Carlos')
GO

-- 🔹 INSERTAR PLATOS
INSERT INTO [dbo].[platos] ([nombre], [descripcion], [precio], [categoria_id], [tiempo_preparacion]) VALUES
(N'Arroz Blanco', N'Arroz blanco cocido al vapor, perfecto acompañamiento', 8000, 1, 20),
(N'Lentejas Tradicionales', N'Lentejas cocidas con verduras y especias', 6000, 6, 40),
(N'Torta de Zanahoria', N'Deliciosa torta de zanahoria con crema de queso', 5000, 4, 60),
(N'Papas Fritas', N'Papas fritas crujientes con sal', 3000, 1, 15),
(N'Fruta Picada', N'Selección de frutas frescas de la temporada', 3000, 4, 10),
(N'Pasta Spaghetti', N'Pasta spaghetti al dente con salsa opcional', 8000, 2, 25),
(N'Albóndigas en Salsa', N'Albóndigas de carne en salsa de tomate', 4000, 2, 35),
(N'Ajiaco Santafereño', N'Traditional ajiaco con pollo, papas y guascas', 5000, 6, 50),
(N'Yuca Frita', N'Yuca frita crujiente con suero costeño', 5000, 1, 20),
(N'Jugo Hit de Mango', N'Refrescante jugo hit sabor mango', 3500, 5, 5),
(N'Ensalada César', N'Ensalada con lechuga, crutones y aderezo césar', 7000, 3, 15),
(N'Pechuga a la Plancha', N'Pechuga de pollo a la plancha con vegetales', 12000, 2, 30)
GO

-- 🔹 INSERTAR RECETAS
INSERT INTO [dbo].[recetas] ([plato_id], [ingrediente_id], [cantidad_requerida], [unidad_medida]) VALUES
(1, 1, 0.2, N'kg'),   -- Arroz Blanco necesita 200g de arroz
(2, 2, 0.3, N'kg'),   -- Lentejas necesita 300g de lentejas
(2, 7, 0.1, N'kg'),   -- Lentejas necesita 100g de tomate
(2, 8, 0.05, N'kg'),  -- Lentejas necesita 50g de cebolla
(3, 4, 0.4, N'kg'),   -- Torta necesita 400g de zanahoria
(3, 12, 1, N'unidad'),-- Torta necesita 1 unidad de pan
(4, 3, 0.3, N'kg'),   -- Papas fritas necesita 300g de papa
(6, 5, 0.25, N'kg'),  -- Pasta necesita 250g de spaghetti
(7, 6, 0.2, N'kg'),   -- Albóndigas necesita 200g de carne
(7, 7, 0.15, N'kg'),  -- Albóndigas necesita 150g de tomate
(8, 3, 0.4, N'kg'),   -- Ajiaco necesita 400g de papa
(9, 10, 0.35, N'kg'), -- Yuca frita necesita 350g de yuca
(10, 13, 0.3, N'litro'), -- Jugo necesita 300ml de jugo hit
(11, 14, 0.2, N'kg'), -- Ensalada necesita 200g de lechuga
(12, 6, 0.3, N'kg')   -- Pechuga necesita 300g de pollo
GO

-- 🔹 INSERTAR INVENTARIO
INSERT INTO [dbo].[inventario] ([ingrediente_id], [cantidad_actual], [stock_minimo], [stock_maximo], [ubicacion_almacen]) VALUES
(1, 50.0, 10.0, 100.0, N'Almacén A'),
(2, 25.0, 5.0, 50.0, N'Almacén A'),
(3, 40.0, 8.0, 80.0, N'Almacén B'),
(4, 15.0, 3.0, 30.0, N'Almacén B'),
(5, 30.0, 6.0, 60.0, N'Almacén A'),
(6, 20.0, 4.0, 40.0, N'Refrigerador 1'),
(7, 18.0, 4.0, 35.0, N'Almacén B'),
(8, 22.0, 5.0, 45.0, N'Almacén B'),
(9, 5.0, 1.0, 10.0, N'Almacén A'),
(10, 35.0, 7.0, 70.0, N'Almacén B'),
(11, 12.0, 3.0, 25.0, N'Refrigerador 2'),
(12, 8.0, 2.0, 15.0, N'Almacén A'),
(13, 20.0, 5.0, 40.0, N'Refrigerador 3'),
(14, 10.0, 2.0, 20.0, N'Refrigerador 2'),
(15, 8.0, 2.0, 15.0, N'Refrigerador 1')
GO

-- 🔹 INSERTAR CLIENTES
INSERT INTO [dbo].[clientes] ([nit], [nombre], [apellido], [telefono], [email]) VALUES
(N'1026250556', N'Brayan Stiven', N'Quiroga', N'310341911', N'bsqp@gmail.com'),
(N'1068952082', N'Diomedes de Jesus', N'Diaz', N'3117892346', N'sinmedirdistancias@gmail.com'),
(N'1074667890', N'Johan', N'Briceño', N'3228856002', N'jbriceno@gmail.com'),
(N'1077112696', N'Daniel', N'Contreras', N'3208531604', N'dan6@gmail.com'),
(N'12938213', N'Cristian Javier', N'Rincon', N'3112384214', N'cjavierincon@gmail.com'),
(N'12938223', N'Jefred', N'Alarcon', N'3112388798', N'jeffedi@gmail.com'),
(N'987654321', N'Maria Fernanda', N'Gomez', N'3156789012', N'mfgomez@hotmail.com'),
(N'123456789', N'Carlos Andres', N'Rodriguez', N'3176543210', N'carodriguez@gmail.com')
GO

-- 🔹 INSERTAR EMPLEADOS
INSERT INTO [dbo].[empleados] ([nit], [nombre], [apellido], [telefono], [email], [salario], [cargo]) VALUES
(N'1115672345', N'Juan', N'Garcia', N'3127893452', N'jgarcia@gmail.com', 1500000, N'Mesero'),
(N'111624043', N'Juan', N'Castrillon', N'3125108927', N'jCastrillon@gmail.com', 2000000, N'Mesero'),
(N'1117825612', N'Pepito', N'Perez', N'3117892345', N'pperez@gmail.com', 1600000, N'Mesero'),
(N'222333444', N'Ana Maria', N'Lopez', N'3187654321', N'amlopez@gmail.com', 1800000, N'Cajero'),
(N'333444555', N'Pedro Antonio', N'Martinez', N'3198765432', N'pmartinez@gmail.com', 2200000, N'Chef'),
(N'444555666', N'Laura Sofia', N'Ramirez', N'3201234567', N'lramirez@gmail.com', 1900000, N'Administrador')
GO

-- 🔹 INSERTAR TURNOS
INSERT INTO [dbo].[turnos] ([nit_empleado], [fecha], [hora_inicio], [hora_fin], [tipo_turno]) VALUES
(N'1115672345', '2025-09-25', '07:00', '15:00', N'Matutino'),
(N'1117825612', '2025-09-25', '12:00', '20:00', N'Vespertino'),
(N'111624043', '2025-09-25', '15:00', '23:00', N'Nocturno'),
(N'222333444', '2025-09-25', '08:00', '16:00', N'Matutino'),
(N'333444555', '2025-09-25', '10:00', '18:00', N'Diurno'),
(N'444555666', '2025-09-25', '09:00', '17:00', N'Administrativo')
GO

-- 🔹 INSERTAR MESAS
INSERT INTO [dbo].[mesas] ([numero_mesa], [capacidad], [estado], [ubicacion]) VALUES
(1, 4, N'Disponible', N'Zona Interior'),
(2, 3, N'Disponible', N'Zona Interior'),
(3, 5, N'Disponible', N'Zona Exterior'),
(4, 10, N'Disponible', N'Zona Privada'),
(5, 6, N'Disponible', N'Zona Exterior'),
(6, 4, N'Disponible', N'Zona Interior'),
(7, 2, N'Disponible', N'Zona Romántica'),
(8, 8, N'Disponible', N'Zona Familiar')
GO

-- 🔹 INSERTAR ÓRDENES
INSERT INTO [dbo].[ordenes] ([fecha], [hora], [nit_empleado], [nit_cliente], [id_mesa], [estado], [observaciones]) VALUES
('2025-09-25', '10:26:15', N'1115672345', N'12938213', 1, N'Completada', N'Cliente frecuente'),
('2025-09-25', '10:45:15', N'1117825612', N'1026250556', 3, N'Completada', N'Sin observaciones'),
('2025-09-25', '10:58:52', N'1117825612', N'1074667890', 3, N'Completada', N'Para llevar'),
('2025-09-25', '11:10:27', N'1117825612', N'12938223', 4, N'Completada', N'Celebración cumpleaños'),
('2025-09-25', '11:21:48', N'111624043', N'1077112696', 4, N'Completada', N'Cliente nuevo')
GO

-- 🔹 INSERTAR DETALLE_ORDEN
INSERT INTO [dbo].[detalle_orden] ([id_orden], [id_plato], [cantidad], [precio_unitario], [subtotal], [estado_plato]) VALUES
(1, 1, 1, 8000, 8000, N'Entregado'),
(1, 2, 1, 6000, 6000, N'Entregado'),
(1, 3, 1, 5000, 5000, N'Entregado'),
(1, 4, 1, 3000, 3000, N'Entregado'),
(1, 5, 1, 3000, 3000, N'Entregado'),
(2, 1, 1, 8000, 8000, N'Entregado'),
(2, 6, 1, 8000, 8000, N'Entregado'),
(2, 7, 1, 4000, 4000, N'Entregado'),
(2, 8, 1, 5000, 5000, N'Entregado'),
(3, 1, 1, 8000, 8000, N'Entregado'),
(3, 6, 1, 8000, 8000, N'Entregado'),
(3, 7, 1, 4000, 4000, N'Entregado'),
(3, 5, 1, 3000, 3000, N'Entregado'),
(4, 2, 1, 6000, 6000, N'Entregado'),
(4, 4, 1, 3000, 3000, N'Entregado'),
(4, 5, 1, 3000, 3000, N'Entregado'),
(4, 3, 1, 5000, 5000, N'Entregado'),
(5, 1, 1, 8000, 8000, N'Entregado'),
(5, 6, 1, 8000, 8000, N'Entregado'),
(5, 7, 1, 4000, 4000, N'Entregado'),
(5, 8, 1, 5000, 5000, N'Entregado'),
(5, 9, 1, 5000, 5000, N'Entregado'),
(5, 10, 1, 3500, 3500, N'Entregado')
GO

-- 🔹 INSERTAR FACTURAS
INSERT INTO [dbo].[facturas] ([id_orden], [subtotal], [impuestos], [total], [metodo_pago]) VALUES
(1, 25000, 4750, 29750, N'Efectivo'),
(2, 25000, 4750, 29750, N'Tarjeta'),
(3, 23000, 4370, 27370, N'Efectivo'),
(4, 17000, 3230, 20230, N'Tarjeta'),
(5, 33500, 6365, 39865, N'Tarjeta')
GO

-- 🔹 INSERTAR MOVIMIENTOS DE INVENTARIO
INSERT INTO [dbo].[movimientos_inventario] ([ingrediente_id], [tipo_movimiento], [cantidad], [responsable], [observaciones]) VALUES
(1, N'Consumo', 2.5, N'333444555', N'Consumo del día'),
(2, N'Consumo', 1.8, N'333444555', N'Consumo del día'),
(3, N'Consumo', 3.2, N'333444555', N'Consumo del día'),
(4, N'Consumo', 1.5, N'333444555', N'Consumo del día'),
(5, N'Consumo', 2.0, N'333444555', N'Consumo del día'),
(1, N'Compra', 50.0, N'444555666', N'Reposición de inventario'),
(2, N'Compra', 25.0, N'444555666', N'Reposición de inventario')
GO

-- 🔹 ACTUALIZAR TOTALES EN ÓRDENES
UPDATE o SET o.total = f.total
FROM ordenes o
INNER JOIN facturas f ON o.id = f.id_orden
GO

