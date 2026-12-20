
# Playwright TypeScript Tests

This repository contains browser UI and API tests written in TypeScript with [Playwright Test](https://playwright.dev/docs/intro).

## What is covered

- **SauceDemo UI**: End-to-end tests sign in as the standard user and add products to the cart, both from the inventory page and from product detail pages. The tests use page objects and a login fixture.
- **Restful-Booker API**: Tests cover creating bookings, retrieving booking details and IDs, filtering booking IDs, and updating a booking. API clients, request/response models, generated booking data, and an authentication fixture keep API concerns separate from the specs.

The tests call public services directly, so running them requires network access.

**Note:** The API update test updates booking ID `20` on the shared Restful-Booker service. Its data may change independently of this repository.

## Requirements

- Node.js (an active LTS release is used in CI)
- pnpm `12.6.0`
- Docker
- Docker Compose

## Setup

### Option 1: Local setup

From the repository root:

```sh
pnpm install
pnpm exec playwright install chromium
```

Chromium is required for SauceDemo browser tests. API tests do not require a browser.

### Option 2: Docker setup (recommended)

Build the Docker image:

```sh
docker compose build
```

Start the container:

```sh
docker compose up -d
```

The container installs project dependencies and uses the Playwright Docker image specified in the `Dockerfile`.

**Important:** Keep the Playwright Docker image version in `Dockerfile` aligned with the Playwright version installed in `package.json` (`@playwright/test`). Both versions should match to avoid browser compatibility issues and unexpected test failures.

For example:

- `package.json`: `"@playwright/test": "^1.63.0"`
- `Dockerfile`: `FROM mcr.microsoft.com/playwright:v1.63.0-noble`

Whenever you upgrade Playwright, update the Docker image version accordingly.

## Docker Compose commands

Run the following commands from the repository root.

| Command | Description |
|---|---|
| `docker compose up -d` | Start the container in the background |
| `docker compose up --build -d` | Rebuild the image and start the container |
| `docker compose down` | Stop and remove containers and networks |
| `docker compose down -v` | Stop and remove containers, networks, and volumes |
| `docker compose ps` | List containers |
| `docker compose logs -f` | Follow container logs |
| `docker compose stop` | Stop the container |
| `docker compose start` | Start an existing stopped container |
| `docker compose restart` | Restart the container |
| `docker compose rm -f` | Remove stopped containers |
| `docker compose rm -sf` | Stop and remove containers |
| `docker compose build --no-cache` | Rebuild without using cache |
| `docker compose down --rmi local` | Remove containers and locally built images |
| `docker compose down --rmi all` | Remove containers and all service images |

### Access the container

Open an interactive Bash shell:

```sh
docker compose exec playwright bash
```

Run commands directly inside the container:

```sh
docker compose exec playwright pnpm test
```

## Run tests

### Local execution

```sh
# Run all tests
pnpm test

# Run only Restful-Booker API tests
pnpm test:api

# Run only SauceDemo UI tests
pnpm test:ui

# Run API or UI tests with the browser visible
pnpm test:api:headed
pnpm test:ui:headed

# List tests without executing them
pnpm test:list
```

### Docker execution

Start the container:

```sh
docker compose up -d
```

Run all tests:

```sh
docker compose exec playwright pnpm test
```

Run API tests:

```sh
docker compose exec playwright pnpm test:api
```

Run UI tests:

```sh
docker compose exec playwright pnpm test:ui
```

Run headed tests:

```sh
docker compose exec playwright pnpm test:api:headed
docker compose exec playwright pnpm test:ui:headed
```

List tests:

```sh
docker compose exec playwright pnpm test:list
```

## Allure reporting

This project uses [Allure](https://allurereport.org/) with `allure-playwright` for test reporting.

### Generate a fresh report

For a clean report, always run `test:clean` before executing a new test run.

**1. Clean previous results**

Local:

```sh
pnpm test:clean
```

Docker:

```sh
docker compose exec playwright pnpm test:clean
```

This removes previous Allure results, generated Allure reports, and Playwright test results.

**2. Execute tests**

Local:

```sh
pnpm test
```

Docker:

```sh
docker compose exec playwright pnpm test
```

**3. Generate the Allure report**

Local:

```sh
pnpm allure:generate
```

Docker:

```sh
docker compose exec playwright pnpm allure:generate
```

**4. Open the report**

Local:

```sh
pnpm allure:open
```

Docker:

```sh
docker compose exec playwright pnpm allure:open
```

The Docker Compose configuration exposes port `4040`, making the Allure report accessible at:

http://localhost:4040

Alternatively, use Allure's built-in serve command:

```sh
pnpm allure:serve
```

### Complete Docker workflow

Run the following commands in sequence for a fresh test report:

```sh
# Start container
docker compose up -d

# Clean previous results
docker compose exec playwright pnpm test:clean

# Execute tests
docker compose exec playwright pnpm test

# Generate Allure report
docker compose exec playwright pnpm allure:generate

# Open Allure report
docker compose exec playwright pnpm allure:open
```

## Project layout

```text
fixtures/
  restful-booker.fixture.ts   # API authentication fixture
  saucedemo.fixture.ts        # SauceDemo login fixture

src/
  restful_booker/
    api/clients/              # Restful-Booker API wrappers
    api/models/               # TypeScript API data models
    data/                     # Booking data generator
  sauce_demo/pages/           # UI page objects and components

tests/
  restful_booker/book/        # Booking API specs
  sauce_demo/standard_user/   # SauceDemo UI specs

playwright.config.ts          # Test projects, URLs, and execution settings
Dockerfile                    # Playwright Docker image configuration
docker-compose.yml            # Docker Compose configuration
```

## Configuration and CI

`playwright.config.ts` defines two Playwright projects:

- **api**: Runs specs under `tests/restful_booker/` against `https://restful-booker.herokuapp.com`.
- **saucedemo**: Runs specs under `tests/sauce_demo/` in Desktop Chrome against `https://www.saucedemo.com/`.

No local `.env` file is required by the current tests. SauceDemo standard user credentials and Restful-Booker authentication credentials are currently provided by the fixtures.

The GitHub Actions workflow in `.github/workflows/playwright.yml` installs dependencies and Playwright browsers, runs the complete suite on pushes and pull requests targeting `main` or `master`, and uploads the HTML report as an artifact.

## Generated reports and test results

The following directories contain generated output and should not be committed:

```text
playwright-report/
test-results/
allure-results/
allure-report/
```

These directories are ignored by Git and mounted as volumes in Docker Compose so that reports remain accessible from the host machine.
