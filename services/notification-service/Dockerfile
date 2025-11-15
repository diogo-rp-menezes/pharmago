# Multi-stage build for a Node.js/NestJS application (Notification Service)
# This approach ensures a smaller, more secure, and efficient production image.

# --- Build Stage ---
# Use a Node.js base image with Alpine Linux for a smaller footprint
FROM node:18-alpine AS builder

# Set the working directory inside the container
WORKDIR /app

# Copy package.json and package-lock.json first to leverage Docker cache
# This step is cached as long as package files don't change
COPY package.json package-lock.json ./

# Install project dependencies
# 'npm ci' ensures clean and consistent installations as per package-lock.json
RUN npm ci --omit=dev --silent

# Copy the rest of the application source code
# Use .dockerignore to exclude unnecessary files like node_modules, .git, etc.
COPY . .

# Build the NestJS application
# This compiles TypeScript code into JavaScript in the 'dist' directory
# The 'nest build' command is typically defined in package.json scripts
RUN npm run build

# --- Production Stage ---
# Use a lean Node.js runtime image for the final production deployment
# Using the same base image (node:18-alpine) ensures compatibility
FROM node:18-alpine AS runner

# Set the working directory for the runtime
WORKDIR /app

# Create a non-root user for enhanced security
# This user will run the application process
RUN addgroup --system appgroup && adduser --system appuser --ingroup appgroup
USER appuser

# Copy only the necessary production dependencies and built application from the builder stage
# This keeps the final image small and free of development dependencies
COPY --from=builder --chown=appuser:appgroup /app/package.json ./
COPY --from=builder --chown=appuser:appgroup /app/node_modules ./node_modules
COPY --from=builder --chown=appuser:appgroup /app/dist ./dist

# Set environment variables for production
ENV NODE_ENV=production

# Expose the port on which the application will run
# NestJS applications commonly run on port 3000 by default
EXPOSE 3000

# Define the command to run the application
# This executes the compiled JavaScript code from the 'dist' folder
CMD ["node", "dist/main"]