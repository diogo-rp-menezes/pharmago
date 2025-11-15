Com certeza! Criar um `guidelines.md` para um projeto com uma stack tão robusta e requisitos de conformidade como o PharmaGo exige detalhe e clareza. Este documento servirá como a "bíblia" para todos os desenvolvedores envolvidos.

---

# PharmaGo - Guidelines de Desenvolvimento

## 1. Visão do Projeto

O projeto **PharmaGo** visa criar o marketplace de farmácias líder no mercado brasileiro, conectando usuários a uma vasta rede de farmácias para a compra e entrega de medicamentos, produtos de saúde e bem-estar. Nosso compromisso inabalável é com a segurança, a confiabilidade, a rastreabilidade e a conformidade estrita com todas as regulamentações da ANVISA e a LGPD.

### 1.1. Missão
Democratizar o acesso a medicamentos e produtos de saúde, garantindo uma experiência de compra segura, transparente e eficiente para milhões de brasileiros, enquanto oferecemos às farmácias uma plataforma robusta para expandir seu alcance.

### 1.2. Valores Centrais
*   **Segurança e Conformidade:** Prioridade máxima na proteção de dados e aderência às normas da ANVISA e LGPD.
*   **Confiabilidade e Resiliência:** Garantiro peração ininterrupta e a integridade de todas as transações.
*   **Performance e Escalabilidade:** Uma experiência fluida para o usuário, independentemente do volume de acessos.
*   **Transparência:** Clareza em todas as etapas do processo, tanto para usuários quanto para farmácias.
*   **Inovação:** Busca contínua por melhorias e novas funcionalidades que agreguem valor.

## 2. Visão Geral da Arquitetura

A arquitetura do PharmaGo é baseada em **Microsserviços Distribuídos**, projetada para máxima escalabilidade, resiliência, segurança e capacidade de auditoria, essenciais para um ambiente de alta conformidade regulatória.

### 2.1. Princípios Arquiteturais
*   **Desacoplamento:** Cada microsserviço é independente e coeso, minimizando dependências e facilitando o desenvolvimento e deploy autônomos.
*   **Resiliência:** Tolerância a falhas através de redundância, padrões de circuit breaker e retry, com recuperação de desastres (DR) multi-zona/multi-região.
*   **Escalabilidade Horizontal:** Capacidade de escalar independentemente cada microsserviço conforme a demanda.
*   **Segurança por Design:** Defesa em profundidade, criptografia em trânsito e em repouso, políticas de acesso granular e auditoria contínua.
*   **Observabilidade Completa:** Monitoramento, logs, métricas e tracing distribuído para entender e diagnosticar o comportamento do sistema em tempo real.
*   **Automação:** CI/CD robusto e Infraestrutura como Código para garantir consistência e reprodutibilidade.
*   **Conformidade Proativa:** Todos os componentes e processos são projetados com a ANVISA e LGPD em mente, garantindo trilhas de auditoria, rastreabilidade e integridade dos dados.

### 2.2. Diagrama Conceitual (Alto Nível)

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

## 3. Stack Tecnológica Detalhada

A stack selecionada é de nível **Enterprise-Grade** e projetada para alta conformidade, performance e escalabilidade global, alinhando-se perfeitamente aos requisitos do PharmaGo e às diretrizes da ANVISA.

### 3.1. Frontend (Mobile)
*   **Framework:** **React Native (Bare Workflow ou Expo Custom Dev Client)**
    *   **Justificativa:** Oferece flexibilidade total para módulos nativos complexos, otimizações de performance específicas da plataforma e integração profunda com APIs de dispositivo, essencial para funcionalidades como leitura de QR codes para rastreabilidade de medicamentos, notificações contextuais e biometria segura.
*   **Gerenciamento de Estado:** **Redux Toolkit com RTK Query**
    *   **Justificativa:** Padrão robusto para gerenciar estados complexos, assincronia e cache de dados de forma previsível e performática em aplicações de grande porte. RTK Query simplifica drasticamente a interação com APIs.
*   **Navegação:** **React Navigation**
    *   **Justificativa:** Padrão da indústria, oferece flexibilidade para diferentes tipos de navegação e integração com deep linking.
*   **UI/Componentes:** **Sistema de Design Proprietário**
    *   **Justificativa:** Desenvolvimento de componentes UI customizados para manter uma identidade visual única, alta consistência e adaptabilidade às necessidades específicas de UX/UI do PharmaGo, inclusive para acessibilidade e conformidade visual.
*   **Validação de Formulários:** **React Hook Form + Zod**
    *   **Justificativa:** Validação de esquema robusta com inferência de tipos (TypeScript), garantindo que os dados inseridos pelos usuários (pedidos, informações de cadastro, etc.) sejam válidos *antes* de serem enviados ao backend, crucial para a integridade dos dados e conformidade.
*   **Performance Monitoring:** **Datadog RUM / New Relic Mobile**
    *   **Justificativa:** Monitoramento de performance da aplicação mobile em tempo real (Real User Monitoring), permitindo identificar gargalos, erros e problemas de experiência do usuário de forma proativa.

### 3.2. Backend (API & Lógica de Negócio - Microsserviços)
*   **Arquitetura:** **Microsserviços Distribuídos**
    *   **Justificativa:** Separação de funcionalidades em serviços independentes (ex: Serviço de Catálogo, Serviço de Usuários, Serviço de Pedidos, Serviço de Pagamentos, Serviço de Notificações, Serviço de Farmácias). Garante escalabilidade, resiliência e independência tecnológica.
*   **Linguagens/Frameworks:** **Polyglot (ex: Node.js com NestJS, Go com Gin, Python com FastAPI)**
    *   **Justificativa:**
        *   **Node.js com NestJS:** Ideal para APIs RESTful e serviços com I/O intensivo, oferecendo um framework robusto, modular e com forte suporte a TypeScript.
        *   **Go com Gin:** Perfeito para serviços de alta performance, baixa latência e processamento intensivo (ex: otimização de rotas de entrega, processamento de transações críticas).
        *   **Python com FastAPI:** Excelente para microsserviços que envolvem IA/Machine Learning (ex: recomendação de produtos, análise de fraude, processamento de linguagem natural para busca).
*   **Orquestração de Contêineres:** **Google Kubernetes Engine (GKE)**
    *   **Justificativa:** Gerenciamento e orquestração de microsserviços em contêineres Docker, oferecendo alta disponibilidade, escalabilidade automática, auto-healing e gerenciamento de recursos, essenciais para a resiliência e a capacidade de resposta a picos de demanda.
*   **API Gateway:** **Google Cloud API Gateway ou Apigee**
    *   **Justificativa:** Gerencia o tráfego de entrada para os microsserviços, aplicando autenticação, rate limiting, logging, transformação de requisições e políticas de segurança, atuando como primeira linha de defesa.
*   **Service Mesh:** **Istio (no GKE)**
    *   **Justificativa:** Para gerenciamento avançado de tráfego (roteamento inteligente, circuit breakers), segurança (mTLS entre serviços), observabilidade (métricas, logs, tracing) e resiliência entre os microsserviços, garantindo controle e auditoria granulares.
*   **Message Broker:** **Google Cloud Pub/Sub ou Apache Kafka (em GKE)**
    *   **Justificativa:** Para comunicação assíncrona e desacoplada entre microsserviços, garantindo resiliência e integridade em cenários de alta carga (ex: eventos de pedido, atualizações de estoque, sincronização de dados de farmácias). Pub/Sub para simplicidade na GCP, Kafka para controle máximo e cenários de streaming complexos.
*   **Cache:** **Google Cloud Memorystore for Redis e Memcached**
    *   **Justificativa:** Camadas de cache distribuídas para alto desempenho em leituras frequentes (ex: catálogo de produtos, perfis de usuários) e redução significativa da carga sobre os bancos de dados.

### 3.3. Bancos de Dados
*   **Relacional Principal:** **Google Cloud SQL for PostgreSQL (com read replicas e multi-zona) / Google Cloud Spanner**
    *   **Justificativa:**
        *   **PostgreSQL:** Ideal para dados transacionais críticos (pedidos, usuários, inventário), com alta disponibilidade, backups automáticos e replicação para read replicas e recuperação de desastres.
        *   **Spanner:** Considerado para dados que exigem escala global com consistência transacional forte e baixa latência, se os requisitos de escala do PostgreSQL forem superados.
*   **NoSQL (para casos específicos):** **Google Cloud Firestore / Google Cloud Bigtable**
    *   **Justificativa:**
        *   **Firestore:** Para dados em tempo real e colaborativos (ex: chat entre usuário e farmácia, notificações em tempo real).
        *   **Bigtable:** Para grandes volumes de dados de logs, analytics, históricos de pedidos ou dados de sensores, onde a baixa latência para acesso por chave é crucial.

### 3.4. Serviços Adicionais
*   **Autenticação & Autorização (IAM):** **Auth0 / Okta / Google Cloud Identity Platform**
    *   **Justificativa:** Soluções IAM de nível empresarial para gerenciamento de identidades, MFA (Autenticação Multifator), SSO (Single Sign-On), e controle de acesso baseado em função (RBAC) e atributos (ABAC), garantindo segurança e conformidade rigorosas.
*   **Busca:** **Elasticsearch Cluster (gerenciado via Google Cloud ou self-hosted em GKE)**
    *   **Justificativa:** Para busca distribuída e de alta performance, facetas avançadas, análise de dados e logs em tempo real (ex: busca de medicamentos por nome, princípio ativo, farmácia, localização).
*   **Pagamentos:** **Microsserviço de Pagamentos dedicado**
    *   **Justificativa:** Integração com múltiplos gateways de pagamento, com foco rigoroso em PCI DSS Compliance (se houver armazenamento de dados de cartão), segurança e resiliência transacional.
*   **Notificações:** **Microsserviço de Notificações (FCM, Twilio para SMS, SendGrid para e-mail)**
    *   **Justificativa:** Sistema centralizado para gerenciar e enviar notificações transacionais e de marketing, com templates, rastreamento de entrega e auditoria de mensagens.
*   **CDN:** **Google Cloud CDN**
    *   **Justificativa:** Para entrega rápida e global de conteúdo estático (imagens de produtos, assets da aplicação, etc.), melhorando a performance e a experiência do usuário.

### 3.5. DevOps & Infraestrutura
*   **Infraestrutura como Código (IaC):** **Terraform**
    *   **Justificativa:** Gerenciamento de toda a infraestrutura da GCP via código, garantindo reprodutibilidade, versionamento, auditoria de mudanças e consistência dos ambientes.
*   **CI/CD:** **Google Cloud Build + GKE + Google Artifact Registry**
    *   **Justificativa:** Pipelines de CI/CD robustas para automação de testes, builds de containers (Docker), armazenamento seguro de imagens (Artifact Registry) e deployment contínuo em GKE, com aprovações e gates de segurança.
*   **Observability (Logs, Monitoramento, Tracing):**
    *   **Logs:** **Google Cloud Logging (centralizado e correlacionado)**
        *   **Justificativa:** Agregação e análise de logs de todos os microsserviços e infraestrutura em um único local, essencial para debugging, auditoria e conformidade ANVISA.
    *   **Métricas:** **Prometheus + Grafana (em GKE) ou Google Cloud Monitoring + Datadog APM**
        *   **Justificativa:** Coleta e visualização de métricas de performance e saúde do sistema em tempo real, com dashboards personalizados para diferentes equipes.
    *   **Tracing Distribuído:** **OpenTelemetry / Jaeger (em GKE)**
        *   **Justificativa:** Rastreamento ponta a ponta de requisições através de múltiplos microsserviços, crucial para diagnosticar problemas em arquiteturas distribuídas e para auditorias de rastreabilidade (ex: jornada de um pedido).
    *   **Alertas:** **PagerDuty / Opsgenie**
        *   **Justificativa:** Gerenciamento de incidentes e escalonamento de alertas críticos, garantindo resposta rápida a falhas.
*   **Segurança:** **Google Cloud Armor (WAF/DDoS Protection), Vulnerability Scanning, Secret Manager, Auditorias de Segurança, Testes de Penetração**
    *   **Justificativa:** Estratégia de segurança multicamadas abrangente para proteger contra ataques, gerenciar segredos de forma segura e garantir a conformidade contínua.

### 3.6. Considerações ANVISA (Implementação Detalhada)
*   **Segurança Multicamadas:** Implementação de Web Application Firewalls (WAF) com Google Cloud Armor, segmentação de rede (VPC com sub-redes e regras de firewall), criptografia de ponta a ponta (TLS em trânsito, KMS/CMEK em repouso), gerenciamento de segredos com Google Secret Manager, políticas de acesso granular (IAM) e varredura contínua de vulnerabilidades (Container Scanning, Security Command Center).
*   **Auditoria Avançada:** Centralização e correlação de logs (Google Cloud Logging) de *todos* os microsserviços e componentes de infraestrutura (GKE, bancos de dados, API Gateway, Auth0), garantindo trilhas de auditoria imutáveis e forensicamente rastreáveis para conformidade regulatória. Cada ação relevante de usuário ou sistema deve gerar um log auditável.
*   **Rastreabilidade:** Implementação obrigatória de Distributed Tracing (OpenTelemetry/Jaeger) para rastrear o fluxo completo de *cada* pedido, transação ou interação crítica em *todos* os microsserviços, desde o frontend até o banco de dados. Isso permite identificar exatamente qual serviço processou qual parte de uma requisição e quando, essencial para auditorias ANVISA e LGPD.
*   **Continuidade de Negócios e Recuperação de Desastres:** Arquitetura multi-zona/multi-região no GKE, backups automáticos de banco de dados com RTO (Recovery Time Objective) e RPO (Recovery Point Objective) definidos e testados, planos de failover automatizados e exercícios regulares de recuperação de desastres.
*   **Conformidade de Dados (LGPD & ANVISA):** Validação rigorosa de dados em *todas as camadas* (frontend, API Gateway, microsserviços), com políticas de retenção, anonimização/pseudonimização e exclusão de dados conforme a LGPD. Endereços de IP, dados de geolocalização e informações de saúde sensíveis devem ser tratados com o mais alto nível de proteção.
*   **Gerenciamento de Alterações:** Processos de CI/CD automatizados e *auditáveis* para garantir que todas as mudanças no código e na infraestrutura sejam rastreadas, revisadas, aprovadas e documentadas *antes* do deployment. Ações manuais na produção são estritamente proibidas.

## 4. Estrutura de Projeto

Para gerenciar a complexidade de uma arquitetura de microsserviços e uma aplicação React Native robusta, adotaremos um modelo híbrido com monorepo para o frontend e repositórios/pastas dedicadas para cada microsserviço no backend.

### 4.1. Estrutura Geral do Repositório (`pharma-go/`)

```
pharma-go/
├── apps/
│   └── mobile/                # Aplicação React Native (Frontend)
│       ├── .expo/
│       ├── node_modules/
│       ├── src/
│       │   ├── api/           # Camada de serviços/chamadas de API (RTK Query)
│       │   ├── assets/        # Imagens, ícones, fontes
│       │   ├── components/    # Componentes UI reutilizáveis (Sistema de Design)
│       │   ├── config/        # Configurações do ambiente, constantes
│       │   ├── hooks/         # Custom hooks
│       │   ├── navigation/    # Estrutura de navegação (React Navigation)
│       │   ├── screens/       # Telas principais da aplicação
│       │   ├── store/         # Configuração Redux (slices, store)
│       │   ├── themes/        # Temas, estilos, tokens de design
│       │   ├── types/         # Definições de tipos TypeScript
│       │   └── utils/         # Funções utilitárias
│       ├── App.tsx
│       ├── app.json
│       ├── package.json
│       ├── tsconfig.json
│       └── ... (outros arquivos de configuração do Expo/RN)
├── services/                  # Microsserviços Backend (cada pasta é um serviço)
│   ├── users-service/         # Microsserviço de Usuários (Node.js/NestJS)
│   │   ├── src/
│   │   ├── config/
│   │   ├── node_modules/
│   │   ├── tests/
│   │   ├── Dockerfile
│   │   ├── package.json
│   │   └── tsconfig.json
│   ├── catalog-service/       # Microsserviço de Catálogo (Node.js/NestJS)
│   │   ├── src/
│   │   ├── config/
│   │   ├── node_modules/
│   │   ├── tests/
│   │   ├── Dockerfile
│   │   ├── package.json
│   │   └── tsconfig.json
│   ├── orders-service/        # Microsserviço de Pedidos (Go/Gin)
│   │   ├── cmd/
│   │   ├── internal/
│   │   ├── pkg/
│   │   ├── Dockerfile
│   │   ├── go.mod
│   │   └── go.sum
│   ├── payments-service/      # Microsserviço de Pagamentos (Go/Gin)
│   │   ├── ... (estrutura similar ao orders-service)
│   ├── notification-service/  # Microsserviço de Notificações (Node.js/NestJS)
│   │   ├── ...
│   ├── pharmacy-service/      # Microsserviço de Farmácias (Node.js/NestJS)
│   │   ├── ...
│   ├── search-service/        # Microsserviço de Busca (Python/FastAPI)
│   │   ├── app/
│   │   ├── tests/
│   │   ├── Dockerfile
│   │   ├── requirements.txt
│   │   └── setup.py
│   └── ... (outros microsserviços)
├── infrastructure/            # Infraestrutura como Código (Terraform)
│   ├── gke/                   # Configurações do GKE
│   ├── databases/             # Configurações de bancos de dados
│   ├── networking/            # Configurações de rede (VPC, firewalls)
│   ├── storage/               # Configurações de armazenamento (buckets)
│   ├── iam/                   # Configurações de IAM
│   └── main.tf
│   └── variables.tf
│   └── versions.tf
├── docs/                      # Documentação do projeto
│   ├── guidelines.md          # Este documento
│   ├── adrs/                  # Architectural Decision Records
│   ├── architecture-overview.md
│   ├── api-specs/             # Especificações OpenAPI/Swagger
│   ├── runbooks/              # Manuais de operação e recuperação
│   └── anvisa-compliance.md   # Detalhes da estratégia de conformidade ANVISA
├── .github/                   # Configurações do GitHub (workflows CI/CD, templates PR)
│   └── workflows/
│       ├── mobile-ci.yml
│       ├── users-service-ci.yml
│       ├── deploy-staging.yml
│       └── ...
├── .gitignore
├── .prettierrc
├── .eslintrc.js (para Node.js/TS)
├── README.md                  # Visão geral do projeto e como começar
└── package.json (root, para scripts de monorepo se necessário, ex: Lerna, Turborepo)
```

### 4.2. Convenções de Nomenclatura e Organização
*   **Pastas/Arquivos:** `kebab-case` para pastas e arquivos (`users-service`, `catalog-service`, `my-component.tsx`).
*   **Componentes React:** `PascalCase` para componentes React (`MyComponent.tsx`).
*   **Variáveis/Funções:** `camelCase` para variáveis e funções (`userName`, `getUserProfile`).
*   **Classes/Tipos TS:** `PascalCase` para classes e interfaces/tipos TypeScript (`UserEntity`, `IUserProfile`).
*   **Branches Git:** `feature/<nome-da-feature>`, `bugfix/<nome-do-bugfix>`, `hotfix/<nome-do-hotfix>`, `release/<versao>`.

## 5. Qualidade de Código e Testes

A qualidade do código é fundamental para a manutenção, escalabilidade e, principalmente, para a conformidade e segurança exigidas pela ANVISA.

### 5.1. Padrões de Código
*   **Clean Code:** Código legível, auto-documentado e fácil de entender.
*   **SOLID:** Princípios de design de software aplicados aos microsserviços.
*   **DRY (Don't Repeat Yourself):** Evitar duplicação de lógica.
*   **KISS (Keep It Simple, Stupid):** Priorizar a simplicidade sempre que possível.

### 5.2. Análise Estática e Formatação
*   **Frontend (React Native):**
    *   **ESLint:** Análise estática de código com regras customizadas e plugins para React Native/TypeScript.
    *   **Prettier:** Formatação automática para garantir consistência em todo o codebase.
    *   **TypeScript:** Uso estrito para tipagem forte, detecção precoce de erros e melhor manutenibilidade.
*   **Backend (Node.js/NestJS):**
    *   **ESLint:** Com regras para Node.js/TypeScript.
    *   **Prettier:** Formatação automática.
    *   **TypeScript:** Obrigatório.
*   **Backend (Go):**
    *   `gofmt`: Ferramenta nativa para formatação de código Go.
    *   `golint`: Análise de estilo de código.
    *   `staticcheck`: Ferramenta para encontrar bugs e problemas de performance.
*   **Backend (Python):**
    *   `Black`: Formatador de código.
    *   `Flake8`: Linter que combina PyFlakes, pycodestyle e McCabe.
    *   `mypy`: Para verificação de tipos estática.

### 5.3. Estratégias de Teste
Todos os testes devem ser parte dos pipelines de CI/CD e rodar automaticamente.
*   **Testes Unitários:**
    *   **Frontend:** Jest com React Testing Library para testar componentes e lógica isoladamente.
    *   **Backend (Node.js):** Jest para testar unidades de lógica de negócio e controllers.
    *   **Backend (Go):** Pacote `testing` nativo do Go.
    *   **Backend (Python):** `pytest`.
*   **Testes de Integração:**
    *   Testar a interação entre componentes de um mesmo serviço ou entre um serviço e seu banco de dados/message broker.
    *   **Consumer-Driven Contracts (CDC) com Pact:** Essencial para arquiteturas de microsserviços, garantindo que as mudanças em um serviço não quebrem os consumidores (outros serviços ou o frontend).
    *   `supertest` para APIs Node.js, testes HTTP Go, testes de integração Pytest.
*   **Testes End-to-End (E2E):**
    *   **Frontend (Mobile):** Detox para testar fluxos completos da aplicação no dispositivo/emulador.
    *   **Sistema Completo:** Cypress (para painel admin web, se aplicável) ou ferramentas como Playwright para simular a jornada completa do usuário através de múltiplos microsserviços, garantindo que o sistema como um todo funcione conforme o esperado.
*   **Testes de Performance e Carga:**
    *   **k6:** Para simular alto volume de requisições nos microsserviços e API Gateway, identificando gargalos e garantindo que o sistema suporte a demanda.
*   **Testes de Segurança:**
    *   **SAST (Static Application Security Testing):** Ferramentas para analisar o código-fonte em busca de vulnerabilidades de segurança (integrado ao CI/CD).
    *   **DAST (Dynamic Application Security Testing):** Testes em ambiente de execução para identificar vulnerabilidades (ex: OWASP ZAP).
    *   **Testes de Penetração:** Auditorias regulares por equipes de segurança externas para identificar e corrigir falhas.
*   **Testes de Conformidade ANVISA:**
    *   **Cenários de Auditoria:** Testes específicos para garantir que as trilhas de auditoria estejam completas, imutáveis e acessíveis.
    *   **Integridade de Dados:** Testes para verificar a validação, armazenamento e recuperação de dados críticos (medicamentos, lotes, receitas) sem alterações indevidas.
    *   **Acesso Controlado:** Testes para assegurar que as políticas de RBAC e ABAC estejam funcionando corretamente, impedindo acessos não autorizados a informações sensíveis.

## 6. Convenções

### 6.1. Estratégia de Branches (Git Flow Adaptado)
*   **`main` (produção):** Contém o código deployado em produção. Apenas `release` e `hotfix` branches podem ser mergeadas aqui.
*   **`develop` (desenvolvimento):** Branch principal para o desenvolvimento contínuo. Features são mergeadas aqui.
*   **`feature/<nome-da-feature>`:** Branches para novas funcionalidades. Devem ser baseadas em `develop` e mergeadas em `develop` via Pull Request.
*   **`bugfix/<nome-do-bugfix>`:** Branches para correções de bugs não urgentes em `develop`.
*   **`release/<versao>`:** Branches criadas a partir de `develop` para preparar uma nova versão (testes finais, docs, etc.). Mergeadas em `main` e `develop`.
*   **`hotfix/<nome-do-hotfix>`:** Branches para correções urgentes em produção. Devem ser baseadas em `main` e mergeadas em `main` e `develop`.

### 6.2. Commit Messages (Conventional Commits)
Utilizaremos Conventional Commits para garantir commits claros, rastreáveis e que facilitem a geração automática de changelogs.
*   **Formato:** `<type>(<scope>): <description>`
    *   **type:** `feat` (nova funcionalidade), `fix` (correção de bug), `docs` (documentação), `style` (formatação, sem mudança de código), `refactor` (refatoração de código), `perf` (melhora de performance), `test` (adição/melhora de testes), `build` (mudanças no build ou dependências externas), `ci` (mudanças no CI/CD), `chore` (outras mudanças que não afetam o código da aplicação).
    *   **scope:** (Opcional) Nome do módulo ou microsserviço afetado (ex: `mobile`, `users-service`, `catalog-service`).
    *   **description:** Descrição concisa no imperativo.

*   **Exemplos:**
    *   `feat(mobile): Adiciona tela de detalhes do produto`
    *   `fix(orders-service): Corrige cálculo de frete para CEPs inválidos`
    *   `docs(anvisa): Atualiza seção de rastreabilidade`
    *   `chore(deps): Atualiza versão do NestJS para 9.x`

### 6.3. Pull Requests (PRs)
*   **Requisitos:**
    *   **Título Claro:** Deve seguir as convenções de commit.
    *   **Descrição Detalhada:** Explicar o que o PR faz, por que foi feito, impacto e como testar.
    *   **Testes:** Todos os testes automatizados devem passar.
    *   **Revisão de Código (Code Review):** Mínimo de 2 aprovações de outros desenvolvedores.
    *   **Testes Manuais:** Se aplicável, descrever os passos para testes manuais.
    *   **Documentação:** Atualizar qualquer documentação afetada.
*   **Processo:**
    1.  Crie uma branch de `feature` ou `bugfix` a partir de `develop`.
    2.  Desenvolva e teste suas alterações.
    3.  Crie um PR para `develop`.
    4.  Aguarde as revisões e aprovações.
    5.  Resolva quaisquer comentários e implemente as sugestões.
    6.  Mergeie o PR (geralmente com Squash and Merge para manter um histórico limpo).

## 7. Roadmap de Desenvolvimento

O desenvolvimento do PharmaGo será iterativo e focado na entrega de valor contínua, com marcos claros e fases para garantir a qualidade e a conformidade.

*   **Fase 1: MVP Core (6-9 meses)**
    *   **Foco:** Funcionalidades essenciais do marketplace (cadastro de usuário/farmácia, catálogo básico, busca simples, carrinho, pedido, acompanhamento de pedido, pagamento básico).
    *   **Conformidade ANVISA:** Baseline de segurança, logs auditáveis para transações críticas, validação de dados de medicamentos.
    *   **Infraestrutura:** Setup inicial do GKE, CI/CD para serviços core.
*   **Fase 2: Expansão e Refinamento (9-18 meses)**
    *   **Foco:** Funcionalidades avançadas (filtros de busca, recomendações, chat com farmácia, programa de fidelidade, múltiplas opções de entrega, sistema de reviews).
    *   **Conformidade ANVISA:** Implementação completa de tracing distribuído, planos de DR testados, refinamento das políticas de retenção/anonimização de dados.
    *   **Infraestrutura:** Otimização de performance, implementação de Istio, escala de bancos de dados.
*   **Fase 3: Otimização e Novos Negócios (18+ meses)**
    *   **Foco:** Expansão para novas categorias de produtos, integração com sistemas de saúde, IA/ML para personalização, automação de processos internos.
    *   **Conformidade ANVISA:** Auditorias externas contínuas, adaptação a novas regulamentações, testes de penetração regulares.
    *   **Infraestrutura:** Exploração de Spanner, otimização de custos, adoção de novas tecnologias.

## 8. Documentos Vivos

A documentação é uma parte integrante do projeto, tão importante quanto o código. Em uma arquitetura de microsserviços complexa e um ambiente regulatório rigoroso, a documentação **NÃO É UM LUXO, É UMA NECESSIDADE**. Adotaremos a filosofia de "Documentos Vivos".

### 8.1. Princípio
*   **Documentação como Código:** A documentação deve ser versionada, revisada e atualizada com a mesma disciplina do código-fonte.
*   **Propriedade da Equipe:** Cada equipe/desenvolvedor é responsável pela documentação das funcionalidades e microsserviços pelos quais é responsável.

### 8.2. Tipos de Documentos Vivos
*   **ADRs (Architectural Decision Records):**
    *   Registram decisões arquiteturais significativas, o contexto, as opções consideradas e as consequências. Essencial para entender "por que" certas escolhas foram feitas, especialmente em um ambiente polyglot e de microsserviços.
    *   Formato: Arquivos Markdown na pasta `docs/adrs/`.
*   **READMEs de Serviços:**
    *   Cada microsserviço deve ter um `README.md` detalhado explicando sua funcionalidade, como rodar localmente, endpoints principais, dependências e links para documentação mais específica (ex: OpenAPI/Swagger).
*   **Especificações OpenAPI/Swagger:**
    *   Todos os microsserviços que expõem APIs devem ter suas especificações OpenAPI geradas e mantidas atualizadas. Elas servem como contrato entre serviços e com o frontend.
    *   Geradas automaticamente a partir do código ou como parte do pipeline de CI.
*   **Runbooks Operacionais:**
    *   Manuais detalhados sobre como operar, monitorar e solucionar problemas de cada microsserviço e do sistema como um todo. Incluem procedimentos de deploy, rollback, recuperação de desastres e cenários de falha.
    *   Local: `docs/runbooks/`.
*   **Documentação de Conformidade ANVISA:**
    *   Um documento dedicado (`docs/anvisa-compliance.md`) detalhando as estratégias, implementações e evidências de conformidade para cada requisito relevante da ANVISA (segurança, rastreabilidade, auditoria, etc.).
*   **Diagramas de Arquitetura:**
    *   Diagramas de alto nível e detalhados (ex: C4 model) devem ser mantidos atualizados na pasta `docs/architecture/` ou via ferramentas como Mermaid (integrado a Markdown) para facilitar a renderização e o versionamento.

### 8.3. Frequência de Atualização
*   A documentação deve ser atualizada *antes ou junto* com a mudança de código ou infraestrutura que a torna obsoleta.
*   PRs que introduzam novas funcionalidades ou alterem significativamente o comportamento devem incluir atualizações de documentação como parte dos requisitos de aprovação.
*   Revisões periódicas (trimestrais/semestrais) de toda a documentação serão realizadas para garantir sua precisão e relevância.

---

Este `guidelines.md` é um documento vivo e será atualizado conforme o projeto evolui. Todos os membros da equipe são encorajados a contribuir com melhorias e sugestões. O sucesso do PharmaGo depende da colaboração, disciplina e adesão a estes princípios.