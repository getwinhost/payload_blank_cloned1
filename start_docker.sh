#!/bin/bash

# start_docker.sh - Start all Docker services for CORE Payload template
# Note: Containers do NOT auto-start on Docker Desktop boot

set -e

BUILD_FLAG=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -b|--build)
            BUILD_FLAG=true
            shift
            ;;
        -h|--help)
            echo "Usage: ./start_docker.sh [-b|--build]"
            echo "  -b, --build  Rebuild containers before starting"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: ./start_docker.sh [-b|--build]"
            exit 1
            ;;
    esac
done

echo "🚀 Starting CORE Payload + Next.js Docker environment..."

# Check if Docker daemon is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Error: Docker daemon is not running."
    echo "   Please start Docker Desktop or run: sudo systemctl start docker"
    exit 1
fi

# Optional: Clean up old containers (uncomment if you want fresh start each time)
# echo "🧹 Cleaning up old containers..."
# docker compose down 2>/dev/null || true

# Build if requested
if [ "$BUILD_FLAG" = true ]; then
    echo "🔨 Building containers..."
    docker compose build
fi

# Start services (payload waits for postgres automatically via depends_on condition)
echo "📦 Starting services..."
docker compose up -d

# Wait for payload to be ready
echo "⏳ Waiting for Payload to be ready..."
max_attempts=30
attempt=0
while [ $attempt -lt $max_attempts ]; do
    if curl -s http://localhost:3010 > /dev/null 2>&1; then
        echo "✅ Payload is ready!"
        break
    fi
    attempt=$((attempt + 1))
    echo "   Attempt $attempt/$max_attempts..."
    sleep 2
done

if [ $attempt -eq $max_attempts ]; then
    echo "⚠️  Payload did not respond yet. Check logs: docker compose logs -f payload"
fi

# Show status
echo ""
docker compose ps

echo ""
echo "✅ All services started successfully!"
echo ""
echo "📝 Next steps:"
echo "   - Access the app: http://localhost:3010"
echo "   - Access Admin UI: http://localhost:3010/admin"
echo "   - View logs: docker compose logs -f payload"
