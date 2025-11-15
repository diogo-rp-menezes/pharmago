```dockerfile
# Stage 1: Builder - Compile the Go application
# Using a specific version of Go (1.22) with Alpine for a smaller base build image.
# Alpine helps keep the builder image lightweight, contributing to faster build times.
FROM golang:1.22-alpine AS builder

# Set environment variables for building a statically linked binary.
# CGO_ENABLED=0 is critical to ensure the Go application doesn't link against C libraries,
# making it portable to a 'scratch' or 'distroless' base image.
# GOOS=linux and GOARCH=amd64 target the Linux operating system and AMD64 architecture,
# which are standard for most cloud environments like GKE.
ENV CGO_ENABLED=0 \
    GOOS=linux \
    GOARCH=amd64

# Set the working directory inside the container for the build stage.
# All subsequent commands will be executed relative to this directory.
WORKDIR /app

# Copy the go.mod and go.sum files first.
# This step is crucial for Docker's layer caching. If these files don't change,
# Docker can reuse the downloaded dependencies from previous builds, speeding up CI/CD.
COPY go.mod go.sum ./

# Download all necessary Go module dependencies.
# The dependencies will be downloaded into the module cache.
RUN go mod download

# Copy the entire source code of the payments-service into the working directory.
# This assumes the Dockerfile is at the root of the payments-service directory.
COPY . .

# Build the Go application.
# -o payments-service: Specifies the output executable name.
# -ldflags "-w -s": Reduces the size of the binary by omitting debug information and symbol table.
#                   This is important for creating lean production-ready images.
# ./cmd/payments-service: Specifies the path to the main package within the service.
#                         This follows the convention for Go projects where executable mains
#                         are placed under a 'cmd' directory.
RUN go build -o payments-service -ldflags="-w -s" ./cmd/payments-service

# Stage 2: Runner - Create a minimal, secure production image
# Using 'gcr.io/distroless/static' for the production image.
# Distroless images contain only your application and its runtime dependencies.
# They are extremely small and secure, as they lack shell, package manager, and other tools,
# significantly reducing the attack surface. Ideal for GKE deployments.
FROM gcr.io/distroless/static AS runner

# Set the working directory for the runtime stage.
WORKDIR /app

# Copy the compiled binary from the 'builder' stage into the 'runner' stage.
# This is the only artifact brought over, ensuring the final image is minimal.
COPY --from=builder /app/payments-service /app/payments-service

# Expose the port on which the service will listen.
# This is mainly for documentation and to inform Kubernetes that the container expects
# traffic on this port (e.g., 8080 is a common port for HTTP services).
EXPOSE 8080

# Define the entrypoint for the container.
# This command is executed when the container starts.
# It runs the compiled Go application directly.
ENTRYPOINT ["/app/payments-service"]

# Optional: If your application requires specific arguments or configuration at startup,
# you can use CMD. For instance, to pass a config file path:
# CMD ["--config", "/etc/payments-service/config.json"]
# In many cloud deployments, environment variables are preferred for configuration.
```