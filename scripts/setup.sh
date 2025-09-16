#!/bin/bash

# Setup script for form application
# This script sets up the development environment

set -e

echo "🔧 Setting up development environment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check for required tools
check_requirements() {
    print_status "Checking requirements..."
    
    # Check Node.js
    if ! command -v node &> /dev/null; then
        print_error "Node.js is not installed. Please install Node.js 18+ and try again."
        exit 1
    fi
    
    # Check npm
    if ! command -v npm &> /dev/null; then
        print_error "npm is not installed. Please install npm and try again."
        exit 1
    fi
    
    # Check Python
    if ! command -v python3 &> /dev/null; then
        print_error "Python 3 is not installed. Please install Python 3.9+ and try again."
        exit 1
    fi
    
    # Check pip
    if ! command -v pip3 &> /dev/null; then
        print_error "pip3 is not installed. Please install pip3 and try again."
        exit 1
    fi
    
    # Check Docker
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker and try again."
        exit 1
    fi
    
    # Check docker-compose
    if ! command -v docker-compose &> /dev/null; then
        print_error "docker-compose is not installed. Please install docker-compose and try again."
        exit 1
    fi
    
    print_status "✅ All requirements met!"
}

# Setup frontend
setup_frontend() {
    print_status "Setting up frontend..."
    cd frontend
    
    if [ ! -d "node_modules" ]; then
        print_status "Installing frontend dependencies..."
        npm install
    else
        print_status "Frontend dependencies already installed."
    fi
    
    # Install Tailwind CSS PostCSS configuration
    if [ ! -f "postcss.config.js" ]; then
        print_status "Creating PostCSS configuration..."
        cat > postcss.config.js << EOF
module.exports = {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
}
EOF
    fi
    
    cd ..
    print_status "✅ Frontend setup complete!"
}

# Setup backend
setup_backend() {
    print_status "Setting up backend..."
    cd backend
    
    # Create virtual environment if it doesn't exist
    if [ ! -d "venv" ]; then
        print_status "Creating Python virtual environment..."
        python3 -m venv venv
    fi
    
    # Activate virtual environment and install dependencies
    print_status "Installing backend dependencies..."
    source venv/bin/activate
    pip install -r requirements.txt
    deactivate
    
    cd ..
    print_status "✅ Backend setup complete!"
}

# Setup test environment
setup_tests() {
    print_status "Setting up test environment..."
    cd tests
    
    if [ ! -d "node_modules" ]; then
        print_status "Installing test dependencies..."
        npm install
        npx playwright install
    else
        print_status "Test dependencies already installed."
    fi
    
    cd ..
    print_status "✅ Test setup complete!"
}

# Create environment files
create_env_files() {
    print_status "Creating environment files..."
    
    # Backend .env file
    if [ ! -f "backend/.env" ]; then
        cat > backend/.env << EOF
DATABASE_URL=mysql://user:password@localhost:3306/formdb
FLASK_ENV=development
FLASK_APP=app.py
EOF
        print_status "Created backend/.env"
    fi
    
    print_status "✅ Environment files created!"
}

# Make scripts executable
make_scripts_executable() {
    print_status "Making scripts executable..."
    chmod +x scripts/deploy.sh
    chmod +x scripts/setup.sh
    print_status "✅ Scripts are now executable!"
}

# Navigate to project root
cd "$(dirname "$0")/.."

# Run setup steps
check_requirements
setup_frontend
setup_backend
setup_tests
create_env_files
make_scripts_executable

print_status "🎉 Setup completed successfully!"
print_status ""
print_status "Next steps:"
print_status "1. Start the development environment:"
print_status "   docker-compose -f docker/docker-compose.yml up"
print_status ""
print_status "2. Run tests:"
print_status "   cd tests && npm test"
print_status ""
print_status "3. Deploy to production:"
print_status "   ./scripts/deploy.sh"