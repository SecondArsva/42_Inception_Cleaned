NAME := inception
COMPOSE := docker compose -p $(NAME) -f srcs/docker-compose.yml

ENV_FILE := srcs/.env

# Falla si no existe el .env
ifeq (,$(wildcard $(ENV_FILE)))
$(error Missing $(ENV_FILE). Copy srcs/.env.example to srcs/.env and fill the values.)
endif

# Carga variables del .env para usarlas en Make
include $(ENV_FILE)
export

.PHONY: all build up down stop restart clean fclean purge re ps logs

all: up

build:
	$(COMPOSE) build

up:
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down --remove-orphans

stop:
	$(COMPOSE) stop

restart:
	$(COMPOSE) restart

ps:
	$(COMPOSE) ps

logs:
	$(COMPOSE) logs -f

# No borra datos persistentes
clean: down

# Limpieza docker fuerte
fclean: clean
	docker system prune -af --volumes

# Reset total (borra datos persistentes del host)
purge: fclean
	sudo rm -rf $(DATA_PATH)/mariadb/*
	sudo rm -rf $(DATA_PATH)/wordpress/*

re: fclean all
