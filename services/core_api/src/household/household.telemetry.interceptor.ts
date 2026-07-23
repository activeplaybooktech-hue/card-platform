import { SpanStatusCode, trace } from "@opentelemetry/api";
import {
  Injectable,
  type CallHandler,
  type ExecutionContext,
  type NestInterceptor
} from "@nestjs/common";
import type { Observable } from "rxjs";
import { tap } from "rxjs";

interface TelemetryRequest {
  readonly method: string;
  readonly correlationId?: string;
  readonly routeOptions?: { readonly url?: string };
}

@Injectable()
export class HouseholdTelemetryInterceptor implements NestInterceptor {
  public intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    const request = context.switchToHttp().getRequest<TelemetryRequest>();
    const span = trace.getTracer("active-playbook.household").startSpan("household.http", {
      attributes: {
        "http.request.method": request.method,
        "http.route": request.routeOptions?.url ?? "unknown",
        "household.handler": context.getHandler().name,
        ...(request.correlationId === undefined
          ? {}
          : { "household.correlation_id": request.correlationId })
      }
    });

    return next.handle().pipe(
      tap({
        complete: () => {
          span.setAttribute("household.outcome", "SUCCESS");
          span.setStatus({ code: SpanStatusCode.OK });
          span.end();
        },
        error: (error: unknown) => {
          const errorCode =
            typeof error === "object" && error !== null && "code" in error
              ? String(error.code)
              : "UNEXPECTED_ERROR";
          span.setAttribute("household.outcome", "ERROR");
          span.setAttribute("household.error_code", errorCode);
          span.setStatus({ code: SpanStatusCode.ERROR });
          span.end();
        }
      })
    );
  }
}
