# Guía de Migración de Playwright a Cypress

Esta guía proporciona ejemplos lado a lado de cómo convertir un framework Playwright (TypeScript) a Cypress (JavaScript).

## 📋 Tabla de Contenidos

1. [Setup y Configuración](#setup-y-configuración)
2. [Page Objects](#page-objects)
3. [Tests](#tests)
4. [API Testing](#api-testing)
5. [Fixtures y Setup](#fixtures-y-setup)
6. [Utilities](#utilities)

---

## Setup y Configuración

### Playwright

```typescript
// playwright.config.ts
import { defineConfig, devices } from '@playwright/test';

export default defineConfig({
  testDir: './tests',
  timeout: 30_000,
  expect: { timeout: 7_000 },
  fullyParallel: true,
  retries: process.env.CI ? 2 : 0,
  reporter: [['html', { outputFolder: 'playwright-report' }]],
  use: {
    baseURL: 'https://parabank.parasoft.com/parabank',
    trace: 'retain-on-failure',
    screenshot: 'only-on-failure',
  },
  projects: [
    { name: 'chromium', use: { ...devices['Desktop Chrome'] } },
    { name: 'firefox', use: { ...devices['Desktop Firefox'] } },
  ]
});
```

### Cypress

```javascript
// cypress.config.js
const { defineConfig } = require('cypress');

module.exports = defineConfig({
  e2e: {
    baseUrl: 'https://parabank.parasoft.com/parabank',
    defaultCommandTimeout: 7000,
    requestTimeout: 5000,
    specPattern: 'cypress/e2e/**/*.cy.js',
  },
  reporter: 'cypress-mochawesome-reporter',
});
```

**Cambios principales:**
- `testDir` → `specPattern`
- `expect.timeout` → `defaultCommandTimeout`
- `trace/screenshot` configurados automáticamente
- Reporter cambia a Mochawesome

---

## Page Objects

### BasePage

#### Playwright

```typescript
// pages/BasePage.ts
import { Locator, Page } from '@playwright/test';

export abstract class BasePage {
  protected readonly page: Page;

  protected constructor(page: Page) {
    this.page = page;
  }

  async navigate(url = '/'): Promise<void> {
    await this.page.goto(url);
  }

  protected async click(locator: Locator): Promise<void> {
    await locator.click();
  }

  protected async fill(locator: Locator, value: string): Promise<void> {
    await locator.fill(value);
  }

  protected async getText(locator: Locator): Promise<string> {
    return locator.innerText();
  }

  protected async isVisible(locator: Locator): Promise<boolean> {
    return locator.isVisible();
  }
}
```

#### Cypress

```javascript
// cypress/pages/BasePage.js
class BasePage {
  navigate(path = '/') {
    cy.visit(path);
  }

  click(selector) {
    cy.get(selector).click();
  }

  fill(selector, value) {
    cy.get(selector).clear().type(value);
  }

  getText(selector) {
    return cy.get(selector).invoke('text');
  }

  isVisible(selector) {
    return cy.get(selector).should('be.visible');
  }
}

module.exports = BasePage;
```

**Cambios principales:**
- Sin `async/await` explícito (Cypress maneja la cola de comandos)
- Métodos usan `cy.` directamente
- Selectores son strings, no Locator objects
- No requiere inyección de `page`

---

### LoginPage

#### Playwright

```typescript
// pages/LoginPage.ts
import { Locator, Page } from '@playwright/test';
import { BasePage } from './BasePage';

export class LoginPage extends BasePage {
  private readonly usernameInput: Locator;
  private readonly passwordInput: Locator;
  private readonly loginButton: Locator;
  private readonly errorMessage: Locator;

  constructor(page: Page) {
    super(page);
    this.usernameInput = page.locator('input[name="username"]');
    this.passwordInput = page.locator('input[name="password"]');
    this.loginButton = page.locator('input[value="Log In"]');
    this.errorMessage = page.locator('#rightPanel p.error');
  }

  async login(username: string, password: string): Promise<void> {
    await this.fill(this.usernameInput, username);
    await this.fill(this.passwordInput, password);
    await this.click(this.loginButton);
  }

  async getErrorMessage(): Promise<string> {
    return this.getText(this.errorMessage);
  }
}
```

#### Cypress

```javascript
// cypress/pages/LoginPage.js
const BasePage = require('./BasePage');

class LoginPage extends BasePage {
  get usernameInput() {
    return 'input[name="username"]';
  }

  get passwordInput() {
    return 'input[name="password"]';
  }

  get loginButton() {
    return 'input[value="Log In"]';
  }

  get errorMessage() {
    return '#rightPanel p.error';
  }

  login(username, password) {
    this.fill(this.usernameInput, username);
    this.fill(this.passwordInput, password);
    this.click(this.loginButton);
  }

  getErrorMessage() {
    return this.getText(this.errorMessage);
  }
}

module.exports = LoginPage;
```

**Cambios principales:**
- Selectores como getters (no inicializados en constructor)
- Sin `async/await`
- Sin type hints (TypeScript)

---

## Tests

### Test de Login

#### Playwright

```typescript
// tests/ui/login.spec.ts
import { test, expect } from '../../fixtures/test.fixture';
import { LoginPage } from '../../pages/LoginPage';
import { HomePage } from '../../pages/HomePage';
import { Environment } from '../../config/Environment';

test.describe('Login', () => {
  test('@smoke valid user can login', async ({ page }) => {
    const loginPage = new LoginPage(page);
    const homePage = new HomePage(page);

    await loginPage.navigate();
    await loginPage.login(Environment.USERNAME, Environment.PASSWORD);
    await expect(homePage.welcomeMessage).toBeVisible();
  });

  test('@regression invalid user is rejected', async ({ page }) => {
    const loginPage = new LoginPage(page);

    await loginPage.navigate();
    await loginPage.login('invalid', 'invalid');
    await expect(loginPage.errorMessage).toBeVisible();
  });
});
```

#### Cypress

```javascript
// cypress/e2e/ui/login.cy.js
const LoginPage = require('../../pages/LoginPage');
const HomePage = require('../../pages/HomePage');
const TestData = require('../../support/TestData');

describe('Login', () => {
  let loginPage;
  let homePage;

  beforeEach(() => {
    loginPage = new LoginPage();
    homePage = new HomePage();
    cy.visit('/');
  });

  it('@smoke valid user can login', () => {
    loginPage.login(TestData.VALID_USER.username, TestData.VALID_USER.password);
    cy.get(homePage.welcomeMessage).should('be.visible');
  });

  it('@regression invalid user is rejected', () => {
    loginPage.login('invalid', 'invalid');
    cy.get(loginPage.errorMessage).should('be.visible');
  });
});
```

**Cambios principales:**
- `test.describe` → `describe`
- `test` → `it`
- Sin `async ({ page })`
- Instanciar Page Objects en `beforeEach`
- `expect().toBeVisible()` → `should('be.visible')`
- Uso de TestData centralizado

---

## API Testing

### Test de API

#### Playwright

```typescript
// tests/api/accounts.spec.ts
import { test, expect } from '@playwright/test';

test.describe('Accounts API', () => {
  const baseURL = 'https://parabank.parasoft.com/parabank/services/bank';

  test('@smoke should retrieve all accounts', async ({ request }) => {
    const response = await request.get(`${baseURL}/accounts/12345`);
    
    expect(response.status()).toBe(200);
    expect(Array.isArray(response.json())).toBeTruthy();
  });

  test('@regression should return 404 for invalid account', async ({ request }) => {
    const response = await request.get(`${baseURL}/accounts/99999`);
    
    expect(response.status()).toBe(404);
  });
});
```

#### Cypress

```javascript
// cypress/e2e/api/accounts.cy.js
const ApiClient = require('../../support/ApiClient');

describe('Accounts API', () => {
  it('@smoke should retrieve all accounts', () => {
    ApiClient.getAccounts('12345').then((response) => {
      expect(response.status).to.equal(200);
      expect(response.body).to.be.an('array');
    });
  });

  it('@regression should return 404 for invalid account', () => {
    ApiClient.getAccountById('99999').then((response) => {
      expect(response.status).to.equal(404);
    });
  });
});
```

**Cambios principales:**
- `request` fixture → `ApiClient` class
- `response.status()` → `response.status`
- `expect().toBe()` → `expect().to.equal()`
- `Array.isArray()` → `.to.be.an('array')`

---

## Fixtures y Setup

### Playwright

```typescript
// fixtures/test.fixture.ts
import { test as base } from '@playwright/test';
import { LoginPage } from '../pages/LoginPage';
import { HomePage } from '../pages/HomePage';

type CustomFixtures = {
  loginPage: LoginPage;
  homePage: HomePage;
};

export const test = base.extend<CustomFixtures>({
  loginPage: async ({ page }, use) => {
    await use(new LoginPage(page));
  },
  homePage: async ({ page }, use) => {
    await use(new HomePage(page));
  },
});

export { expect };
```

### Cypress

```javascript
// cypress/support/e2e.js
const LoginPage = require('../pages/LoginPage');
const HomePage = require('../pages/HomePage');

Cypress.Commands.add('login', (username, password) => {
  cy.get('input[name="username"]').type(username);
  cy.get('input[name="password"]').type(password);
  cy.get('input[value="Log In"]').click();
});

Cypress.Commands.add('logout', () => {
  cy.get('a').contains('Log Out').click();
});

beforeEach(() => {
  cy.visit('/');
});
```

**Cambios principales:**
- Fixtures → Custom Commands
- Inyección de dependencias → Instanciación en tests
- Hooks globales → `beforeEach()` en e2e.js

---

## Utilities

### Environment Config

#### Playwright

```typescript
// config/Environment.ts
export class Environment {
  static readonly BASE_URL = process.env.BASE_URL || 'https://parabank.parasoft.com/parabank';
  static readonly API_URL = process.env.API_URL || 'https://parabank.parasoft.com/parabank/services/bank';
  static readonly USERNAME = process.env.VALID_USERNAME || 'testuser';
  static readonly PASSWORD = process.env.VALID_PASSWORD || 'password';
}
```

#### Cypress

```javascript
// cypress/support/TestData.js
class TestData {
  static VALID_USER = {
    username: Cypress.env('VALID_USERNAME') || 'testuser',
    password: Cypress.env('VALID_PASSWORD') || 'password',
  };
}

module.exports = TestData;
```

### Logger

#### Playwright

```typescript
// utils/Logger.ts
export class Logger {
  static log(message: string): void {
    console.log(`[LOG] ${message}`);
  }

  static error(message: string): void {
    console.error(`[ERROR] ${message}`);
  }
}
```

#### Cypress

```javascript
// cypress/support/Logger.js
class Logger {
  static log(message) {
    cy.log(`[LOG] ${message}`);
  }

  static error(message) {
    cy.log(`[ERROR] ${message}`);
  }
}

module.exports = Logger;
```

---

## Comandos Equivalentes

| Playwright | Cypress | Notas |
|-----------|---------|-------|
| `page.goto()` | `cy.visit()` | Navegar |
| `page.locator()` | `cy.get()` | Seleccionar elemento |
| `locator.click()` | `cy.get().click()` | Click |
| `locator.fill()` | `cy.get().type()` o `.clear().type()` | Rellenar input |
| `locator.innerText()` | `cy.get().invoke('text')` | Obtener texto |
| `locator.isVisible()` | `cy.get().should('be.visible')` | Verificar visibilidad |
| `request.get()` | `cy.request('GET')` | Request HTTP |
| `expect().toBe()` | `expect().to.equal()` | Assertion |
| `page.waitForSelector()` | `cy.get().should('exist')` | Esperar elemento |
| `page.screenshot()` | Auto capturado | Screenshot |
| `await page.goto()` | `cy.visit()` | Sin await (cola de comandos) |

---

## Ejemplo de Conversión Completa

### Antes (Playwright)

```typescript
// tests/ui/transfer.spec.ts
import { test, expect } from '@playwright/test';
import { LoginPage } from '../../pages/LoginPage';
import { TransferPage } from '../../pages/TransferPage';
import { Environment } from '../../config/Environment';

test.describe('Transfer Money', () => {
  test('@smoke transfer money between accounts', async ({ page }) => {
    const loginPage = new LoginPage(page);
    const transferPage = new TransferPage(page);

    // Login
    await loginPage.navigate();
    await loginPage.login(Environment.USERNAME, Environment.PASSWORD);

    // Transfer
    await transferPage.navigate();
    await transferPage.fillAmount('100');
    await transferPage.fillDescription('Test Transfer');
    await transferPage.clickTransfer();

    // Verify
    await expect(page.locator('.alert-success')).toBeVisible();
    const message = await transferPage.getSuccessMessage();
    expect(message).toContain('Transfer Complete');
  });
});
```

### Después (Cypress)

```javascript
// cypress/e2e/ui/transfer.cy.js
const LoginPage = require('../../pages/LoginPage');
const TransferPage = require('../../pages/TransferPage');
const TestData = require('../../support/TestData');

describe('Transfer Money', () => {
  let loginPage;
  let transferPage;

  beforeEach(() => {
    loginPage = new LoginPage();
    transferPage = new TransferPage();
    cy.visit('/');
  });

  it('@smoke transfer money between accounts', () => {
    // Login
    loginPage.login(TestData.VALID_USER.username, TestData.VALID_USER.password);

    // Transfer
    transferPage.fillAmount('100');
    transferPage.fillDescription('Test Transfer');
    transferPage.clickTransfer();

    // Verify
    cy.get('.alert-success').should('be.visible');
    transferPage.getSuccessMessage().should('contain', 'Transfer Complete');
  });
});
```

---

## Tips de Migración

1. **Reemplaza `async/await` con la cola de comandos de Cypress**
   - Cypress maneja automáticamente la espera
   - No necesitas `await` en cada comando

2. **Usa getters para selectores**
   - Facilita el mantenimiento
   - Permite cambios centralizados

3. **Centraliza datos de prueba**
   - Usa `TestData.js` en lugar de constantes dispersas

4. **Aprovecha Custom Commands**
   - `cy.login()` es más legible que los pasos individuales

5. **Usa `cy.request()` para API**
   - Más simple que Playwright's `request` fixture

6. **Estructura: AAA (Arrange, Act, Assert)**
   - Mantiene tests legibles y mantenibles

---

## Recursos

- [Migrando de Playwright a Cypress](https://docs.cypress.io/guides/getting-started/why-cypress)
- [Cypress Best Practices](https://docs.cypress.io/guides/references/best-practices)
- [Configuración de Page Objects en Cypress](https://docs.cypress.io/guides/core-concepts/command-queue)

