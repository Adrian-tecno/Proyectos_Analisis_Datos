/* PROYECTO: Reporte de Estructura Organizacional
OBJETIVO: Unificar datos de empleados con sus respectivos departamentos.
TIPO DE JOIN: Se utiliza INNER JOIN para asegurar que solo se listen empleados 
con asignación departamental activa. 
NOTA: Para auditorías de nómina donde se requieran empleados sin departamento, 
cambiar a LEFT JOIN.
*/

SELECT
    emp.name AS employee_name,
    emp.role AS employee_role,
    dept.name AS department_name
FROM `mi-primer-proyectobq.datos_empelado.employees` AS emp
INNER JOIN `mi-primer-proyectobq.datos_empelado.departaments` AS dept
    ON emp.department_id = dept.department_id;

