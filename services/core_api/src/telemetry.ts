import { ConsoleSpanExporter, SimpleSpanProcessor } from "@opentelemetry/sdk-trace-base";
import { NodeSDK } from "@opentelemetry/sdk-node";

export const startLocalTelemetry = (enabled: boolean): NodeSDK | undefined => {
  if (!enabled) {
    return undefined;
  }

  const sdk = new NodeSDK({
    serviceName: "active-playbook-core-api-local",
    spanProcessors: [new SimpleSpanProcessor(new ConsoleSpanExporter())]
  });
  sdk.start();
  return sdk;
};
