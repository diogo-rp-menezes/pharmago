# Stage 1: Builder - Build the NestJS application
FROM node:18-alpine AS builder

# Set working directory for the builder stage
WORKDIR /app

# Copy package.json and package-lock.json (or yarn.lock) first.
# This leverages Docker's layer caching. This layer only changes when dependencies are updated.
COPY package.json ./
COPY package-lock.json ./

# Install all project dependencies (including devDependencies required for building).
# 'npm ci' ensures clean and reproducible installs by using package-lock.json.
RUN npm ci

# Copy the rest of the application source code into the builder container.
COPY . .

# Build the NestJS application.
# NestJS typically compiles TypeScript to JavaScript into a 'dist' folder.
RUN npm run build

# Remove development dependencies from node_modules.
# This significantly reduces the size of the node_modules directory and the final image.
RUN npm prune --production

# Stage 2: Runner - Create the final production image
# Using a lightweight base image for the final stage to keep the image size minimal.
FROM node:18-alpine AS runner

# Set working directory for the runner stage.
WORKDIR /app

# Create a dedicated non-root user and group for security best practices.
# Running the application as a non-root user mitigates potential security risks.
RUN addgroup --system appgroup && adduser --system --ingroup appgroup appuser
USER appuser

# Copy only the necessary files from the builder stage:
# 1. node_modules (production dependencies, pruned in the builder stage)
# 2. The compiled application (dist folder)
# 3. package.json (potentially for referencing metadata or running basic scripts)
# 4. config folder (if it contains runtime configurations outside of 'dist')
# '--chown' ensures the copied files are owned by the non-root 'appuser'.
COPY --from=builder --chown=appuser:appgroup /app/node_modules ./node_modules
COPY --from=builder --chown=appuser:appgroup /app/dist ./dist
COPY --from=builder --chown=appuser:appgroup /app/package.json ./package.json
COPY --from=builder --chown=appuser:appgroup /app/config ./config

# Expose the port on which the NestJS application will run.
# This informs Docker that the container listens on the specified network port at runtime.
EXPOSE 3000

# Set environment variables for the application.
# NODE_ENV=production optimizes Node.js performance and behavior for production.
# PORT specifies the port the application server should listen on.
ENV NODE_ENV=production
ENV PORT=3000

# Health Check: Ensure the application is up and running and responsive.
# This is crucial for Kubernetes liveness and readiness probes, allowing the orchestrator
# to determine if a container is healthy and should receive traffic.
# The `/health` endpoint must be implemented within the NestJS application (e.g., a simple GET endpoint).
HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:${PORT}/health || exit 1

# Define the command to run the application when the container starts.
# For NestJS, the entry point is typically the compiled 'main.js' file within the 'dist' directory.
CMD ["node", "dist/main"]

# Optional: Add metadata labels for better image identification and management.
# These follow Open Container Initiative (OCI) image specification.
LABEL org.opencontainers.image.source="https://github.com/pharma-go/pharma-go"
LABEL org.opencontainers.image.description="PharmaGo Catalog Service - Microservice responsible for managing product and pharmacy catalog data."
LABEL org.opencontainers.image.licenses="Apache-2.0" # Assuming a common enterprise license
LABEL org.opencontainers.image.vendor="PharmaGo Inc."
LABEL org.opencontainers.image.version="1.0.0-MVP"