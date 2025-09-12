#!/bin/bash
# ==========================================================
# Script de déploiement pour reproduire le docker-stack.yml
# avec docker run (et ports distincts pour tester via navigateur)
# ==========================================================

echo "=== [1/5] Création des réseaux (si non existants) ==="
docker network create frontend || true
docker network create backend || true

echo "=== [2/5] Création du volume pour Postgres (si non existant) ==="
docker volume create db-data || true

echo "=== [3/5] Lancement des réplicas supplémentaires (avec ports) ==="

# Vote replicas avec ports différents
docker run -d \
  --name vote1 \
  --network frontend \
  -p 8082:80 \
  dockersamples/examplevotingapp_vote

docker run -d \
  --name vote2 \
  --network frontend \
  -p 8083:80 \
  dockersamples/examplevotingapp_vote

# Worker replicas (pas de ports nécessaires)
docker run -d \
  --name worker1 \
  --network frontend \
  --network backend \
  dockersamples/examplevotingapp_worker

docker run -d \
  --name worker2 \
  --network frontend \
  --network backend \
  dockersamples/examplevotingapp_worker

echo "=== [4/5] Vérification des conteneurs actifs ==="
docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"

echo "=== [5/5] Déploiement terminé ✅ ==="
echo ""
echo "Accès aux applications :"
echo " - Vote (original) : http://<IP-EC2>:8080"
echo " - Vote1 (réplica) : http://<IP-EC2>:8082"
echo " - Vote2 (réplica) : http://<IP-EC2>:8083"
echo " - Result          : http://<IP-EC2>:8081"

