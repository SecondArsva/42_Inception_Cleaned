NAME := inception
COMPOSE := docker compose -p $(NAME) -f srcs/docker-compose.yml

.PHONY: all build up down stop restart clean fclean re ps logs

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

clean:
	$(COMPOSE) down -v --remove-orphans

fclean: clean
	docker system prune -af --volumes

re: fclean all

