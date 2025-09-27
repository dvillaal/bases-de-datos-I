-- Búsqueda 1 --
SELECT tiquete.puesto, tiquete.codViaje, tiquete.metodoDePago, tiquete.fechaDeEmision, tiquete.taquilleroVendedor, tiquete.taquilleroValidador, oficina.id
FROM (oficina INNER JOIN taquillero ON oficina.id = taquillero.oficina)
INNER JOIN tiquete ON tiquete.taquilleroVendedor = taquillero.cedula
WHERE tiquete.fechaDeEmision NOT BETWEEN oficina.fechaDeApertura AND oficina.fechaVencArrendamiento AND oficina.id = '$numero'

-- Búsqueda 2 --
SELECT oficina.id, oficina.telefono, oficina.ubicacion, oficina.fechaDeApertura, oficina.fechaVencArrendamiento
FROM (tiquete INNER JOIN taquillero ON tiquete.taquilleroValidador = taquillero.cedula)
INNER JOIN oficina ON taquillero.oficina = oficina.id
WHERE tiquete.puesto = '$puesto' and tiquete.codViaje = '$codViaje'