-- =====================================================================
-- Comandapp Saboratto · 03_seed.sql
-- Catálogo inicial tomado de la web (WebSaboratto/index.html) y configuración.
-- Se puede ejecutar varias veces sin duplicar.
-- =====================================================================

-- ---------- Categorías ----------
insert into categorias (nombre, emoji, orden, lleva_icopor, permite_combo) values
  ('Hamburguesas', '🍔', 1, false, true),
  ('Perros',       '🌭', 2, true,  true),
  ('Salchipapas',  '🍟', 3, true,  false),
  ('Sándwiches',   '🥪', 4, false, true),
  ('Bebidas',      '🥤', 5, false, false),
  ('Adicionales',  '➕', 6, false, false)
on conflict (nombre) do update set
  emoji = excluded.emoji, orden = excluded.orden,
  lleva_icopor = excluded.lleva_icopor, permite_combo = excluded.permite_combo;

-- ---------- Productos ----------
-- Ingredientes removibles = INGREDIENTES_REMOVIBLES de WebSaboratto/src/cart.js
with datos (categoria, nombre, precio, precio_combo, ingredientes, orden) as (
  values
  -- Hamburguesas (combo = +6.000: papas + Coca-Cola Cero)
  ('Hamburguesas', 'Hamburguesa Tradicional', 11900, 17900,
     array['Queso','Cebolla Saboratto','Lechuga','Tomate','Papa ripio','Salsa de la casa'], 1),
  ('Hamburguesas', 'Hamburguesa Especial', 15900, 21900,
     array['Queso','Cebolla Saboratto','Lechuga','Tomate','Papa ripio','Salsa de la casa','Jamón ahumado','Tocineta','Huevo de codorniz'], 2),
  ('Hamburguesas', 'Hamburguesa Ranchera', 15900, 21900,
     array['Queso','Cebolla Saboratto','Lechuga','Tomate','Papa ripio','Salsa de la casa','Tocineta','Huevo de codorniz'], 3),
  ('Hamburguesas', 'Hamburguesa Con Todo', 22900, 28900,
     array['Queso','Cebolla Saboratto','Lechuga','Tomate','Papa ripio','Salsa de la casa','Jamón ahumado','Tocineta','Huevo de codorniz'], 4),
  ('Hamburguesas', 'Hamburguesa Doble', 18900, 24900,
     array['Queso','Cebolla Saboratto','Lechuga','Tomate','Salsas','Jamón ahumado','Tocineta','Huevo de codorniz'], 5),
  -- Perros (combo = precio + extra_combo)
  ('Perros', 'Perro Caliente Tradicional', 9900, null,
     array['Queso doble crema','Cebolla Saboratto','Papa ripio','Salsa de la casa'], 1),
  ('Perros', 'Perro Caliente Especial', 13900, null,
     array['Queso doble crema','Cebolla Saboratto','Papa ripio','Salsa de la casa','Jamón ahumado','Tocineta','Huevo de codorniz'], 2),
  ('Perros', 'Perro Caliente Ranchero', 13900, null,
     array['Queso doble crema','Cebolla Saboratto','Papa ripio','Salsa de la casa','Tocineta'], 3),
  -- Salchipapas
  ('Salchipapas', 'Salchipapa Tradicional', 10900, null,
     array['Queso','Huevo de codorniz','Salsa cheddar'], 1),
  ('Salchipapas', 'Salchipapa Ranchera', 15900, null,
     array['Queso','Huevo de codorniz','Salsa cheddar','Tocineta'], 2),
  ('Salchipapas', 'Salchipapa Doble', 22900, null,
     array['Queso','Huevo de codorniz','Salsa cheddar','Tocineta'], 3),
  ('Salchipapas', 'La suprema', 25900, null,
     array['Salsas','Carne','Pollo','Queso','Huevos','Cebolla Caramelizada'], 4),
  -- Sándwiches (combo = precio + extra_combo)
  ('Sándwiches', 'Sándwich con carne de hamburguesa', 12900, null,
     array['Queso','Cebolla Saboratto','Lechuga','Tomate','Papa ripio','Salsa de la casa'], 1),
  -- Bebidas Coca-Cola
  ('Bebidas', 'Coca Cola pequeña de combo', 2000, null, array[]::text[], 1),
  ('Bebidas', 'Coca Cola pequeña original', 2500, null, array[]::text[], 2),
  ('Bebidas', 'Coca Cola personal',         4000, null, array[]::text[], 3),
  ('Bebidas', 'Coca Cola 1.5L',             7500, null, array[]::text[], 4),
  ('Bebidas', 'Quatro personal',            4000, null, array[]::text[], 5),
  ('Bebidas', 'Sprite personal',            4000, null, array[]::text[], 6),
  ('Bebidas', 'Jugo Del Valle personal',    4000, null, array[]::text[], 7),
  ('Bebidas', 'Quatro 1.5L',                6000, null, array[]::text[], 8),
  ('Bebidas', 'Sprite 1.5L',                6000, null, array[]::text[], 9),
  ('Bebidas', 'Jugo Del Valle 1.5L',        6000, null, array[]::text[], 10),
  -- Bebidas Postobón
  ('Bebidas', 'Manzana 2.5L',               7000, null, array[]::text[], 11),
  ('Bebidas', 'Colombiana 2.5L',            7000, null, array[]::text[], 12),
  ('Bebidas', 'Pepsi 2.5L',                 7000, null, array[]::text[], 13),
  ('Bebidas', 'Hit personal',               4000, null, array[]::text[], 14),
  ('Bebidas', 'Hit familiar 1.5L',          6500, null, array[]::text[], 15),
  -- Adicionales
  ('Adicionales', 'Porción de papas',       5000, null, array[]::text[], 1)
)
insert into productos (categoria_id, nombre, precio, precio_combo, ingredientes, orden)
select c.id, d.nombre, d.precio, d.precio_combo, d.ingredientes, d.orden
  from datos d join categorias c on c.nombre = d.categoria
 where not exists (select 1 from productos p where p.nombre = d.nombre);

-- ---------- Configuración ----------
insert into configuracion (clave, valor) values
  ('umbrales_min',      '{"verde": 15, "amarillo": 25}'),   -- verde 0-15, amarillo 15-25, naranja +25
  ('costo_domicilio',   '1000'),
  ('costo_icopor',      '500'),
  ('extra_combo',       '6000'),
  ('mensajes_whatsapp', '{"listo": "¡Hola {nombre}! 👋 Tu pedido #{numero} de Saboratto ya está listo 🍔✅", "en_camino": "¡Hola {nombre}! 👋 Tu pedido #{numero} de Saboratto va en camino 🛵 Total: {total}"}')
on conflict (clave) do nothing;
