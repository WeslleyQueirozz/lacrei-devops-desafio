# Lacrei DevOps — Desafio Técnico

API simples em Django com endpoint de health check, containerizada com Docker e com pipeline de CI no GitHub Actions. Projeto desenvolvido para o desafio técnico da seleção de voluntariado Lacrei no #DevOps, da Lacrei Saúde.
A API é stateless por escopo do desafio: o único endpoint é o /health, que responde {"status": "ok"} e serve para healthchecks de container, load balancer e monitoramento. Em um cenário real, o banco de dados seria um PostgreSQL gerenciado (por exemplo, Amazon RDS), com credenciais fora do código, via AWS Secrets Manager.

# Stack
Python 3.13
Django
Docker (imagem python:3.13-slim, usuário não-root)
GitHub Actions (lint, testes e build da imagem)
Ruff (lint)
Como rodar localmente
Pré-requisito: Python 3.13 instalado.

# Clonar o repositório
git clone https://github.com/WeslleyQueirozz/lacrei-devops-desafio.git
cd lacrei-devops-desafio

# Criar e ativar o ambiente virtual
python -m venv venv
venv\Scripts\activate        # Windows
 source venv/bin/activate   # Linux/macOS

# Instalar as dependências
pip install -r requirements.txt

# Subir o servidor de desenvolvimento
python manage.py runserver
Acesse http://127.0.0.1:8000/health. A resposta esperada é:
{"status": "ok"}

Como rodar com Docker
Pré-requisito: Docker instalado e em execução.

# Construir a imagem
docker build -t lacrei-api .

# Subir o container
docker run -p 8000:8000 lacrei-api
Acesse http://127.0.0.1:8000/health. O container roda com usuário não-root (appuser), expõe a porta 8000 e possui HEALTHCHECK chamando o endpoint /health a cada 30 segundos.
Variáveis de ambiente
As configurações sensíveis são lidas de variáveis de ambiente, nunca versionadas. O arquivo .env.example traz o modelo com valores fictícios:
DJANGO_SECRET_KEY=troque-esta-chave
DJANGO_DEBUG=True
DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1
Copie para .env no ambiente local e ajuste os valores. O .env real está no .gitignore e no .dockerignore, portanto nunca entra no repositório nem na imagem.
Testes e lint
# Testes automatizados (endpoint /health)
python manage.py test

# Lint com Ruff
ruff check .
O teste do /health usa SimpleTestCase, que não cria banco de testes, coerente com a API stateless do desafio. A configuração do Ruff fica no pyproject.toml.
Pipeline CI/CD (GitHub Actions)
O workflow .github/workflows/ci.yml roda a cada push e pull_request, com três jobs independentes:
lint — instala o Ruff e executa ruff check ..
test — instala as dependências do requirements.txt (Python 3.13) e executa python manage.py test.
docker — constrói a imagem (docker build), sobe o container e faz um teste de fumaça chamando http://127.0.0.1:8000/health até responder. Ao final, sempre imprime os logs do container (docker logs), o que facilita diagnosticar falhas.
Segredos do pipeline, quando necessários, são fornecidos via GitHub Secrets, nunca escritos no YAML nem no código.

# Uso de IA
Este projeto foi desenvolvido com apoio de ferramentas de IA (assistente de IA em chat), usadas para:
Estudo guiado da documentação oficial (Django, Docker e GitHub Actions), com explicações passo a passo;
Revisão de erros encontrados no caminho (configuração do WSL/Docker no Windows, regras do Ruff, permissão de arquivos no container);
Estrutura e revisão deste README.
Todo o código foi escrito, executado e validado por mim: a API rodando localmente, o pipeline verde nos três jobs e a leitura dos logs a cada falha. Nenhum trecho foi aceito sem ser testado no meu ambiente ou no GitHub Actions.
