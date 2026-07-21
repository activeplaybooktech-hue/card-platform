export interface MediaWorkerShell {
  readonly providerCallsEnabled: false;
  start(): Promise<void>;
}

export const mediaWorkerShell: MediaWorkerShell = {
  providerCallsEnabled: false,
  start: async () => Promise.resolve()
};

await mediaWorkerShell.start();
