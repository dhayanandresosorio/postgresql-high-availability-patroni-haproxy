# PostgreSQL High Availability - Patroni and HAProxy

Laboratorio de alta disponibilidad en PostgreSQL usando Docker, Patroni, etcd y HAProxy.

El objetivo fue montar un clúster con dos nodos PostgreSQL, un sistema de coordinación con etcd y un punto único de entrada mediante HAProxy. Después se comprobó el estado del clúster, la conexión a PostgreSQL y el comportamiento de failover al parar el nodo principal.

## Tecnologías utilizadas

- PostgreSQL
- Docker
- Docker Compose
- Patroni
- etcd
- HAProxy
- Bash
- Ubuntu

## Qué se trabaja

- Creación de un entorno PostgreSQL en alta disponibilidad.
- Uso de Patroni para gestionar leader y replica.
- Uso de etcd como sistema de coordinación del clúster.
- Uso de HAProxy como punto único de acceso.
- Comprobación del estado del clúster con `patronictl`.
- Prueba de conexión a PostgreSQL a través de HAProxy.
- Prueba de failover parando el nodo principal.
- Comprobación de recuperación del nodo parado.
- Documentación de errores y comprobaciones.

## Arquitectura del laboratorio

~~~text
Cliente
  |
  | puerto 5432
  v
HAProxy
  |
  |---------- pg-1
  |
  |---------- pg-2

Patroni gestiona el rol de cada nodo.
etcd mantiene el estado del clúster.
~~~

## Estructura del repositorio

~~~text
postgresql-high-availability-patroni-haproxy/
|-- README.md
|-- Dockerfile
|-- docker-compose.yml
|-- .gitignore
|-- .gitattributes
|-- config/
|   |-- patroni/
|   |   |-- patroni.yml
|   |-- haproxy/
|   |   |-- haproxy.cfg
|-- docs/
|   |-- memoria.md
|   |-- apuntes-originales.md
|-- img/
|   |-- 1.png
|   |-- 2.png
|-- scripts/
|   |-- check-cluster.sh
|   |-- check-haproxy.sh
|   |-- failover-test.sh
~~~

## Puesta en marcha

Levantar el entorno:

~~~bash
docker compose up -d --build
~~~

Comprobar contenedores:

~~~bash
docker compose ps
~~~

Comprobar el estado del clúster:

~~~bash
docker exec -it pg-1 patronictl -c /patroni.yml list
~~~

Acceder al panel de HAProxy:

~~~text
http://localhost:7000
~~~

Probar conexión a PostgreSQL mediante HAProxy:

~~~bash
psql -h localhost -p 5432 -U postgres_admin -d postgres
~~~

## Prueba de failover

Parar el nodo principal:

~~~bash
docker stop pg-1
~~~

Comprobar si el otro nodo pasa a ser líder:

~~~bash
docker exec -it pg-2 patronictl -c /patroni.yml list
~~~

Volver a levantar el nodo:

~~~bash
docker start pg-1
~~~

## Seguridad

Las contraseñas reales no se publican en el repositorio.

Se usan placeholders:

~~~text
CHANGE_ME_ADMIN_PASSWORD
CHANGE_ME_REPLICATION_PASSWORD
~~~

Antes de reutilizar la configuración, hay que sustituir esos valores por contraseñas locales.

## Capturas

Panel de HAProxy:

![HAProxy stats](img/1.png)

Estado del clúster / comprobaciones:

![Cluster check](img/2.png)

## Documentación

La explicación ordenada está en:

~~~text
docs/memoria.md
~~~

Los apuntes originales limpiados están en:

~~~text
docs/apuntes-originales.md
~~~
