FROM python:3.11-slim
WORKDIR /app

# 1. Copiamos solo lo necesario, evitando el COPY . .
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 2. En lugar de COPY . ., copiamos archivos específicos
COPY app.py .
COPY Jenkinsfile .
COPY sonar-project.properties .

# 3. Creamos un usuario no root por seguridad (SonarQube ama esto)
RUN useradd -m myuser
USER myuser

CMD ["python", "app.py"]
