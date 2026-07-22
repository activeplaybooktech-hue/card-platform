import { Catch, HttpException, type ArgumentsHost, type ExceptionFilter } from "@nestjs/common";
import { ZodError } from "zod";
import { IdentityHttpError } from "./identity.errors.js";

interface ErrorRequest {
  readonly correlationId?: string;
}

interface ErrorReply {
  status(code: number): ErrorReply;
  send(body: unknown): void;
}

@Catch()
export class IdentityExceptionFilter implements ExceptionFilter {
  public catch(error: unknown, host: ArgumentsHost): void {
    const http = host.switchToHttp();
    const request = http.getRequest<ErrorRequest>();
    const reply = http.getResponse<ErrorReply>();
    const correlationId = request.correlationId ?? "00000000-0000-0000-0000-000000000000";

    if (error instanceof IdentityHttpError) {
      reply.status(error.statusCode).send({
        code: error.code,
        message: error.message,
        correlation_id: correlationId,
        ...(typeof error.details.retry_after_seconds === "number"
          ? { retry_after_seconds: error.details.retry_after_seconds }
          : {}),
        ...(typeof error.details.current_version === "number"
          ? { current_version: error.details.current_version }
          : {})
      });
      return;
    }

    if (error instanceof ZodError) {
      reply.status(400).send({
        code: "AUTH_INVALID_CREDENTIALS",
        message: "Yêu cầu chưa hợp lệ. Vui lòng kiểm tra và thử lại.",
        correlation_id: correlationId
      });
      return;
    }

    if (error instanceof HttpException) {
      reply.status(error.getStatus()).send(error.getResponse());
      return;
    }

    reply.status(500).send({
      code: "AUDIT_WRITE_FAILED",
      message: "Hệ thống tạm thời chưa thể thực hiện thao tác này.",
      correlation_id: correlationId
    });
  }
}
