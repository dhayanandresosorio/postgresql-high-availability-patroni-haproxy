# Memoria técnica - Alta disponibilidad en PostgreSQL con Patroni y HAProxy

## 1. Punto de partida

Esta práctica consistió en montar un entorno de PostgreSQL en alta disponibilidad usando contenedores Docker.

El objetivo fue tener dos nodos PostgreSQL, uno funcionando como líder y otro como réplica. Para gestionar el clúster se usó Patroni, para coordinar el estado se usó etcd y para acceder siempre al nodo correcto se usó HAProxy.

La parte importante de la práctica fue comprobar que el sistema seguía funcionando aunque el nodo principal se detuviera.

---

## 2. Tecnologías usadas

En el laboratorio se usaron estas tecnologías:

- Docker y Docker Compose para levantar los servicios.
- PostgreSQL como sistema de base de datos.
- Patroni para gestionar el clúster y el cambio de líder.
- etcd como sistema de coordinación.
- HAProxy como punto único de acceso.
- `patronictl` para comprobar el estado del clúster.
- `psql` para probar conexión y operaciones sobre PostgreSQL.

---

## 3. Arquitectura del entorno

El entorno está formado por estos servicios:

~~~text
etcd
pg-1
pg-2
haproxy
~~~

Los nodos `pg-1` y `pg-2` ejecutan PostgreSQL con Patroni.

HAProxy escucha en el puerto `5432` y redirige las conexiones al nodo que esté actuando como líder.

También se expone el panel web de HAProxy en el puerto `7000`.

---

## 4. Dockerfile

El Dockerfile parte de una imagen de PostgreSQL y añade Patroni y las dependencias necesarias.

Archivo:

~~~text
Dockerfile
~~~

La idea es que los contenedores `pg-1` y `pg-2` arranquen ejecutando Patroni con la configuración montada en `/patroni.yml`.

---

## 5. Configuración de Patroni

La configuración principal está en:

~~~text
config/patroni/patroni.yml
~~~

En este archivo se define:

- nombre del clúster;
- conexión con etcd;
- API REST de Patroni;
- inicialización de PostgreSQL;
- usuario administrador;
- usuario de replicación;
- reglas básicas de `pg_hba`;
- parámetros principales del clúster.

Las contraseñas quedan como placeholders para no publicar datos reales.

---

## 6. Configuración de HAProxy

HAProxy se configura en:

~~~text
config/haproxy/haproxy.cfg
~~~

Tiene dos partes importantes:

- panel de estadísticas en el puerto `7000`;
- entrada PostgreSQL en el puerto `5432`.

HAProxy usa el endpoint `/primary` de Patroni para saber qué nodo es el líder.

---

## 7. Docker Compose

El archivo `docker-compose.yml` levanta todos los servicios:

- `etcd`;
- `pg-1`;
- `pg-2`;
- `haproxy`.

También crea la red interna y los volúmenes de datos de PostgreSQL.

Para arrancar el entorno:

~~~bash
docker compose up -d --build
~~~

---

## 8. Comprobación del clúster

Después de levantar los contenedores, se revisa el estado:

~~~bash
docker compose ps
~~~

Y se comprueba Patroni:

~~~bash
docker exec -it pg-1 patronictl -c /patroni.yml list
~~~

Ahí se puede ver qué nodo es líder y cuál es réplica.

---

## 9. Prueba con HAProxy

La conexión a PostgreSQL se hace a través de HAProxy:

~~~bash
psql -h localhost -p 5432 -U postgres_admin -d postgres
~~~

De esta forma, el cliente no necesita saber qué nodo es el líder en ese momento.

También se puede revisar el panel web:

~~~text
http://localhost:7000
~~~

---

## 10. Prueba de escritura

Para comprobar que la conexión funciona, se puede crear una tabla de prueba:

~~~sql
CREATE TABLE prueba_ha (
    id SERIAL PRIMARY KEY,
    mensaje TEXT
);

INSERT INTO prueba_ha (mensaje)
VALUES ('replicacion comprobada correctamente');

SELECT * FROM prueba_ha;
~~~

Esto confirma que el acceso mediante HAProxy llega al nodo principal.

---

## 11. Prueba de failover

La prueba principal consiste en parar el nodo líder:

~~~bash
docker stop pg-1
~~~

Después se comprueba el estado desde el nodo que sigue activo:

~~~bash
docker exec -it pg-2 patronictl -c /patroni.yml list
~~~

Si la configuración es correcta, `pg-2` pasa a ser el nuevo líder.

---

## 12. Recuperación del nodo parado

Después de la prueba, se vuelve a levantar el nodo detenido:

~~~bash
docker start pg-1
~~~

Patroni lo reincorpora al clúster, normalmente como réplica.

La idea es comprobar que el entorno no solo cambia de líder, sino que también puede recuperar el nodo que había fallado.

---

## 13. Qué me llevo de esta práctica

Esta práctica me sirvió para entender mejor cómo se monta un escenario de alta disponibilidad en PostgreSQL.

No fue solo levantar contenedores. También hubo que entender qué papel tenía cada servicio:

- PostgreSQL guarda los datos.
- Patroni decide qué nodo es líder.
- etcd mantiene el estado compartido del clúster.
- HAProxy da un punto único de acceso.
- Docker Compose permite levantar todo el laboratorio de forma ordenada.

La parte más importante fue comprobar el failover: parar el nodo principal y verificar que el otro nodo podía asumir el rol de líder.
