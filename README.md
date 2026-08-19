# ParaBank Cypress Framework

Framework de automatización de pruebas E2E para ParaBank utilizando **Cypress + JavaScript** con patrón **Page Object Model (POM)**.

## 📋 Tabla de Contenidos

1. [Características](#características)
2. [Requisitos](#requisitos)
3. [Instalación](#instalación)
4. [Estructura del Proyecto](#estructura-del-proyecto)
5. [Configuración](#configuración)
6. [Uso](#uso)
7. [Escritura de Tests](#escritura-de-tests)
8. [Guía de Migración de Playwright](#guía-de-migración-de-playwright)
9. [Mejores Prácticas](#mejores-prácticas)
10. [Troubleshooting](#troubleshooting)

---

## ✨ Características

- ✅ **Cypress 13.x** - Último framework de testing E2E
- ✅ **JavaScript (ES6+)** - Sintaxis moderna y simple
- ✅ **Page Object Model** - Mantenimiento y escalabilidad
- ✅ **Tests UI + API** - Pruebas E2E completas
- ✅ **Reportes HTML** - Mochawesome Reporter
- ✅ **Videos y Screenshots** - Captura automática de fallos
- ✅ **Parallel Execution** - Ejecución en paralelo
- ✅ **Custom Commands** - Comandos reutilizables
- ✅ **Multi-browser** - Chrome, Firefox, Edge
- ✅ **CI/CD Ready** - Configurado para GitHub Actions

---

## 📦 Requisitos

- **Node.js** 14.x o superior
- **npm** 6.x o superior
- **Cypress** 13.x

Para verificar tu versión de Node.js:
```bash
node --version
npm --version
```

---

## 🚀 Instalación

### 1. Clonar el repositorio (o descargar)
```bash
git clone <repository-url>
cd parabank-cypress-framework
```

### 2. Instalar dependencias
```bash
npm install
```

Esto instalará:
- `cypress` - Framework de testing
- `cypress-mochawesome-reporter` - Generador de reportes

### 3. Crear archivo .env
```bash
cp .env.example .env
```

Edita `.env` con tu configuración:
```
BASE_URL=https://parabank.parasoft.com/parabank
API_URL=https://parabank.parasoft.com/parabank/services/bank
VALID_USERNAME=tu_usuario
VALID_PASSWORD=tu_contraseña
```

---

## 📁 Estructura del Proyecto

```
parabank-cypress-framework/
├── cypress/
│   ├── e2e/                    # Tests E2E
│   │   ├── ui/                 # Tests de interfaz
│   │   │   └── login.cy.js
│   │   ├── api/                # Tests de API
│   │   │   └── accounts.cy.js
│   │   └── e2e/                # Tests combinados
│   │       └── api-ui-combined.cy.js
│   ├── pages/                  # Page Objects
│   │   ├── BasePage.js         # Clase base
│   │   ├── LoginPage.js
│   │   └── HomePage.js
│   ├── support/                # Utilidades
│   │   ├── e2e.js              # Config principal
│   │   ├── TestData.js         # Datos de prueba
│   │   └── ApiClient.js        # Cliente API
│   ├── fixtures/               # Datos de fixtures (opcional)
│   └── reports/                # Reportes generados
├── cypress.config.js           # Config de Cypress
├── package.json                # Dependencias
├── .env.example                # Variables de entorno
├── .gitignore
└── README.md

```

---

## ⚙️ Configuración

### cypress.config.js

Archivo principal de configuración. Incluye:

```javascript
module.exports = defineConfig({
  e2e: {
    baseUrl: 'https://parabank.parasoft.com/parabank',
    defaultCommandTimeout: 7000,
    viewportWidth: 1280,
    viewportHeight: 720,
    specPattern: 'cypress/e2e/**/*.cy.js',
  }
});
```

### Configurar Variables de Entorno

En `cypress.config.js`:
```javascript
env: {
  API_URL: process.env.API_URL || 'https://...',
}
```

En tests:
```javascript
const apiUrl = Cypress.env('API_URL');
```

---

## 🎯 Uso

### Ejecutar todos los tests
```bash
npm test
```

### Ejecutar tests en modo interactivo (Cypress UI)
```bash
npm run test:open
```

### Ejecutar tests en navegador específico
```bash
npm run test:chrome      # Chrome
npm run test:firefox     # Firefox
npm run test:edge        # Edge
```

### Ejecutar tests específicos
```bash
npm run test:ui          # Solo tests UI
npm run test:api         # Solo tests API
npm run test:e2e         # Solo tests E2E
```

### Ejecutar tests por etiqueta
```bash
npm run test:smoke       # Tests con @smoke
npm run test:regression  # Tests con @regression
```

### Modo headless
```bash
npm run test:headed      # Interfaz gráfica
npm test                 # Headless (background)
```

### Modo debug
```bash
npm run test:debug
```

### Ver reportes
```bash
npm run report:open
```

---

## 🧪 Escritura de Tests

### Estructura básica de un test

```javascript
describe('Suite de Tests', () => {
  let loginPage;

  beforeEach(() => {
    loginPage = new LoginPage();
    cy.visit('/');
  });

  it('@smoke should do something', () => {
    // Arrange
    const testData = { username: 'user', password: 'pass' };

    // Act
    loginPage.login(testData.username, testData.password);

    // Assert
    cy.contains('Welcome').should('be.visible');
  });
});
```

### Usando Page Objects

```javascript
const LoginPage = require('../../pages/LoginPage');

it('should login successfully', () => {
  const loginPage = new LoginPage();
  
  // Usar métodos del Page Object
  loginPage.login('username', 'password');
  loginPage.verifyPageLoaded();
});
```

### Usando TestData

```javascript
const TestData = require('../../support/TestData');

it('should login with valid credentials', () => {
  loginPage.login(
    TestData.VALID_USER.username,
    TestData.VALID_USER.password
  );
});
```

### Llamadas API

```javascript
const ApiClient = require('../../support/ApiClient');

it('should get accounts via API', () => {
  ApiClient.getAccounts('12345').then((response) => {
    expect(response.status).to.equal(200);
    expect(response.body).to.be.an('array');
  });
});
```

### Combinando UI + API

```javascript
it('should login UI and verify accounts API', () => {
  // Login via UI
  loginPage.login(TestData.VALID_USER.username, TestData.VALID_USER.password);
  
  // Verify via API
  ApiClient.getAccounts('12345').then((response) => {
    expect(response.status).to.equal(200);
    cy.contains(response.body[0].accountNumber).should('be.visible');
  });
});
```

---

## 🔄 Guía de Migración de Playwright

### Diferencias principales

| Aspecto | Playwright | Cypress |
|---------|-----------|---------|
| **Lenguaje** | TypeScript | JavaScript |
| **Sintaxis** | `await page.goto()` | `cy.visit()` |
| **Selectores** | `page.locator()` | `cy.get()` |
| **Clicks** | `await element.click()` | `cy.get().click()` |
| **Texto** | `await element.innerText()` | `cy.get().invoke('text')` |
| **Assertions** | Expect library | Chai assertions |

### Conversión de Selectores

**Playwright:**
```typescript
private readonly usernameInput: Locator = page.locator('input[name="username"]');
```

**Cypress:**
```javascript
get usernameInput() {
  return 'input[name="username"]';
}
```

### Conversión de Métodos

#### Click

**Playwright:**
```typescript
await this.click(locator);
// O directamente:
await locator.click();
```

**Cypress:**
```javascript
this.click(selector);
// O directamente:
cy.get(selector).click();
```

#### Fill (llenar input)

**Playwright:**
```typescript
await this.fill(locator, value);
```

**Cypress:**
```javascript
this.fill(selector, value);
// Internamente:
cy.get(selector).clear().type(value);
```

#### Get Text

**Playwright:**
```typescript
return locator.innerText();
```

**Cypress:**
```javascript
return cy.get(selector).invoke('text');
```

#### Wait for Element

**Playwright:**
```typescript
await page.waitForSelector(selector);
```

**Cypress:**
```javascript
cy.get(selector, { timeout: 10000 }).should('exist');
```

### Conversión de Fixtures

**Playwright (test.fixture.ts):**
```typescript
export const test = base.extend<{ loginPage: LoginPage }>({
  loginPage: async ({ page }, use) => {
    await use(new LoginPage(page));
  },
});
```

**Cypress (e2e.js):**
```javascript
beforeEach(() => {
  loginPage = new LoginPage();
  cy.visit('/');
});
```

### Conversión de API Tests

**Playwright:**
```typescript
const response = await fetch(url, { method: 'GET' });
expect(response.status).toBe(200);
```

**Cypress:**
```javascript
cy.request('GET', url).then((response) => {
  expect(response.status).to.equal(200);
});
```

### Conversión de Models/Interfaces

**Playwright:**
```typescript
export interface User {
  username: string;
  password: string;
}
```

**Cypress:**
```javascript
// Usar comentarios JSDoc
/**
 * @typedef {Object} User
 * @property {string} username
 * @property {string} password
 */
```

---

## ✅ Mejores Prácticas

### 1. Naming Conventions

```javascript
// ✅ Nombres descriptivos
it('@smoke should login with valid credentials', () => {});
it('@regression should reject invalid password', () => {});

// ❌ Nombres genéricos
it('test login', () => {});
```

### 2. Usar Page Objects

```javascript
// ✅ Bueno
loginPage.login(username, password);

// ❌ Malo
cy.get('input[name="username"]').type(username);
cy.get('input[name="password"]').type(password);
```

### 3. Usar TestData centralizado

```javascript
// ✅ Bueno
const testUser = TestData.VALID_USER;

// ❌ Malo
const testUser = { username: 'user', password: 'pass' };
```

### 4. Usar tagging para categorizar tests

```javascript
it('@smoke @regression should do something', () => {});

// Ejecutar:
// npm run test:smoke
// npm run test:regression
```

### 5. Estructura AAA (Arrange, Act, Assert)

```javascript
it('should transfer money', () => {
  // Arrange
  const transferAmount = 100;

  // Act
  transferPage.fillAmount(transferAmount);
  transferPage.clickTransfer();

  // Assert
  cy.contains('Transfer successful').should('be.visible');
});
```

### 6. Usar cy.wait() con interceptar

```javascript
cy.intercept('POST', '/api/login').as('loginRequest');
loginPage.login(username, password);
cy.wait('@loginRequest');
```

### 7. Limpiar datos después de tests

```javascript
afterEach(() => {
  // Limpiar cookies, localStorage, etc.
  cy.clearCookies();
  cy.window().then(win => win.localStorage.clear());
});
```

---

## 🐛 Troubleshooting

### Problema: "cy is not defined"

**Solución:** Asegúrate de que estés dentro de un contexto de Cypress:

```javascript
// ❌ Fuera del contexto de Cypress
class MyClass {
  myMethod() {
    cy.visit('/'); // Error
  }
}

// ✅ Dentro del contexto de Cypress
describe('Suite', () => {
  it('test', () => {
    cy.visit('/'); // Correcto
  });
});
```

### Problema: "Element not found"

**Solución:** Verificar que el selector sea correcto:

```javascript
// Usar Cypress Selector Playground
// Presiona ctrl+` en Cypress UI

// Verificar que el elemento exista
cy.get('selector').should('exist');
```

### Problema: "Timeout"

**Solución:** Aumentar timeout o esperar elemento

```javascript
// Opción 1: Aumentar timeout
cy.get('selector', { timeout: 15000 });

// Opción 2: Esperar elemento
cy.get('selector').should('be.visible');

// Opción 3: Esperar request
cy.intercept('GET', '/api/data').as('getData');
cy.wait('@getData');
```

### Problema: "Tests pasan localmente pero fallan en CI"

**Solución:**
1. Verificar timeouts
2. Agregar esperas explícitas
3. Usar headless browser
4. Verificar que la URL base sea correcta

```javascript
// En CI, es más lento
cy.get('selector', { timeout: 10000 });
```

### Problema: "Cannot find module"

**Solución:** Verificar rutas de importación

```javascript
// ✅ Correcto (desde el archivo actual)
const BasePage = require('../BasePage');

// ❌ Incorrecto
const BasePage = require('BasePage');
```

---

## 📚 Recursos Útiles

- [Documentación oficial de Cypress](https://docs.cypress.io)
- [Best Practices de Cypress](https://docs.cypress.io/guides/references/best-practices)
- [Cypress Examples](https://github.com/cypress-io/cypress-example-kitchensink)
- [Page Object Model Pattern](https://www.cypress.io/blog/2019/01/03/stop-using-page-objects-and-start-using-app-actions/)

---

## 📝 Convenciones de Commits

```bash
git commit -m "feat: agregar test de login"
git commit -m "fix: corregir selector en LoginPage"
git commit -m "chore: actualizar dependencias"
```

---

## 🤝 Contribución

1. Crear rama: `git checkout -b feature/nueva-caracteristica`
2. Hacer cambios y tests
3. Commit: `git commit -m "feature: descripción"`
4. Push: `git push origin feature/nueva-caracteristica`
5. Pull Request

---

## 📄 Licencia

MIT License - 2024

---

## 📞 Soporte

Para preguntas o issues, contactar al equipo de QA.

---

**Última actualización:** Agosto 2024
