# Image Python officielle, variante slim (leger) — meme base que l'api.
FROM python:3.12-slim

WORKDIR /app

# 1) Dependances seules d'abord : couche en cache tant que requirements.txt
#    ne change pas (rebuilds rapides).
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 2) Puis le code applicatif.
COPY app.py .

# 3) Utilisateur non root (ANSSI ARCH-05) ; home cree pour le cache
#    de streamlit (~/.streamlit).
RUN useradd --create-home --shell /usr/sbin/nologin appuser
USER appuser

EXPOSE 8501

# Streamlit ecoute sur 0.0.0.0 DANS le conteneur (sinon inaccessible) ;
# la regle "127.0.0.1 uniquement" est appliquee cote hote par le compose.
# headless=true : ne tente pas d'ouvrir de navigateur au demarrage.
CMD ["streamlit", "run", "app.py", "--server.address", "0.0.0.0", "--server.port", "8501", "--server.headless", "true"]
