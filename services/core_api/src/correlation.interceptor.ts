import { Injectable } from "@nestjs/common";
import type { CallHandler, ExecutionContext, NestInterceptor } from "@nestjs/common";
import { randomUUID } from "node:crypto";
import type { Observable } from "rxjs";
import { z } from "zod";

interface HeaderRequest {
  headers: Readonly<Record<string, string | string[] | undefined>>;
  correlationId?: string;
}

interface HeaderReply {
  header(name: string, value: string): void;
}

@Injectable()
export class CorrelationInterceptor implements NestInterceptor {
  public intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    const http = context.switchToHttp();
    const request = http.getRequest<HeaderRequest>();
    const reply = http.getResponse<HeaderReply>();
    const supplied = request.headers["x-correlation-id"];
    const correlationId =
      typeof supplied === "string" && z.uuid().safeParse(supplied).success
        ? supplied
        : randomUUID();

    request.correlationId = correlationId;
    reply.header("x-correlation-id", correlationId);
    return next.handle();
  }
}
