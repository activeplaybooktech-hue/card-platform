# Requirement Authoring Rules

## Scope

Các task chạy trong thư mục này là BA/documentation tasks.

Chỉ được sửa:

- docs/requirements/**
- docs/decisions/**
- docs/traceability/**
- docs/reviews/**
- tests/acceptance/**

Không được sửa:

- apps/**
- services/**
- workers/**
- supabase/migrations/**
- infrastructure/**
- production source code

## Mandatory rules

1. Final Pack là nguồn đầu vào hiện hành.
2. Không tự quyết định thay Product Owner.
3. Vấn đề chưa chốt phải ghi `[OWNER DECISION REQUIRED]`.
4. Giả định tạm thời phải ghi `[ASSUMPTION]`.
5. Không hard-code theo ví dụ CHÓ + NHẢY.
6. Hệ thống phải hỗ trợ đa chủ đề và đa loại tri thức.
7. Mỗi người lớn có tài khoản riêng.
8. Trẻ không phải Auth User.
9. Public Card ID không cấp ownership.
10. AI Agent không được approve hoặc publish.
11. Không tạo nội dung AI trong phiên chơi của trẻ.
12. Không autoplay.
13. SCREEN_HANDOFF là trạng thái bắt buộc.
14. Mỗi requirement phải kiểm thử được.
15. Mỗi requirement phải có traceability.
16. Không chỉ viết happy path.
17. Authorization phải được thực thi ở backend.
18. Không được tự thay đổi quyết định đã được đánh dấu APPROVED.

## Required use-case contents

Mỗi Use Case phải có:

- metadata;
- actors;
- trigger;
- preconditions;
- postconditions;
- main flow;
- alternative flows;
- exception flows;
- business rules;
- permissions;
- UI states;
- validations;
- data changes;
- transaction boundary;
- idempotency;
- concurrency;
- API mapping;
- events;
- errors;
- audit;
- telemetry;
- NFR;
- Gherkin acceptance;
- traceability;
- owner decisions;
- Definition of Ready;
- Definition of Done.
