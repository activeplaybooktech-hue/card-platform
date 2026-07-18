import type { CorrelationId, IdempotencyKey } from "@active-playbook/domain";

export interface ApiRequest<Body = undefined> {
  readonly method: "GET" | "POST" | "PUT" | "PATCH" | "DELETE";
  readonly path: string;
  readonly correlationId: CorrelationId;
  readonly idempotencyKey?: IdempotencyKey;
  readonly body?: Body;
}

export interface ApiResponse<Body> {
  readonly status: number;
  readonly correlationId: CorrelationId;
  readonly body: Body;
}

export interface ApiTransport {
  send<ResponseBody, RequestBody = undefined>(
    request: ApiRequest<RequestBody>
  ): Promise<ApiResponse<ResponseBody>>;
}

export const assertCommandHeaders = (request: ApiRequest<unknown>): void => {
  if (request.method === "POST" && request.idempotencyKey === undefined) {
    throw new TypeError("POST commands require an idempotency key");
  }
};
