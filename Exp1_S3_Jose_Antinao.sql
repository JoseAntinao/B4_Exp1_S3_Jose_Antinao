SELECT
    -- 1. RUT Cliente (Formato con puntos y guion)
    (CASE
        -- Formato para RUT de 8 dígitos
        WHEN LENGTH(TO_CHAR(c.numrut_cli)) = 8 THEN
            SUBSTR(TO_CHAR(c.numrut_cli), 1, 2) || '.' ||
            SUBSTR(TO_CHAR(c.numrut_cli), 3, 3) || '.' ||
            SUBSTR(TO_CHAR(c.numrut_cli), 6, 3)
        -- Formato para RUT de 7 dígitos
        WHEN LENGTH(TO_CHAR(c.numrut_cli)) = 7 THEN
            SUBSTR(TO_CHAR(c.numrut_cli), 1, 1) || '.' ||
            SUBSTR(TO_CHAR(c.numrut_cli), 2, 3) || '.' ||
            SUBSTR(TO_CHAR(c.numrut_cli), 5, 3)
        ELSE
            TO_CHAR(c.numrut_cli)
    END) || '-' || c.dvrut_cli AS "RUT Cliente",

    -- 2. Nombre Completo Cliente usando NOMBRE_CLI
    INITCAP(c.nombre_cli || ' ' || c.appaterno_cli || ' ' || c.apmaterno_cli) AS "Nombre Completo Cliente",

    -- 3. Dirección Cliente
    c.direccion_cli AS "Dirección Cliente",

    -- 4. Renta Cliente (Formato con signo pesos y separador de miles)
    TO_CHAR(c.renta_cli, '$999G999G999') AS "Renta Cliente",

    -- 5. Celular Cliente (Formato XX-XXX-XXXX, asumiendo 9 dígitos)
    SUBSTR(c.celular_cli, 1, 2) || '-' || SUBSTR(c.celular_cli, 3, 3) || '-' || SUBSTR(c.celular_cli, 6) AS "Celular Cliente",

    -- 6. Tramo Renta Cliente (Clasificación condicional)
    CASE
        WHEN c.renta_cli > 500000 THEN 'TRAMO 1'
        WHEN c.renta_cli BETWEEN 400000 AND 500000 THEN 'TRAMO 2'
        WHEN c.renta_cli BETWEEN 200000 AND 399999 THEN 'TRAMO 3'
        ELSE 'TRAMO 4'
    END AS "Tramo Renta Cliente"

FROM
    cliente c

WHERE
    -- Filtro para la renta
    c.renta_cli BETWEEN &RENTA_MINIMA AND &RENTA_MAXIMA
    -- Requisito de solo clientes con celular registrado
    AND c.celular_cli IS NOT NULL

ORDER BY
    "Nombre Completo Cliente" ASC;

-- Caso 2

SELECT
    -- 1. Código de Categoría
    ce.id_categoria_emp AS "CODIGO_CATEGORIA",
    -- 2. Descripción de Categoría
    ce.desc_categoria_emp AS "DESCRIPCION_CATEGORIA",
    -- 3. Sucursal
    s.desc_sucursal AS "SUCURSAL",
    -- 4. Cantidad de Empleados
    COUNT(e.numrut_emp) AS "CANTIDAD_EMPLEADOS",
    
    -- 5. Sueldo Promedio 
    TO_CHAR(
        ROUND(AVG(e.sueldo_emp)), 
        '$999G999G999'
    ) AS "SUELDO_PROMEDIO"

FROM
    empleado e
JOIN
    sucursal s ON e.id_sucursal = s.id_sucursal
JOIN
    categoria_empleado ce ON e.id_categoria_emp = ce.id_categoria_emp
    
-- Agrupamiento 
GROUP BY
    ce.id_categoria_emp,
    ce.desc_categoria_emp,
    s.desc_sucursal

-- Restricción de Grupos 
HAVING
    ROUND(AVG(e.sueldo_emp)) >= &SUELDO_PROMEDIO_MINIMO

-- Ordenamiento por valor promedio, mayor a menor
ORDER BY
    AVG(e.sueldo_emp) DESC;
    
    -- caso 3
    
 SELECT
    -- 1. Código de Tipo 
    p.id_tipo_propiedad AS "CODIGO_TIPO",

    -- 2. Descripción de Tipo 
    CASE p.id_tipo_propiedad
        WHEN 'A' THEN 'A.CASA'
        WHEN 'B' THEN 'B.DEPARTAMENTO'
        WHEN 'C' THEN 'C.LOCAL'
        WHEN 'D' THEN 'D.PARCELA SIN CASA'
        WHEN 'E' THEN 'E.PARCELA CON CASA'
        ELSE 'OTROS'
    END AS "DESCRIPCION_TIPO",

    -- 3. Total de Propiedades
    COUNT(p.nro_propiedad) AS "TOTAL_PROPIEDADES",

    -- 4. Promedio Valor Arriendo 
    TO_CHAR(
        ROUND(AVG(p.valor_arriendo)),
        '$999G999G999'
    ) AS "PROMEDIO_ARRIENDO",

    -- 5. Promedio Superficie 
    TO_CHAR(
        ROUND(AVG(p.superficie), 2), 
        '999D99'
    ) AS "PROMEDIO_SUPERFICIE", 

    -- 6. Razón de Arriendo por m2
    TO_CHAR(
        ROUND(AVG(p.valor_arriendo / p.superficie)), 
        '$99G999'
    ) AS "VALOR_ARRIENDO_M2", 

    -- 7. Clasificación de Arriendo
    CASE
        WHEN ROUND(AVG(p.valor_arriendo / p.superficie)) > 10000 THEN 'Alto'
        WHEN ROUND(AVG(p.valor_arriendo / p.superficie)) BETWEEN 5000 AND 10000 THEN 'Medio'
        ELSE 'Económico'
    END AS "CLASIFICACION"

FROM
    propiedad p

GROUP BY
    p.id_tipo_propiedad

-- Restricción de Grupos 
HAVING
    ROUND(AVG(p.valor_arriendo / p.superficie)) > 1000

-- Ordenamiento
ORDER BY
    ROUND(AVG(p.valor_arriendo / p.superficie)) DESC;