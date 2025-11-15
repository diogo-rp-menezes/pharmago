```javascript
// Base ESLint configuration for the PharmaGo monorepo.
// This file integrates ESLint with TypeScript, React (Native), Prettier,
// and enforces coding standards and best practices for security and maintainability.
//
// PharmaGo requires high code quality, security, and traceability due to ANVISA
// and LGPD compliance. This configuration helps ensure consistent code style,
// catches common errors, and promotes safer coding patterns across the codebase.
//
// The configuration uses 'overrides' to apply specific rules and environments
// for different parts of the monorepo, such as the React Native frontend
// and Node.js/NestJS backend services.

module.exports = {
  root: true, // Stops ESLint from looking for configuration files in parent directories.

  // Define global environments. Node.js and browser environments are enabled/disabled
  // based on specific 'overrides' sections to prevent conflicts.
  env: {
    es2021: true, // Enables ES2021 features.
    browser: true, // Default to browser environment for general JS/TS files.
    node: false,   // Node.js globals are disabled by default.
  },

  // Specifies the parser to use for parsing TypeScript files.
  // This is essential for TypeScript-aware linting.
  parser: '@typescript-eslint/parser',

  // Parser options for TypeScript.
  parserOptions: {
    ecmaVersion: 'latest', // Allow parsing of modern ECMAScript features.
    sourceType: 'module',  // Allow the use of imports.
    ecmaFeatures: {
      jsx: true,           // Enable JSX for React projects.
    },
    // This setting is crucial for rules that require type information.
    // It should point to the tsconfig.json files for each project within the monorepo.
    // Ensure all relevant tsconfig.json files are listed here.
    // The `tsconfigRootDir` helps ESLint resolve paths correctly relative to this config file.
    project: [
      './tsconfig.json', // Root tsconfig.json (if present, often references sub-projects)
      './apps/mobile/tsconfig.json', // For the React Native application
      './services/users-service/tsconfig.json', // Example Node.js/NestJS service
      './services/catalog-service/tsconfig.json', // Example Node.js/NestJS service
      './services/notification-service/tsconfig.json', // Example Node.js/NestJS service
      './services/pharmacy-service/tsconfig.json', // Example Node.js/NestJS service
      // IMPORTANT: Add other Node.js service tsconfig.json paths here as they are created.
      // For very large monorepos, consider creating a dedicated `tsconfig.eslint.json`
      // that extends and includes all relevant project tsconfigs to simplify this list.
    ],
    tsconfigRootDir: __dirname, // Resolve project paths relative to this config file.
  },

  // Plugins used in this configuration.
  plugins: [
    '@typescript-eslint', // Official ESLint plugin for TypeScript.
    'react',              // ESLint plugin for React specific linting rules.
    'react-hooks',        // ESLint plugin for React Hooks specific rules.
    'jsx-a11y',           // Checks accessibility rules for JSX elements.
    'import',             // Linter for ES modules import/export syntax.
    'prettier',           // Runs Prettier as an ESLint rule.
    'security',           // Identifies potential security vulnerabilities.
  ],

  // Shared settings that apply to all files.
  settings: {
    react: {
      version: 'detect', // Automatically detects the React version from package.json.
    },
    // Configures the 'eslint-plugin-import' to work with TypeScript path aliases.
    'import/resolver': {
      typescript: {
        // Points to the same tsconfig.json files as parserOptions.project for consistent path resolution.
        project: [
          './tsconfig.json',
          './apps/mobile/tsconfig.json',
          './services/users-service/tsconfig.json',
          './services/catalog-service/tsconfig.json',
          './services/notification-service/tsconfig.json',
          './services/pharmacy-service/tsconfig.json',
        ],
      },
      node: {
        extensions: ['.js', '.jsx', '.ts', '.tsx', '.mjs'], // File extensions to resolve for Node.js.
      },
    },
    // Specifies parsers for import plugin.
    'import/parsers': {
      '@typescript-eslint/parser': ['.ts', '.tsx'],
    },
  },

  // Base set of ESLint rules, extended from recommended configurations.
  // These are applied to all TypeScript/JavaScript files unless overridden by specific `overrides` sections.
  extends: [
    'eslint:recommended',                               // ESLint's core recommended rules.
    'plugin:@typescript-eslint/recommended',            // TypeScript recommended rules.
    'plugin:@typescript-eslint/recommended-requiring-type-checking', // More strict TS rules that require type information.
    'plugin:react/recommended',                         // React recommended rules.
    'plugin:react-hooks/recommended',                   // React Hooks specific rules.
    'plugin:jsx-a11y/recommended',                      // Accessibility rules for JSX.
    'plugin:import/recommended',                        // Recommended import rules.
    'plugin:import/typescript',                         // Import rules specific to TypeScript files.
    'plugin:security/recommended',                      // Security rules (e.g., detecting unsafe patterns).
    'plugin:prettier/recommended',                      // Enables eslint-plugin-prettier and eslint-config-prettier.
                                                        // This MUST be the last extension to disable conflicting rules and
                                                        // ensure Prettier takes precedence for formatting.
  ],

  // Specific rules to override or add to the extended configurations.
  // These apply globally unless explicitly overridden in an `overrides` section.
  rules: {
    // --- General ESLint Rules ---
    'no-console': ['warn', { allow: ['warn', 'error'] }], // Warn about console.log, but allow console.warn/error for debugging/logging.
    'no-debugger': 'error',                               // Disallow debugger statements, which should not be present in committed code.
    'prefer-const': 'error',                              // Enforce `const` for variables that are never reassigned.
    'curly': ['error', 'all'],                            // Enforce consistent brace style for all control statements (e.g., `if`, `for`).
    'eqeqeq': ['error', 'always'],                        // Require `===` and `!==` instead of `==` and `!=` for strict comparison.
    'no-trailing-spaces': 'error',                        // Disallow trailing whitespace at the end of lines.
    'no-multi-spaces': 'error',                           // Disallow multiple spaces where a single space is expected.
    'semi': ['error', 'always'],                          // Enforce semicolons at the end of statements.
    'indent': 'off',                                      // Defer to Prettier for indentation; ESLint's indent rule often conflicts.

    // --- TypeScript ESLint Rules ---
    '@typescript-eslint/no-unused-vars': ['error', { argsIgnorePattern: '^_' }], // Disallow unused variables, allow `_` prefixed arguments.
    '@typescript-eslint/no-explicit-any': 'warn',         // Warn about using `any`. For stricter projects, consider making this 'error'.
    '@typescript-eslint/explicit-module-boundary-types': 'error', // Require explicit return and argument types on exported functions.
    '@typescript-eslint/no-floating-promises': 'error',   // Disallow promises that are not handled (e.g., `void` a promise).
    '@typescript-eslint/restrict-template-expressions': ['error', {
      allowNumber: true,                                  // Allow numbers in template literals.
      allowBoolean: false,                                // Disallow booleans without explicit conversion to string.
      allowAny: false,                                    // Disallow `any` in template literals.
      allowNullish: false,                                // Disallow null/undefined without explicit conversion to string.
      allowRegExp: false,                                 // Disallow RegExp objects in template literals.
    }], // Enforce template literal expressions to be of specific types for safety.
    '@typescript-eslint/no-unsafe-argument': 'error',     // Disallow passing arguments of type `any`.
    '@typescript-eslint/no-unsafe-assignment': 'error',   // Disallow assigning `any` to variables.
    '@typescript-eslint/no-unsafe-call': 'error',         // Disallow calling functions with `any` types.
    '@typescript-eslint/no-unsafe-member-access': 'error',// Disallow accessing members on `any` type values.
    '@typescript-eslint/no-unsafe-return': 'error',       // Disallow returning `any` type values from functions.
    '@typescript-eslint/await-thenable': 'error',         // Disallow awaiting a non-`Thenable` value.
    '@typescript-eslint/unbound-method': ['error', {      // Enforce `this` is bound for methods when passed as callbacks.
      ignoreStatic: true,
    }],
    '@typescript-eslint/prefer-nullish-coalescing': 'error', // Prefer `??` over `||` for nullish checks.
    '@typescript-eslint/prefer-optional-chaining': 'error', // Prefer `?.` for optional property access.
    '@typescript-eslint/array-type': ['error', { default: 'array-simple' }], // Enforce `T[]` over `Array<T>`.
    '@typescript-eslint/consistent-type-definitions': ['error', 'interface'], // Prefer interfaces over type aliases for object definitions.

    // Naming Conventions (aligned with PharmaGo guidelines for clarity and consistency)
    '@typescript-eslint/naming-convention': [
      'error',
      {
        selector: 'variable',
        format: ['camelCase', 'PascalCase', 'UPPER_CASE'], // camelCase for variables, PascalCase for components/constants, UPPER_CASE for global constants.
        leadingUnderscore: 'allow',                        // Allow leading underscores for ignored variables (e.g., `_unusedVar`).
      },
      {
        selector: 'function',
        format: ['camelCase', 'PascalCase'],               // camelCase for functions, PascalCase for React components.
      },
      {
        selector: 'typeLike', // Interfaces, types, enums, classes.
        format: ['PascalCase'],                            // PascalCase for all type-like declarations.
      },
      {
        selector: 'interface',
        format: ['PascalCase'],
        custom: {
          regex: '^I[A-Z]',                                // Do not enforce 'I' prefix for interfaces (modern TypeScript style).
          match: false,
        },
      },
      {
        selector: 'enumMember',
        format: ['PascalCase', 'UPPER_CASE'],              // PascalCase or UPPER_CASE for enum members.
      },
      {
        selector: 'property',
        format: ['camelCase', 'PascalCase', 'snake_case', 'UPPER_CASE'], // Flexible for properties (e.g., for API responses or database fields).
        leadingUnderscore: 'allow',
      },
      {
        selector: 'parameter',
        format: ['camelCase'],                             // Parameters should be camelCase.
        leadingUnderscore: 'allow',                        // Allow `_` prefix for unused parameters.
      },
    ],

    // --- Import Rules (from 'eslint-plugin-import') ---
    'import/order': [
      'error',
      {
        groups: ['builtin', 'external', 'internal', 'parent', 'sibling', 'index'], // Consistent order for imports (builtin, npm, project internal, etc.).
        'newlines-between': 'always',                                            // Always add a newline between import groups.
        alphabetize: {
          order: 'asc',                                                          // Alphabetical sorting within groups.
          caseInsensitive: true,
        },
      },
    ],
    'import/no-default-export': 'off', // Default exports are common in React components and NestJS modules, so allow them.
    'import/no-unresolved': 'error',    // Ensure that imported modules can be resolved to a file system path.
    'import/namespace': 'off',          // Can be slow for very large projects; disable if performance is an issue.
    'import/extensions': ['error', 'ignorePackages', {
      js: 'never',
      jsx: 'never',
      ts: 'never',
      tsx: 'never',
    }], // Don't require file extensions for imports (e.g., `import Foo from './Foo'`).

    // --- Prettier Integration (from 'eslint-plugin-prettier') ---
    'prettier/prettier': 'error', // Reports Prettier formatting differences as ESLint errors.

    // --- Security Plugin Rules (from 'eslint-plugin-security') ---
    // These rules help identify common security vulnerabilities in the code.
    'security/detect-buffer-noassert': 'warn',          // Warns about Buffer without assertions (can lead to out-of-bounds access).
    'security/detect-child-process': 'warn',            // Warns about child process execution.
    'security/detect-eval-with-expression': 'error',    // Disallows `eval()` with expressions, a common security risk.
    'security/detect-pseudoRandomBytes': 'warn',        // Warns about `pseudoRandomBytes` for critical security functions if not used correctly.
    'security/detect-unsafe-regex': 'error',            // Disallows potentially unsafe regular expressions (ReDoS vulnerabilities).
    // The 'plugin:security/recommended' already includes many rules.
    // Refer to the plugin documentation for a comprehensive list and their impact.

    // --- React Specific Rules (disabled by default, will be enabled/modified in overrides) ---
    'react/react-in-jsx-scope': 'off', // Not needed for React 17+ with the new JSX transform.
    'react/prop-types': 'off',         // Prop types are handled by TypeScript for type safety.
    'react/jsx-uses-react': 'off',     // Not needed for React 17+ with the new JSX transform.
    'react/display-name': 'off',       // Can be too strict for HOCs or `forwardRef` without explicit names.
  },

  // --- Overrides for specific file patterns within the monorepo ---
  overrides: [
    // --- React Native Application (apps/mobile) ---
    {
      files: ['apps/mobile/**/*.{js,jsx,ts,tsx}'], // Apply these rules to React Native files.
      env: {
        browser: true,                  // Enable browser globals.
        node: false,                    // Disable Node.js globals.
        'react-native/react-native': true, // Enable React Native specific environment globals.
      },
      parserOptions: {
        project: ['apps/mobile/tsconfig.json'], // Use the React Native project's tsconfig.
        tsconfigRootDir: __dirname,
      },
      // Plugins for React Native context.
      plugins: [
        'react-native',
        'react',
        'react-hooks',
        'jsx-a11y',
        'import',
        '@typescript-eslint',
        'prettier',
        'security',
      ],
      // Extended rules for React Native context.
      extends: [
        'plugin:react/recommended',
        'plugin:react-hooks/recommended',
        'plugin:jsx-a11y/recommended',
        'plugin:react-native/all', // Comprehensive set of React Native specific linting rules.
        'plugin:security/recommended',
        'plugin:prettier/recommended', // Ensure Prettier runs last.
      ],
      settings: {
        react: {
          version: 'detect',
        },
        'import/resolver': {
          typescript: {
            project: ['apps/mobile/tsconfig.json'],
          },
          node: {
            // Add platform-specific extensions for React Native imports.
            extensions: ['.js', '.jsx', '.ts', '.tsx', '.mjs', '.native.js', '.ios.js', '.android.js'],
          },
        },
      },
      rules: {
        // --- React Native Specific Rules (from 'plugin:react-native/all') ---
        'react-native/no-unused-styles': 'error',          // Disallow unused StyleSheet rules.
        'react-native/split-platform-components': 'warn',  // Encourage platform-specific files for better organization.
        'react-native/no-inline-styles': 'warn',           // Prefer StyleSheet for maintainability and performance benefits.
        'react-native/no-color-literals': 'error',         // Enforce using named color palettes for consistency.
        'react-native/no-raw-text': ['error', { skip: ['FormattedText'] }], // Disallow raw text outside <Text> components.

        // --- React Specific Rules (overrides for mobile) ---
        'react/no-unstable-nested-components': ['error', { allowAsProps: true }], // Useful for performance in RN, but allow prop passthrough.
        'react/function-component-definition': ['error', {
          namedComponents: 'arrow-function',               // Enforce arrow functions for named components.
          unnamedComponents: 'arrow-function',             // Enforce arrow functions for unnamed components.
        }],
        'react/self-closing-comp': ['error', {             // Enforce self-closing for components without children.
          component: true,
          html: true,
        }],
        'react/jsx-boolean-value': ['error', 'never'],     // Enforce explicit `true`/`false` for boolean props (e.g., `value={true}`).
        'react/jsx-curly-brace-presence': ['error', { props: 'never', children: 'never' }], // Consistent usage of `{}` in JSX.
        'react/jsx-filename-extension': ['error', { extensions: ['.jsx', '.tsx'] }], // Enforce `.jsx` or `.tsx` for files containing JSX.
        'react/jsx-key': 'error',                          // Enforce `key` prop on lists for correct rendering.

        // --- Accessibility Rules for React Native ---
        'jsx-a11y/accessible-emoji': 'off', // Emoji accessibility is complex, often requires custom handling.
        'jsx-a11y/alt-text': ['error', {                   // Apply alt-text requirement to React Native `Image` component.
          elements: ['Image'],
          img: ['Image'],
        }],
      },
    },

    // --- Node.js/NestJS Backend Services (services/*) ---
    {
      files: ['services/**/*.{js,ts}'],               // Apply these rules to backend service files.
      excludedFiles: ['services/**/node_modules/**'], // Exclude node_modules within services to avoid linting external libraries.
      env: {
        node: true,                                   // Enable Node.js globals.
        browser: false,                               // Disable browser globals.
        es2021: true,
      },
      parserOptions: {
        // Dynamically specify project for each service.
        // This relies on each service having its `tsconfig.json` in its root.
        project: [
          './services/users-service/tsconfig.json',
          './services/catalog-service/tsconfig.json',
          './services/notification-service/tsconfig.json',
          './services/pharmacy-service/tsconfig.json',
          // IMPORTANT: Add other service tsconfig.json files here.
        ],
        tsconfigRootDir: __dirname,
      },
      // Backend specific extensions. React-specific plugins are removed here.
      extends: [
        'eslint:recommended',
        'plugin:@typescript-eslint/recommended',
        'plugin:@typescript-eslint/recommended-requiring-type-checking',
        'plugin:import/recommended',
        'plugin:import/typescript',
        'plugin:security/recommended',
        'plugin:prettier/recommended', // Prettier last.
      ],
      settings: {
        'import/resolver': {
          typescript: {
            project: [
              './services/users-service/tsconfig.json',
              './services/catalog-service/tsconfig.json',
              './services/notification-service/tsconfig.json',
              './services/pharmacy-service/tsconfig.json',
            ],
          },
          node: {
            extensions: ['.js', '.ts', '.mjs'], // Only Node.js relevant extensions.
          },
        },
      },
      rules: {
        // --- Node.js/NestJS Specific Rules ---
        '@typescript-eslint/interface-name-prefix': 'off', // NestJS often uses classes instead of interfaces or infers types.
        '@typescript-eslint/explicit-function-return-type': 'off', // Return types often inferred in controllers/services.
        '@typescript-eslint/no-explicit-any': 'warn',         // Still warn, but might be needed for DI or external libraries.
        '@typescript-eslint/no-var-requires': 'error',     // Prefer ES modules over CommonJS `require()`.
        '@typescript-eslint/no-empty-function': ['error', { allow: ['constructors'] }], // Allow empty constructors for dependency injection.
        'security/detect-non-literal-require': 'warn',     // Discourage dynamic `require()` statements.
        'security/detect-non-literal-fs-filename': 'warn', // Discourage dynamic file system access patterns.

        // --- Disable React/JSX/A11y Rules for Backend ---
        // Ensure that rules specific to React, JSX, or accessibility are turned off in backend context.
        'react/react-in-jsx-scope': 'off',
        'react/prop-types': 'off',
        'react/jsx-uses-react': 'off',
        'react/display-name': 'off',
        'react-hooks/rules-of-hooks': 'off',
        'react-hooks/exhaustive-deps': 'off',
        'jsx-a11y/alt-text': 'off',
        // All other jsx-a11y rules are implicitly off as the plugin is not extended in this override.
      },
    },

    // --- Configuration Files (e.g., .eslintrc.js, *.config.js) ---
    // This override applies to configuration files written in JavaScript (not TypeScript)
    // where CommonJS syntax and certain relaxed rules are necessary.
    {
      files: [
        '.eslintrc.js',
        '**/*.config.js',    // Generic config files (e.g., webpack.config.js, jest.config.js)
        '**/*.setup.js',     // Setup files for tests
        '**/*.d.ts',         // Type declaration files often don't need strict linting
      ],
      env: {
        node: true,          // Enable Node.js globals for config files.
        browser: false,
      },
      parserOptions: {
        project: null,       // No TypeScript type-checking needed for plain JavaScript config files.
      },
      rules: {
        '@typescript-eslint/no-var-requires': 'off',     // Allow `require()` in config files.
        '@typescript-eslint/no-unsafe-assignment': 'off', // Allow `any` assignments, common when dealing with config objects.
        '@typescript-eslint/restrict-template-expressions': 'off', // Relax template literal checks.
        '@typescript-eslint/no-unsafe-call': 'off',      // Relax `any` calls.
        '@typescript-eslint/no-unsafe-member-access': 'off', // Relax `any` member access.
        'import/no-commonjs': 'off',                     // Allow CommonJS in config files.
        'no-console': 'off',                             // Allow console statements in config files.
      },
    },
  ],
};
```