USE Monedas

select * from Pais
select * from Moneda
select * from CambioMoneda

/*1.Realizar consultas de modificación de tablas con alter table teniendo en cuenta las siguientes preguntas:*/

-- a) Adicionar un nuevo campo y eliminar
ALTER TABLE CambioMoneda
ADD criptomoneda_tipo VARCHAR(20);

-- b) Modificar un campo (Actualizar todos los NULL a 0)
-- Primero, actualizar los registros con NULL a un valor predeterminado
UPDATE CambioMoneda 
SET criptomoneda_tipo = 0 
WHERE criptomoneda_tipo IS NULL;

-- Luego, modificar la columna para que sea NOT NULL
ALTER TABLE CambioMoneda
ALTER COLUMN criptomoneda_tipo DECIMAL(20, 8) NOT NULL;

-- Actualizar el nombre del campo criptomoneda_tipo por criptomoneda_cantidad
EXEC sp_rename 'CambioMoneda.criptomoneda_tipo', 'criptomoneda_cantidad', 'COLUMN';

-- Elimina el nombre del criptomoneda_cantidad (Columna)
ALTER TABLE CambioMoneda
DROP COLUMN criptomoneda_cantidad;

-- c) Consulta como Adicionar una clave foranea

-- Agregar la columna para la FK
ALTER TABLE CambioMoneda
ADD IdPais INT NULL;


-- =============================================
-- AGREGAR FOREIGN KEY A TABLA EXISTENTE
-- =============================================

BEGIN TRY
    BEGIN TRANSACTION;
    
    -- 1. VERIFICAR Y AGREGAR COLUMNA
    IF NOT EXISTS (
        SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
        WHERE TABLE_NAME = 'CambioMoneda' AND COLUMN_NAME = 'IdPais'
    )
    BEGIN
        ALTER TABLE CambioMoneda
        ADD IdPais INT NULL;
        PRINT '✅ Columna IdPais agregada correctamente';
    END
    ELSE
    BEGIN
        PRINT 'ℹ️ La columna IdPais ya existe';
    END
    
    -- 2. VERIFICAR SI LA FK YA EXISTE
    IF NOT EXISTS (
        SELECT * FROM sys.foreign_keys 
        WHERE name = 'FK_CambioMoneda_Pais'
    )
    BEGIN
        -- 3. AGREGAR LA FOREIGN KEY
        ALTER TABLE CambioMoneda
        ADD CONSTRAINT FK_CambioMoneda_Pais
        FOREIGN KEY (IdPais) REFERENCES Pais(Id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION;
        
        PRINT '✅ Foreign Key FK_CambioMoneda_Pais creada exitosamente';
    END
    ELSE
    BEGIN
        PRINT 'ℹ️ La Foreign Key ya existe';
    END
    
    -- 4. MOSTRAR RESULTADO
    SELECT 
        fk.name AS ForeignKeyName,
        tp.name AS TablaPadre,
        cp.name AS ColumnaPadre,
        tr.name AS TablaHija,
        cr.name AS ColumnaHija,
        fk.delete_referential_action_desc AS AccionDelete,
        fk.update_referential_action_desc AS AccionUpdate
    FROM sys.foreign_keys fk
    INNER JOIN sys.tables tp ON fk.referenced_object_id = tp.object_id
    INNER JOIN sys.tables tr ON fk.parent_object_id = tr.object_id
    INNER JOIN sys.foreign_key_columns fkc ON fk.object_id = fkc.constraint_object_id
    INNER JOIN sys.columns cp ON fkc.referenced_object_id = cp.object_id 
        AND fkc.referenced_column_id = cp.column_id
    INNER JOIN sys.columns cr ON fkc.parent_object_id = cr.object_id 
        AND fkc.parent_column_id = cr.column_id
    WHERE fk.name = 'FK_CambioMoneda_Pais';
    
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
    PRINT '❌ ERROR: ' + ERROR_MESSAGE();
END CATCH

--d) Adicionar un constraint a un campo con la instrucción: CHECK para atributos

-- Si tuvieras fecha de creación
ALTER TABLE CambioMoneda
ADD CONSTRAINT CHK_Fecha_No_Futura
CHECK (Fecha <= GETDATE());

-- Validaciones múltiples para Pais
ALTER TABLE Pais
ADD CONSTRAINT CHK_Pais_Validacion_Completa
CHECK (
    LEN(TRIM(Pais)) > 0
    AND LEN(CodigoAlfa2) = 2 
    AND LEN(CodigoAlfa3) = 3
    AND CodigoAlfa2 = UPPER(CodigoAlfa2)
    AND CodigoAlfa3 = UPPER(CodigoAlfa3)
);


-- PASO 1: Crear tabla vacía con misma estructura
SELECT TOP 0 * INTO Coins
FROM Moneda;

-- PASO 2: Agregar constraints (PK, FK, etc.)
ALTER TABLE coins
ADD CONSTRAINT PK_coins PRIMARY KEY (Id);

-- PASO 3: Insertar los datos
--Nota: aca se agrega solo el Id, porque es auto incrementable, entonces en el script no se coloca para que no salga error
INSERT INTO coins (Moneda, Sigla, Simbolo, Emisor, Imagen)
SELECT  Moneda, Sigla, Simbolo, Emisor, Imagen
FROM Moneda;

-- e) Usar el procedimiento SP_RENAME para cambiar el nombre de una tabla

-- Cambiar nombre de tabla Moneda
EXEC sp_rename 'Coins', 'Divisa';

-- f) Cree un índice por código adicional en una de las tablas y explique la diferencia entre índice agrupado y no agrupado.

-----------------------------
-----------------------------
 ----- Índice Agrupado  ----
 -----------------------------
-----------------------------
-- Crear índice por código adicional (sigla)
CREATE INDEX IX_Divisa_Sigla 
ON Divisa(Sigla);

-- Índice compuesto (varias columnas)
CREATE INDEX IX_Divisa_Busqueda 
ON Divisa(Moneda, Sigla);

-- Índice con opciones
CREATE INDEX IX_Divisa_Sigla_Incluye 
ON Divisa(Sigla)
INCLUDE (Moneda, Simbolo);  -- Columnas adicionales no indexadas

-----------------------------
-----------------------------
 --- Índice No Agrupado  ---
 -----------------------------
-----------------------------
-- Índice por código alfa2
CREATE INDEX IX_Pais_CodigoAlfa2 
ON Pais(CodigoAlfa2);

-- Índice por código alfa3
CREATE INDEX IX_Pais_CodigoAlfa3 
ON Pais(CodigoAlfa3);

-- Índice por búsqueda de país
CREATE INDEX IX_Pais_Nombre 
ON Pais(Pais);

-----------------------------------------------------
-----------------------------------------------------
--------  2.Realizar estas operaciones:  ------------

--- -2 con operadores relacionales y lógicos
-- Muestro la fecha específica, todas las fechas del año 2025 nomas
SELECT * FROM CambioMoneda 
WHERE Fecha >= '2025-09-11';

-- AND (Y lógico)
SELECT * FROM Pais 
WHERE Id = 170 AND IdMoneda > 2;

-- Combinación de operadores relacionales y lógicos con -2
SELECT 
    p.Pais,
    p.CodigoAlfa2,
    m.Moneda,
    m.Sigla
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE 
    (p.Id > -2) AND                          -- Operador relacional con -2
    (m.Sigla IN ('USD', 'EUR', 'GBP')) AND    -- Operador lógico IN
    (p.CodigoAlfa2 IS NOT NULL);  
	
	--2 de left join o righ join
	--Ejemplo de Left Join, Operador relacional, Operador lógico
	SELECT 
    p.Pais,
    p.CodigoAlfa2,
    m.Moneda,
    m.Sigla,
    m.Simbolo
FROM Pais p
LEFT JOIN Moneda m ON p.IdMoneda = m.Id
WHERE 
    p.Id > 2 AND                              
    (m.Simbolo IS NOT NULL OR m.Sigla = 'USD');


-- RIGHT JOIN simple: todas las monedas con sus países (si tienen)
SELECT 
    p.Pais,
    p.CodigoAlfa2,
    m.Moneda,
    m.Sigla,
    m.Simbolo
FROM Pais p
RIGHT JOIN Moneda m ON p.IdMoneda = m.Id;

---- Monedas sin países asignados
SELECT 
    m.Moneda,
    m.Sigla,
    m.Simbolo
FROM Pais p
RIGHT JOIN Moneda m ON p.IdMoneda = m.Id
WHERE 
    p.Id IS NULL AND
    m.Id > 2;

----2 consultas de agrupamiento con group by y con having

-- Todos los países agrupados por moneda
SELECT 
    m.Id as IdMoneda,
    m.Moneda,
    m.Sigla,
    COUNT(p.Id) as Cantidad_Paises,
    CASE 
        WHEN COUNT(p.Id) > 1 THEN 'Compartida'
        ELSE 'Exclusiva'
    END as Tipo_Moneda,
    STRING_AGG(p.Pais, ', ') as Lista_Paises
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
GROUP BY m.Id, m.Moneda, m.Sigla
ORDER BY Cantidad_Paises DESC;

-- ¿Qué países tienen su propia moneda exclusiva?
SELECT 
    p.Pais,
    m.Moneda,
    p.CodigoAlfa2,
    'Moneda propia' as Tipo
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE p.IdMoneda NOT IN (
    SELECT IdMoneda
    FROM Pais
    GROUP BY IdMoneda
    HAVING COUNT(*) > 1
)
ORDER BY p.Pais;


-- Países que usan monedas compartidas por múltiples países
SELECT 
    p.Pais,
    m.Moneda,
    p.CodigoAlfa2,
    'Moneda compartida' as Tipo,
    paises_compartidos.TotalPaises
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
INNER JOIN (
    SELECT IdMoneda, COUNT(*) as TotalPaises
    FROM Pais
    GROUP BY IdMoneda
    HAVING COUNT(*) > 1    -- Monedas usadas por más de 1 país
) paises_compartidos ON p.IdMoneda = paises_compartidos.IdMoneda
ORDER BY m.Moneda, p.Pais;

-----4 consultas con IN, NOT IN, NOT
-- Países que usan monedas específicas (USD, EUR, GBP)
SELECT 
    p.Pais,
    p.CodigoAlfa2,
    m.Moneda,
    m.Sigla,
    m.Simbolo
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE m.Sigla IN ('USD', 'EUR', 'GBP')
ORDER BY m.Sigla, p.Pais;

-- Países que NO usan las monedas principales (excluyendo USD, EUR, GBP)
SELECT 
    p.Pais,
    p.CodigoAlfa2,
    m.Moneda,
    m.Sigla
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE m.Sigla NOT IN ('USD', 'EUR', 'GBP')
ORDER BY p.Pais;

-- Países que usan monedas que NO tienen imagen
SELECT 
    p.Pais,
    p.CodigoAlfa2,
    m.Moneda,
    m.Sigla
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE m.Id NOT IN (
    SELECT Id 
    FROM Moneda 
    WHERE Imagen IS NOT NULL
)
ORDER BY p.Pais;

----------------------------------------------------
----------------------------------------------------
------- 3.Investigar estas instrucciones:
/*UNION, INTERSECT, EXCEPT, lower,upper,getdate, day,month, year,datedif,
algunas funciones matemáticasABS,RAND,SQRT,POWER,la función SUBSTRING, 
la función CONCAT y la función CAST, y la sentencia TOP, distint */

/* El operador SQL UNION
Este UNIONoperador se utiliza para combinar el conjunto de resultados 
de dos o más SELECT instrucciones.
El UNIONoperador elimina automáticamente las filas duplicadas del conjunto de resultados.

Requisitos para UNION:

.Cada SELECTinstrucción dentro UNIONdebe tener el mismo número de columnas.
.Las columnas también deben tener tipos de datos similares.
.Las columnas de cada SELECTextracto también deben estar en el mismo orden. */

-- UNION: Países que usan monedas con símbolo O países con código Alfa2 específico
SELECT 
    p.Pais,
    p.CodigoAlfa2,
    'País con moneda con símbolo' as Tipo
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE m.Simbolo IS NOT NULL

UNION

SELECT 
    p.Pais,
    p.CodigoAlfa2,
    'País con código Alfa2 que empieza con C' as Tipo
FROM Pais p
WHERE p.CodigoAlfa2 LIKE 'C%'
ORDER BY Pais;

/* El operador INTERSECT en SQL Server devuelve las filas distintas que son comunes a dos 
o más consultas SELECT, actuando como una intersección de conjuntos (). 
Elimina duplicados automáticamente y requiere que las consultas tengan el mismo número y 
tipo de columnas. 
*/
-- Países que usan monedas con emisor definido Y que están en la lista de códigos específicos
-- Países y monedas que cumplen múltiples criterios
-- INTERSECT combinando información de ambas tablas con diferentes perspectivas
SELECT 
    p.Pais,
    p.CodigoAlfa2,
    p.CodigoAlfa3,
    m.Moneda,
    m.Sigla,
    'Moneda principal' as Tipo
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE m.Sigla IN ('USD', 'EUR')

INTERSECT

SELECT 
    p.Pais,
    p.CodigoAlfa2,
    p.CodigoAlfa3,
    m.Moneda,
    m.Sigla,
    'Moneda principal' as Tipo
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE LEN(p.CodigoAlfa3) = 3 
   AND p.CodigoAlfa2 NOT LIKE '%X%'
ORDER BY Pais;

/*La función LOWER() convierte una cadena a minúsculas. */
-- LOWER: Países que tienen moneda con símbolo Y su código Alfa2 contiene 'A'
-- Ver qué países tienen símbolo en moneda
SELECT p.Pais, p.CodigoAlfa2, m.Moneda, m.Simbolo
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE m.Simbolo IS NOT NULL
ORDER BY p.Pais;

-- Ver qué países tienen la letra 'a' en su código (insensible)
SELECT p.Pais, p.CodigoAlfa2, m.Moneda
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE LOWER(p.CodigoAlfa2) LIKE '%a%'
ORDER BY p.Pais;

-- Ver la intersección esperada
SELECT p.Pais, p.CodigoAlfa2, m.Moneda
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE m.Simbolo IS NOT NULL 
  AND LOWER(p.CodigoAlfa2) LIKE '%a%'  -- Esta es la intersección
ORDER BY p.Pais;

/* El operador EXCEPT en SQL Server compara dos consultas y devuelve las filas distintas de la 
primera consulta que no existen en la segunda. Actúa como una resta de conjuntos () y elimina 
duplicados automáticamente. Es equivalente a un LEFT OUTER JOIN para encontrar registros únicos.*/
-- Países con monedas principales (USD, EUR, GBP) PERO que NO contienen 'e' en su código
SELECT 
    p.Pais,
    LOWER(p.CodigoAlfa2) as Codigo,
    LOWER(m.Sigla) as Sigla,
    m.Moneda
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE LOWER(m.Sigla) IN ('usd', 'eur', 'gbp')

EXCEPT

SELECT 
    p.Pais,
    LOWER(p.CodigoAlfa2) as Codigo,
    LOWER(m.Sigla) as Sigla,
    m.Moneda
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE LOWER(p.CodigoAlfa2) LIKE '%e%'
ORDER BY Pais;

--- La función UPPER() convierte una cadena de texto a mayúsculas.
-- Buscar países que contengan 'COLOMBIA' sin importar cómo esté escrito
SELECT 
    p.Pais,
    p.CodigoAlfa2,
    m.Moneda,
    m.Sigla
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE UPPER(p.Pais) LIKE '%COLOMBIA%'
ORDER BY p.Pais;

/* La función GETDATE() devuelve la fecha y hora actuales del sistema de base de datos,
en formato 'AAAA-MM-DD hh:mm:ss.mmm'.*/
/* La función CAST() convierte un valor (de cualquier tipo) en un tipo de dato específico.*/

-- Mostrar la fecha y hora actual del sistema
SELECT 
    GETDATE() as FechaHoraActual,
    CAST(GETDATE() AS DATE) as SoloFecha,
    CAST(GETDATE() AS TIME) as SoloHora;

/* ---La función DAY() devuelve el día del mes (del 1 al 31) para una fecha específica.
---La función MONTH() devuelve la parte del mes correspondiente a una fecha específica (un número del 1 al 12).
---La función YEAR() devuelve la parte del año correspondiente a una fecha específica.
---La función DATEDIFF() devuelve la diferencia entre dos fechas como un número entero.
	*/

-- Extraer componentes de la fecha actual
SELECT 
    GETDATE() as FechaActual,
    DAY(GETDATE()) as Dia,
    MONTH(GETDATE()) as Mes,
    YEAR(GETDATE()) as Anio,
    'Fecha: ' + CAST(DAY(GETDATE()) AS VARCHAR) + '/' + 
    CAST(MONTH(GETDATE()) AS VARCHAR) + '/' + 
    CAST(YEAR(GETDATE()) AS VARCHAR) as FechaFormateada;

/* La función ABS() devuelve el valor absoluto de un número.*/
-- ABS: Devuelve el valor absoluto de un número
SELECT 
    p.Pais,
    p.Id,
    -p.Id as Negativo,
    ABS(-p.Id) as Absoluto,
    'El valor absoluto de ' + CAST(-p.Id AS VARCHAR) + ' es ' + CAST(ABS(-p.Id) AS VARCHAR) as Explicacion
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
ORDER BY p.Id;

/* La función RAND() devuelve un número aleatorio entre 0 (inclusive) y 1 (exclusivo).*/
-- RAND: Genera un número aleatorio entre 0 y 1
SELECT 
    p.Pais,
    RAND() as NumeroAleatorio,
    RAND() * 100 as AleatorioEntre0y100,
    CAST(RAND() * 1000 AS INT) as AleatorioEntero,
    RAND(CHECKSUM(NEWID())) as AleatorioUnico  -- Aleatorio diferente por fila
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
ORDER BY p.Pais;

/* La función SQRT() devuelve la raíz cuadrada de un número.*/
-- SQRT: Calcula la raíz cuadrada
SELECT 
    p.Pais,
    p.Id as Numero,
    SQRT(p.Id) as RaizCuadrada,
    ROUND(SQRT(p.Id), 2) as RaizRedondeada,
    '√' + CAST(p.Id AS VARCHAR) + ' = ' + CAST(ROUND(SQRT(p.Id), 2) AS VARCHAR) as Operacion
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
WHERE p.Id > 0
ORDER BY p.Id;

/* La función POWER() devuelve el valor de un número elevado a la potencia de otro número.*/
-- POWER: Eleva un número a una potencia
-- Combinando ABS, RAND, SQRT, POWER
SELECT 
    p.Pais,
    p.Id,
    ABS(-p.Id) as Absoluto,
    ROUND(RAND(CHECKSUM(NEWID())) * 100, 2) as Aleatorio,
    ROUND(SQRT(p.Id), 2) as RaizCuadrada,
    POWER(p.Id, 2) as Potencia2,
    POWER(p.Id, 3) as Potencia3,
    ROUND(SQRT(POWER(p.Id, 2)), 0) as Verificacion  -- SQRT(x²) = |x|
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
ORDER BY p.Id;

/* La función SUBSTRING() extrae algunos caracteres de una cadena.
Sintaxis: 
--string: Requerida. La cadena a extraer
--start: Requerida. La posición inicial. La primera posición en la cadena es 1.
--length: Requerida. El número de caracteres a extraer. Debe ser un número positivo*/

-- SUBSTRING(texto, inicio, longitud)
SELECT 
    p.Pais,
    p.CodigoAlfa2,
    SUBSTRING(p.CodigoAlfa2, 1, 1) as PrimeraLetra,
    SUBSTRING(p.CodigoAlfa2, 2, 1) as SegundaLetra,
    SUBSTRING(p.Pais, 1, 3) as PrimerasTresLetras,
    SUBSTRING(p.Pais, LEN(p.Pais) - 2, 3) as UltimasTresLetras
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
ORDER BY p.Pais;

/* La función CONCAT() suma dos o más cadenas de texto.*/
-- Crear mensajes descriptivos con CONCAT
SELECT 
    p.Pais,
    m.Moneda,
    CONCAT(
        'El país ',
        p.Pais,
        ' (',
        p.CodigoAlfa2,
        ') utiliza como moneda el ',
        m.Moneda,
        ' con la sigla ',
        m.Sigla,
        CASE 
            WHEN m.Simbolo IS NOT NULL 
            THEN CONCAT(' y el símbolo ', m.Simbolo)
            ELSE ''
        END,
        '.'
    ) as DescripcionCompleta
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
ORDER BY p.Pais;

/* La cláusula SELECT TOP:
-- Esta SELECT TOPcláusula se utiliza para limitar el número de registros que se van a devolver.
-- Esta SELECT TOPcláusula resulta útil en tablas grandes con miles de registros. 
   Devolver un gran número de registros puede afectar al rendimiento.
   
   La instrucción SQL SELECT DISTINCT:
--Esta SELECT DISTINCTinstrucción se utiliza para devolver únicamente valores distintos (únicos).
--En una tabla, una columna puede contener muchos valores duplicados, y a veces solo se desea 
  listar los valores únicos*/

   -- Top 5 países con fechas simuladas más recientes
SELECT TOP 5
    p.Pais,
    DATEADD(DAY, -p.Id, GETDATE()) as FechaSimulada
FROM Pais p
ORDER BY FechaSimulada DESC;

-- Fechas distintas de actualización simuladas
SELECT DISTINCT
    CAST(DATEADD(DAY, -p.Id, GETDATE()) AS DATE) as FechaDistinta
FROM Pais p
ORDER BY FechaDistinta DESC;

-- Países distintos por tipo de código
--- WHEN se usa exclusivamente dentro de CASE para crear lógica condicional en SQL.
SELECT DISTINCT
    CASE 
        WHEN p.CodigoAlfa2 LIKE 'E%' THEN 'Europa'
        WHEN p.CodigoAlfa2 LIKE 'A%' THEN 'América'
        ELSE 'Otros'
    END as Region,
    COUNT(*) as Cantidad
FROM Pais p
GROUP BY CASE 
        WHEN p.CodigoAlfa2 LIKE 'E%' THEN 'Europa'
        WHEN p.CodigoAlfa2 LIKE 'A%' THEN 'América'
        ELSE 'Otros'
    END;

/* 4.Punto:
-- 2 vistas, utilizando 3 inner join con agrupamiento y con where
-- 2 vistas utilizando mínimo 3 inner join con agrupamiento y con having */


-- Crear tabla Continente
CREATE TABLE Continente (
    Id INT IDENTITY NOT NULL,
    CONSTRAINT pkContinente_Id PRIMARY KEY (Id),
    Continente VARCHAR(100) NOT NULL,
    Codigo VARCHAR(5) NOT NULL,
    PoblacionEstimada BIGINT NULL,
    Superficie DECIMAL(15,2) NULL
);

-- Insertar datos de ejemplo
INSERT INTO Continente (Continente, Codigo, PoblacionEstimada, Superficie) VALUES
('América', 'AM', 1000000000, 42549000),
('Europa', 'EU', 748000000, 10180000),
('Asia', 'AS', 4600000000, 44579000),
('África', 'AF', 1340000000, 30370000),
('Oceanía', 'OC', 43000000, 8526000);

-- Agregar columna IdContinente a la tabla Pais
ALTER TABLE Pais ADD IdContinente INT NULL;
ALTER TABLE Pais ADD CONSTRAINT fkPais_IdContinente FOREIGN KEY (IdContinente) REFERENCES Continente(Id);

-- Actualizar algunos países con continente (ejemplo)
UPDATE Pais SET IdContinente = 1 WHERE CodigoAlfa2 IN ('US', 'CA', 'BR', 'AR', 'MX');
UPDATE Pais SET IdContinente = 2 WHERE CodigoAlfa2 IN ('GB', 'FR', 'DE', 'ES', 'IT');
UPDATE Pais SET IdContinente = 3 WHERE CodigoAlfa2 IN ('CN', 'JP', 'IN', 'KR', 'ID');
UPDATE Pais SET IdContinente = 4 WHERE CodigoAlfa2 IN ('ZA', 'EG', 'NG', 'KE', 'MA');
UPDATE Pais SET IdContinente = 5 WHERE CodigoAlfa2 IN ('AU', 'NZ', 'PG', 'FJ', 'SB');



-- Vista que permite filtrar por continente y mostrar top monedas
CREATE VIEW vw_TopMonedasPorContinente AS
SELECT 
    c.Continente,
    m.Sigla,
    m.Moneda,
    COUNT(p.Id) as TotalPaises,
    RANK() OVER (PARTITION BY c.Id ORDER BY COUNT(p.Id) DESC) as Ranking,
    DENSE_RANK() OVER (PARTITION BY c.Id ORDER BY COUNT(p.Id) DESC) as DenseRanking,
    STRING_AGG(p.Pais, ', ') WITHIN GROUP (ORDER BY p.Pais) as ListaPaises
FROM Continente c
INNER JOIN Pais p ON c.Id = p.IdContinente
INNER JOIN Moneda m ON p.IdMoneda = m.Id
GROUP BY c.Id, c.Continente, m.Sigla, m.Moneda;


--- Ver vistas
SELECT * FROM vw_TopMonedasPorContinente;

-- Vista detallada que muestra países con información completa, filtrando y clasificando datos.
CREATE VIEW vw_DetallePaisesMonedasContinentes AS
SELECT 
    c.Continente,
    c.Codigo as CodigoContinente,
    p.Pais,
    p.CodigoAlfa2 as CodigoPais,
    m.Moneda,
    m.Sigla as SiglaMoneda,
    m.Simbolo as SimboloMoneda,
    m.Emisor,
    CASE 
        WHEN m.Simbolo IS NOT NULL THEN 'Completa'
        ELSE 'Básica'
    END as TipoMoneda,
    CASE 
        WHEN p.CodigoAlfa2 LIKE 'E%' THEN 'Europa'
        WHEN p.CodigoAlfa2 LIKE 'A%' THEN 'América'
        ELSE 'Otros'
    END as RegionPorCodigo,
    ROW_NUMBER() OVER (PARTITION BY c.Continente ORDER BY p.Pais) as OrdenPorContinente,
    COUNT(*) OVER (PARTITION BY c.Continente) as TotalPaisesEnContinente
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
INNER JOIN Continente c ON p.IdContinente = c.Id
WHERE 
    p.IdMoneda IN (SELECT Id FROM Moneda WHERE Sigla IS NOT NULL)
    AND c.Id IN (SELECT Id FROM Continente WHERE PoblacionEstimada > 100000000)
    AND p.CodigoAlfa2 NOT LIKE '%X%'
GROUP BY 
    c.Continente,
    c.Codigo,
    p.Pais,
    p.CodigoAlfa2,
    m.Moneda,
    m.Sigla,
    m.Simbolo,
    m.Emisor
HAVING 
    LEN(p.Pais) > 3;  -- Países con nombre mayor a 3 letras

--- Ver vistas
SELECT * FROM vw_DetallePaisesMonedasContinentes;


-- Vista con información formateada para reportes
CREATE VIEW vw_ReportePaisesMonedas AS
SELECT 
    p.Id,
    UPPER(p.Pais) as PaisMayuscula,
    p.CodigoAlfa2,
    p.CodigoAlfa3,
    UPPER(c.Continente) as Continente,
    CONCAT(m.Moneda, ' (', m.Sigla, ')') as MonedaCompleta,
    ISNULL(m.Simbolo, 'No tiene') as Simbolo,
    ISNULL(m.Emisor, 'No especificado') as Emisor,
    CONCAT(p.Pais, ' - ', m.Moneda) as PaisMoneda,
    CONCAT('https://www.ejemplo.com/paises/', LOWER(p.CodigoAlfa2)) as UrlSimulada,
    LEN(p.Pais) as LongitudNombrePais,
    DATEDIFF(YEAR, '2020-01-01', GETDATE()) as AniosDesde2020
FROM Pais p
INNER JOIN Continente c ON p.IdContinente = c.Id
INNER JOIN Moneda m ON p.IdMoneda = m.Id;

--- Ver vistas
SELECT * FROM vw_ReportePaisesMonedas;

-- Vista que muestra países con monedas exclusivas y condiciones adicionales
CREATE VIEW vw_PaisesMonedasExclusivas_HAVING AS
SELECT 
    c.Continente,
    p.Pais,
    p.CodigoAlfa2,
    m.Moneda,
    m.Sigla,
    COUNT(p2.Id) as TotalPaisesQueUsanMoneda,
    AVG(p2.Id) as PromedioIdPaisesQueUsan,
    STRING_AGG(p2.Pais, ', ') as TodosLosPaisesQueUsan
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
INNER JOIN Continente c ON p.IdContinente = c.Id
INNER JOIN Pais p2 ON m.Id = p2.IdMoneda
GROUP BY c.Continente, p.Pais, p.CodigoAlfa2, m.Moneda, m.Sigla, p.Id
HAVING 
    COUNT(p2.Id) = 1  -- Moneda usada por un solo país (exclusiva)
    AND AVG(p2.Id) BETWEEN 1 AND 100  -- Promedio de ID en rango
    AND MAX(p2.Id) = MIN(p2.Id);  -- Solo un país, máximo igual a mínimo

--- Ver vistas
SELECT * FROM vw_PaisesMonedasExclusivas_HAVING;

-- Vista que clasifica monedas por región con filtros estadísticos
CREATE VIEW vw_MonedasPorRegion_HAVING AS
SELECT 
    CASE 
        WHEN p.CodigoAlfa2 LIKE 'E%' THEN 'Europa'
        WHEN p.CodigoAlfa2 LIKE 'A%' AND p.CodigoAlfa2 NOT LIKE 'AF%' THEN 'América'
        WHEN p.CodigoAlfa2 LIKE 'A%' THEN 'Asia'
        WHEN p.CodigoAlfa2 LIKE 'AF%' THEN 'África'
        ELSE 'Oceanía'
    END as Region,
    m.Sigla,
    m.Moneda,
    COUNT(DISTINCT p.Id) as CantidadPaises,
    COUNT(DISTINCT c.Id) as CantidadContinentes,
    AVG(LEN(p.Pais)) as PromedioLongitudNombre,
    SUM(p.Id) as SumaIds,
    MIN(p.Id) as MinId,
    MAX(p.Id) as MaxId
FROM Pais p
INNER JOIN Moneda m ON p.IdMoneda = m.Id
INNER JOIN Continente c ON p.IdContinente = c.Id
GROUP BY 
    CASE 
        WHEN p.CodigoAlfa2 LIKE 'E%' THEN 'Europa'
        WHEN p.CodigoAlfa2 LIKE 'A%' AND p.CodigoAlfa2 NOT LIKE 'AF%' THEN 'América'
        WHEN p.CodigoAlfa2 LIKE 'A%' THEN 'Asia'
        WHEN p.CodigoAlfa2 LIKE 'AF%' THEN 'África'
        ELSE 'Oceanía'
    END,
    m.Sigla,
    m.Moneda
HAVING 
    COUNT(DISTINCT p.Id) >= 2  -- Al menos 2 países
    AND AVG(LEN(p.Pais)) BETWEEN 4 AND 15  -- Longitud promedio entre 4 y 15
    AND MAX(p.Id) - MIN(p.Id) > 1  -- Rango de IDs mayor a 1
    AND SUM(p.Id) > 10;  -- Suma de IDs mayor a 10

--- Ver vistas
SELECT * FROM vw_MonedasPorRegion_HAVING;


---Eliminar vista
--DROP VIEW vw_RMonedasXContinente;

/* Consulta de inserción en una tabla temporal basado en una consulta.*/
-- Crear tabla temporal con estructura definida
CREATE TABLE #ResumenMonedas (
    Sigla VARCHAR(5),
    Moneda VARCHAR(100),
    TotalPaises INT,
    TotalContinentes INT,
    FechaCreacion DATETIME
);

-- Insertar datos
INSERT INTO #ResumenMonedas (Sigla, Moneda, TotalPaises, TotalContinentes, FechaCreacion)
SELECT 
    m.Sigla,
    m.Moneda,
    COUNT(DISTINCT p.Id) as TotalPaises,
    COUNT(DISTINCT c.Id) as TotalContinentes,
    GETDATE()
FROM Moneda m
INNER JOIN Pais p ON m.Id = p.IdMoneda
INNER JOIN Continente c ON p.IdContinente = c.Id
GROUP BY m.Sigla, m.Moneda
HAVING COUNT(DISTINCT p.Id) >= 2;

-- Consultar resultados
SELECT * FROM #ResumenMonedas ORDER BY TotalPaises DESC;

-- Crear tabla temporal para análisis avanzado
CREATE TABLE #AnalisisMonedas (
    Id INT IDENTITY PRIMARY KEY,
    SiglaMoneda VARCHAR(5),
    NombreMoneda VARCHAR(100),
    TotalPaises INT,
    TotalContinentes INT,
    PromedioIdPais DECIMAL(10,2),
    DesviacionEstandar DECIMAL(10,2),
    Categoria VARCHAR(50),
    FechaAnalisis DATETIME
);

-- Insertar con consulta compleja
INSERT INTO #AnalisisMonedas (
    SiglaMoneda,
    NombreMoneda,
    TotalPaises,
    TotalContinentes,
    PromedioIdPais,
    DesviacionEstandar,
    Categoria,
    FechaAnalisis
)
SELECT 
    m.Sigla,
    m.Moneda,
    COUNT(DISTINCT p.Id) as TotalPaises,
    COUNT(DISTINCT c.Id) as TotalContinentes,
    AVG(CAST(p.Id AS DECIMAL(10,2))) as PromedioIdPais,
    STDEV(p.Id) as DesviacionEstandar,
    CASE 
        WHEN COUNT(DISTINCT p.Id) >= 10 THEN 'Muy popular'
        WHEN COUNT(DISTINCT p.Id) >= 5 THEN 'Popular'
        WHEN COUNT(DISTINCT p.Id) >= 2 THEN 'Moderada'
        ELSE 'Poco común'
    END as Categoria,
    GETDATE()
FROM Moneda m
INNER JOIN Pais p ON m.Id = p.IdMoneda
INNER JOIN Continente c ON p.IdContinente = c.Id
GROUP BY m.Sigla, m.Moneda
HAVING COUNT(DISTINCT p.Id) > 0;

-- Ver resultados
SELECT * FROM #AnalisisMonedas ORDER BY TotalPaises DESC;


select * from Divisa
select * from Moneda
select * from Coins
select * from Continente
select * from Pais
select * from CambioMoneda