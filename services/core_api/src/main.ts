import "reflect-metadata";
import { NestFactory } from "@nestjs/core";
import { FastifyAdapter, type NestFastifyApplication } from "@nestjs/platform-fastify";
import pino from "pino";
import { AppModule } from "./app.module.js";
import { readLocalEnvironment } from "./config.js";
import { startLocalTelemetry } from "./telemetry.js";

const environment = readLocalEnvironment();
const telemetry = startLocalTelemetry(environment.OTEL_CONSOLE_EXPORTER === "true");
const logger = pino({
  level: "info",
  redact: ["req.headers.authorization", "req.headers.cookie", "*.token", "*.secret"]
});

const application = await NestFactory.create<NestFastifyApplication>(
  AppModule,
  new FastifyAdapter({ loggerInstance: logger }),
  { bufferLogs: true }
);
application.enableShutdownHooks();

await application.listen(environment.PORT, environment.HOST);
logger.info({ event: "api.started", host: environment.HOST, port: environment.PORT });

const shutdown = async (): Promise<void> => {
  await application.close();
  await telemetry?.shutdown();
};

process.once("SIGINT", () => void shutdown());
process.once("SIGTERM", () => void shutdown());
