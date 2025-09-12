cat > README.md << 'EOF'
# Example Voting App - Déploiement en mode impératif avec `docker run`

Ce projet est une mise en œuvre de l’**application Example Voting App** sans `docker-compose` ni `docker swarm`.  
Toutes les étapes sont réalisées uniquement avec des commandes `docker run`.

---

## 📌 Architecture
- **Redis** : file d’attente des votes (mémoire temporaire).
- **PostgreSQL** : base de données persistante pour stocker les résultats.
- **Vote App** : interface utilisateur pour voter (frontend).
- **Result App** : interface de visualisation des résultats.
- **Workers** : services qui transfèrent les votes de Redis vers PostgreSQL.

---

## 🚀 Étapes de déploiement

### 1. Créer les réseaux
\`\`\`bash
docker network create frontend
docker network create backend
\`\`\`

### 2. Lancer Redis
\`\`\`bash
docker run -d \
  --name redis \
  --network frontend \
  redis:alpine
\`\`\`

### 3. Lancer PostgreSQL
\`\`\`bash
docker volume create db-data

docker run -d \
  --name db \
  --network backend \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  -v db-data:/var/lib/postgresql/data \
  postgres:15-alpine
\`\`\`

### 4. Lancer l’application Vote (2 conteneurs)
\`\`\`bash
docker run -d \
  --name vote1 \
  --network frontend \
  -p 8080:80 \
  dockersamples/examplevotingapp_vote

docker run -d \
  --name vote2 \
  --network frontend \
  dockersamples/examplevotingapp_vote
\`\`\`

> ⚠️ Seul \`vote1\` expose le port **8080**.  
> \`vote2\` tourne en interne mais n’est pas accessible directement depuis l’extérieur.

### 5. Lancer l’application Result
\`\`\`bash
docker run -d \
  --name result \
  --network backend \
  -p 8081:80 \
  dockersamples/examplevotingapp_result
\`\`\`

### 6. Lancer les Workers (2 conteneurs reliés aux deux réseaux)
\`\`\`bash
docker run -d --name worker1 --network frontend dockersamples/examplevotingapp_worker
docker network connect backend worker1

docker run -d --name worker2 --network frontend dockersamples/examplevotingapp_worker
docker network connect backend worker2
\`\`\`

---

## 🌍 Accès aux applications
- **Vote App** : [http://localhost:8080](http://localhost:8080)  
- **Result App** : [http://localhost:8081](http://localhost:8081)  

---

## 🧹 Nettoyage
Pour arrêter et supprimer tous les conteneurs :
\`\`\`bash
docker rm -f redis db vote1 vote2 result worker1 worker2
\`\`\`

Pour supprimer les réseaux :
\`\`\`bash
docker network rm frontend backend
\`\`\`

Pour supprimer le volume de la base :
\`\`\`bash
docker volume rm db-data
\`\`\`

---
✍️ Auteur : **SEKANLIN Principe**
EOF
git add README.md && git commit -m "Ajout du README.md avec commandes docker run" && git push origin main

