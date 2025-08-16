#!/bin/bash
set -e

echo "Starting workspace initialization..."

# Set workspace directory
WORKSPACE_DIR="/var/www/html/storage/workspaces/project-27/scaffold_1755324218"
cd "$WORKSPACE_DIR"

# Function to setup Laravel component
setup_laravel() {
    local dir=$1
    echo "Setting up Laravel in $dir..."
    cd "$WORKSPACE_DIR/$dir"
    
    if [ ! -f .env ]; then
        cp .env.example .env
        php artisan key:generate
    fi
    
    composer install
    php artisan migrate --force
    npm install
    npm run build
    
    chmod -R 775 storage bootstrap/cache
    chown -R www-data:www-data storage bootstrap/cache
}

# Function to setup Vue component
setup_vue() {
    local dir=$1
    echo "Setting up Vue in $dir..."
    cd "$WORKSPACE_DIR/$dir"
    npm install
    npm run build
}

# Function to setup static site
setup_static() {
    local dir=$1
    echo "Setting up static site in $dir..."
    cd "$WORKSPACE_DIR/$dir"
    if [ -f package.json ]; then
        npm install
        npm run build
    fi
}

echo "Initializing components..."

# Setup Laravel API
if [ -d "api" ]; then
    setup_laravel "api"
fi

# Setup Vue frontends
if [ -d "frontend-dashboard" ]; then
    setup_vue "frontend-dashboard"
fi

if [ -d "frontend-login" ]; then
    setup_vue "frontend-login"
fi

if [ -d "frontend-register" ]; then
    setup_vue "frontend-register"
fi

# Setup static marketing site
if [ -d "marketing-site" ]; then
    setup_static "marketing-site"
fi

echo "Setting global permissions..."
find . -type f -exec chmod 664 {} \;
find . -type d -exec chmod 775 {} \;

echo "Workspace initialization complete!"
echo "You can now start the development servers:"
echo "- Laravel API: cd api && php artisan serve"
echo "- Vue Dashboard: cd frontend-dashboard && npm run dev"
echo "- Vue Login: cd frontend-login && npm run dev"
echo "- Vue Register: cd frontend-register && npm run dev"
echo "- Marketing Site: cd marketing-site && npm run dev (if configured)"