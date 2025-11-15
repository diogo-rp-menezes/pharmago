Olá! Como mantenedor do projeto PharmaGo, fico muito feliz em ver seu interesse em contribuir. Agradeço por se voluntariar a se aprofundar em nosso ecossistema robusto e focado em conformidade.

Preparei este guia de contribuição (`CONTRIBUTING.md`) detalhado, extraído diretamente do nosso `guidelines.md`, que é a nossa fonte primária de verdade para todos os aspectos do desenvolvimento do PharmaGo.

---

# CONTRIBUTING to PharmaGo

Bem-vindo(a) ao **PharmaGo**! Estamos entusiasmados com seu interesse em contribuir para a nossa missão de construir o marketplace de farmácias líder no mercado brasileiro. Suas contribuições nos ajudam a alcançar nossos objetivos inabaláveis de segurança, confiabilidade, rastreabilidade e conformidade estrita com as regulamentações da ANVISA e a LGPD.

Este documento descreve as diretrizes para contribuir com o projeto PharmaGo. Por favor, dedique um momento para revisá-lo antes de fazer sua primeira contribuição.

## Sumário
1.  [Nossa Visão e Valores](#1-nossa-visão-e-valores)
2.  [Começando](#2-começando)
    *   [Visão Geral do Projeto](#21-visão-geral-do-projeto)
    *   [Stack Tecnológica](#22-stack-tecnológica)
    *   [Configuração do Ambiente de Desenvolvimento Local](#23-configuração-do-ambiente-de-desenvolvimento-local)
3.  [Como Contribuir](#3-como-contribuir)
    *   [Relatando Bugs](#31-relatando-bugs)
    *   [Sugerindo Melhorias](#32-sugerindo-melhorias)
    *   [Sua Primeira Contribuição de Código](#33-sua-primeira-contribuição-de-código)
    *   [Estrutura do Projeto](#34-estrutura-do-projeto)
    *   [Padrões de Qualidade de Código e Testes](#35-padrões-de-qualidade-de-código-e-testes)
        *   [Princípios de Código](#351-princípios-de-código)
        *   [Análise Estática e Formatação](#352-análise-estática-e-formatação)
        *   [Estratégia de Testes](#353-estratégia-de-testes)
    *   [Fluxo de Trabalho Git](#36-fluxo-de-trabalho-git)
        *   [Estratégia de Branches](#361-estratégia-de-branches)
        *   [Mensagens de Commit](#362-mensagens-de-commit)
    *   [Processo de Pull Request (PR)](#363-processo-de-pull-request-pr)
4.  [Documentação: Documentos Vivos](#4-documentação-documentos-vivos)
5.  [Roadmap e Direções Futuras](#5-roadmap-e-direções-futuras)
6.  [Código de Conduta](#6-código-de-conduta)
7.  [Licença](#7-licença)

---

## 1. Nossa Visão e Valores

O PharmaGo visa criar o marketplace de farmácias líder no mercado brasileiro, conectando usuários a uma vasta rede de farmácias. Nosso compromisso inabalável é com a segurança, a confiabilidade, a rastreabilidade e a conformidade estrita com todas as regulamentações da ANVISA e a LGPD.

Nossos **Valores Centrais** guiam todas as nossas decisões e implementações:
*   **Segurança e Conformidade:** Prioridade máxima na proteção de dados e aderência às normas da ANVISA e LGPD.
*   **Confiabilidade e Resiliência:** Garantia de operação ininterrupta e integridade de todas as transações.
*   **Performance e Escalabilidade:** Experiência fluida para o usuário, independentemente do volume de acessos.
*   **Transparência:** Clareza em todas as etapas do processo, tanto para usuários quanto para farmácias.
*   **Inovação:** Busca contínua por melhorias e novas funcionalidades que agreguem valor.

## 2. Começando

### 2.1. Visão Geral do Projeto

A arquitetura do PharmaGo é baseada em **Microsserviços Distribuídos**, projetada para máxima escalabilidade, resiliência, segurança e capacidade de auditoria. Isso é essencial para um ambiente de alta conformidade regulatória. Entender que cada microsserviço é independente e coeso é fundamental para a colaboração.

### 2.2. Stack Tecnológica

O PharmaGo utiliza uma stack de nível **Enterprise-Grade** para alta conformidade, performance e escalabilidade. Familiarizar-se com essas tecnologias será crucial:

*   **Frontend (Mobile):**
    *   **Framework:** `React Native` (Bare Workflow ou Expo Custom Dev Client)
    *   **Gerenciamento de Estado:** `Redux Toolkit` com `RTK Query`
    *   **Validação de Formulários:** `React Hook Form` + `Zod`
*   **Backend (API & Lógica de Negócio - Microsserviços):**
    *   **Arquitetura:** Microsserviços Distribuídos
    *   **Linguagens/Frameworks:** Abordagem `Polyglot`
        *   `Node.js` com `NestJS` (para APIs RESTful e I/O intensivo)
        *   `Go` com `Gin` (para alta performance, baixa latência)
        *   `Python` com `FastAPI` (para IA/Machine Learning)
    *   **Orquestração de Contêineres:** `Google Kubernetes Engine (GKE)`
    *   **Bancos de Dados:**
        *   **Relacional Principal:** `Google Cloud SQL for PostgreSQL` (com read replicas e multi-zona)
        *   **NoSQL (casos específicos):** `Google Cloud Firestore` / `Google Cloud Bigtable`
    *   **Mensageria:** `Google Cloud Pub/Sub` ou `Apache Kafka`
    *   **Cache:** `Google Cloud Memorystore for Redis`
    *   **Busca:** `Elasticsearch Cluster`

*   **DevOps & Infraestrutura:**
    *   **Infraestrutura como Código (IaC):** `Terraform`
    *   **CI/CD:** `Google Cloud Build` + `GKE` + `Google Artifact Registry`
    *   **Observabilidade:** `Google Cloud Logging`, `Prometheus`/`Grafana` ou `Google Cloud Monitoring`/`Datadog APM`, `OpenTelemetry`/`Jaeger` (Tracing Distribuído).

### 2.3. Configuração do Ambiente de Desenvolvimento Local

Devido à natureza de microsserviços e à diversidade de linguagens e ferramentas, a configuração do ambiente de desenvolvimento pode variar para cada serviço.

*   **Recomendamos:** Consultar os arquivos `README.md` específicos dentro de cada pasta de microsserviço (`services/`) e na pasta `apps/mobile/` para instruções detalhadas sobre como configurar e rodar o projeto localmente.
*   **Ferramentas Essenciais:** Docker, um IDE compatível com as linguagens (`VS Code` com extensões `TypeScript`, `Go`, `Python` é uma boa pedida), e as ferramentas de linha de comando para Node.js (npm/yarn), Go e Python (pip).

## 3. Como Contribuir

### 3.1. Relatando Bugs

Encontrou um bug? Ajude-nos a melhorar o PharmaGo!
1.  Verifique se o bug já não foi relatado no nosso [Issue Tracker](https://github.com/PharmaGo/pharma-go/issues) (link fictício).
2.  Se não for o caso, abra uma nova issue.
3.  Descreva o bug de forma clara e concisa, incluindo:
    *   Passos para reproduzir o comportamento.
    *   Comportamento esperado vs. comportamento atual.
    *   Qualquer mensagem de erro ou screenshot relevante.
    *   Ambiente (SO, versão do app, etc.).

### 3.2. Sugerindo Melhorias

Tem uma ideia para uma nova funcionalidade ou uma melhoria existente?
1.  Verifique se a sugestão já não foi discutida no nosso [Issue Tracker](https://github.com/PharmaGo/pharma-go/issues).
2.  Abra uma nova issue, utilizando o template de "Feature Request".
3.  Descreva sua sugestão, explicando o problema que ela resolve e como ela se alinha com a visão do PharmaGo.

### 3.3. Sua Primeira Contribuição de Código

Se você encontrou um bug ou tem uma pequena melhoria em mente, siga o fluxo de trabalho abaixo. Para contribuições maiores, é altamente recomendável discutir a ideia em uma issue primeiro para garantir que estamos alinhados.

### 3.4. Estrutura do Projeto

Nosso projeto adota um modelo híbrido com monorepo para o frontend e repositórios/pastas dedicadas para cada microsserviço no backend. Entender essa estrutura é crucial:

```
pharma-go/
├── apps/
│   └── mobile/                # Aplicação React Native (Frontend)
├── services/                  # Microsserviços Backend (cada pasta é um serviço)
│   ├── users-service/         # Microsserviço de Usuários (Node.js/NestJS)
│   ├── catalog-service/       # Microsserviço de Catálogo (Node.js/NestJS)
│   ├── orders-service/        # Microsserviço de Pedidos (Go/Gin)
│   ├── payments-service/      # Microsserviço de Pagamentos (Go/Gin)
│   └── ... (outros microsserviços)
├── infrastructure/            # Infraestrutura como Código (Terraform)
├── docs/                      # Documentação do projeto (guidelines, ADRs, runbooks)
├── .github/                   # Configurações do GitHub (workflows CI/CD, templates PR)
└── README.md                  # Visão geral do projeto e como começar
```

**Convenções de Nomenclatura:**
*   **Pastas/Arquivos:** `kebab-case` (`users-service`, `my-component.tsx`).
*   **Componentes React:** `PascalCase` (`MyComponent.tsx`).
*   **Variáveis/Funções:** `camelCase` (`userName`, `getUserProfile`).
*   **Classes/Tipos TS:** `PascalCase` (`UserEntity`, `IUserProfile`).
*   **Branches Git:** `feature/<nome-da-feature>`, `bugfix/<nome-do-bugfix>`, `hotfix/<nome-do-hotfix>`, `release/<versao>`.

### 3.5. Padrões de Qualidade de Código e Testes

A qualidade do código é fundamental para a manutenção, escalabilidade e, principalmente, para a conformidade e segurança exigidas pela ANVISA.

#### 3.5.1. Princípios de Código
Pedimos que todo o código adira aos seguintes princípios:
*   **Clean Code:** Código legível, auto-documentado e fácil de entender.
*   **SOLID:** Princípios de design de software aplicados aos microsserviços.
*   **DRY (Don't Repeat Yourself):** Evitar duplicação de lógica.
*   **KISS (Keep It Simple, Stupid):** Priorizar a simplicidade sempre que possível.

#### 3.5.2. Análise Estática e Formatação
Utilizamos ferramentas para garantir a consistência e a qualidade do código. Seu código deve passar por essas verificações:
*   **Frontend (React Native) & Backend (Node.js/NestJS):**
    *   **ESLint:** Análise estática de código com regras customizadas.
    *   **Prettier:** Formatação automática para garantir consistência.
    *   **TypeScript:** Uso estrito para tipagem forte.
*   **Backend (Go):**
    *   `gofmt`: Formatação de código Go.
    *   `golint`: Análise de estilo de código.
    *   `staticcheck`: Para encontrar bugs e problemas de performance.
*   **Backend (Python):**
    *   `Black`: Formatador de código.
    *   `Flake8`: Linter.
    *   `mypy`: Verificação de tipos estática.

#### 3.5.3. Estratégia de Testes
Todos os testes são parte dos pipelines de CI/CD e rodam automaticamente. Suas contribuições devem incluir testes apropriados:
*   **Testes Unitários:** Para testar unidades de lógica de negócio e componentes isoladamente (Jest para JS/TS, pacote `testing` para Go, `pytest` para Python).
*   **Testes de Integração:** Para testar a interação entre componentes de um mesmo serviço ou entre um serviço e suas dependências (banco de dados/message broker). **Consumer-Driven Contracts (CDC) com Pact** é essencial para microsserviços.
*   **Testes End-to-End (E2E):** Para testar fluxos completos da aplicação (Detox para mobile, Cypress/Playwright para sistemas completos).
*   **Testes de Performance e Carga:** Utilizamos `k6` para simular alto volume.
*   **Testes de Segurança:** Incluem SAST, DAST e Testes de Penetração.
*   **Testes de Conformidade ANVISA:** Testes específicos para garantir trilhas de auditoria, integridade de dados e acesso controlado, essenciais para nossa conformidade regulatória.

### 3.6. Fluxo de Trabalho Git

Adotamos uma versão adaptada do Git Flow.

#### 3.6.1. Estratégia de Branches
*   **`main`:** Contém o código em produção.
*   **`develop`:** Branch principal para o desenvolvimento contínuo.
*   **`feature/<nome-da-feature>`:** Para novas funcionalidades. Baseadas em `develop`, mergeadas em `develop` via PR.
*   **`bugfix/<nome-do-bugfix>`:** Para correções de bugs não urgentes. Baseadas em `develop`, mergeadas em `develop` via PR.
*   **`release/<versao>`:** Para preparar uma nova versão. Criadas a partir de `develop`, mergeadas em `main` e `develop`.
*   **`hotfix/<nome-do-hotfix>`:** Para correções urgentes em produção. Baseadas em `main`, mergeadas em `main` e `develop`.

#### 3.6.2. Mensagens de Commit (Conventional Commits)
Utilizamos Conventional Commits para garantir commits claros e rastreáveis.
*   **Formato:** `<type>(<scope>): <description>`
    *   **`type`**:
        *   `feat`: Nova funcionalidade
        *   `fix`: Correção de bug
        *   `docs`: Mudanças na documentação
        *   `style`: Formatação, sem mudança de código
        *   `refactor`: Refatoração de código
        *   `perf`: Melhoria de performance
        *   `test`: Adição/melhoria de testes
        *   `build`: Mudanças no build ou dependências externas
        *   `ci`: Mudanças no CI/CD
        *   `chore`: Outras mudanças que não afetam o código da aplicação
    *   **`scope`**: (Opcional) Nome do módulo ou microsserviço afetado (ex: `mobile`, `users-service`, `catalog-service`).
    *   **`description`**: Descrição concisa no imperativo.

*   **Exemplos:**
    *   `feat(mobile): Adiciona tela de detalhes do produto`
    *   `fix(orders-service): Corrige cálculo de frete para CEPs inválidos`
    *   `docs(anvisa): Atualiza seção de rastreabilidade`
    *   `chore(deps): Atualiza versão do NestJS para 9.x`

### 3.6.3. Processo de Pull Request (PR)

Seu PR é o ponto de entrada para suas contribuições serem revisadas e mergeadas.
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

## 4. Documentação: Documentos Vivos

A documentação é uma parte integrante do projeto, tão importante quanto o código. Em uma arquitetura de microsserviços complexa e um ambiente regulatório rigoroso, a documentação **NÃO É UM LUXO, É UMA NECESSIDADE**.
*   **Princípio:** A documentação deve ser versionada, revisada e atualizada com a mesma disciplina do código-fonte.
*   **Sua Responsabilidade:** Cada contribuidor é responsável por manter a documentação atualizada para as funcionalidades e microsserviços que afeta.
*   **Tipos de Documentos:**
    *   **ADRs (Architectural Decision Records):** Registram decisões arquiteturais.
    *   **READMEs de Serviços:** Detalham cada microsserviço.
    *   **Especificações OpenAPI/Swagger:** Contratos de API.
    *   **Runbooks Operacionais:** Manuais de operação e solução de problemas.
    *   **Documentação de Conformidade ANVISA:** Detalhes da estratégia de conformidade.
    *   **Diagramas de Arquitetura:** Diagramas de alto nível e detalhados.
*   **Frequência de Atualização:** A documentação deve ser atualizada *antes ou junto* com a mudança de código ou infraestrutura que a torna obsoleta. PRs que introduzam novas funcionalidades ou alterem significativamente o comportamento devem incluir atualizações de documentação como parte dos requisitos de aprovação.

## 5. Roadmap e Direções Futuras

O desenvolvimento do PharmaGo é iterativo. Compreender o nosso roadmap pode ajudar a direcionar suas contribuições:
*   **Fase 1: MVP Core:** Foco em funcionalidades essenciais (cadastro, catálogo básico, pedido, pagamento básico).
*   **Fase 2: Expansão e Refinamento:** Funcionalidades avançadas (filtros, recomendações, chat, programa de fidelidade).
*   **Fase 3: Otimização e Novos Negócios:** Expansão para novas categorias, IA/ML, automação.

Suas contribuições são bem-vindas em todas as fases, mas se alinhar com o foco atual do projeto pode acelerar a revisão e integração.

## 6. Código de Conduta

O PharmaGo se dedica a fornecer uma experiência inclusiva e acolhedora para todos. Esperamos que todos os colaboradores sigam nosso [Código de Conduta](CODE_OF_CONDUCT.md) (ainda a ser criado, mas será vinculado aqui) em todas as interações do projeto.

## 7. Licença

Ao contribuir para o PharmaGo, você concorda que suas contribuições serão licenciadas sob a licença [LICENSE.md](LICENSE.md) (ainda a ser criada, mas será vinculada aqui) do projeto.

---

Agradecemos sua colaboração e por fazer parte da comunidade PharmaGo! Juntos, construiremos uma plataforma segura, confiável e inovadora.