
FROM mcr.microsoft.com/playwright:v1.63.0-noble

WORKDIR /app

# Enable pnpm through Corepack
RUN corepack enable

# Copy dependency files
COPY package.json pnpm-lock.yaml ./

# Install dependencies
RUN pnpm install --frozen-lockfile

# Copy project
COPY . .

# Run Playwright
CMD ["pnpm", "exec", "playwright", "test"]
