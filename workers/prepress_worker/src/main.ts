export interface PrepressWorkerShell {
  readonly providerCallsEnabled: false;
  start(): Promise<void>;
}

export const prepressWorkerShell: PrepressWorkerShell = {
  providerCallsEnabled: false,
  start: async () => Promise.resolve()
};

await prepressWorkerShell.start();
