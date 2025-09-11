#!/bin/bash
set -e

# 1. Création des réseaux
docker network create front-tier || true
docker network create back-tier || true

# 2. Création du volume Postgres
docker volume create db-data || true

# 3. Redis
docker run -d \
  --name redis \
  --network back-tier \
  -v $(pwd)/healthchecks:/healthchecks \
  redis:alpine

# 4. Base de données Postgres
docker run -d \
  --name db \
  --network back-tier \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  -v db-data:/var/lib/postgresql/data \
  -v $(pwd)/healthchecks:/healthchecks \
  postgres:15-alpine

# 5. Vote (frontend)
docker build -t vote:dev ./vote --target=dev

docker run -d \
  --name vote \
  --network front-tier \
  --network back-tier \
  -p 8080:80 \
  -v $(pwd)/vote:/usr/local/app \
  vote:dev

# 6. Result (dashboard)
docker build -t result ./result

docker run -d \
  --name result \
  --network front-tier \
  --network back-tier \
  -p 8081:80 \
  -p 127.0.0.1:9229:9229 \
  -v $(pwd)/result:/usr/local/app \
  result nodemon --inspect=0.0.0.0 server.js

# 7. Worker
docker build -t worker ./worker

docker run -d \
  --name worker \
  --network back-tier \
  worker

# 8. Seed (optionnel, à lancer une fois)
docker build -t seed ./seed-data

echo "Pour lancer le conteneur de seed une fois, exécute:"
echo "docker run --rm --name seed --network front-tier seed"

echo "✅ Déploiement terminé."
