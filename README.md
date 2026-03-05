*This project has been created as part of the 42 curriculum by
davidga2.*

# Inception

## Description

Inception is a system administration project from the 42 curriculum
focused on building a small infrastructure using Docker containers.

The goal of the project is to deploy a functional web stack composed
of: - Nginx (reverse proxy with TLS) - WordPress (PHP‑FPM application) -
MariaDB (database)

Each service runs in its own container and communicates through a Docker
network. Persistent data is stored using bind mounts so that database
and WordPress data survive container restarts.

The project is orchestrated using Docker Compose and managed through a
Makefile.

## Architecture

The stack contains three main services:

-   **Nginx**
    -   Reverse proxy
    -   TLS enabled (TLSv1.2 / TLSv1.3)
    -   Entry point of the infrastructure (port 443)
-   **WordPress**
    -   Runs with PHP‑FPM
    -   Connects to MariaDB for data storage
-   **MariaDB**
    -   Database backend for WordPress
    -   Credentials handled using Docker secrets

## Instructions

### Requirements

-   Docker
-   Docker Compose
-   Make

### Build and launch

From the root of the repository:

``` bash
make
```

This builds the images and launches the containers.

### Stop the project

``` bash
make down
```

### Rebuild everything

``` bash
make re
```

### Check running containers

``` bash
make ps
```

### View logs

``` bash
make logs
```

## Accessing the website

After starting the project, access the site using:

    https://<login>.42.fr

WordPress administration panel:

    https://<login>.42.fr/wp-admin

Credentials are generated through Docker secrets.

## Design Choices

### Virtual Machines vs Docker

Virtual machines emulate full operating systems and require significant
resources. Docker containers share the host kernel and isolate
applications using namespaces and cgroups. Containers are lighter,
faster to start, and easier to reproduce, making them suitable for
microservice architectures.

### Secrets vs Environment Variables

Environment variables can expose sensitive information through logs or
inspection commands. Docker secrets store sensitive data in files
mounted inside containers, reducing exposure and improving security.

### Docker Network vs Host Network

Docker networks isolate container communication and provide automatic
DNS resolution between services. Using host networking would remove
isolation and reduce portability.

### Docker Volumes vs Bind Mounts

Docker volumes are managed by Docker and stored internally. Bind mounts
map directories from the host filesystem directly into containers. In
this project bind mounts are used so that data persists in
`/home/<login>/data` and can be easily inspected.

## Resources

Docker documentation\
https://docs.docker.com/

Docker Compose documentation\
https://docs.docker.com/compose/

Nginx documentation\
https://nginx.org/en/docs/

MariaDB documentation\
https://mariadb.org/documentation/

WordPress documentation\
https://developer.wordpress.org/

### Use of AI

AI tools were used as assistance for: - Debugging Docker networking and
container configuration - Generating documentation structure - Reviewing
configuration issues and troubleshooting container interactions

All architectural decisions and implementation details were validated
and implemented manually.
