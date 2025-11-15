# PharmaGo - Marketplace de Farmácias

## Visão Geral

O PharmaGo é um ambicioso projeto que visa criar o marketplace de farmácias líder no mercado brasileiro. Nossa plataforma conectará usuários a uma vasta rede de farmácias, facilitando a compra e entrega de medicamentos, produtos de saúde e bem-estar. Priorizamos **segurança, confiabilidade, rastreabilidade e conformidade estrita** com as regulamentações da ANVISA e LGPD.

### Missão

Democratizar o acesso a medicamentos e produtos de saúde, garantindo uma experiência de compra segura, transparente e eficiente para milhões de brasileiros, enquanto oferecemos às farmácias uma plataforma robusta para expandir seu alcance.

### Valores Essenciais

*   **Segurança e Conformidade:** Proteção de dados, aderência à ANVISA e LGPD.
*   **Confiabilidade e Resiliência:** Operação ininterrupta e integridade transacional.
*   **Performance e Escalabilidade:** Experiência fluida para o usuário em qualquer volume.
*   **Transparência:** Clareza em todas as etapas do processo.
*   **Inovação:** Melhoria contínua e novas funcionalidades.

## MVP (Produto Mínimo Viável) - Foco Inicial

A primeira fase do PharmaGo entregará as funcionalidades essenciais para um marketplace funcional:

*   **Cadastro de Usuários e Farmácias:** Gerenciamento de perfis.
*   **Catálogo Básico de Produtos:** Visualização de medicamentos e produtos.
*   **Busca Simples:** Localização de itens por nome/farmácia.
*   **Carrinho de Compras:** Adição e remoção de produtos.
*   **Gestão de Pedidos:** Realização e acompanhamento do status do pedido.
*   **Pagamento Básico:** Processamento de transações.

## Arquitetura de Ponta

O PharmaGo é construído sobre uma arquitetura de **Microsserviços Distribuídos** no **Google Cloud Platform (GCP)**, garantindo máxima escalabilidade, resiliência, segurança e capacidade de auditoria, essenciais para ambientes de alta conformidade regulatória.

### Principais Componentes da Stack:

*   **Frontend (Mobile):** **React Native** (Bare Workflow) com **Redux Toolkit + RTK Query**.
*   **Backend (Microsserviços):** Linguagens **Polyglot** (Node.js/NestJS, Go/Gin, Python/FastAPI) orquestrados por **Google Kubernetes Engine (GKE)** e **Istio Service Mesh**.
*   **Bancos de Dados:** **Google Cloud SQL for PostgreSQL** para dados transacionais críticos e **Elasticsearch** para busca de alta performance.
*   **Mensageria:** **Google Cloud Pub/Sub** para comunicação assíncrona e desacoplada entre serviços.
*   **Infraestrutura como Código (IaC):** Gerenciamento de toda a infraestrutura com **Terraform**.
*   **CI/CD:** Pipelines automatizadas com **Google Cloud Build** para builds e deploys contínuos.
*   **Observabilidade:** Monitoramento completo com Google Cloud Logging, Monitoring e OpenTelemetry/Jaeger para rastreamento distribuído.
*   **Segurança & IAM:** **Auth0** para gerenciamento de identidades, **Google Cloud Armor** (WAF/DDoS) e criptografia de ponta a ponta.

## Como Começar (Ambiente de Desenvolvimento)

Este repositório contém o código-fonte do projeto PharmaGo, incluindo a aplicação mobile, os microsserviços de backend e a infraestrutura como código.

### Pré-requisitos

Certifique-se de ter as seguintes ferramentas instaladas e configuradas:

*   Node.js (LTS) e npm/yarn
*   Go (última versão estável)
*   Python 3.9+
*   Docker Desktop
*   Google Cloud SDK (gcloud CLI)
*   Terraform CLI
*   Git

### 1. Clonar o Repositório

```bash
git clone https://github.com/PharmaGo/pharma-go.git
cd pharma-go
```

### 2. Configurar o Frontend Mobile (`apps/mobile`)

```bash
cd apps/mobile
yarn install # ou npm install
# Para rodar emulador/dispositivo
yarn start
# Siga as instruções no terminal para abrir no iOS/Android
```

### 3. Configurar os Microsserviços Backend (`services/`)

Cada microsserviço reside em sua própria pasta (`services/<nome-do-servico>`) e pode ter dependências e instruções de execução específicas. Para uma configuração completa localmente, é recomendável consultar o `README.md` individual de cada serviço e, se disponível, usar Docker Compose.

**Exemplo rápido para `users-service` (Node.js/NestJS):**

```bash
cd services/users-service
yarn install # ou npm install
yarn start:dev # Inicia o serviço em modo de desenvolvimento
```

**Nota:** Você precisará configurar as variáveis de ambiente e as conexões com os bancos de dados e message broker para cada serviço. Para desenvolvimento local, é comum usar emuladores ou instâncias locais/dev dos serviços da GCP.

### 4. Configurar a Infraestrutura (`infrastructure/`)

A infraestrutura é provisionada via Terraform. **É crucial entender o ambiente alvo antes de aplicar qualquer mudança.**

```bash
cd infrastructure
terraform init
terraform plan # Revisa as mudanças que serão aplicadas
terraform apply # Aplica as mudanças (USE COM EXTREMA CAUTELA NO AMBIENTE CERTO!)
```

## Executando Testes

Para garantir a qualidade e conformidade, todos os microsserviços e o frontend possuem testes unitários, de integração e, quando aplicável, testes E2E.

**Exemplo de execução de testes unitários:**

*   **Frontend (React Native):**
    ```bash
    cd apps/mobile
    yarn test
    ```
*   **Backend (Node.js/NestJS):**
    ```bash
    cd services/users-service
    yarn test
    ```
*   **Backend (Go/Gin):**
    ```bash
    cd services/orders-service
    go test ./...
    ```
*   **Backend (Python/FastAPI):**
    ```bash
    cd services/search-service
    pytest
    ```

Para testes de integração, E2E e performance, consulte a documentação detalhada nas pastas `docs/runbooks/` ou nos `README.md` dos serviços específicos.

## Contribuindo

O PharmaGo é um projeto colaborativo. Agradecemos todas as contribuições da comunidade!

Por favor, revise nossos [Guidelines de Desenvolvimento](docs/guidelines.md) antes de começar. Eles cobrem padrões de código, estratégias de branch (Git Flow adaptado), convenções de commit (Conventional Commits) e o processo de Pull Request.

## Segurança e Conformidade (ANVISA & LGPD)

A segurança dos dados e a conformidade regulatória são pilares fundamentais do PharmaGo. A arquitetura e os processos são projetados com defesa em profundidade, auditoria completa, rastreabilidade ponta a ponta e criptografia para atender e superar os requisitos rigorosos da ANVISA e LGPD.

Consulte `docs/anvisa-compliance.md` para detalhes específicos sobre nossa estratégia de conformidade e as medidas implementadas.