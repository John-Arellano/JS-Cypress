const { defineConfig } = require("cypress");

module.exports = defineConfig({
  e2e: {
    baseUrl: process.env.BASE_URL || "https://parabank.parasoft.com/parabank",
    setupNodeEvents(on, config) {
      // event listeners can be registered here
      //require('cypress-mochawesome-reporter/plugin')(on);
    },
    viewportWidth: 1280,
    viewportHeight: 720,
    defaultCommandTimeout: 7000,
    requestTimeout: 5000,
    responseTimeout: 5000,
    chromeWebSecurity: false,
    video: true,
    videoUploadOnPasses: false,
    screenshotOnRunFailure: true,
    specPattern: "cypress/e2e/**/*.cy.js",
    supportFile: "cypress/support/e2e.js",
  },
  env: {
    API_URL:
      process.env.API_URL ||
      "https://parabank.parasoft.com/parabank/services/bank",
  },
  reporter: "cypress-mochawesome-reporter",
  reporterOptions: {
    charts: true,
    reportDir: "cypress/reports",
    reportFilename: "index.html",
    embeddedScreenshots: true,
    inlineAssets: true,
  },
});
