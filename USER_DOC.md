# USER DOCUMENTATION

## Overview

This project deploys a small web infrastructure composed of three
services:

-   Nginx (HTTPS reverse proxy)
-   WordPress (web application)
-   MariaDB (database)

The stack runs using Docker containers and is managed through Docker
Compose.

## Starting the project

From the root directory:

``` bash
make
```

This builds and launches all services.

## Stopping the project

``` bash
make down
```

## Restarting containers

``` bash
make restart
```

## Checking running services

``` bash
make ps
```

or

``` bash
docker ps
```

## Accessing the website

Open a browser and navigate to:

    https://<login>.42.fr

WordPress administration panel:

    https://<login>.42.fr/wp-admin

## Credentials

Credentials are managed through Docker secrets stored in:

    secrets/

Files include:

-   db_root_password.txt
-   db_password.txt
-   wp_admin_password.txt
-   wp_user_password.txt

These files contain the passwords used by the services and should not be
committed to Git.

## Checking services

To verify that the services are running correctly:

``` bash
docker ps
```

To inspect logs:

``` bash
docker compose -f srcs/docker-compose.yml logs
```

## Persistent data

Project data is stored in:

    /home/<login>/data

This directory contains:

-   WordPress files
-   MariaDB database data

The data persists even if containers are removed.
