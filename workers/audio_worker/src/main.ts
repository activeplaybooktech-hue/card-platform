export interface AudioWorkerShell {
  readonly providerCallsEnabled: false;
  start(): Promise<void>;
}

export const audioWorkerShell: AudioWorkerShell = {
  providerCallsEnabled: false,
  start: async () => Promise.resolve()
};

await audioWorkerShell.start();
