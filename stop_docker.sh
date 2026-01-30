#!/bin/bash

# stop_docker.sh - Stop all Docker services for CORE Payload template

set -e

REMOVE_VOLUMES=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -v|--volumes)
            REMOVE_VOLUMES=true
            shift
            ;;
        -h|--help)
            echo "Usage: ./stop_docker.sh [-v|--volumes]"
            echo "  -v, --volumes  Remove PostgreSQL data volumes (WARNING: data loss!)"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: ./stop_docker.sh [-v|--volumes]"
            exit 1
            ;;
    esac
done

echo "🛑 Stopping CORE Payload + Next.js Docker environment..."

# Stop and remove containers
if [ "$REMOVE_VOLUMES" = true ]; then
    echo "🗑️  Removing containers and volumes (ALL DATA WILL BE LOST!)..."
    docker compose down -v
else
    echo "📦 Stopping containers..."
    docker compose down
fi

# Show status
echo ""
docker compose ps -a

echo ""
if [ "$REMOVE_VOLUMES" = true ]; then
    echo "✅ All services stopped and data removed!"
else
    echo "✅ All services stopped!"
    echo ""
    echo "📝 Note: PostgreSQL data is persisted in 'pgdata' volume."
    echo "   To remove all data: ./stop_docker.sh -v"
fi
