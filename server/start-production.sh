#!/bin/bash
# Start the server in production mode
export NODE_ENV=production

# Install production dependencies only
npm ci --only=production

# Start the server
node index.js 