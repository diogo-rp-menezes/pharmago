```dockerfile
# Dockerfile para o microsserviço orders-service (Go/Gin)
# Utiliza uma abordagem multi-stage para criar imagens de contêineres pequenas e seguras.

# --- Stage 1: Builder ---
# Esta fase é responsável por compilar o código Go.
# Usamos uma imagem Go oficial baseada em Alpine para um ambiente de build leve.
FROM golang:1.21-alpine AS builder

# Define o diretório de trabalho dentro do contêiner para esta fase.
WORKDIR /app

# Instala ferramentas necessárias para o build, como git, que pode ser exigido
# para módulos Go privados ou dependências via repositórios Git.
RUN apk add --no-cache git

# Copia os arquivos go.mod e go.sum primeiro.
# Isso permite que o Docker cache esta etapa de download de dependências
# se apenas o código-fonte mudar, acelerando builds futuros.
COPY go.mod go.sum ./

# Baixa as dependências do módulo Go.
# `go mod download` garante que todas as dependências estejam disponíveis para o build.
RUN go mod download

# Copia o restante do código-fonte da aplicação para o diretório de trabalho.
# A estrutura de pastas `cmd/`, `internal/`, `pkg/` é esperada aqui.
COPY . .

# Constrói o executável da aplicação Go.
# CGO_ENABLED=0: Desabilita cgo para criar um binário estaticamente linkado,
#                eliminando dependências externas e tornando o executável portátil.
# GOOS=linux: Compila para o sistema operacional Linux, que é o ambiente do contêiner.
# -a: Força a reconstrução de pacotes que foram construídos de forma inconsistente.
# -installsuffix cgo: Evita colisões de cache quando CGO_ENABLED é alterado.
# -ldflags "-s -w": Reduz o tamanho do binário removendo tabelas de símbolos (-s)
#                   e informações de depuração DWARF (-w).
# -o /app/bin/orders-service: Define o nome e o caminho de saída do executável compilado.
# ./cmd/orders-service: Especifica o diretório do pacote principal (main package) do serviço.
RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -ldflags "-s -w" -o /app/bin/orders-service ./cmd/orders-service

# --- Stage 2: Runner ---
# Esta fase cria a imagem final de produção, que é mínima e segura.
# Usamos uma imagem Alpine ainda mais leve para o runtime.
FROM alpine:3.18

# Instala certificados de CA. Essencial para que a aplicação possa fazer
# requisições HTTPS para outros serviços (ex: banco de dados, API Gateway, microsserviços).
RUN apk add --no-cache ca-certificates

# Cria um usuário e grupo não-root para rodar a aplicação.
# Esta é uma prática de segurança fundamental para reduzir o vetor de ataque.
# O UID/GID 65532 é comumente usado para o usuário 'nobody' em imagens Alpine.
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

# Define o diretório de trabalho para a aplicação em tempo de execução.
WORKDIR /app

# Copia o executável compilado da fase 'builder' para a imagem final.
# O nome do arquivo é mantido como orders-service.
COPY --from=builder /app/bin/orders-service /app/orders-service

# Expõe a porta que a aplicação Go escutará.
# A porta 8080 é um padrão comum para aplicações HTTP em contêineres.
EXPOSE 8080

# Define o ENTRYPOINT do contêiner.
# O executável será o ponto de entrada principal para o contêiner.
# Isso garante que o binário seja sempre executado quando o contêiner for iniciado.
ENTRYPOINT ["/app/orders-service"]

# Opcional: Você pode adicionar um CMD se o executável precisar de argumentos padrão,
# mas para um microsserviço Go simples, o ENTRYPOINT é geralmente suficiente.
# Exemplo: CMD ["--config", "/app/config.json"]
```