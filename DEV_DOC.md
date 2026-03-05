# DEVELOPER DOCUMENTATION

## Environment setup

### Requirements

-   Docker
-   Docker Compose
-   Make
-   Linux environment (tested with Ubuntu)

### Project structure

    .
    ├── Makefile
    ├── README.md
    ├── secrets/
    ├── srcs/
    │   ├── docker-compose.yml
    │   └── requirements/
    │       ├── mariadb/
    │       ├── nginx/
    │       └── wordpress/

### Secrets

Before running the project, create the required secrets inside the
`secrets` directory.

Example generation:

``` bash
cd secrets

openssl rand -base64 20 > db_root_password.txt
openssl rand -base64 20 > db_password.txt
openssl rand -base64 20 > wp_admin_password.txt
openssl rand -base64 20 > wp_user_password.txt
```

These secrets are mounted inside containers under `/run/secrets`.

## Building the project

From the root directory:

``` bash
make
```

This command builds all images and launches the stack using Docker
Compose.

## Docker Compose

The infrastructure is defined in:

    srcs/docker-compose.yml

It defines: - Services - Networks - Volumes - Secrets

## Managing containers

Useful commands:

List containers:

``` bash
docker ps
```

View logs:

``` bash
docker compose -f srcs/docker-compose.yml logs
```

Stop containers:

``` bash
docker compose -f srcs/docker-compose.yml down
```

Rebuild images:

``` bash
docker compose -f srcs/docker-compose.yml build
```

## Data persistence

Data is stored using bind mounts:

    /home/<login>/data/mariadb
    /home/<login>/data/wordpress

These directories persist independently of the containers.

## Networking

All services communicate through a dedicated Docker bridge network
defined in the compose file.

Service resolution uses Docker internal DNS, allowing containers to
communicate using service names.

## Notes for development

-   Each service has its own Dockerfile.
-   Entry scripts initialize services and handle configuration.
-   WordPress installation is automated through WP‑CLI.
