# Imagem oficial do Node.js 22 em uma distribuição Alpine Linux.
FROM node:22-alpine

# Define a pasta de trabalho dentro do contêiner.
WORKDIR /app

# Copia primeiro os arquivos de dependências para aproveitar o cache do Docker.
COPY package.json package-lock.json ./

# Instala as dependências registradas no package-lock.json.
# As dependências de desenvolvimento são necessárias porque o projeto usa tsx e tsc.
RUN npm ci

# Copia o restante do código-fonte e as configurações.
COPY . .

# Inicia as quatro simulações em sequência.
CMD ["npm", "start"]
