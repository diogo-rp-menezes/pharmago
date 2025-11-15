Como engenheiro de software, entendo a importância fundamental de um `CHANGELOG.md` bem mantido. Ele é a primeira parada para qualquer colega de equipe, testador ou usuário final que queira entender o que mudou em uma nova versão ou o que está por vir. Seguir o formato "Keep a Changelog" garante clareza, consistência e facilidade de leitura.

Aqui está o arquivo `CHANGELOG.md` inicial para o projeto "PharmaGo", incluindo a seção `[Unreleased]` e um exemplo para a versão `[0.1.0]`.

---

```markdown
# Changelog

Todas as mudanças notáveis neste projeto serão documentadas neste arquivo.

O formato é baseado em [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
e este projeto adere a [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Adicionado endpoint para buscar histórico de prescrições por paciente.
- Implementada validação de estoque em tempo real ao dispensar medicamentos.

### Changed
- Refatorado módulo de autenticação para usar tokens JWT em vez de sessões baseadas em cookies.

### Deprecated
- (N/A)

### Removed
- (N/A)

### Fixed
- Corrigido bug onde a data de validade de um medicamento não era exibida corretamente na interface de administração.

### Security
- Atualizadas dependências de segurança `axios` e `express` para versões mais recentes.

## [0.1.0] - 2023-10-27

### Added
- **Inicialização do Projeto PharmaGo:**
    - Estrutura inicial do projeto e repositório.
    - Configuração básica do ambiente de desenvolvimento (Docker, Node.js).
- **Módulo de Usuários e Autenticação:**
    - Implementação inicial de registro e login de usuários (Admin, Farmacêutico, Paciente).
    - API para gerenciamento básico de perfis de usuário (CRUD).
- **Módulo de Medicamentos:**
    - CRUD completo para gerenciamento de medicamentos (nome, dosagem, fabricante, validade).
    - Persistência de dados usando PostgreSQL.
- **Módulo de Inventário:**
    - Funcionalidade básica para adicionar e remover estoque de medicamentos.
    - Visualização do estoque atual.
- **Módulo de Prescrições (MVP):**
    - Criação de prescrições por farmacêuticos associadas a pacientes e medicamentos.
    - Visualização de prescrições existentes.
- **Interface de Usuário (Admin/Farmacêutico):**
    - Painel inicial para gerenciamento de medicamentos e usuários.
    - Formulários para adicionar novos medicamentos e usuários.
- **Documentação:**
    - Arquivo `README.md` com instruções de setup e uso básico.

### Changed
- (N/A - Primeira versão)

### Deprecated
- (N/A)

### Removed
- (N/A)

### Fixed
- (N/A)

### Security
- (N/A)

<!-- LINKS DO CHANGELOG -->
[unreleased]: https://github.com/your-org/PharmaGo/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/your-org/PharmaGo/releases/tag/v0.1.0
```

---

**Explicação das Melhores Práticas Utilizadas:**

1.  **Cabeçalho Claro:** Informa o nome do projeto, o propósito do arquivo (`Changelog`) e menciona as bases de formatação (`Keep a Changelog`) e versionamento (`Semantic Versioning`), estabelecendo as expectativas desde o início.
2.  **Seção `[Unreleased]`:** É a primeira seção, sempre no topo. Ela documenta as mudanças que foram integradas ao código principal (por exemplo, na branch `main` ou `develop`) mas que ainda não foram lançadas em uma versão estável. Isso permite que desenvolvedores e stakeholders vejam o que está por vir na próxima release.
3.  **Categorias Explícitas:** Cada seção de versão (incluindo `[Unreleased]`) é subdividida em `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed` e `Security`. Mesmo que algumas estejam vazias para uma versão específica, a presença delas garante que estamos pensando em todas as categorias de mudanças.
    *   `Added`: Para novas funcionalidades.
    *   `Changed`: Para mudanças em funcionalidades existentes.
    *   `Deprecated`: Para funcionalidades que serão removidas em futuras versões e cujo uso deve ser evitado.
    *   `Removed`: Para funcionalidades removidas nesta versão.
    *   `Fixed`: Para correções de bugs.
    *   `Security`: Para vulnerabilidades de segurança corrigidas.
4.  **Formato de Título de Versão:** `## [VERSÃO] - YYYY-MM-DD`. Isso torna fácil escanear as versões e suas datas de lançamento.
5.  **Detalhes Concisos e Orientados ao Usuário:** As descrições das mudanças são diretas e explicam o *impacto* da mudança, não apenas o *como* foi feito tecnicamente (embora detalhes técnicos possam ser incluídos se relevantes para o entendimento do usuário).
6.  **Links de Referência:** No final do arquivo, `[unreleased]` e as tags de versão são mapeadas para URLs que apontam para as diferenças (diffs) entre as versões no repositório Git (e.g., GitHub, GitLab). Isso permite que qualquer pessoa clique e veja exatamente quais arquivos e linhas de código foram alterados entre as versões. Para `[unreleased]`, o link compara a última versão lançada (`v0.1.0`) com o estado atual do `HEAD` (o topo da branch principal). Para uma versão específica como `[0.1.0]`, o link pode ir diretamente para a página de release da tag correspondente.
7.  **`0.1.0` como Primeira Versão:** Descreve o "Minimum Viable Product" (MVP) ou as funcionalidades iniciais do sistema, estabelecendo a base para futuras iterações.

Este `CHANGELOG.md` fornece um excelente ponto de partida para o projeto PharmaGo, garantindo transparência e rastreabilidade das mudanças ao longo do tempo.