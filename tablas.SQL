CREATE TABLE sucursalVirtual (
  url    VARCHAR(200) PRIMARY KEY,
  region VARCHAR(20)  NOT NULL UNIQUE
);

CREATE TABLE oficina (
  id        NUMERIC(7) PRIMARY KEY CHECK (id > 0),
  ubicacion VARCHAR(20) NOT NULL,
  nombre    VARCHAR(20) NOT NULL,
  horario   VARCHAR(20) NOT NULL
);

CREATE TABLE propietario (
  cedula NUMERIC(12) PRIMARY KEY,
  nombre VARCHAR(50)  NOT NULL,
  celular NUMERIC(12) NOT NULL,
  correo  VARCHAR(50)  NOT NULL
    CHECK (correo LIKE '%_@_%._%')
);

CREATE TABLE vehiculo (
  placa          VARCHAR(7)   PRIMARY KEY
    CHECK (placa REGEXP '^[A-Z]{3}-[0-9]{3}$'),
  modelo         VARCHAR(50)  NOT NULL,
  fechaVencSeguro DATE        NOT NULL,
  fechaVencTecno  DATE        NOT NULL,
  cantPuestos    NUMERIC(2)   NOT NULL,
  propietario    NUMERIC(12)  NOT NULL
    REFERENCES propietario(cedula)
);

CREATE TABLE trabajador (
  cedula  NUMERIC(12) PRIMARY KEY CHECK (cedula > 0),
  nombre  VARCHAR(50)  NOT NULL,
  celular NUMERIC(12)  NOT NULL CHECK (celular > 0),
  eps     VARCHAR(25)  NOT NULL,
  correo  VARCHAR(50)
    CHECK (correo LIKE '%_@_%._%'),
  sueldo  NUMERIC(10)  NOT NULL CHECK (sueldo > 0)
);

CREATE TABLE taquillero (
  cedula  NUMERIC(12) PRIMARY KEY
    REFERENCES trabajador(cedula),
  oficina NUMERIC(7)
    REFERENCES oficina(id),
  horario VARCHAR(10) NOT NULL
    CHECK (horario IN ('diurno','nocturno'))
);

CREATE TABLE conductor (
  cedula         NUMERIC(12) PRIMARY KEY
    REFERENCES trabajador(cedula),
  fechaVencLic   DATE        NOT NULL,
  categLic       VARCHAR(2)  NOT NULL
    CHECK (categLic IN ('C1','C2','C3')),
  vehiculo       VARCHAR(7)
    REFERENCES vehiculo(placa)
);

CREATE TABLE ruta (
  id             NUMERIC(7) PRIMARY KEY CHECK (id > 0),
  origen         VARCHAR(20) NOT NULL,
  destino        VARCHAR(20) NOT NULL,
  precio         NUMERIC(7)  NOT NULL,
  rutaPrincipal  NUMERIC(7)
    REFERENCES ruta(id),
  CHECK (rutaPrincipal IS NULL OR rutaPrincipal <> id),
  UNIQUE (origen, destino)
);

CREATE TABLE pasajero (
  cedula  NUMERIC(12) PRIMARY KEY CHECK (cedula > 0),
  nombre  VARCHAR(30)  NOT NULL,
  celular NUMERIC(12)  NOT NULL CHECK (celular > 0)
);

CREATE TABLE viaje (
  codigo      NUMERIC(12) PRIMARY KEY CHECK (codigo > 0),
  fechaSalida TIMESTAMP   NOT NULL,
  conductor   NUMERIC(12)  NOT NULL
    REFERENCES conductor(cedula),
  vehiculo    VARCHAR(7)   NOT NULL
    REFERENCES vehiculo(placa),
  ruta        NUMERIC(7)   NOT NULL
    REFERENCES ruta(id)
);

CREATE TABLE tiquete (
  puesto            NUMERIC(2)    NOT NULL CHECK (puesto > 0),
  codViaje          NUMERIC(10)   NOT NULL
    REFERENCES viaje(codigo),
  pasajero          NUMERIC(12)   NOT NULL
    REFERENCES pasajero(cedula),
  taquillero        NUMERIC(12)
    REFERENCES taquillero(cedula),
  fechaEmision      DATE          NOT NULL,
  oficinaId         NUMERIC(7)
    REFERENCES oficina(id),
  sucursalVirtualId VARCHAR(200)
    REFERENCES sucursalVirtual(url),
  metodoDePago      VARCHAR(20)   NOT NULL
    CHECK (metodoDePago IN ('credito','debito','efectivo')),
  PRIMARY KEY (puesto, codViaje),

  -- XOR: o se vende en oficina (taquillero IS NOT NULL y oficinaId IS NOT NULL),
  -- o se vende en sucursal virtual (taquillero IS NULL y sucursalVirtualId IS NOT NULL)
  CHECK (
    (taquillero IS NOT NULL AND oficinaId IS NOT NULL AND sucursalVirtualId IS NULL)
    OR
    (taquillero IS NULL     AND oficinaId IS NULL     AND sucursalVirtualId IS NOT NULL)
  )
);