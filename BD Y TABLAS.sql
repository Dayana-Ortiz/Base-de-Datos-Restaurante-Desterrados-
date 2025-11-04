-- 🔹 CREACIÓN DE LA BASE DE DATOS
USE [master]
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'restaurante_desterrados')
BEGIN
    ALTER DATABASE [restaurante_desterrados] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [restaurante_desterrados];
END
GO

CREATE DATABASE [restaurante_desterrados]
ON PRIMARY 
( NAME = N'restaurante_desterrados', 
  FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA\restaurante_desterrados.mdf', 
  SIZE = 8192KB, MAXSIZE = UNLIMITED, FILEGROWTH = 65536KB )
LOG ON 
( NAME = N'restaurante_desterrados_log', 
  FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA\restaurante_desterrados_log.ldf', 
  SIZE = 8192KB, MAXSIZE = 2048GB, FILEGROWTH = 65536KB )
GO

USE [restaurante_desterrados]
GO

-- 🔹 TABLA DE CLIENTES
CREATE TABLE [dbo].[clientes](
    [nit] [varchar](15) NOT NULL,
    [nombre] [varchar](30) NOT NULL,
    [apellido] [varchar](30) NOT NULL,
    [telefono] [varchar](15) NOT NULL,
    [email] [varchar](60) NULL,
    [fecha_registro] [date] NOT NULL DEFAULT GETDATE(),
    PRIMARY KEY CLUSTERED ([nit] ASC)
)
GO

-- 🔹 TABLA DE EMPLEADOS
CREATE TABLE [dbo].[empleados](
    [nit] [varchar](15) NOT NULL,
    [nombre] [varchar](30) NOT NULL,
    [apellido] [varchar](30) NOT NULL,
    [telefono] [varchar](15) NOT NULL,
    [email] [varchar](60) NULL,
    [salario] [float] NOT NULL,
    [cargo] [varchar](20) NOT NULL,
    [activo] [bit] NOT NULL DEFAULT 1,
    [fecha_contratacion] [date] NOT NULL DEFAULT GETDATE(),
    PRIMARY KEY CLUSTERED ([nit] ASC)
)
GO

-- 🔹 TABLA DE TURNOS
CREATE TABLE [dbo].[turnos](
    [id] [int] IDENTITY(1,1) NOT NULL,
    [nit_empleado] [varchar](15) NOT NULL,
    [fecha] [date] NOT NULL,
    [hora_inicio] [time](7) NOT NULL,
    [hora_fin] [time](7) NOT NULL,
    [tipo_turno] [varchar](20) NOT NULL,
    PRIMARY KEY CLUSTERED ([id] ASC)
)
GO

-- 🔹 TABLA DE MESAS
CREATE TABLE [dbo].[mesas](
    [id] [int] IDENTITY(1,1) NOT NULL,
    [numero_mesa] [int] NOT NULL,
    [capacidad] [int] NOT NULL,
    [estado] [varchar](20) NOT NULL DEFAULT 'Disponible',
    [ubicacion] [varchar](30) NULL,
    PRIMARY KEY CLUSTERED ([id] ASC)
)
GO

-- 🔹 TABLA DE CATEGORÍAS DE PLATOS
CREATE TABLE [dbo].[categorias_platos](
    [id] [int] IDENTITY(1,1) NOT NULL,
    [nombre] [varchar](30) NOT NULL,
    [descripcion] [varchar](100) NULL,
    [activa] [bit] NOT NULL DEFAULT 1,
    PRIMARY KEY CLUSTERED ([id] ASC)
)
GO

-- 🔹 TABLA DE PLATOS
CREATE TABLE [dbo].[platos](
    [id] [int] IDENTITY(1,1) NOT NULL,
    [nombre] [varchar](50) NOT NULL,
    [descripcion] [text] NOT NULL,
    [precio] [float] NOT NULL,
    [categoria_id] [int] NOT NULL,
    [activo] [bit] NOT NULL DEFAULT 1,
    [tiempo_preparacion] [int] NULL,
    [imagen_url] [varchar](200) NULL,
    PRIMARY KEY CLUSTERED ([id] ASC)
)
GO

-- 🔹 TABLA DE INGREDIENTES
CREATE TABLE [dbo].[ingredientes](
    [id] [int] IDENTITY(1,1) NOT NULL,
    [nombre] [varchar](50) NOT NULL,
    [unidad_medida] [varchar](20) NOT NULL,
    [costo_unitario] [float] NOT NULL,
    [proveedor] [varchar](50) NULL,
    PRIMARY KEY CLUSTERED ([id] ASC)
)
GO

-- 🔹 TABLA DE INVENTARIO
CREATE TABLE [dbo].[inventario](
    [id] [int] IDENTITY(1,1) NOT NULL,
    [ingrediente_id] [int] NOT NULL,
    [cantidad_actual] [float] NOT NULL,
    [stock_minimo] [float] NOT NULL,
    [stock_maximo] [float] NOT NULL,
    [fecha_ultima_actualizacion] [datetime] NOT NULL DEFAULT GETDATE(),
    [ubicacion_almacen] [varchar](30) NULL,
    PRIMARY KEY CLUSTERED ([id] ASC)
)
GO

-- 🔹 TABLA DE RECETAS (RELACIÓN PLATOS-INGREDIENTES)
CREATE TABLE [dbo].[recetas](
    [id] [int] IDENTITY(1,1) NOT NULL,
    [plato_id] [int] NOT NULL,
    [ingrediente_id] [int] NOT NULL,
    [cantidad_requerida] [float] NOT NULL,
    [unidad_medida] [varchar](20) NOT NULL,
    PRIMARY KEY CLUSTERED ([id] ASC)
)
GO

-- 🔹 TABLA DE ÓRDENES
CREATE TABLE [dbo].[ordenes](
    [id] [int] IDENTITY(1,1) NOT NULL,
    [fecha] [date] NOT NULL DEFAULT GETDATE(),
    [hora] [time](7) NOT NULL DEFAULT GETDATE(),
    [nit_empleado] [varchar](15) NOT NULL,
    [nit_cliente] [varchar](15) NOT NULL,
    [id_mesa] [int] NOT NULL,
    [estado] [varchar](20) NOT NULL DEFAULT 'Pendiente',
    [total] [float] NULL,
    [observaciones] [text] NULL,
    PRIMARY KEY CLUSTERED ([id] ASC)
)
GO

-- 🔹 TABLA DE DETALLE_ORDEN
CREATE TABLE [dbo].[detalle_orden](
    [id_detalle] [int] IDENTITY(1,1) NOT NULL,
    [id_orden] [int] NOT NULL,
    [id_plato] [int] NOT NULL,
    [cantidad] [int] NOT NULL DEFAULT 1,
    [precio_unitario] [float] NOT NULL,
    [subtotal] [float] NOT NULL,
    [estado_plato] [varchar](20) NOT NULL DEFAULT 'Pendiente',
    [observaciones] [varchar](200) NULL,
    PRIMARY KEY CLUSTERED ([id_detalle] ASC)
)
GO

-- 🔹 TABLA DE FACTURAS
CREATE TABLE [dbo].[facturas](
    [id] [int] IDENTITY(1,1) NOT NULL,
    [id_orden] [int] NOT NULL,
    [fecha_emision] [datetime] NOT NULL DEFAULT GETDATE(),
    [subtotal] [float] NOT NULL,
    [impuestos] [float] NOT NULL,
    [total] [float] NOT NULL,
    [metodo_pago] [varchar](20) NOT NULL,
    [estado_pago] [varchar](20) NOT NULL DEFAULT 'Pagado',
    PRIMARY KEY CLUSTERED ([id] ASC)
)
GO

-- 🔹 TABLA DE MOVIMIENTOS_INVENTARIO
CREATE TABLE [dbo].[movimientos_inventario](
    [id] [int] IDENTITY(1,1) NOT NULL,
    [ingrediente_id] [int] NOT NULL,
    [tipo_movimiento] [varchar](20) NOT NULL,
    [cantidad] [float] NOT NULL,
    [fecha_movimiento] [datetime] NOT NULL DEFAULT GETDATE(),
    [responsable] [varchar](15) NOT NULL,
    [observaciones] [varchar](200) NULL,
    PRIMARY KEY CLUSTERED ([id] ASC)
)
GO

-- 🔹 LLAVES FORÁNEAS

-- Turnos -> Empleados
ALTER TABLE [dbo].[turnos] WITH CHECK ADD CONSTRAINT [fk_turnos_empleados] 
FOREIGN KEY([nit_empleado]) REFERENCES [dbo].[empleados] ([nit])
ON UPDATE CASCADE
ON DELETE CASCADE
GO

-- Platos -> Categorías
ALTER TABLE [dbo].[platos] WITH CHECK ADD CONSTRAINT [fk_platos_categorias] 
FOREIGN KEY([categoria_id]) REFERENCES [dbo].[categorias_platos] ([id])
ON UPDATE CASCADE
ON DELETE NO ACTION
GO

-- Inventario -> Ingredientes
ALTER TABLE [dbo].[inventario] WITH CHECK ADD CONSTRAINT [fk_inventario_ingredientes] 
FOREIGN KEY([ingrediente_id]) REFERENCES [dbo].[ingredientes] ([id])
ON UPDATE CASCADE
ON DELETE NO ACTION
GO

-- Recetas -> Platos
ALTER TABLE [dbo].[recetas] WITH CHECK ADD CONSTRAINT [fk_recetas_platos] 
FOREIGN KEY([plato_id]) REFERENCES [dbo].[platos] ([id])
ON UPDATE CASCADE
ON DELETE CASCADE
GO

-- Recetas -> Ingredientes
ALTER TABLE [dbo].[recetas] WITH CHECK ADD CONSTRAINT [fk_recetas_ingredientes] 
FOREIGN KEY([ingrediente_id]) REFERENCES [dbo].[ingredientes] ([id])
ON UPDATE CASCADE
ON DELETE NO ACTION
GO

-- Órdenes -> Empleados
ALTER TABLE [dbo].[ordenes] WITH CHECK ADD CONSTRAINT [fk_ordenes_empleados] 
FOREIGN KEY([nit_empleado]) REFERENCES [dbo].[empleados] ([nit])
ON UPDATE CASCADE
ON DELETE NO ACTION
GO

-- Órdenes -> Clientes
ALTER TABLE [dbo].[ordenes] WITH CHECK ADD CONSTRAINT [fk_ordenes_clientes] 
FOREIGN KEY([nit_cliente]) REFERENCES [dbo].[clientes] ([nit])
ON UPDATE CASCADE
ON DELETE NO ACTION
GO

-- Órdenes -> Mesas
ALTER TABLE [dbo].[ordenes] WITH CHECK ADD CONSTRAINT [fk_ordenes_mesas] 
FOREIGN KEY([id_mesa]) REFERENCES [dbo].[mesas] ([id])
ON UPDATE CASCADE
ON DELETE NO ACTION
GO

-- Detalle_orden -> Órdenes
ALTER TABLE [dbo].[detalle_orden] WITH CHECK ADD CONSTRAINT [fk_detalle_orden_ordenes] 
FOREIGN KEY([id_orden]) REFERENCES [dbo].[ordenes] ([id])
ON UPDATE CASCADE
ON DELETE CASCADE
GO

-- Detalle_orden -> Platos
ALTER TABLE [dbo].[detalle_orden] WITH CHECK ADD CONSTRAINT [fk_detalle_orden_platos] 
FOREIGN KEY([id_plato]) REFERENCES [dbo].[platos] ([id])
ON UPDATE CASCADE
ON DELETE NO ACTION
GO

-- Facturas -> Órdenes
ALTER TABLE [dbo].[facturas] WITH CHECK ADD CONSTRAINT [fk_facturas_ordenes] 
FOREIGN KEY([id_orden]) REFERENCES [dbo].[ordenes] ([id])
ON UPDATE CASCADE
ON DELETE NO ACTION
GO

-- Movimientos_inventario -> Ingredientes
ALTER TABLE [dbo].[movimientos_inventario] WITH CHECK ADD CONSTRAINT [fk_movimientos_ingredientes] 
FOREIGN KEY([ingrediente_id]) REFERENCES [dbo].[ingredientes] ([id])
ON UPDATE CASCADE
ON DELETE NO ACTION
GO

-- Movimientos_inventario -> Empleados
ALTER TABLE [dbo].[movimientos_inventario] WITH CHECK ADD CONSTRAINT [fk_movimientos_empleados] 
FOREIGN KEY([responsable]) REFERENCES [dbo].[empleados] ([nit])
ON UPDATE CASCADE
ON DELETE NO ACTION
GO

-- 🔹 ÍNDICES ÚNICOS
CREATE UNIQUE NONCLUSTERED INDEX [uq_clientes_email] ON [dbo].[clientes] ([email] ASC) WHERE [email] IS NOT NULL
GO

CREATE UNIQUE NONCLUSTERED INDEX [uq_empleados_email] ON [dbo].[empleados] ([email] ASC) WHERE [email] IS NOT NULL
GO

CREATE UNIQUE NONCLUSTERED INDEX [uq_mesas_numero] ON [dbo].[mesas] ([numero_mesa] ASC)
GO

CREATE UNIQUE NONCLUSTERED INDEX [uq_platos_nombre] ON [dbo].[platos] ([nombre] ASC)
GO

