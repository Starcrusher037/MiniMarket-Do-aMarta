--DROPS PARA ELIMINAR TABLAS Y HACER PRUEBAS.
DROP TABLE region CASCADE CONSTRAINTS;
DROP TABLE categoria CASCADE CONSTRAINTS;
DROP TABLE marca CASCADE CONSTRAINTS;
DROP TABLE medio_pago CASCADE CONSTRAINTS;
DROP TABLE salud CASCADE CONSTRAINTS;
DROP TABLE afp CASCADE CONSTRAINTS;
DROP TABLE comuna CASCADE CONSTRAINTS;
DROP TABLE proveedor CASCADE CONSTRAINTS;
DROP TABLE producto CASCADE CONSTRAINTS;
DROP TABLE empleado CASCADE CONSTRAINTS;
DROP TABLE venta CASCADE CONSTRAINTS;
DROP TABLE detalle_venta CASCADE CONSTRAINTS;
DROP TABLE administrativo CASCADE CONSTRAINTS;
DROP TABLE vendedor CASCADE CONSTRAINTS;
DROP SEQUENCE se_salud_id_salud;
DROP SEQUENCE se_empleado_id_empleado;


--CASO 1: IMPLEMENTACION DEL MODELO
--CREACION DE ENTIDADES FUERTES.
CREATE TABLE region (
    id_region NUMBER(4) PRIMARY KEY,
    nom_region VARCHAR2(255)NOT NULL
);

CREATE TABLE categoria(
    id_categoria NUMBER(3) PRIMARY KEY,
    nombre_categoria VARCHAR2(255) NOT NULL
);

CREATE TABLE marca(
    id_marca NUMBER(3)PRIMARY KEY,
    nombre_marca VARCHAR2(25)NOT NULL
);

CREATE TABLE medio_pago(
    id_mpago NUMBER(3) PRIMARY KEY,
    nombre_mpago VARCHAR2(50) NOT NULL
);

CREATE TABLE salud(
    id_salud NUMBER(4) PRIMARY KEY,
    nom_salud VARCHAR2(40) NOT NULL
);

CREATE TABLE afp(
    id_afp NUMBER(5) GENERATED ALWAYS AS IDENTITY START WITH 210 INCREMENT BY 6 PRIMARY KEY,
    nom_afp VARCHAR2(255) NOT NULL
);


--CREACION DE ENTIDADES FUERTES DEPENDIENTES.
CREATE TABLE comuna(
    id_comuna NUMBER(4) PRIMARY KEY,
    nom_comuna VARCHAR2(100) NOT NULL,
    cod_region NUMBER(4)NOT NULL,
    CONSTRAINT fk_comuna_region FOREIGN KEY(cod_region) REFERENCES region (id_region)
);

CREATE TABLE proveedor(
    id_proveedor NUMBER(5) PRIMARY KEY,
    nombre_proveedor VARCHAR2(150) NOT NULL,
    rut_proveedor VARCHAR2(10) NOT NULL,
    telefono VARCHAR2(10) NOT NULL,
    email VARCHAR2(200) NOT NULL,
    direccion VARCHAR2(200) NOT NULL,
    cod_comuna NUMBER(4) NOT NULL,
    CONSTRAINT fk_proveedor_comuna FOREIGN KEY(cod_comuna) REFERENCES comuna(id_comuna)
);

CREATE TABLE producto(
    id_producto NUMBER(4) PRIMARY KEY,
    nombre_producto VARCHAR2(100) NOT NULL,
    precio_unitario NUMBER NOT NULL,
    origen_nacional CHAR(1) NOT NULL,
    stock_minimo NUMBER(3) NOT NULL,
    activo CHAR(1) NOT NULL,
    cod_marca NUMBER(3) NOT NULL,
    cod_categoria NUMBER(3) NOT NULL,
    cod_proveedor NUMBER(5) NOT NULL,
    CONSTRAINT fk_producto_marca FOREIGN KEY(cod_marca) REFERENCES marca(id_marca),
    CONSTRAINT fk_producto_categoria FOREIGN KEY(cod_categoria) REFERENCES categoria(id_categoria),
    CONSTRAINT fk_producto_proveedor FOREIGN KEY(cod_proveedor) REFERENCES proveedor(id_proveedor)
);

CREATE TABLE empleado(
    id_empleado NUMBER(4) PRIMARY KEY,
    rut_empleado VARCHAR2(10) NOT NULL,
    nombre_empleado VARCHAR2(25) NOT NULL,
    apellido_paterno VARCHAR2(25) NOT NULL,
    apellido_materno VARCHAR2(25) NOT NULL,
    fecha_contratacion DATE NOT NULL,
    sueldo_base NUMBER(10) NOT NULL,
    bono_jefatura NUMBER(10),
    activo CHAR(1) NOT NULL,
    tipo_empleado VARCHAR2(25) NOT NULL,
    cod_empleado NUMBER(4),
    cod_salud NUMBER(4) NOT NULL,
    cod_afp NUMBER(5) NOT NULL,
    CONSTRAINT fk_empleado_empleado FOREIGN KEY(cod_empleado) REFERENCES empleado(id_empleado),
    CONSTRAINT fk_empleado_salud FOREIGN KEY(cod_salud) REFERENCES salud(id_salud),
    CONSTRAINT fk_empleado_afp FOREIGN KEY(cod_afp) REFERENCES afp(id_afp)
);

CREATE TABLE venta(
    id_venta NUMBER(4) GENERATED ALWAYS AS IDENTITY START WITH 5050 INCREMENT BY 3 PRIMARY KEY,
    fecha_venta DATE NOT NULL,
    total_venta NUMBER(10) NOT NULL,
    cod_mpago NUMBER(3) NOT NULL,
    cod_empleado NUMBER(4) NOT NULL,
    CONSTRAINT fk_venta_medio_pago FOREIGN KEY(cod_mpago) REFERENCES medio_pago(id_mpago),
    CONSTRAINT fk_venta_empleado FOREIGN KEY(cod_empleado) REFERENCES empleado(id_empleado)
);

--CREACION DE ENTIDADES DEBILES
CREATE TABLE detalle_venta(
    cod_venta NUMBER(4) NOT NULL,
    cod_producto NUMBER(4) NOT NULL,
    cantidad NUMBER(6) NOT NULL,
    CONSTRAINT fk_det_venta_venta FOREIGN KEY(cod_venta) REFERENCES venta(id_venta),
    CONSTRAINT fk_det_venta_producto FOREIGN KEY(cod_producto) REFERENCES producto(id_producto),
    CONSTRAINT pk_detalle_venta PRIMARY KEY(cod_venta,cod_producto)
);

CREATE TABLE administrativo (
    id_empleado NUMBER(4) NOT NULL,
    CONSTRAINT fk_admin_empleado FOREIGN KEY(id_empleado) REFERENCES empleado(id_empleado),
    CONSTRAINT pk_administrativo PRIMARY KEY(id_empleado) 
);

CREATE TABLE vendedor(
    id_empleado NUMBER(4) NOT NULL,
    comision_venta NUMBER(5,2) NOT NULL,
    CONSTRAINT fk_vendedor_empleado FOREIGN KEY(id_empleado) REFERENCES empleado(id_empleado),
    CONSTRAINT pk_vendedor PRIMARY KEY(id_empleado)
);


--CASO 2: MODIFICACION DEL MODELO

ALTER TABLE empleado 
ADD CONSTRAINT ck_monto_minimo CHECK(sueldo_base >= 400000);

ALTER TABLE vendedor
ADD CONSTRAINT ck_comision_maxima CHECK(comision_venta >=0 AND comision_venta <= 0.25);

ALTER TABLE producto
ADD CONSTRAINT ck_stock_minimo CHECK(stock_minimo >= 3);

ALTER TABLE proveedor 
ADD CONSTRAINT uk_mail_unico UNIQUE(email); 

ALTER TABLE marca
ADD CONSTRAINT uk_nombre_unico_prod UNIQUE(nombre_marca);

ALTER TABLE detalle_venta
ADD CONSTRAINT ck_cant_minima_prod CHECK(cantidad > 0);



--CASO 3: POBLAMIENTO DEL MODELO.

--CREACION DE SECUENCIAS 
CREATE SEQUENCE se_salud_id_salud
START WITH 2050 INCREMENT BY 10;

CREATE SEQUENCE se_empleado_id_empleado
START WITH 750 INCREMENT BY 3;

--POBLACION TABLA REGION
INSERT INTO region VALUES(1,'Region Metropolitana');
INSERT INTO region VALUES(2,'Valparaiso');
INSERT INTO region VALUES(3,'BioBio');
INSERT INTO region VALUES(4,'Los Lagos');

--POBLACION TABLA AFP
INSERT INTO afp (nom_afp) VALUES('Habitat');
INSERT INTO afp (nom_afp) VALUES('Cuprum');
INSERT INTO afp (nom_afp) VALUES('Provida');
INSERT INTO afp (nom_afp) VALUES('PlanVital');

--POBLACION TABLA SALUD
INSERT INTO salud (id_salud,nom_salud) VALUES(se_salud_id_salud.NEXTVAL,'Fonasa');
INSERT INTO salud (id_salud,nom_salud) VALUES(se_salud_id_salud.NEXTVAL,'Isapre Colmena');
INSERT INTO salud (id_salud,nom_salud) VALUES(se_salud_id_salud.NEXTVAL,'Isapre Banmedica');
INSERT INTO salud (id_salud,nom_salud) VALUES(se_salud_id_salud.NEXTVAL,'Isapre Cruz Blanca');

--POBLACION TABLA MEDIO_PAGO
INSERT INTO medio_pago (id_mpago,nombre_mpago) VALUES (11,'Efectivo');
INSERT INTO medio_pago (id_mpago,nombre_mpago) VALUES (12,'Tarjeta Debito');
INSERT INTO medio_pago (id_mpago,nombre_mpago) VALUES (13,'Tarjeta Credito');
INSERT INTO medio_pago (id_mpago,nombre_mpago) VALUES (14,'Cheque');

--POBLACION TABLA EMPLEADO
INSERT INTO empleado VALUES (se_empleado_id_empleado.NEXTVAL,'11111111-1','Marcela','Gonzalez','Perez','15-03-22',950000,80000,'S','Administrativo',null,2050,210);
INSERT INTO empleado VALUES (se_empleado_id_empleado.NEXTVAL,'22222222-2','Jose','munoz','Ramirez','10-07-21',900000,75000,'S','Administrativo',null,2060,216);
INSERT INTO empleado VALUES (se_empleado_id_empleado.NEXTVAL,'33333333-3','Veronica','Soto','Alarcon','05-01-20',880000,70000,'S','Vendedor',750,2060,228);
INSERT INTO empleado VALUES (se_empleado_id_empleado.NEXTVAL,'44444444-4','Luis','Reyes','Fuentes','01-04-23',560000,null,'S','Vendedor',750,2070,228);
INSERT INTO empleado VALUES (se_empleado_id_empleado.NEXTVAL,'55555555-5','Claudia','Fernandez','Lagos','15-04-23',600000,null,'S','Vendedor',753,2070,216);
INSERT INTO empleado VALUES (se_empleado_id_empleado.NEXTVAL,'66666666-6','Carlos','Navarro','Vega','01-05-23',610000,null,'S','Administrativo',753,2060,210);
INSERT INTO empleado VALUES (se_empleado_id_empleado.NEXTVAL,'77777777-7','Javera','Pino','Rojas','10-05-23',650000,null,'S','Administrativo',750,2050,210);
INSERT INTO empleado VALUES (se_empleado_id_empleado.NEXTVAL,'88888888-8','Diego','Mella','Contreras','12-05-23',620000,null,'S','Vendedor',750,2060,216);
INSERT INTO empleado VALUES (se_empleado_id_empleado.NEXTVAL,'99999999-9','Fernanda','Salas','Herrera','18-05-23',570000,null,'S','Vendedor',753,2070,228);
INSERT INTO empleado VALUES (se_empleado_id_empleado.NEXTVAL,'10101010-0','Tomas','Vidal','Espinoza','01-06-23',530000,null,'S','Vendedor',null,2050,222);

--POBLACION TABLA VENTA
INSERT INTO venta (fecha_venta,total_venta,cod_mpago,cod_empleado) VALUES ('12-05-23',225990,12,771);
INSERT INTO venta (fecha_venta,total_venta,cod_mpago,cod_empleado) VALUES ('23-10-23',524990,13,777);
INSERT INTO venta (fecha_venta,total_venta,cod_mpago,cod_empleado) VALUES ('17-02-23',466990,11,759);


--INFORME #1  
SELECT id_empleado AS "Identificador",nombre_empleado ||' '||apellido_paterno||' '||apellido_materno AS "Nombre Completo",sueldo_base AS "Salario",
bono_jefatura AS "Bonificacion",(sueldo_base + bono_jefatura) AS "Salario Simulado" FROM empleado WHERE activo = 'S' AND bono_jefatura IS NOT NULL
ORDER BY "Salario Simulado" DESC,apellido_paterno DESC;

--INFORME #2
SELECT nombre_empleado ||' '|| apellido_paterno ||' '|| apellido_materno AS "Empleado",sueldo_base AS "Sueldo",sueldo_base * 0.08 AS "Posible Aumento",
sueldo_base * 1.08 AS "Salario Simulado" FROM empleado WHERE sueldo_base >= 550000 AND sueldo_base <= 800000
ORDER BY "Sueldo" ASC; 



/*SUGERENCIAS DE MEJORA FUTURAS
TABLA REGION: PASAR NOMBRE COMO UK

TABLA COMUNA: IMPLEMENTAR PK COMPUESTA POR ID_REGION Y ID_COMUNA

TABLA PROVEEDOR: PASAR A UK "NOMBRE_PROVEEDOR,TELEFONO Y MAIL
RUT CONSIDERAR PASAR A NUMBER Y EL DIGITO VERIFICADOR SE PUEDE CALCULAR CON UN ALGORITMO

TABLA PRODUCTO: ESTABLECER EL LARGO DEL CAMPO PRECIO_UNITARIO O BIEN AGREGAR UN CHECK PARA ESTABLECER LIMITES

TABLA CATEGORIA, AFP, SALUD Y MEDIO PAGO: ESTABLECER SUS RESPECTIVOS NOMBRES COMO UK

TABLA VENDEDOR: PARA COMISION_VENTA, AUNQUE YA ESTÁ ETSABLECIDA UNA CK SERÍA MEJOR CONTROLAR EL FORMATO NUMBER DE (5.2) A (4.2)

TABLA EMPLEADO: PASAR RUT A NUMBER Y CALCULAR EL DV, PARA SUELDO BASE Y BONO JEFATURA AUNQUE YA ESTÁ CONTROLADA LA COMISION AUN ASI SERIA
RECOMENDABLE AGREGAR UN CHECK PARA ESTABLECER UN LIMITE O CAMBIAR FORMATO DE NUMBER(10) A NUMBER(6 o 7) dependiendo del volumen de ventas.

EXISTEN CAMPOS EN VARIAS TABLAS DE TIPO VARCHAR2 CON RANGOS EXCESIVAMENTE LARGOS DE HASTA 255 CARACTERES PARA COSAS COMO NOMBRE AFP O REGION,
LO CUAL DE MOMENTO NO ESTA CONTROLADO Y PUEDE OCASIONAR PERDIDA DE EFICIENCIA Y RECURSOS.
"*/