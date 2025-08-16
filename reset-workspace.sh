#!/bin/bash
set -e

WORKSPACE_DIR="/var/www/html/storage/workspaces/project-27/scaffold_1755324218"
cd "$WORKSPACE_DIR"

echo "=== Starting workspace reset ==="

# Stop any running development servers
echo "Stopping development servers..."
pkill -f "php artisan serve" || true
pkill -f "vite" || true
pkill -f "npm run dev" || true

# Laravel API cleanup
echo "Cleaning Laravel API..."
cd "$WORKSPACE_DIR/api"
php artisan cache:clear
php artisan config:clear
php artisan route:clear
php artisan view:clear
php artisan optimize:clear
rm -rf bootstrap/cache/*
rm -rf storage/framework/cache/*
rm -rf storage/framework/sessions/*
rm -rf storage/framework/views/*
rm -rf storage/logs/*.log
php artisan migrate:fresh --seed

# Frontend applications cleanup
for frontend in frontend-dashboard frontend-login frontend-register; do
    echo "Cleaning $frontend..."
    cd "$WORKSPACE_DIR/$frontend"
    rm -rf dist
    rm -rf .vite
    rm -rf node_modules/.vite
    rm -rf node_modules/.cache
    npm cache clean --force
    npm install
    npm run build
done

# Marketing site cleanup
echo "Cleaning marketing site..."
cd "$WORKSPACE_DIR/marketing-site"
rm -rf node_modules/.cache
npm cache clean --force
npm install
npm run build

# General workspace cleanup
echo "Cleaning general workspace files..."
cd "$WORKSPACE_DIR"
find . -type f -name "*.log" -exec rm -f {} +
find . -type f -name "*.cache" -exec rm -f {} +
find . -type f -name ".DS_Store" -exec rm -f {} +
find . -type f -name "Thumbs.db" -exec rm -f {} +
find . -type d -name ".temp" -exec rm -rf {} +

# Rebuild all node_modules if necessary
echo "Checking node_modules integrity..."
for dir in frontend-dashboard frontend-login frontend-register marketing-site; do
    if [ -f "$WORKSPACE_DIR/$dir/package.json" ]; then
        cd "$WORKSPACE_DIR/$dir"
        if [ ! -d "node_modules" ] || [ ! -f "node_modules/.package-lock.json" ]; then
            echo "Rebuilding node_modules in $dir..."
            rm -rf node_modules
            npm install
        fi
    fi
done

echo "=== Workspace reset complete ==="
echo "You can now start your development servers:"
echo "- API: cd api && php artisan serve"
echo "- Frontend Dashboard: cd frontend-dashboard && npm run dev"
echo "- Frontend Login: cd frontend-login && npm run dev"
echo "- Frontend Register: cd frontend-register && npm run dev"
echo "- Marketing Site: cd marketing-site && npm run dev"