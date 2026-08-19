# 🚀 Guía Rápida de Inicio - ParaBank Cypress Framework

¡Bienvenido! Este documento te ayudará a empezar en 5 minutos.

---

## 1️⃣ Instalación (2 minutos)

### Descarga e instala Node.js
```bash
# Verifica que tengas Node.js 14+
node --version  # Debe ser v14 o superior
npm --version   # Debe ser v6 o superior
```

### Clona o descarga el proyecto
```bash
# Opción 1: Git
git clone <url-del-repo>
cd parabank-cypress-framework

# Opción 2: Descarga el ZIP
# Extrae parabank-cypress-framework.zip
cd parabank-cypress-framework
```

### Instala las dependencias
```bash
npm install
```

---

## 2️⃣ Configuración (1 minuto)

### Crea el archivo .env
```bash
# Copiar el archivo de ejemplo
cp .env.example .env

# Editar .env con tu editor favorito
# Cambiar VALID_USERNAME y VALID_PASSWORD
```

**Contenido mínimo de .env:**
```
BASE_URL=https://parabank.parasoft.com/parabank
API_URL=https://parabank.parasoft.com/parabank/services/bank
VALID_USERNAME=testuser01
VALID_PASSWORD=password
```

---

## 3️⃣ Ejecuta un test (1 minuto)

### Opción A: Modo headless (sin interfaz)
```bash
npm test
```

### Opción B: Modo interactivo (recomendado para empezar)
```bash
npm run test:open
```

Esto abrirá la interfaz de Cypress donde puedes:
- Ver los tests en tiempo real
- Hacer debugging
- Ver screenshots y videos
- Inspeccionar elementos

### Opción C: Ejecutar un test específico
```bash
npm run test:smoke    # Solo tests con @smoke
npm run test:ui       # Solo tests de interfaz
npm run test:api      # Solo tests de API
```

---

## 4️⃣ Ver los resultados (1 minuto)

### Ver reporte HTML
```bash
npm run report:open
```

Esto abrirá un reporte bonito con:
- Resumen de tests
- Screenshots de fallos
- Videos de ejecución
- Gráficas y estadísticas

---

## ✅ ¡Listo! Ahora qué?

### Estructura del Proyecto
```
cypress/
├── e2e/              # Tests (dónde escribes tests nuevos)
│   ├── ui/           # Tests de interfaz
│   ├── api/          # Tests de API
│   └── e2e/          # Tests E2E combinados
├── pages/            # Page Objects (localizadores)
└── support/          # Utilidades
```

### Para escribir un test nuevo:

1. **Crea el archivo test**
   ```bash
   # Ejemplo: cypress/e2e/ui/transfer.cy.js
   ```

2. **Usa este template:**
   ```javascript
   const LoginPage = require('../../pages/LoginPage');
   const HomePage = require('../../pages/HomePage');
   const TestData = require('../../support/TestData');

   describe('Transfer Money', () => {
     let loginPage;
     let homePage;

     beforeEach(() => {
       loginPage = new LoginPage();
       homePage = new HomePage();
       cy.visit('/');
     });

     it('@smoke should transfer money', () => {
       // Arrange
       const amount = 100;

       // Act
       loginPage.login(TestData.VALID_USER.username, TestData.VALID_USER.password);
       homePage.clickTransfer();

       // Assert
       cy.contains('Transfer successful').should('be.visible');
     });
   });
   ```

3. **Ejecuta el test**
   ```bash
   npm run test:open
   ```

---

## 🧩 Componentes Principales

### 1. Page Objects (cypress/pages/)
Contienen los selectores y métodos para interactuar con cada página:
- `BasePage.js` - Métodos comunes
- `LoginPage.js` - Página de login
- `HomePage.js` - Página principal

### 2. Tests (cypress/e2e/)
Archivos con los tests (*.cy.js):
- `login.cy.js` - Tests de login
- `accounts.cy.js` - Tests de API
- `example.cy.js` - 15 ejemplos de patrones

### 3. Utilidades (cypress/support/)
- `ApiClient.js` - Hacer llamadas API
- `TestData.js` - Datos reutilizables
- `e2e.js` - Configuración global

---

## 📝 Comandos Útiles

```bash
# Ejecutar todos los tests (headless)
npm test

# Interfaz interactiva de Cypress (RECOMENDADO)
npm run test:open

# Tests específicos
npm run test:ui          # Solo UI tests
npm run test:api         # Solo API tests
npm run test:e2e         # Solo E2E tests

# Por tags
npm run test:smoke       # @smoke
npm run test:regression  # @regression

# Por navegador
npm run test:chrome      # Chrome
npm run test:firefox     # Firefox
npm run test:edge        # Edge

# Otros
npm run test:headed      # Con interfaz gráfica
npm run test:debug       # Modo debug
npm run report:open      # Ver reporte HTML
```

---

## 🐛 Troubleshooting Rápido

### "npm: command not found"
→ Instala Node.js desde https://nodejs.org/

### "Cannot find module 'cypress'"
→ Ejecuta `npm install`

### "Tests pasan localmente pero fallan en CI"
→ Verifica que .env tenga las credenciales correctas

### "No puedo ver la interfaz de Cypress"
→ Intenta: `npm run test:open`

### "Los selectores no funcionan"
→ Verifica los selectores en `cypress/pages/`
→ Usa Cypress Selector Playground (presiona ctrl+`)

---

## 📚 Documentación Completa

Para más información:
- **README.md** - Guía completa y detallada
- **MIGRATION_GUIDE.md** - Cómo migrar de Playwright
- **SUMMARY.md** - Resumen de cambios
- **example.cy.js** - 15 patrones de testing

---

## 💡 Tips Importantes

1. **No uses `cy.wait(1000)`** 
   - En lugar de esperar tiempo, espera a elementos o requests
   ```javascript
   // ❌ Malo
   cy.wait(1000);
   
   // ✅ Bueno
   cy.get('.loading').should('not.exist');
   ```

2. **Usa Page Objects**
   ```javascript
   // ✅ Bueno
   loginPage.login(user, pass);
   
   // ❌ Malo
   cy.get('input[name="username"]').type(user);
   ```

3. **Estructura Arrange-Act-Assert**
   ```javascript
   it('test', () => {
     // Arrange - Preparar datos
     const user = TestData.VALID_USER;
     
     // Act - Realizar acciones
     loginPage.login(user.username, user.password);
     
     // Assert - Verificar resultados
     cy.get('.success').should('be.visible');
   });
   ```

4. **Centraliza datos**
   - Usa `TestData.js` para todos los datos
   - Facilita cambios y mantenimiento

5. **Usa tags para categorizar**
   ```javascript
   it('@smoke @critical should do something', () => {
     // Este test tiene tags
   });
   ```

---

## 🎯 Próximos Pasos

1. ✅ **Ejecuta los tests de ejemplo**
   ```bash
   npm run test:open
   ```

2. ✅ **Lee example.cy.js**
   - Contiene 15 patrones prácticos
   - Cópialo y adáptalo

3. ✅ **Crea un test nuevo**
   - Usa la template de arriba
   - Ejecuta y debugea

4. ✅ **Lee la documentación**
   - README.md para detalles
   - MIGRATION_GUIDE.md si vienes de Playwright

---

## 🚨 En Caso de Problemas

### Check list de troubleshooting:

- [ ] ¿Instalaste Node.js? (`node --version`)
- [ ] ¿Ejecutaste `npm install`?
- [ ] ¿Creaste el archivo `.env`?
- [ ] ¿Actualizaste las credenciales en `.env`?
- [ ] ¿Usas la URL correcta?

### Si todo lo anterior está bien:
1. Abre una issue en GitHub
2. Incluye:
   - Versión de Node.js (`node --version`)
   - Versión de Cypress (`npm list cypress`)
   - El error completo
   - Screenshots si es posible

---

## 📞 Recursos Útiles

- **Cypress Docs**: https://docs.cypress.io
- **Cypress Best Practices**: https://docs.cypress.io/guides/references/best-practices
- **Selector Playground**: Presiona `ctrl+`` en Cypress UI
- **Cypress Examples**: https://github.com/cypress-io/cypress-example-kitchensink

---

## 🎉 ¡Éxito!

Ahora estás listo para:
- ✅ Escribir tests E2E
- ✅ Automatizar la UI
- ✅ Testear APIs
- ✅ Generar reportes

**¡Diviértete testeando!** 🚀

---

**Última actualización:** Agosto 2024
**Versión:** 1.0.0
