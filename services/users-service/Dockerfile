```dockerfile
# Stage 1: Build the application
# Use a Node.js LTS base image with Alpine for a smaller build environment.
# This stage installs all development and production dependencies, and then builds the NestJS application.
FROM node:20-alpine AS builder

# Set the working directory inside the container for all subsequent commands.
WORKDIR /app

# Copy package.json and package-lock.json (or yarn.lock if used) first.
# This allows Docker to cache the npm install step. If only source code changes,
# this layer remains valid, speeding up subsequent builds.
COPY package.json ./
COPY package-lock.json ./ # Assuming npm is used and package-lock.json is present for reproducible builds.

# Install all dependencies (production and dev) required for the build process.
# 'npm ci' is preferred in CI/CD environments for reproducible builds based on package-lock.json.
RUN npm ci

# Copy the rest of the application source code into the container.
COPY . .

# Build the NestJS application.
# This command typically compiles TypeScript files into JavaScript and places them in a 'dist' directory.
RUN npm run build

# Stage 2: Create the final production-ready image
# Use a minimal Node.js runtime image with Alpine for the final image to keep it small and secure.
# This image will only contain the necessary files to run the application in production.
FROM node:20-alpine AS runner

# Set the working directory for the runner stage.
WORKDIR /app

# Copy package.json to the runner stage. This is needed for the 'npm run start:prod' command.
COPY package.json ./

# Install only production dependencies in the runner stage.
# This creates a lean node_modules directory, excluding development dependencies.
RUN npm install --omit=dev

# Copy the compiled application code (typically from the 'dist' directory) from the builder stage.
COPY --from=builder /app/dist ./dist

# Expose the port on which the NestJS application will listen.
# The default port for NestJS applications is commonly 3000.
EXPOSE 3000

# Create a non-root user and group ('appuser' and 'appgroup') for enhanced security.
# Running as a non-root user is a critical security best practice.
RUN addgroup --system appgroup && adduser --system --ingroup appgroup appuser
USER appuser

# Set environment variables that are crucial for production Node.js applications.
# NODE_ENV=production optimizes Node.js runtime performance and error reporting.
ENV NODE_ENV=production

# Define the command to run the application when the container starts.
# 'npm run start:prod' is the standard NestJS command for running the production build.
CMD ["npm", "run", "start:prod"]

# Note: Ensure a '.dockerignore' file is present in the 'services/users-service' directory
# to exclude unnecessary files and folders (e.g., node_modules, .git, .vscode, logs, etc.)
# from being copied into the Docker build context.
```