-- Consulta 1 --
SELECT * FROM tiquete INNER JOIN taquillero
ON tiquete.taquilleroValidador = taquillero.cedula
WHERE taquilleroVendedor IS NULL
ORDER BY codViaje DESC 
LIMIT 3

-- Consulta 2 --
SELECT 
  t.cedula,
  t.nombre,
  t.celular,
  t.oficina
FROM taquillero AS t
LEFT JOIN tiquete AS ti
  ON ti.taquilleroVendedor  = t.cedula
  OR ti.taquilleroValidador = t.cedula
GROUP BY 
  t.cedula,
  t.nombre,
  t.celular,
  t.oficina
HAVING
  -- al menos 2 tiquetes vendidos
  SUM(
    CASE 
      WHEN ti.taquilleroVendedor = t.cedula THEN 1 
      ELSE 0 
    END
  ) >= 2
  -- y ninguno validado
  AND SUM(
    CASE 
      WHEN ti.taquilleroValidador = t.cedula THEN 1 
      ELSE 0 
    END
  ) = 0