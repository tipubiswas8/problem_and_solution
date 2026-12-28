# CI/CD Setup Guide (Windows Local Development → Ubuntu VM Deployment)

## Overview

This guide demonstrates how to create a simple CI/CD pipeline using:

* **Windows PC** – Local development environment
* **GitHub** – Source code repository and GitHub Actions
* **Ubuntu Virtual Machine (VirtualBox)** – Deployment server
* **Docker** – Application runtime on the Ubuntu VM

### Workflow

```text
Developer (Windows)
        │
        │  git push
        ▼
GitHub Repository
        │
        │ GitHub Actions
        ▼
Ubuntu VM (Self-hosted Runner)
        │
        ├── git pull
        ├── docker compose up --build
        └── php artisan migrate --force
```

Whenever code is pushed to the **main** branch:

1. GitHub Actions runs automated tests.
2. If all tests pass, GitHub deploys the application to the Ubuntu VM automatically.

---

# Prerequisites

Ensure the following are installed and configured:

### Windows (Local Development)

* Git
* Docker Desktop
* VS Code (or preferred editor)
* Laravel project

### Ubuntu VM (Deployment Server)

* Ubuntu
* Docker & Docker Compose
* Git
* Laravel project
* SSH access (optional)

---

# Step 1: Install a Self-hosted GitHub Runner

On the Ubuntu VM:

```bash
cd ~
mkdir actions-runner
cd actions-runner
```

Open your GitHub repository:

```
Repository
→ Settings
→ Actions
→ Runners
→ New self-hosted runner
```

Select:

* Operating System: **Linux**
* Architecture: **x64**

GitHub will generate installation commands similar to:

```bash
curl -o actions-runner-linux-x64-xxxx.tar.gz -L <download-url>

tar xzf actions-runner-linux-x64-xxxx.tar.gz

./config.sh --url https://github.com/<username>/<repository> --token <generated-token>
```

> **Note:** The generated token is temporary. Copy and run the commands immediately.

During configuration, press **Enter** to accept the default options, or provide a custom runner name (e.g., `ubuntu-vm`).

---

# Step 2: Install the Runner as a Service

Inside the `actions-runner` directory:

```bash
sudo ./svc.sh install
sudo ./svc.sh start
```

Refresh the **GitHub → Actions → Runners** page.

The runner status should display:

```
Idle (Online)
```

This confirms the runner is ready to receive deployment jobs.

---

# Step 3: Verify the Project Repository

Ensure the deployment project is already connected to GitHub.

```bash
cd /home/sohel/tipu/projects/cicd

git status
```

Expected output:

```
On branch main
```

If the project is not a Git repository, clone it from GitHub before continuing.

---

# Step 4: Create the GitHub Actions Workflow

Create the workflow file:

```
.github/workflows/ci.yml
```

The workflow should contain two jobs:

## Test Job

Runs on GitHub-hosted runners.

Responsibilities:

* Checkout source code
* Install PHP dependencies
* Generate application key
* Run database migrations
* Execute automated tests

---

## Deploy Job

Runs on the Ubuntu VM using the self-hosted runner.

Responsibilities:

```bash
cd /home/sohel/tipu/projects/cicd

git pull origin main

docker compose down

docker compose up -d --build

docker compose exec -T php php artisan migrate --force
```

The deploy job should execute **only after the test job completes successfully**.

---

# Step 5: Push Configuration Files

Ensure the following files exist in your local project:

```
docker-compose.yml
------------------------

services:
  php:
    image: php85-cicd-image:1.0
    container_name: cicd
    volumes:
      - ./:/var/www/html
    networks: [devnet]

  nginx:
    image: myorg/nginx:latest
    container_name: nginx-ati-erp
    environment:
      SERVER_NAME: localhost
      DOCUMENT_ROOT: /var/www/html/public # public for laravel project
      PHP_UPSTREAM: php                   # service name = DNS name on devnet
    volumes:
      - ./:/var/www/html
    ports:
      - "8085:80"
    depends_on:
      - php
    networks: [devnet]

networks:
  devnet:
    external: true
    driver: bridge



.github/workflows/ci.yml
------------------------
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    services:
      mysql:
        image: mysql:8.4
        env:
          MYSQL_ROOT_PASSWORD: root123
          MYSQL_DATABASE: database_one
        ports:
          - 3351:3306
        options: --health-cmd="mysqladmin ping" --health-interval=10s --health-timeout=5s --health-retries=3
    steps:
      - uses: actions/checkout@v4
      - name: Setup PHP
        uses: shivammathur/setup-php@v2
        with:
          php-version: "8.5"
          extensions: mbstring, pdo_mysql, bcmath
      - name: Copy .env
        run: cp .env.example .env
      - name: Install dependencies
        run: composer install --prefer-dist --no-progress
      - name: Generate key
        run: php artisan key:generate
      - name: Run migrations
        run: php artisan migrate --force
        env:
          DB_CONNECTION: mysql
          DB_HOST: 127.0.0.1
          DB_PORT: 3351
          DB_DATABASE: database_one
          DB_USERNAME: root
          DB_PASSWORD: root123
      - name: Run tests
        run: php artisan test

  deploy:
    needs: test
    runs-on: self-hosted
    if: github.ref == 'refs/heads/main' && github.event_name == 'push'
    steps:
      - name: Pull latest code
        run: |
          cd /home/sohel/tipu/projects/cicd
          git pull origin main

      - name: Rebuild and restart containers
        run: |
          cd /home/sohel/tipu/projects/cicd
          docker compose down
          docker compose up -d --build

      - name: Run migrations
        run: |
          cd /home/sohel/tipu/projects/cicd
          docker compose exec -T php php artisan migrate --force


Commit and push them to GitHub.

```bash
git add docker-compose.yml .github/workflows/ci.yml

git commit -m "Add CI/CD pipeline"

git push origin main
```

---

# Step 6: Synchronize the Ubuntu VM

If the VM already contains local modifications, synchronize it once.

```bash
cd /home/sohel/tipu/projects/cicd

git stash

git pull origin main
```

This preserves local changes while updating the project from GitHub.

---

# Step 7: Test the Pipeline

Make a small change on the Windows development machine.

Example:

* Update `README.md`

Then commit and push:

```bash
git add .

git commit -m "Test CI/CD pipeline"

git push origin main
```

---

# Step 8: Monitor the Workflow

Open:

```
https://github.com/<username>/<repository>/actions
```

The workflow execution should be:

```
Push to main
        │
        ▼
Test Job (GitHub Runner)
        │
        ▼
Deploy Job (Ubuntu Self-hosted Runner)
        │
        ▼
Application Updated
```

---

# Configure Git (One-Time Setup)

If Git is not configured on the Ubuntu VM:

```bash
git config --global user.name "Md. Sohel Rana Tipu"

git config --global user.email "tipubiswas8@gmail.com"
```

---

# Deployment Flow Summary

```text
1. Develop application on Windows.

2. Commit and push changes to GitHub.

3. GitHub Actions starts automatically.

4. Test job runs on GitHub.

5. If tests pass:
      • Self-hosted runner receives the deployment job.
      • Latest code is pulled.
      • Docker containers are rebuilt.
      • Database migrations are executed.

6. Updated application is available on the Ubuntu VM.


# Benefits

* Fully automated deployment
* Automatic testing before deployment
* Consistent deployment process
* Production-like environment for learning
* No manual `git pull` or Docker commands after each push
* Easy transition to cloud servers (AWS, Azure, DigitalOcean, Google Cloud) in the future
