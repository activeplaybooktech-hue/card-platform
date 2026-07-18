export type ErrorDetails = Readonly<Record<string, unknown>>;

export class AppError extends Error {
  public constructor(
    public readonly code: string,
    message: string,
    public readonly retryable = false,
    public readonly details: ErrorDetails = {}
  ) {
    super(message);
    this.name = new.target.name;
  }
}

export class ValidationError extends AppError {}
export class DomainError extends AppError {}
export class AuthorizationError extends AppError {}
export class ConflictError extends AppError {}
export class RetryableError extends AppError {
  public constructor(code: string, message: string, details: ErrorDetails = {}) {
    super(code, message, true, details);
  }
}
