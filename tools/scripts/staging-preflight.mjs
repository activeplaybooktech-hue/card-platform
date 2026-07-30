import {
  readAndValidateAndroidSigning,
  readAndValidateMobileConfig,
  readAndValidateServerConfig
} from "./staging-config.mjs";

const target = process.argv[2] ?? "all";
const actions = {
  mobile: () => readAndValidateMobileConfig(),
  server: () => readAndValidateServerConfig(),
  "android-release": () => {
    readAndValidateMobileConfig();
    readAndValidateAndroidSigning();
  },
  all: () => {
    readAndValidateMobileConfig();
    readAndValidateServerConfig();
    readAndValidateAndroidSigning();
  }
};

if (!actions[target]) {
  throw new Error(`Unsupported staging preflight target: ${target}`);
}

actions[target]();
console.log(`Staging preflight passed for ${target}. No secret values were printed.`);
