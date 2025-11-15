# Visão Geral da Arquitetura do PharmaGo

Este documento detalha a visão geral da arquitetura do projeto PharmaGo, um marketplace de farmácias robusto e seguro. A arquitetura é projetada para atender aos mais altos padrões de escalabilidade, resiliência, segurança e, crucialmente, conformidade com regulamentações como ANVISA e LGPD, nosso compromisso inabalável.

## 1. Visão Arquitetural

A arquitetura do PharmaGo é fundamentalmente baseada em **Microsserviços Distribuídos**. Esta escolha estratégica visa proporcionar máxima escalabilidade, resiliência, segurança e capacidade de auditoria, aspectos essenciais para operar em um ambiente de alta conformidade regulatória. Cada microsserviço é um componente independente e coeso, o que permite o desenvolvimento, deployment e escalabilidade autônomos, minimizando dependências e riscos.

## 2. Princípios Arquiteturais Chave

Nossa arquitetura é guiada pelos seguintes princípios fundamentais:

*   **Desacoplamento:** Serviços independentes para modularidade e flexibilidade.
*   **Resiliência:** Tolerância a falhas através de redundância e padrões como circuit breaker, com recuperação de desastres (DR) multi-zona/multi-região.
*   **Escalabilidade Horizontal:** Capacidade de escalar cada microsserviço independentemente para atender à demanda.
*   **Segurança por Design:** Defesa em profundidade, criptografia em trânsito e em repouso, políticas de acesso granular e auditoria contínua.
*   **Observabilidade Completa:** Monitoramento, logs, métricas e tracing distribuído para diagnósticos em tempo real.
*   **Automação:** CI/CD robusto e Infraestrutura como Código (IaC) para consistência e reprodutibilidade.
*   **Conformidade Proativa:** Componentes e processos projetados com ANVISA e LGPD em mente, garantindo trilhas de auditoria, rastreabilidade e integridade dos dados.

## 3. Diagrama Conceitual de Alto Nível

O diagrama abaixo ilustra a interação entre os principais componentes e microsserviços do PharmaGo, oferecendo uma visão macro de como o sistema opera:

```mermaid
graph TD
    A[Usuário Mobile] -- Requisições HTTP/S --> B(Google Cloud API Gateway)
    B -- Roteamento & Segurança --> C(Service Mesh: Istio)
    C --> D[Microsserviço de Usuários]
    C --> E[Microsserviço de Catálogo]
    C --> F[Microsserviço de Pedidos]
    C --> G[Microsserviço de Pagamentos]
    C --> H[Microsserviço de Notificações]
    C --> I[Microsserviço de Farmácias]
    C --> J[Microsserviço de Busca]
    J -- Consome Dados --> K[Elasticsearch Cluster]

    D -- Persistência --> L(Cloud SQL for PostgreSQL)
    E -- Persistência --> L
    F -- Persistência --> L
    G -- Persistência --> L
    H -- Persistência --> L
    I -- Persistência --> L

    L -- Cache --> M(Cloud Memorystore for Redis)

    F -- Eventos Assíncronos --> N(Cloud Pub/Sub / Kafka)
    G -- Eventos Assíncronos --> N
    H -- Eventos Assíncronos --> N
    I -- Eventos Assíncronos --> N

    N --> D
    N --> E
    N --> F
    N --> G
    N --> H
    N --> I
    N --> J

    SubGraph Infraestrutura e Observabilidade
        O[Google Kubernetes Engine - GKE]
        P[Terraform (IaC)]
        Q[Google Cloud Build (CI/CD)]
        R[Cloud Logging / Monitoring / OpenTelemetry / Datadog]
        S[Google Cloud Armor (WAF/DDoS)]
        T[Auth0 / Okta (IAM)]
        U[Google Cloud CDN]
        O --> D
        O --> E
        O --> F
        O --> G
        O --> H
        O --> I
        O --> J
        O --> K
        O --> M
        O --> N
        O -- Gerencia & Monitora --> R
        P -- Provisiona --> O
        Q -- Deploy --> O
        S -- Protege --> B
        B -- Autentica --> T
        A -- Conteúdo Estático --> U
    End
```

## 4. Stack Tecnológica em Destaque

Nossa stack tecnológica é de nível **Enterprise-Grade** e foi selecionada visando alta conformidade, performance e escalabilidade.

### 4.1. Frontend (Mobile)
*   **Framework:** **React Native** (Bare Workflow ou Expo Custom Dev Client) para flexibilidade e integração nativa profunda.
*   **Gerenciamento de Estado:** **Redux Toolkit com RTK Query** para um gerenciamento de estado previsível e performático.
*   **UI/Componentes:** Sistema de Design Proprietário para identidade visual única e consistência.

### 4.2. Backend (Microsserviços)
*   **Orquestração:** **Google Kubernetes Engine (GKE)** para gerenciamento de contêineres Docker, alta disponibilidade e escalabilidade.
*   **Polyglot:** Linguagens como **Node.js (NestJS)** para APIs I/O intensivas, **Go (Gin)** para serviços de alta performance e **Python (FastAPI)** para necessidades de IA/ML.
*   **API Gateway:** **Google Cloud API Gateway** (ou Apigee) como primeira linha de defesa, gerenciando tráfego, autenticação e segurança.
*   **Service Mesh:** **Istio** (no GKE) para gerenciamento avançado de tráfego, segurança (mTLS) e observabilidade entre microsserviços.
*   **Message Broker:** **Google Cloud Pub/Sub** (ou Apache Kafka) para comunicação assíncrona, garantindo resiliência e integridade em alta carga.
*   **Cache:** **Google Cloud Memorystore for Redis** para aceleração de leituras frequentes e redução da carga de banco de dados.

### 4.3. Bancos de Dados
*   **Relacional Principal:** **Google Cloud SQL for PostgreSQL** (com read replicas e multi-zona) para dados transacionais críticos (pedidos, usuários, inventário), com foco em alta disponibilidade e consistência. O **Google Cloud Spanner** é considerado para dados com requisitos de escala global e consistência transacional extrema.
*   **NoSQL (Casos Específicos):** **Google Cloud Firestore** para dados em tempo real e colaborativos; **Google Cloud Bigtable** para grandes volumes de dados de logs, analytics ou históricos.

### 4.4. Serviços Adicionais, DevOps e Observabilidade
*   **Autenticação & Autorização (IAM):** **Auth0 / Okta / Google Cloud Identity Platform** para gerenciamento robusto de identidades, MFA, SSO e RBAC/ABAC.
*   **Busca:** **Elasticsearch Cluster** para busca distribuída de alta performance, facets e análise de dados.
*   **Notificações:** Microsserviço dedicado, integrando **Firebase Cloud Messaging (FCM), Twilio (SMS) e SendGrid (e-mail)**.
*   **Infraestrutura como Código (IaC):** **Terraform** para gerenciamento de toda a infraestrutura GCP, garantindo reprodutibilidade e auditoria de mudanças.
*   **CI/CD:** **Google Cloud Build** + GKE + Google Artifact Registry para pipelines automatizadas de testes, builds e deployments.
*   **Observabilidade:** **Google Cloud Logging** (logs centralizados), **Prometheus + Grafana / Google Cloud Monitoring + Datadog APM** (métricas e saúde do sistema), e **OpenTelemetry / Jaeger** (tracing distribuído) para diagnósticos completos e rastreamento de requisições.
*   **Segurança:** **Google Cloud Armor** (WAF/DDoS Protection), varredura de vulnerabilidades, Google Secret Manager, auditorias e testes de penetração regulares.

## 5. Compromisso com Segurança e Conformidade (ANVISA & LGPD)

A arquitetura do PharmaGo é intrinsecamente construída com foco em segurança e conformidade, adotando uma abordagem "security and compliance by design". Isso se manifesta através de:

*   **Segurança Multicamadas:** Proteção abrangente com WAF, segmentação de rede, criptografia ponta a ponta (TLS, KMS/CMEK) e gerenciamento seguro de segredos.
*   **Auditoria Avançada:** Logs centralizados e correlacionados de *todos* os microsserviços e componentes, garantindo trilhas de auditoria imutáveis e forensicamente rastreáveis, cruciais para ANVISA.
*   **Rastreabilidade Completa:** Implementação obrigatória de Distributed Tracing para rastrear o fluxo completo de *cada* pedido, transação ou interação crítica, fundamental para auditorias regulatórias e identificação de responsabilidade.
*   **Continuidade de Negócios e Recuperação de Desastres:** Arquitetura multi-zona/multi-região, backups automatizados com RTO/RPO definidos e planos de failover testados regularmente.
*   **Conformidade de Dados:** Validação rigorosa em todas as camadas, políticas de retenção, anonimização/pseudonimização e exclusão de dados conforme LGPD. Dados sensíveis de saúde são tratados com o mais alto nível de proteção.
*   **Gerenciamento de Alterações:** Processos de CI/CD automatizados e auditáveis, assegurando que todas as mudanças no código e infraestrutura sejam rastreadas, revisadas e aprovadas *antes* do deployment.