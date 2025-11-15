from setuptools import setup, find_packages

setup(
    name='pharma-go-search-service',
    version='0.1.0',
    author='PharmaGo Team',
    author_email='devs@pharmago.com',
    description='Microservice responsável por todas as funcionalidades de busca no marketplace PharmaGo, utilizando Elasticsearch.',
    long_description='O PharmaGo Search Service é o coração da busca de produtos e farmácias, fornecendo capacidades de indexação e consulta de alta performance baseadas em Elasticsearch para o marketplace PharmaGo.',
    long_description_content_type='text/plain', # Or 'text/markdown' if you add a README.md
    url='https://github.com/pharmago/pharma-go/tree/main/services/search-service', # Link para o repositório do serviço
    packages=find_packages(where='.', include=['app*']), # Assume que o código da aplicação está na pasta 'app'
    classifiers=[
        'Development Status :: 3 - Alpha',
        'Intended Audience :: Developers',
        'Programming Language :: Python :: 3',
        'Programming Language :: Python :: 3.9',
        'Programming Language :: Python :: 3.10',
        'Programming Language :: Python :: 3.11',
        'License :: OSI Approved :: MIT License',
        'Operating System :: OS Independent',
        'Topic :: Internet :: WWW/HTTP :: API',
        'Topic :: Software Development :: Libraries :: Application Frameworks',
        'Topic :: Text Processing :: Indexing',
        'Topic :: Database :: Front-Ends',
    ],
    python_requires='>=3.9,<3.12', # Compatível com Python 3.9, 3.10, 3.11
    install_requires=[
        'fastapi~=0.103.0',
        'uvicorn[standard]~=0.23.0', # Inclui dependências para otimização de Uvicorn (httptools, watchfiles)
        'elasticsearch~=8.9.0',
        'pydantic~=2.0', # Dependência do FastAPI, incluída explicitamente
        'python-dotenv~=1.0.0', # Para gerenciamento de variáveis de ambiente no desenvolvimento
    ],
    extras_require={
        'dev': [
            'pytest~=7.4.0',
            'pytest-asyncio~=0.21.0', # Para testar funções assíncronas com pytest
            'httpx~=0.24.0', # Cliente HTTP para testes de integração do FastAPI
            'black~=23.7.0', # Formatador de código
            'flake8~=6.1.0', # Linter
            'mypy~=1.5.0', # Verificador de tipos estático
        ],
        'test': [ # Dependências específicas para execução de testes
            'pytest~=7.4.0',
            'pytest-asyncio~=0.21.0',
            'httpx~=0.24.0',
        ]
    },
    # entry_points={
    #     # O Search Service será executado via uvicorn diretamente,
    #     # então não são necessários pontos de entrada de console customizados neste momento.
    #     # Exemplo: 'console_scripts': ['search-service=app.main:start'],
    # },
)