# Use Node 18 LTS — compatible with firebase-admin 13.x and all current dependencies.
# This matches the engines field in package.json.
FROM node:18-alpine

# Set working directory
WORKDIR /app

# Copy package files first for better layer caching
COPY package*.json ./

# Install dependencies (npm install is used instead of ci to handle lock file drift)
RUN npm install --omit=dev

# Copy source code
COPY . .

# Expose port (Render sets $PORT automatically)
EXPOSE 3000

# Start command
CMD ["node", "server.js"]
