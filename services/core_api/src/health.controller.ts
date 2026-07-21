import { Controller, Get } from "@nestjs/common";

export interface ProbeResponse {
  readonly status: "ok" | "ready";
  readonly service: "core-api";
}

@Controller()
export class HealthController {
  @Get("health")
  public health(): ProbeResponse {
    return { status: "ok", service: "core-api" };
  }

  @Get("ready")
  public ready(): ProbeResponse {
    return { status: "ready", service: "core-api" };
  }
}
