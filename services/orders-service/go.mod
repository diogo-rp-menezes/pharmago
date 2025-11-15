module github.com/pharmago/pharma-go/services/orders-service

go 1.22

require (
	cloud.google.com/go/pubsub v1.38.0
	github.com/gin-gonic/gin v1.9.1
	github.com/go-playground/validator/v10 v10.19.0
	github.com/go-redis/redis/v9 v9.5.1
	github.com/google/uuid v1.6.0
	github.com/spf13/viper v1.18.2
	go.opentelemetry.io/otel v1.24.0
	go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracegrpc v1.24.0
	go.opentelemetry.io/otel/sdk v1.24.0
	go.uber.org/zap v1.27.0
	gorm.io/driver/postgres v1.5.7
	gorm.io/gorm v1.25.8
	google.golang.org/grpc v1.62.1
)
