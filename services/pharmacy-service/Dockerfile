# Stage 1: Builder - Build the NestJS application
FROM node:lts-alpine AS builder

# Define the working directory inside the container for the builder stage
WORKDIR /app

# Copy package.json and package-lock.json (or yarn.lock) first.
# This leverages Docker's layer caching. If only source code changes,
# dependency installation layer won't be rebuilt, speeding up builds.
COPY package*.json ./

# Install project dependencies.
# Using 'npm ci' for reproducible builds, especially important in CI/CD environments.
RUN npm ci

# Copy the rest of the application source code into the working directory.
# This includes src/, config/, tsconfig.json, nest-cli.json, etc.
COPY . .

# Build the NestJS application. This compiles TypeScript into JavaScript.
# The compiled output is typically placed in a 'dist' directory.
RUN npm run build

# Stage 2: Production - Create a lean, production-ready image
FROM node:lts-alpine AS production

# Define the working directory inside the container for the production stage
WORKDIR /app

# Create a dedicated non-root user and group for enhanced security.
# Using specific UID/GID for consistency across environments.
# The 'node' user in official Node.js Alpine images typically has UID 1000.
# We'll create 'appuser' with UID 1001 to avoid potential conflicts and be explicit.
RUN addgroup --system --gid 1001 appgroup && adduser --system --uid 1001 --ingroup appgroup appuser

# Copy only the production dependencies from package.json and install them.
# This ensures that development dependencies are not included in the final image,
# reducing the image size and potential attack surface.
COPY package*.json ./
RUN npm ci --only=production

# Copy only the compiled application code (from 'dist' folder)
# and the node_modules from the builder stage.
COPY --from=builder /app/dist ./dist

# Ensure the compiled application and node_modules directories are owned
# by the newly created non-root user, 'appuser'.
RUN chown -R appuser:appgroup /app/dist \
    && chown -R appuser:appgroup /app/node_modules

# Set environment variables for the production environment.
# This informs the Node.js application that it's running in production mode.
ENV NODE_ENV production

# Expose the port on which the application listens.
# NestJS applications typically listen on port 3000 by default.
EXPOSE 3000

# Switch to the non-root user 'appuser'.
# Running as a non-root user significantly improves container security.
USER appuser

# Define the command to run the application.
# The entry point for a compiled NestJS application is usually 'dist/main.js'.
CMD ["node", "dist/main.js"]