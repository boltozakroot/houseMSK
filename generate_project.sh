#!/bin/bash

PROJECT_NAME="dom-aggregator"

echo "Создаём проект $PROJECT_NAME..."

mkdir -p $PROJECT_NAME/backend/app
mkdir -p $PROJECT_NAME/frontend/app/offers
mkdir -p $PROJECT_NAME/frontend/lib

cd $PROJECT_NAME

# =========================
# docker-compose.yml
# =========================
cat > docker-compose.yml <<EOF
services:
  db:
    image: postgres:16
    environment:
      POSTGRES_USER: dom
      POSTGRES_PASSWORD: dom
      POSTGRES_DB: dom
    ports:
      - "5432:5432"
    volumes:
      - pgdata:/var/lib/postgresql/data

  backend:
    build: ./backend
    environment:
      DATABASE_URL: postgresql+psycopg://dom:dom@db:5432/dom
      CORS_ORIGINS: http://localhost:3000
    depends_on:
      - db
    ports:
      - "8000:8000"
    volumes:
      - ./backend:/app

  frontend:
    build: ./frontend
    environment:
      NEXT_PUBLIC_API_BASE: http://localhost:8000
    depends_on:
      - backend
    ports:
      - "3000:3000"
    volumes:
      - ./frontend:/app
      - /app/node_modules

volumes:
  pgdata:
EOF

# =========================
# .gitignore
# =========================
cat > .gitignore <<EOF
.env
node_modules
.next
pycache
*.pyc
pgdata
EOF

# =========================
# Backend
# =========================

cat > backend/requirements.txt <<EOF
fastapi
uvicorn[standard]
SQLAlchemy
psycopg[binary]
EOF

cat > backend/Dockerfile <<EOF
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app ./app
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
EOF

cat > backend/app/main.py <<EOF
from fastapi import FastAPI

app = FastAPI()

@app.get("/health")
def health():
    return {"status": "ok"}
EOF

# =========================
# Frontend
# =========================

cat > frontend/package.json <<EOF
{
  "name": "dom-aggregator",
  "private": true,
  "scripts": {
    "dev": "next dev -p 3000",
    "build": "next build",
    "start": "next start -p 3000"
  },
  "dependencies": {
    "next": "14.2.15",
    "react": "18.3.1",
    "react-dom": "18.3.1"
  }
}
EOF

cat > frontend/Dockerfile <<EOF
FROM node:20-alpine
WORKDIR /app
COPY package.json ./
RUN npm install
COPY . .
CMD ["npm", "run", "dev"]
EOF

cat > frontend/app/page.tsx <<EOF
export default function Home() {
  return (
    <main style={{ padding: 40 }}>
      <h1>Агрегатор домов Подмосковья</h1>
      <p>MVP запущен ??</p>
    </main>
  );
}
EOF

echo "Проект создан!"