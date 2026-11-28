# Image Python officielle, variante slim (leger) pour le PoC.
FROM python:3.12-slim

WORKDIR /app

# 1) On copie d'abord uniquement les dependances : Docker met cette couche
#    en cache tant que requirements.txt ne change pas (rebuilds rapides).
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 2) Puis tout le code applicatif (main.py + les modules comme llm.py).
COPY . .

EXPOSE 8000

# uvicorn ecoute sur 0.0.0.0 DANS le conteneur (sinon inaccessible).
# La regle "127.0.0.1 uniquement" est appliquee cote hote par le compose.
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
