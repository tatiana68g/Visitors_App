#!/bin/bash
# EVMS Quick Setup Script

set -e

echo "============================================="
echo "  EVMS – Enterprise Visitor Management System"
echo "  Setup Script"
echo "============================================="

# Check Python
python3 --version || { echo "Python 3 is required"; exit 1; }

# Create virtualenv
echo ""
echo "→ Creating virtual environment..."
python3 -m venv venv
source venv/bin/activate

# Install dependencies
echo "→ Installing dependencies..."
pip install --upgrade pip -q
pip install -r requirements.txt -q
echo "  Dependencies installed."

# Copy .env
if [ ! -f .env ]; then
    cp .env.example .env
    echo "→ Created .env from .env.example"
    echo "  ⚠️  Please edit .env with your PostgreSQL credentials before continuing."
    echo ""
    read -p "Press Enter once you've configured .env..."
fi

# Create media dirs
mkdir -p media/qr_codes media/avatars media/visitors/photos visits/documents

# Migrations
echo "→ Running migrations..."
python manage.py migrate

# Seed data
echo "→ Seeding demo data..."
python manage.py seed_data

echo ""
echo "============================================="
echo "  ✅ Setup complete!"
echo ""
echo "  Start the server:"
echo "    source venv/bin/activate"
echo "    python manage.py runserver"
echo ""
echo "  Open: http://127.0.0.1:8000"
echo "  Login: admin / admin123"
echo "============================================="
