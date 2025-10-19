#!/bin/bash

# Album API Test Script
# Usage: ./scripts/test-api.sh [host:port]

HOST=${1:-"127.0.0.1:3000"}
BASE_URL="http://${HOST}"

echo "🎵 Testing Album API at ${BASE_URL}"
echo "=================================="

# Test album index endpoint
echo "📋 Fetching all albums..."
curl -s "${BASE_URL}/album/index" | jq '.' || curl -s "${BASE_URL}/album/index"

echo -e "\n✅ Test completed!"