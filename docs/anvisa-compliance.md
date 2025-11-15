# PharmaGo - Estratégia de Conformidade com a ANVISA

Este documento detalha a abordagem e as implementações técnicas do projeto PharmaGo para garantir a conformidade estrita com as regulamentações da ANVISA, bem como com a LGPD e outras normas aplicáveis a softwares de saúde e e-commerce de medicamentos. Nossa estratégia é construída sobre os princípios de segurança por design, rastreabilidade completa e auditoria proativa.

## 1. Princípios Fundamentais

*   **Segurança por Design:** Todas as camadas da arquitetura são projetadas com a segurança em mente, desde o desenvolvimento até o deploy e a operação.
*   **Transparência e Rastreabilidade:** Todas as operações críticas são registradas e auditáveis, permitindo a reconstrução de qualquer evento no sistema.
*   **Integridade dos Dados:** Medidas robustas para garantir que os dados sensíveis (especialmente os relacionados a medicamentos, prescrições e saúde do usuário) não sejam alterados, perdidos ou acessados indevidamente.
*   **Resiliência e Continuidade:** O sistema é construído para operar continuamente, minimizando o tempo de inatividade e garantindo a disponibilidade de serviços essenciais.
*   **Auditoria Contínua:** Mecanismos de auditoria são intrínsecos ao sistema, fornecendo logs imutáveis e correlacionados.

## 2. Segurança Multicamadas (Defesa em Profundidade)

A segurança é implementada em múltiplas camadas para proteger o PharmaGo contra uma variedade de ameaças, alinhando-se aos requisitos da ANVISA para sistemas que lidam com produtos de saúde.

### 2.1. Proteção de Borda e Rede
*   **Google Cloud API Gateway:** Atua como primeira linha de defesa, aplicando autenticação, autorização e rate limiting antes que as requisições cheguem aos microsserviços.
*   **Google Cloud Armor (WAF/DDoS Protection):** Proteção contra ataques DDoS e explorações de vulnerabilidades comuns da web (OWASP Top 10) no nível de borda, antes mesmo de atingir o API Gateway.
*   **Segmentação de Rede (VPC e Firewall Rules):** O Google Cloud VPC é configurado com sub-redes e regras de firewall granulares, isolando microsserviços e bancos de dados. A comunicação entre esses componentes é estritamente controlada.
*   **mTLS com Istio:** Dentro do cluster GKE, o Istio garante que toda a comunicação entre microsserviços seja criptografada e autenticada via mTLS (mutual TLS), prevenindo ataques "man-in-the-middle" e garantindo que apenas serviços autorizados possam se comunicar.

### 2.2. Criptografia de Dados
*   **Dados em Trânsito (In-transit Encryption):**
    *   Todas as comunicações externas (usuário-aplicação, aplicação-API Gateway) utilizam TLS 1.2+ (HTTPS) com certificados robustos.
    *   Comunicações internas entre microsserviços são protegidas por mTLS via Istio.
    *   Conexões a bancos de dados e message brokers são sempre criptografadas via TLS.
*   **Dados em Repouso (At-rest Encryption):**
    *   Todos os dados armazenados em Google Cloud SQL (PostgreSQL), Cloud Memorystore (Redis), Elasticsearch, Cloud Pub/Sub e Cloud Storage são criptografados por padrão com chaves gerenciadas pelo Google (CMK).
    *   Para dados extremamente sensíveis, podemos optar por CMEK (Customer-Managed Encryption Keys) utilizando o Google Cloud KMS, oferecendo controle adicional sobre as chaves de criptografia.

### 2.3. Gerenciamento de Acesso e Identidade (IAM)
*   **Auth0 / Okta / Google Cloud Identity Platform:** Soluções IAM empresariais para autenticação e autorização de usuários e farmácias.
    *   **MFA (Multi-Factor Authentication):** Obrigatório para acesso de administradores e farmácias. Recomendado para usuários finais.
    *   **SSO (Single Sign-On):** Para uma experiência de usuário e farmácia fluida e segura.
    *   **RBAC (Role-Based Access Control) e ABAC (Attribute-Based Access Control):** Implementação granular de políticas de acesso para garantir que cada usuário e sistema acesse apenas os recursos e dados necessários para suas funções. Ex: Um farmacêutico só pode gerenciar o estoque de sua própria farmácia.

### 2.4. Gerenciamento de Segredos
*   **Google Secret Manager:** Todas as credenciais de API, chaves de criptografia, senhas de banco de dados e outros segredos são armazenados e gerenciados de forma segura no Google Secret Manager, com acesso estritamente controlado por IAM.
    *   Acesso aos segredos é feito em tempo de execução pelos microsserviços, evitando o hardcoding em código-fonte ou variáveis de ambiente expostas.

### 2.5. Varredura e Testes de Vulnerabilidade
*   **Container Scanning:** Imagens Docker são automaticamente escaneadas em busca de vulnerabilidades conhecidas (CVEs) durante o processo de CI/CD.
*   **Google Cloud Security Command Center:** Oferece visibilidade centralizada sobre a postura de segurança na GCP, identificando configurações incorretas, vulnerabilidades e ameaças.
*   **SAST (Static Application Security Testing):** Ferramentas de análise de código estático são integradas aos pipelines de CI para identificar padrões de código vulneráveis antes do deploy.
*   **DAST (Dynamic Application Security Testing):** Testes em ambientes de execução (staging/produção) para identificar vulnerabilidades que só se manifestam em tempo de execução (ex: injeção SQL, XSS).
*   **Testes de Penetração e Auditorias de Segurança:** Auditorias regulares por equipes de segurança externas para identificar e corrigir falhas de segurança de alto nível.

## 3. Auditoria Avançada e Trilha de Auditoria Imutável

A capacidade de auditar todas as ações e eventos no sistema é um pilar da conformidade com a ANVISA.

### 3.1. Centralização e Correlação de Logs
*   **Google Cloud Logging:** Todos os logs de *todos* os microsserviços (aplicação), componentes de infraestrutura (GKE, bancos de dados, API Gateway, Istio), e sistemas externos (Auth0) são agregados centralmente no Google Cloud Logging.
*   **Logs Estruturados:** Todos os logs são gerados em formato estruturado (JSON) com campos padronizados (timestamp, nível, serviço, ID de requisição, ID de usuário, ID de transação, mensagem, etc.).
*   **Correlação de Logs:** O `request_id` (propagado via headers HTTP e contexto de tracing) é crucial para correlacionar todos os logs de uma única requisição através de múltiplos microsserviços. Isso permite a reconstrução completa de uma transação, essencial para auditorias regulatórias.
*   **Retenção de Logs:** Políticas de retenção de logs são configuradas para atender aos requisitos da ANVISA e LGPD, garantindo que os dados de auditoria estejam disponíveis pelo tempo necessário. Logs são imutáveis após a ingestão.

### 3.2. Logs Auditáveis de Ações Relevantes
*   **Registro de Ações Críticas:** Cada ação relevante do usuário, farmácia ou sistema gera um log auditável, incluindo:
    *   Autenticação (login, logout, falhas de login).
    *   Autorização (tentativas de acesso a recursos restritos).
    *   Criação, atualização e exclusão de dados de usuário, farmácia e produtos.
    *   Modificações em informações de pedidos (status, itens, valores).
    *   Transações de pagamento.
    *   Ações administrativas (ex: alteração de permissões).
    *   Acesso a dados sensíveis (IP, geolocalização, dados de saúde).
*   **Informações Mínimas do Log Auditável:** `timestamp`, `user_id` (ou `system_id`), `action_type`, `resource_affected`, `resource_id`, `old_value` (se aplicável), `new_value` (se aplicável), `source_ip`, `user_agent`, `request_id`.

## 4. Rastreabilidade Completa (Distributed Tracing)

A rastreabilidade é vital para entender o fluxo de uma transação complexa através de uma arquitetura de microsserviços e para cumprir requisitos da ANVISA sobre a jornada de produtos e informações.

*   **OpenTelemetry / Jaeger (em GKE):** Implementação de tracing distribuído utilizando OpenTelemetry para instrumentar todos os microsserviços.
*   **Contexto de Trace Propagado:** Um `trace_id` e `span_id` são propagados automaticamente (via headers HTTP e contexto de mensagem em Pub/Sub/Kafka) através de todos os serviços que participam de uma requisição.
*   **Visualização da Jornada:** O Jaeger permite visualizar graficamente a jornada completa de uma requisição, mostrando quais serviços foram invocados, a ordem, a duração e quaisquer erros, desde o frontend até o banco de dados e vice-versa.
*   **Integração com Logs e Métricas:** O `trace_id` é incluído em todos os logs gerados (Google Cloud Logging) e correlacionado com métricas, permitindo uma visão holística do comportamento do sistema e facilitando investigações de auditoria.

## 5. Continuidade de Negócios e Recuperação de Desastres

Garantir a operação ininterrupta do PharmaGo é crucial, especialmente para a disponibilidade de produtos de saúde.

*   **Arquitetura Multi-zona/Multi-região:**
    *   **GKE:** O cluster Kubernetes é configurado para ser multi-zona dentro de uma região, distribuindo os nós de trabalho em diferentes zonas de disponibilidade para tolerância a falhas.
    *   **Bancos de Dados (Cloud SQL for PostgreSQL):** Configurados com alta disponibilidade, incluindo failover automático para uma réplica em outra zona e replicação para read replicas para balanceamento de carga e continuidade.
    *   **Cloud Pub/Sub:** Serviço global e altamente disponível por natureza.
    *   **Cloud Memorystore (Redis):** Configurado com alta disponibilidade para failover automático.
*   **Backups e RTO/RPO Definidos:**
    *   Backups automáticos e contínuos de todos os bancos de dados críticos (Cloud SQL).
    *   **RTO (Recovery Time Objective):** Tempo máximo tolerável para restabelecer o serviço após uma interrupção. Definido e testado para cada microsserviço/componente crítico.
    *   **RPO (Recovery Point Objective):** Quantidade máxima de dados que podem ser perdidos. Definido e testado para garantir a mínima perda de dados.
*   **Planos de Failover Automatizados:** Mecanismos de failover são configurados e testados para bancos de dados, microsserviços e balanceadores de carga.
*   **Exercícios Regulares de Recuperação de Desastres (DR Drills):** Simulações periódicas de cenários de falha para validar a eficácia dos planos de DR e garantir a capacidade da equipe de responder a incidentes.

## 6. Conformidade de Dados (LGPD e ANVISA)

A proteção de dados pessoais e de saúde é uma prioridade máxima, em alinhamento com a LGPD e as diretrizes da ANVISA.

### 6.1. Validação e Integridade de Dados
*   **Validação em Todas as Camadas:**
    *   **Frontend (React Hook Form + Zod):** Validação de esquema rigorosa no lado do cliente para garantir que os dados de entrada sejam válidos antes de serem enviados.
    *   **API Gateway:** Validação básica de esquema e formato.
    *   **Microsserviços:** Validação robusta de lógica de negócio e esquema de dados na camada de serviço.
*   **Tipagem Forte (TypeScript, Go):** O uso de TypeScript (Node.js) e tipagem estática (Go) em nossos microsserviços ajuda a garantir a integridade e a consistência dos dados em tempo de compilação.
*   **Restrições de Banco de Dados:** Uso de constraints de banco de dados (chaves primárias, chaves estrangeiras, `NOT NULL`, `CHECK` constraints) para aplicar a integridade referencial e de domínio.

### 6.2. Tratamento de Dados Pessoais e Sensíveis
*   **Anonimização/Pseudonimização:** Dados de saúde sensíveis, endereços IP e informações de geolocalização são pseudonimizados ou anonimizados sempre que possível, especialmente para fins de análise e testes.
*   **Políticas de Retenção de Dados:** Políticas claras de retenção e descarte de dados são implementadas e aplicadas, garantindo que os dados sejam mantidos apenas pelo tempo necessário, conforme as regulamentações (LGPD, ANVISA, fiscais).
*   **Direito ao Esquecimento (LGPD):** Implementação de mecanismos para a exclusão segura e completa de dados pessoais de usuários mediante solicitação, conforme o direito ao esquecimento.
*   **Consentimento Explícito:** Para a coleta e processamento de dados pessoais e, especialmente, dados de saúde, é obtido o consentimento explícito do usuário, com registro auditável.
*   **Auditoria de Acesso:** O acesso a dados sensíveis é estritamente controlado via RBAC/ABAC e todas as tentativas de acesso são logadas e auditáveis.

## 7. Gerenciamento de Alterações Controlado e Auditável

A ANVISA exige controle rigoroso sobre as mudanças em sistemas que afetam produtos de saúde. Nosso processo de desenvolvimento é projetado para garantir isso.

*   **Infraestrutura como Código (Terraform):** Toda a infraestrutura é provisionada e gerenciada via Terraform.
    *   **Versionamento:** O código Terraform é versionado no Git, permitindo rastrear todas as alterações na infraestrutura.
    *   **Revisão e Aprovação:** Alterações no código Terraform exigem Pull Requests e revisão por pares, com aprovação antes do merge.
    *   **Auditoria:** Cada aplicação de mudança de infraestrutura via Terraform é logada e auditável.
*   **CI/CD Robusto (Google Cloud Build + GKE):**
    *   **Pipelines Automatizadas:** Todas as construções (builds), testes e deploys são automatizados via pipelines de CI/CD, minimizando a chance de erros humanos.
    *   **Gates de Qualidade:** Pipelines incluem etapas obrigatórias de linting, testes unitários, de integração e de segurança. Somente após a aprovação em todos os gates o código pode ser deployado.
    *   **Aprovações Manuais em Produção:** Deploys para ambientes de produção exigem aprovação manual de múltiplos engenheiros, garantindo um gate final de segurança.
    *   **Rastreamento de Deploys:** Cada deploy é registrado com informações sobre quem iniciou, qual código foi deployado, e para qual ambiente.
*   **Proibição de Ações Manuais em Produção:** É estritamente proibido fazer alterações manuais diretas nos ambientes de produção (ex: via console do GKE, acesso SSH a nós). Todas as alterações devem passar pelos pipelines de IaC e CI/CD.
*   **Documentação das Alterações:** Todas as mudanças significativas (código ou infraestrutura) são documentadas em ADRs, READMEs de serviço ou changelogs, e linkadas a PRs específicos.

## 8. Monitoramento e Resposta a Incidentes

*   **Observability Completa:**
    *   **Google Cloud Monitoring / Datadog APM:** Monitoramento proativo da performance e saúde de todos os microsserviços e infraestrutura. Dashboards personalizados para identificar anomalias e gargalos.
    *   **Alertas:** Configuração de alertas para métricas críticas (erros, latência, uso de recursos) com notificação via PagerDuty/Opsgenie para as equipes responsáveis, garantindo resposta rápida a incidentes.
*   **Runbooks Operacionais:** Documentação detalhada de como responder a incidentes específicos, incluindo passos de diagnóstico, mitigação e resolução, garantindo uma resposta consistente e eficaz.
*   **Análise de Causa Raiz (RCA):** Processos definidos para conduzir RCAs após incidentes críticos, identificando a causa raiz e implementando ações preventivas para evitar recorrências.

## 9. Treinamento e Cultura de Conformidade

*   **Treinamento Regular:** Todos os membros da equipe de desenvolvimento, operações e suporte recebem treinamento regular sobre as regulamentações da ANVISA, LGPD e as políticas internas de segurança e conformidade do PharmaGo.
*   **Cultura de Segurança e Conformidade:** Promovemos uma cultura onde a segurança e a conformidade são responsabilidades de todos, e não apenas de uma equipe específica. A segurança é um aspecto inerente a cada decisão de design e implementação.

Este documento é um guia vivo e será atualizado conforme novas regulamentações forem publicadas, a arquitetura do PharmaGo evoluir e as melhores práticas de segurança e conformidade se desenvolverem.