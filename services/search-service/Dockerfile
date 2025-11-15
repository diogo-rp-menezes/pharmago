# Stage 1: Builder - Install Python dependencies
# Usa uma imagem slim-buster que é menor, mas inclui ferramentas necessárias para muitos pacotes.
# Se suas dependências Python exigirem a compilação de extensões C (ex: psycopg2-binary, numpy),
# você pode precisar usar uma imagem maior como `python:3.10` ou instalar `build-essential` aqui.
FROM python:3.10-slim-buster AS builder

# Define variáveis de ambiente para saída Python não-bufferizada e comportamento do pip.
# PYTHONUNBUFFERED=1 garante que stdout e stderr do Python não sejam bufferizados,
# fazendo com que os logs apareçam imediatamente nos logs do contêiner.
# PIP_NO_CACHE_DIR=off permite que o pip use seu cache durante as instalações, o que pode acelerar reconstruções.
ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=off \
    PIP_DISABLE_PIP_VERSION_CHECK=on \
    PIP_DEFAULT_TIMEOUT=100

# Define o diretório de trabalho dentro do contêiner.
WORKDIR /app

# Copia o arquivo de requisitos primeiro para aproveitar o cache de camadas do Docker.
# Se requirements.txt não mudar, esta camada e o comando RUN subsequente não serão reexecutados.
COPY requirements.txt .

# Instala as dependências Python.
# Usa --no-cache-dir para evitar que o pip armazene pacotes baixados na imagem,
# o que ajuda a manter o tamanho final da imagem menor.
RUN pip install -r requirements.txt

# Stage 2: Runner - Cria a imagem final de produção
# Inicia da mesma imagem slim-buster para consistência e pegada pequena.
FROM python:3.10-slim-buster AS runner

# Define variáveis de ambiente para saída Python não-bufferizada.
ENV PYTHONUNBUFFERED=1

# Define o diretório de trabalho dentro do contêiner.
WORKDIR /app

# Copia as dependências Python instaladas do estágio do builder.
# Isso garante que apenas as dependências necessárias sejam incluídas,
# potencialmente excluindo ferramentas de tempo de construção se elas foram instaladas no estágio do builder.
COPY --from=builder /usr/local/lib/python3.10/site-packages /usr/local/lib/python3.10/site-packages
# Copia também scripts de ponto de entrada, se houver, instalados pelo pip.
COPY --from=builder /usr/local/bin /usr/local/bin

# Copia o código-fonte da aplicação.
# O guideline especifica 'app/' como o diretório da fonte.
COPY app/ ./app/

# Expõe a porta em que o FastAPI escutará.
# FastAPI tipicamente roda na porta 8000 por padrão.
EXPOSE 8000

# Cria um usuário não-root e muda para ele, seguindo as melhores práticas de segurança.
# Rodar como não-root previne potenciais ataques de escalada de privilégios.
RUN adduser --system --group appuser \
    && chown -R appuser:appuser /app
USER appuser

# Define o comando para rodar a aplicação FastAPI usando Uvicorn.
# Assume que a instância da aplicação FastAPI é nomeada 'app' dentro de 'app/main.py'.
# O --host 0.0.0.0 torna o servidor acessível de fora do contêiner.
# A --port 8000 corresponde à instrução EXPOSE.
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]