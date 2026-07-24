# Scan, Physical Card Recognition & Linker Runtime — Visual Batch A/B/C/D Gallery

Status: **PENDING HUMAN VISUAL APPROVAL**. Đây là BA review candidates render từ static HTML fixture xác định; không phải production implementation hoặc approved regression baseline.

## Delivery summary

| Screen | Name | Batch | Rendered canonical states | PNG | Render-blocked states |
|---|---|---|---:|---:|---|
| F-028 | Quét thẻ | A/C | 11 | 72 | None |
| F-029 | Chọn thẻ theo cách khác | A/B/C | 11 | 48 | None |
| F-030 | Kết quả kết hợp thẻ | B/C | 10 | 80 | None |
| O-008 | Biên tập quan hệ và quy tắc kết hợp | D | 13 | 26 | None |

## Boundary preserved

```text
Physical Card Decode
        ↓
Public Card Resolution
        ↓
Edition / Recall / Compatibility
        ↓
Card Selection Set
        ↓
Linker Resolution
        ↓
Resolution Result
        ↓
Play Session
```

Scan, Linker và Play Session không bị gộp. Nhận diện Public Card ID không cấp ownership hoặc entitlement. `SCREEN_HANDOFF` và episode playback không xuất hiện trong visual source này.

## Render contract

- Source: `prototypes/scan-recognition-linker/index.html`.
- Method: `STATIC_HTML_PLAYWRIGHT` with local Chromium.
- Family viewports: 360×800, 390×844, 430×932, 1024×1366.
- Operator viewports: 1280×800, 1440×1024.
- Synthetic multi-topic fixtures only; no camera, network, production service, AI generation or production data.
- User-facing language gate fails closed before capture.
- Human visual approval remains `PENDING`; reviewer is `UNASSIGNED`.

## F-028 — Quét thẻ
### F-028 / DEFAULT / 360x800 / v1

![F-028 / DEFAULT / 360x800 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__DEFAULT__360x800__v1.png)

### F-028 / DEFAULT / 390x844 / v1

![F-028 / DEFAULT / 390x844 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__DEFAULT__390x844__v1.png)

### F-028 / DEFAULT / 430x932 / v1

![F-028 / DEFAULT / 430x932 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__DEFAULT__430x932__v1.png)

### F-028 / DEFAULT / 1024x1366 / v1

![F-028 / DEFAULT / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__DEFAULT__1024x1366__v1.png)

### F-028 / LOADING / 360x800 / v1

![F-028 / LOADING / 360x800 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__LOADING__360x800__v1.png)

### F-028 / LOADING / 390x844 / v1

![F-028 / LOADING / 390x844 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__LOADING__390x844__v1.png)

### F-028 / LOADING / 430x932 / v1

![F-028 / LOADING / 430x932 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__LOADING__430x932__v1.png)

### F-028 / LOADING / 1024x1366 / v1

![F-028 / LOADING / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__LOADING__1024x1366__v1.png)

### F-028 / SUCCESS / 360x800 / v1

![F-028 / SUCCESS / 360x800 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__SUCCESS__360x800__v1.png)

### F-028 / SUCCESS / 390x844 / v1

![F-028 / SUCCESS / 390x844 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__SUCCESS__390x844__v1.png)

### F-028 / SUCCESS / 430x932 / v1

![F-028 / SUCCESS / 430x932 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__SUCCESS__430x932__v1.png)

### F-028 / SUCCESS / 1024x1366 / v1

![F-028 / SUCCESS / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__SUCCESS__1024x1366__v1.png)

### F-028 / SUCCESS / 360x800 / v2

![F-028 / SUCCESS / 360x800 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__SUCCESS__360x800__v2.png)

### F-028 / SUCCESS / 390x844 / v2

![F-028 / SUCCESS / 390x844 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__SUCCESS__390x844__v2.png)

### F-028 / SUCCESS / 430x932 / v2

![F-028 / SUCCESS / 430x932 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__SUCCESS__430x932__v2.png)

### F-028 / SUCCESS / 1024x1366 / v2

![F-028 / SUCCESS / 1024x1366 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__SUCCESS__1024x1366__v2.png)

### F-028 / ERROR_RECOVERABLE / 360x800 / v1

![F-028 / ERROR_RECOVERABLE / 360x800 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_RECOVERABLE__360x800__v1.png)

### F-028 / ERROR_RECOVERABLE / 390x844 / v1

![F-028 / ERROR_RECOVERABLE / 390x844 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_RECOVERABLE__390x844__v1.png)

### F-028 / ERROR_RECOVERABLE / 430x932 / v1

![F-028 / ERROR_RECOVERABLE / 430x932 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_RECOVERABLE__430x932__v1.png)

### F-028 / ERROR_RECOVERABLE / 1024x1366 / v1

![F-028 / ERROR_RECOVERABLE / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_RECOVERABLE__1024x1366__v1.png)

### F-028 / ERROR_RECOVERABLE / 360x800 / v2

![F-028 / ERROR_RECOVERABLE / 360x800 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_RECOVERABLE__360x800__v2.png)

### F-028 / ERROR_RECOVERABLE / 390x844 / v2

![F-028 / ERROR_RECOVERABLE / 390x844 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_RECOVERABLE__390x844__v2.png)

### F-028 / ERROR_RECOVERABLE / 430x932 / v2

![F-028 / ERROR_RECOVERABLE / 430x932 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_RECOVERABLE__430x932__v2.png)

### F-028 / ERROR_RECOVERABLE / 1024x1366 / v2

![F-028 / ERROR_RECOVERABLE / 1024x1366 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_RECOVERABLE__1024x1366__v2.png)

### F-028 / ERROR_RECOVERABLE / 360x800 / v3

![F-028 / ERROR_RECOVERABLE / 360x800 / v3](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_RECOVERABLE__360x800__v3.png)

### F-028 / ERROR_RECOVERABLE / 390x844 / v3

![F-028 / ERROR_RECOVERABLE / 390x844 / v3](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_RECOVERABLE__390x844__v3.png)

### F-028 / ERROR_RECOVERABLE / 430x932 / v3

![F-028 / ERROR_RECOVERABLE / 430x932 / v3](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_RECOVERABLE__430x932__v3.png)

### F-028 / ERROR_RECOVERABLE / 1024x1366 / v3

![F-028 / ERROR_RECOVERABLE / 1024x1366 / v3](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_RECOVERABLE__1024x1366__v3.png)

### F-028 / ERROR_BLOCKING / 360x800 / v1

![F-028 / ERROR_BLOCKING / 360x800 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__360x800__v1.png)

### F-028 / ERROR_BLOCKING / 390x844 / v1

![F-028 / ERROR_BLOCKING / 390x844 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__390x844__v1.png)

### F-028 / ERROR_BLOCKING / 430x932 / v1

![F-028 / ERROR_BLOCKING / 430x932 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__430x932__v1.png)

### F-028 / ERROR_BLOCKING / 1024x1366 / v1

![F-028 / ERROR_BLOCKING / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__1024x1366__v1.png)

### F-028 / ERROR_BLOCKING / 360x800 / v2

![F-028 / ERROR_BLOCKING / 360x800 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__360x800__v2.png)

### F-028 / ERROR_BLOCKING / 390x844 / v2

![F-028 / ERROR_BLOCKING / 390x844 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__390x844__v2.png)

### F-028 / ERROR_BLOCKING / 430x932 / v2

![F-028 / ERROR_BLOCKING / 430x932 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__430x932__v2.png)

### F-028 / ERROR_BLOCKING / 1024x1366 / v2

![F-028 / ERROR_BLOCKING / 1024x1366 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__1024x1366__v2.png)

### F-028 / ERROR_BLOCKING / 360x800 / v3

![F-028 / ERROR_BLOCKING / 360x800 / v3](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__360x800__v3.png)

### F-028 / ERROR_BLOCKING / 390x844 / v3

![F-028 / ERROR_BLOCKING / 390x844 / v3](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__390x844__v3.png)

### F-028 / ERROR_BLOCKING / 430x932 / v3

![F-028 / ERROR_BLOCKING / 430x932 / v3](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__430x932__v3.png)

### F-028 / ERROR_BLOCKING / 1024x1366 / v3

![F-028 / ERROR_BLOCKING / 1024x1366 / v3](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__1024x1366__v3.png)

### F-028 / ERROR_BLOCKING / 360x800 / v4

![F-028 / ERROR_BLOCKING / 360x800 / v4](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__360x800__v4.png)

### F-028 / ERROR_BLOCKING / 390x844 / v4

![F-028 / ERROR_BLOCKING / 390x844 / v4](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__390x844__v4.png)

### F-028 / ERROR_BLOCKING / 430x932 / v4

![F-028 / ERROR_BLOCKING / 430x932 / v4](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__430x932__v4.png)

### F-028 / ERROR_BLOCKING / 1024x1366 / v4

![F-028 / ERROR_BLOCKING / 1024x1366 / v4](../../design/screens/scan-recognition-linker/F-028/F-028__ERROR_BLOCKING__1024x1366__v4.png)

### F-028 / OFFLINE / 360x800 / v1

![F-028 / OFFLINE / 360x800 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__OFFLINE__360x800__v1.png)

### F-028 / OFFLINE / 390x844 / v1

![F-028 / OFFLINE / 390x844 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__OFFLINE__390x844__v1.png)

### F-028 / OFFLINE / 430x932 / v1

![F-028 / OFFLINE / 430x932 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__OFFLINE__430x932__v1.png)

### F-028 / OFFLINE / 1024x1366 / v1

![F-028 / OFFLINE / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__OFFLINE__1024x1366__v1.png)

### F-028 / OFFLINE / 360x800 / v2

![F-028 / OFFLINE / 360x800 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__OFFLINE__360x800__v2.png)

### F-028 / OFFLINE / 390x844 / v2

![F-028 / OFFLINE / 390x844 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__OFFLINE__390x844__v2.png)

### F-028 / OFFLINE / 430x932 / v2

![F-028 / OFFLINE / 430x932 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__OFFLINE__430x932__v2.png)

### F-028 / OFFLINE / 1024x1366 / v2

![F-028 / OFFLINE / 1024x1366 / v2](../../design/screens/scan-recognition-linker/F-028/F-028__OFFLINE__1024x1366__v2.png)

### F-028 / PERMISSION_REQUIRED / 360x800 / v1

![F-028 / PERMISSION_REQUIRED / 360x800 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__PERMISSION_REQUIRED__360x800__v1.png)

### F-028 / PERMISSION_REQUIRED / 390x844 / v1

![F-028 / PERMISSION_REQUIRED / 390x844 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__PERMISSION_REQUIRED__390x844__v1.png)

### F-028 / PERMISSION_REQUIRED / 430x932 / v1

![F-028 / PERMISSION_REQUIRED / 430x932 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__PERMISSION_REQUIRED__430x932__v1.png)

### F-028 / PERMISSION_REQUIRED / 1024x1366 / v1

![F-028 / PERMISSION_REQUIRED / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__PERMISSION_REQUIRED__1024x1366__v1.png)

### F-028 / PERMISSION_DENIED / 360x800 / v1

![F-028 / PERMISSION_DENIED / 360x800 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__PERMISSION_DENIED__360x800__v1.png)

### F-028 / PERMISSION_DENIED / 390x844 / v1

![F-028 / PERMISSION_DENIED / 390x844 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__PERMISSION_DENIED__390x844__v1.png)

### F-028 / PERMISSION_DENIED / 430x932 / v1

![F-028 / PERMISSION_DENIED / 430x932 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__PERMISSION_DENIED__430x932__v1.png)

### F-028 / PERMISSION_DENIED / 1024x1366 / v1

![F-028 / PERMISSION_DENIED / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__PERMISSION_DENIED__1024x1366__v1.png)

### F-028 / SESSION_EXPIRED / 360x800 / v1

![F-028 / SESSION_EXPIRED / 360x800 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__SESSION_EXPIRED__360x800__v1.png)

### F-028 / SESSION_EXPIRED / 390x844 / v1

![F-028 / SESSION_EXPIRED / 390x844 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__SESSION_EXPIRED__390x844__v1.png)

### F-028 / SESSION_EXPIRED / 430x932 / v1

![F-028 / SESSION_EXPIRED / 430x932 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__SESSION_EXPIRED__430x932__v1.png)

### F-028 / SESSION_EXPIRED / 1024x1366 / v1

![F-028 / SESSION_EXPIRED / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__SESSION_EXPIRED__1024x1366__v1.png)

### F-028 / REDUCED_MOTION / 360x800 / v1

![F-028 / REDUCED_MOTION / 360x800 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__REDUCED_MOTION__360x800__v1.png)

### F-028 / REDUCED_MOTION / 390x844 / v1

![F-028 / REDUCED_MOTION / 390x844 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__REDUCED_MOTION__390x844__v1.png)

### F-028 / REDUCED_MOTION / 430x932 / v1

![F-028 / REDUCED_MOTION / 430x932 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__REDUCED_MOTION__430x932__v1.png)

### F-028 / REDUCED_MOTION / 1024x1366 / v1

![F-028 / REDUCED_MOTION / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__REDUCED_MOTION__1024x1366__v1.png)

### F-028 / LARGE_TEXT / 360x800 / v1

![F-028 / LARGE_TEXT / 360x800 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__LARGE_TEXT__360x800__v1.png)

### F-028 / LARGE_TEXT / 390x844 / v1

![F-028 / LARGE_TEXT / 390x844 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__LARGE_TEXT__390x844__v1.png)

### F-028 / LARGE_TEXT / 430x932 / v1

![F-028 / LARGE_TEXT / 430x932 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__LARGE_TEXT__430x932__v1.png)

### F-028 / LARGE_TEXT / 1024x1366 / v1

![F-028 / LARGE_TEXT / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-028/F-028__LARGE_TEXT__1024x1366__v1.png)

## F-029 — Chọn thẻ theo cách khác
### F-029 / DEFAULT / 360x800 / v1

![F-029 / DEFAULT / 360x800 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__DEFAULT__360x800__v1.png)

### F-029 / DEFAULT / 390x844 / v1

![F-029 / DEFAULT / 390x844 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__DEFAULT__390x844__v1.png)

### F-029 / DEFAULT / 430x932 / v1

![F-029 / DEFAULT / 430x932 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__DEFAULT__430x932__v1.png)

### F-029 / DEFAULT / 1024x1366 / v1

![F-029 / DEFAULT / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__DEFAULT__1024x1366__v1.png)

### F-029 / LOADING / 360x800 / v1

![F-029 / LOADING / 360x800 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__LOADING__360x800__v1.png)

### F-029 / LOADING / 390x844 / v1

![F-029 / LOADING / 390x844 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__LOADING__390x844__v1.png)

### F-029 / LOADING / 430x932 / v1

![F-029 / LOADING / 430x932 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__LOADING__430x932__v1.png)

### F-029 / LOADING / 1024x1366 / v1

![F-029 / LOADING / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__LOADING__1024x1366__v1.png)

### F-029 / EMPTY / 360x800 / v1

![F-029 / EMPTY / 360x800 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__EMPTY__360x800__v1.png)

### F-029 / EMPTY / 390x844 / v1

![F-029 / EMPTY / 390x844 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__EMPTY__390x844__v1.png)

### F-029 / EMPTY / 430x932 / v1

![F-029 / EMPTY / 430x932 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__EMPTY__430x932__v1.png)

### F-029 / EMPTY / 1024x1366 / v1

![F-029 / EMPTY / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__EMPTY__1024x1366__v1.png)

### F-029 / SUCCESS / 360x800 / v1

![F-029 / SUCCESS / 360x800 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__SUCCESS__360x800__v1.png)

### F-029 / SUCCESS / 390x844 / v1

![F-029 / SUCCESS / 390x844 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__SUCCESS__390x844__v1.png)

### F-029 / SUCCESS / 430x932 / v1

![F-029 / SUCCESS / 430x932 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__SUCCESS__430x932__v1.png)

### F-029 / SUCCESS / 1024x1366 / v1

![F-029 / SUCCESS / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__SUCCESS__1024x1366__v1.png)

### F-029 / ERROR_RECOVERABLE / 360x800 / v1

![F-029 / ERROR_RECOVERABLE / 360x800 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__ERROR_RECOVERABLE__360x800__v1.png)

### F-029 / ERROR_RECOVERABLE / 390x844 / v1

![F-029 / ERROR_RECOVERABLE / 390x844 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__ERROR_RECOVERABLE__390x844__v1.png)

### F-029 / ERROR_RECOVERABLE / 430x932 / v1

![F-029 / ERROR_RECOVERABLE / 430x932 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__ERROR_RECOVERABLE__430x932__v1.png)

### F-029 / ERROR_RECOVERABLE / 1024x1366 / v1

![F-029 / ERROR_RECOVERABLE / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__ERROR_RECOVERABLE__1024x1366__v1.png)

### F-029 / ERROR_BLOCKING / 360x800 / v1

![F-029 / ERROR_BLOCKING / 360x800 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__ERROR_BLOCKING__360x800__v1.png)

### F-029 / ERROR_BLOCKING / 390x844 / v1

![F-029 / ERROR_BLOCKING / 390x844 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__ERROR_BLOCKING__390x844__v1.png)

### F-029 / ERROR_BLOCKING / 430x932 / v1

![F-029 / ERROR_BLOCKING / 430x932 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__ERROR_BLOCKING__430x932__v1.png)

### F-029 / ERROR_BLOCKING / 1024x1366 / v1

![F-029 / ERROR_BLOCKING / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__ERROR_BLOCKING__1024x1366__v1.png)

### F-029 / ERROR_BLOCKING / 360x800 / v2

![F-029 / ERROR_BLOCKING / 360x800 / v2](../../design/screens/scan-recognition-linker/F-029/F-029__ERROR_BLOCKING__360x800__v2.png)

### F-029 / ERROR_BLOCKING / 390x844 / v2

![F-029 / ERROR_BLOCKING / 390x844 / v2](../../design/screens/scan-recognition-linker/F-029/F-029__ERROR_BLOCKING__390x844__v2.png)

### F-029 / ERROR_BLOCKING / 430x932 / v2

![F-029 / ERROR_BLOCKING / 430x932 / v2](../../design/screens/scan-recognition-linker/F-029/F-029__ERROR_BLOCKING__430x932__v2.png)

### F-029 / ERROR_BLOCKING / 1024x1366 / v2

![F-029 / ERROR_BLOCKING / 1024x1366 / v2](../../design/screens/scan-recognition-linker/F-029/F-029__ERROR_BLOCKING__1024x1366__v2.png)

### F-029 / OFFLINE / 360x800 / v1

![F-029 / OFFLINE / 360x800 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__OFFLINE__360x800__v1.png)

### F-029 / OFFLINE / 390x844 / v1

![F-029 / OFFLINE / 390x844 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__OFFLINE__390x844__v1.png)

### F-029 / OFFLINE / 430x932 / v1

![F-029 / OFFLINE / 430x932 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__OFFLINE__430x932__v1.png)

### F-029 / OFFLINE / 1024x1366 / v1

![F-029 / OFFLINE / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__OFFLINE__1024x1366__v1.png)

### F-029 / SESSION_EXPIRED / 360x800 / v1

![F-029 / SESSION_EXPIRED / 360x800 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__SESSION_EXPIRED__360x800__v1.png)

### F-029 / SESSION_EXPIRED / 390x844 / v1

![F-029 / SESSION_EXPIRED / 390x844 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__SESSION_EXPIRED__390x844__v1.png)

### F-029 / SESSION_EXPIRED / 430x932 / v1

![F-029 / SESSION_EXPIRED / 430x932 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__SESSION_EXPIRED__430x932__v1.png)

### F-029 / SESSION_EXPIRED / 1024x1366 / v1

![F-029 / SESSION_EXPIRED / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__SESSION_EXPIRED__1024x1366__v1.png)

### F-029 / READ_ONLY / 360x800 / v1

![F-029 / READ_ONLY / 360x800 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__READ_ONLY__360x800__v1.png)

### F-029 / READ_ONLY / 390x844 / v1

![F-029 / READ_ONLY / 390x844 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__READ_ONLY__390x844__v1.png)

### F-029 / READ_ONLY / 430x932 / v1

![F-029 / READ_ONLY / 430x932 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__READ_ONLY__430x932__v1.png)

### F-029 / READ_ONLY / 1024x1366 / v1

![F-029 / READ_ONLY / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__READ_ONLY__1024x1366__v1.png)

### F-029 / REDUCED_MOTION / 360x800 / v1

![F-029 / REDUCED_MOTION / 360x800 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__REDUCED_MOTION__360x800__v1.png)

### F-029 / REDUCED_MOTION / 390x844 / v1

![F-029 / REDUCED_MOTION / 390x844 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__REDUCED_MOTION__390x844__v1.png)

### F-029 / REDUCED_MOTION / 430x932 / v1

![F-029 / REDUCED_MOTION / 430x932 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__REDUCED_MOTION__430x932__v1.png)

### F-029 / REDUCED_MOTION / 1024x1366 / v1

![F-029 / REDUCED_MOTION / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__REDUCED_MOTION__1024x1366__v1.png)

### F-029 / LARGE_TEXT / 360x800 / v1

![F-029 / LARGE_TEXT / 360x800 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__LARGE_TEXT__360x800__v1.png)

### F-029 / LARGE_TEXT / 390x844 / v1

![F-029 / LARGE_TEXT / 390x844 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__LARGE_TEXT__390x844__v1.png)

### F-029 / LARGE_TEXT / 430x932 / v1

![F-029 / LARGE_TEXT / 430x932 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__LARGE_TEXT__430x932__v1.png)

### F-029 / LARGE_TEXT / 1024x1366 / v1

![F-029 / LARGE_TEXT / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-029/F-029__LARGE_TEXT__1024x1366__v1.png)

## F-030 — Kết quả kết hợp thẻ
### F-030 / DEFAULT / 360x800 / v1

![F-030 / DEFAULT / 360x800 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__DEFAULT__360x800__v1.png)

### F-030 / DEFAULT / 390x844 / v1

![F-030 / DEFAULT / 390x844 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__DEFAULT__390x844__v1.png)

### F-030 / DEFAULT / 430x932 / v1

![F-030 / DEFAULT / 430x932 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__DEFAULT__430x932__v1.png)

### F-030 / DEFAULT / 1024x1366 / v1

![F-030 / DEFAULT / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__DEFAULT__1024x1366__v1.png)

### F-030 / LOADING / 360x800 / v1

![F-030 / LOADING / 360x800 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__LOADING__360x800__v1.png)

### F-030 / LOADING / 390x844 / v1

![F-030 / LOADING / 390x844 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__LOADING__390x844__v1.png)

### F-030 / LOADING / 430x932 / v1

![F-030 / LOADING / 430x932 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__LOADING__430x932__v1.png)

### F-030 / LOADING / 1024x1366 / v1

![F-030 / LOADING / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__LOADING__1024x1366__v1.png)

### F-030 / SUCCESS / 360x800 / v1

![F-030 / SUCCESS / 360x800 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__360x800__v1.png)

### F-030 / SUCCESS / 390x844 / v1

![F-030 / SUCCESS / 390x844 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__390x844__v1.png)

### F-030 / SUCCESS / 430x932 / v1

![F-030 / SUCCESS / 430x932 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__430x932__v1.png)

### F-030 / SUCCESS / 1024x1366 / v1

![F-030 / SUCCESS / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__1024x1366__v1.png)

### F-030 / SUCCESS / 360x800 / v2

![F-030 / SUCCESS / 360x800 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__360x800__v2.png)

### F-030 / SUCCESS / 390x844 / v2

![F-030 / SUCCESS / 390x844 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__390x844__v2.png)

### F-030 / SUCCESS / 430x932 / v2

![F-030 / SUCCESS / 430x932 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__430x932__v2.png)

### F-030 / SUCCESS / 1024x1366 / v2

![F-030 / SUCCESS / 1024x1366 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__1024x1366__v2.png)

### F-030 / SUCCESS / 360x800 / v3

![F-030 / SUCCESS / 360x800 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__360x800__v3.png)

### F-030 / SUCCESS / 390x844 / v3

![F-030 / SUCCESS / 390x844 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__390x844__v3.png)

### F-030 / SUCCESS / 430x932 / v3

![F-030 / SUCCESS / 430x932 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__430x932__v3.png)

### F-030 / SUCCESS / 1024x1366 / v3

![F-030 / SUCCESS / 1024x1366 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__SUCCESS__1024x1366__v3.png)

### F-030 / ERROR_RECOVERABLE / 360x800 / v1

![F-030 / ERROR_RECOVERABLE / 360x800 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_RECOVERABLE__360x800__v1.png)

### F-030 / ERROR_RECOVERABLE / 390x844 / v1

![F-030 / ERROR_RECOVERABLE / 390x844 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_RECOVERABLE__390x844__v1.png)

### F-030 / ERROR_RECOVERABLE / 430x932 / v1

![F-030 / ERROR_RECOVERABLE / 430x932 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_RECOVERABLE__430x932__v1.png)

### F-030 / ERROR_RECOVERABLE / 1024x1366 / v1

![F-030 / ERROR_RECOVERABLE / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_RECOVERABLE__1024x1366__v1.png)

### F-030 / ERROR_RECOVERABLE / 360x800 / v2

![F-030 / ERROR_RECOVERABLE / 360x800 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_RECOVERABLE__360x800__v2.png)

### F-030 / ERROR_RECOVERABLE / 390x844 / v2

![F-030 / ERROR_RECOVERABLE / 390x844 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_RECOVERABLE__390x844__v2.png)

### F-030 / ERROR_RECOVERABLE / 430x932 / v2

![F-030 / ERROR_RECOVERABLE / 430x932 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_RECOVERABLE__430x932__v2.png)

### F-030 / ERROR_RECOVERABLE / 1024x1366 / v2

![F-030 / ERROR_RECOVERABLE / 1024x1366 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_RECOVERABLE__1024x1366__v2.png)

### F-030 / ERROR_BLOCKING / 360x800 / v1

![F-030 / ERROR_BLOCKING / 360x800 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_BLOCKING__360x800__v1.png)

### F-030 / ERROR_BLOCKING / 390x844 / v1

![F-030 / ERROR_BLOCKING / 390x844 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_BLOCKING__390x844__v1.png)

### F-030 / ERROR_BLOCKING / 430x932 / v1

![F-030 / ERROR_BLOCKING / 430x932 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_BLOCKING__430x932__v1.png)

### F-030 / ERROR_BLOCKING / 1024x1366 / v1

![F-030 / ERROR_BLOCKING / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_BLOCKING__1024x1366__v1.png)

### F-030 / ERROR_BLOCKING / 360x800 / v2

![F-030 / ERROR_BLOCKING / 360x800 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_BLOCKING__360x800__v2.png)

### F-030 / ERROR_BLOCKING / 390x844 / v2

![F-030 / ERROR_BLOCKING / 390x844 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_BLOCKING__390x844__v2.png)

### F-030 / ERROR_BLOCKING / 430x932 / v2

![F-030 / ERROR_BLOCKING / 430x932 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_BLOCKING__430x932__v2.png)

### F-030 / ERROR_BLOCKING / 1024x1366 / v2

![F-030 / ERROR_BLOCKING / 1024x1366 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_BLOCKING__1024x1366__v2.png)

### F-030 / ERROR_BLOCKING / 360x800 / v3

![F-030 / ERROR_BLOCKING / 360x800 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_BLOCKING__360x800__v3.png)

### F-030 / ERROR_BLOCKING / 390x844 / v3

![F-030 / ERROR_BLOCKING / 390x844 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_BLOCKING__390x844__v3.png)

### F-030 / ERROR_BLOCKING / 430x932 / v3

![F-030 / ERROR_BLOCKING / 430x932 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_BLOCKING__430x932__v3.png)

### F-030 / ERROR_BLOCKING / 1024x1366 / v3

![F-030 / ERROR_BLOCKING / 1024x1366 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__ERROR_BLOCKING__1024x1366__v3.png)

### F-030 / OFFLINE / 360x800 / v1

![F-030 / OFFLINE / 360x800 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__OFFLINE__360x800__v1.png)

### F-030 / OFFLINE / 390x844 / v1

![F-030 / OFFLINE / 390x844 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__OFFLINE__390x844__v1.png)

### F-030 / OFFLINE / 430x932 / v1

![F-030 / OFFLINE / 430x932 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__OFFLINE__430x932__v1.png)

### F-030 / OFFLINE / 1024x1366 / v1

![F-030 / OFFLINE / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__OFFLINE__1024x1366__v1.png)

### F-030 / OFFLINE / 360x800 / v2

![F-030 / OFFLINE / 360x800 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__OFFLINE__360x800__v2.png)

### F-030 / OFFLINE / 390x844 / v2

![F-030 / OFFLINE / 390x844 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__OFFLINE__390x844__v2.png)

### F-030 / OFFLINE / 430x932 / v2

![F-030 / OFFLINE / 430x932 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__OFFLINE__430x932__v2.png)

### F-030 / OFFLINE / 1024x1366 / v2

![F-030 / OFFLINE / 1024x1366 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__OFFLINE__1024x1366__v2.png)

### F-030 / SESSION_EXPIRED / 360x800 / v1

![F-030 / SESSION_EXPIRED / 360x800 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__SESSION_EXPIRED__360x800__v1.png)

### F-030 / SESSION_EXPIRED / 390x844 / v1

![F-030 / SESSION_EXPIRED / 390x844 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__SESSION_EXPIRED__390x844__v1.png)

### F-030 / SESSION_EXPIRED / 430x932 / v1

![F-030 / SESSION_EXPIRED / 430x932 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__SESSION_EXPIRED__430x932__v1.png)

### F-030 / SESSION_EXPIRED / 1024x1366 / v1

![F-030 / SESSION_EXPIRED / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__SESSION_EXPIRED__1024x1366__v1.png)

### F-030 / READ_ONLY / 360x800 / v1

![F-030 / READ_ONLY / 360x800 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__READ_ONLY__360x800__v1.png)

### F-030 / READ_ONLY / 390x844 / v1

![F-030 / READ_ONLY / 390x844 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__READ_ONLY__390x844__v1.png)

### F-030 / READ_ONLY / 430x932 / v1

![F-030 / READ_ONLY / 430x932 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__READ_ONLY__430x932__v1.png)

### F-030 / READ_ONLY / 1024x1366 / v1

![F-030 / READ_ONLY / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__READ_ONLY__1024x1366__v1.png)

### F-030 / REDUCED_MOTION / 360x800 / v1

![F-030 / REDUCED_MOTION / 360x800 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__REDUCED_MOTION__360x800__v1.png)

### F-030 / REDUCED_MOTION / 390x844 / v1

![F-030 / REDUCED_MOTION / 390x844 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__REDUCED_MOTION__390x844__v1.png)

### F-030 / REDUCED_MOTION / 430x932 / v1

![F-030 / REDUCED_MOTION / 430x932 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__REDUCED_MOTION__430x932__v1.png)

### F-030 / REDUCED_MOTION / 1024x1366 / v1

![F-030 / REDUCED_MOTION / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__REDUCED_MOTION__1024x1366__v1.png)

### F-030 / REDUCED_MOTION / 360x800 / v2

![F-030 / REDUCED_MOTION / 360x800 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__REDUCED_MOTION__360x800__v2.png)

### F-030 / REDUCED_MOTION / 390x844 / v2

![F-030 / REDUCED_MOTION / 390x844 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__REDUCED_MOTION__390x844__v2.png)

### F-030 / REDUCED_MOTION / 430x932 / v2

![F-030 / REDUCED_MOTION / 430x932 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__REDUCED_MOTION__430x932__v2.png)

### F-030 / REDUCED_MOTION / 1024x1366 / v2

![F-030 / REDUCED_MOTION / 1024x1366 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__REDUCED_MOTION__1024x1366__v2.png)

### F-030 / REDUCED_MOTION / 360x800 / v3

![F-030 / REDUCED_MOTION / 360x800 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__REDUCED_MOTION__360x800__v3.png)

### F-030 / REDUCED_MOTION / 390x844 / v3

![F-030 / REDUCED_MOTION / 390x844 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__REDUCED_MOTION__390x844__v3.png)

### F-030 / REDUCED_MOTION / 430x932 / v3

![F-030 / REDUCED_MOTION / 430x932 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__REDUCED_MOTION__430x932__v3.png)

### F-030 / REDUCED_MOTION / 1024x1366 / v3

![F-030 / REDUCED_MOTION / 1024x1366 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__REDUCED_MOTION__1024x1366__v3.png)

### F-030 / LARGE_TEXT / 360x800 / v1

![F-030 / LARGE_TEXT / 360x800 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__LARGE_TEXT__360x800__v1.png)

### F-030 / LARGE_TEXT / 390x844 / v1

![F-030 / LARGE_TEXT / 390x844 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__LARGE_TEXT__390x844__v1.png)

### F-030 / LARGE_TEXT / 430x932 / v1

![F-030 / LARGE_TEXT / 430x932 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__LARGE_TEXT__430x932__v1.png)

### F-030 / LARGE_TEXT / 1024x1366 / v1

![F-030 / LARGE_TEXT / 1024x1366 / v1](../../design/screens/scan-recognition-linker/F-030/F-030__LARGE_TEXT__1024x1366__v1.png)

### F-030 / LARGE_TEXT / 360x800 / v2

![F-030 / LARGE_TEXT / 360x800 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__LARGE_TEXT__360x800__v2.png)

### F-030 / LARGE_TEXT / 390x844 / v2

![F-030 / LARGE_TEXT / 390x844 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__LARGE_TEXT__390x844__v2.png)

### F-030 / LARGE_TEXT / 430x932 / v2

![F-030 / LARGE_TEXT / 430x932 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__LARGE_TEXT__430x932__v2.png)

### F-030 / LARGE_TEXT / 1024x1366 / v2

![F-030 / LARGE_TEXT / 1024x1366 / v2](../../design/screens/scan-recognition-linker/F-030/F-030__LARGE_TEXT__1024x1366__v2.png)

### F-030 / LARGE_TEXT / 360x800 / v3

![F-030 / LARGE_TEXT / 360x800 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__LARGE_TEXT__360x800__v3.png)

### F-030 / LARGE_TEXT / 390x844 / v3

![F-030 / LARGE_TEXT / 390x844 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__LARGE_TEXT__390x844__v3.png)

### F-030 / LARGE_TEXT / 430x932 / v3

![F-030 / LARGE_TEXT / 430x932 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__LARGE_TEXT__430x932__v3.png)

### F-030 / LARGE_TEXT / 1024x1366 / v3

![F-030 / LARGE_TEXT / 1024x1366 / v3](../../design/screens/scan-recognition-linker/F-030/F-030__LARGE_TEXT__1024x1366__v3.png)

## O-008 — Biên tập quan hệ và quy tắc kết hợp
### O-008 / DEFAULT / 1280x800 / v1

![O-008 / DEFAULT / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__DEFAULT__1280x800__v1.png)

### O-008 / DEFAULT / 1440x1024 / v1

![O-008 / DEFAULT / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__DEFAULT__1440x1024__v1.png)

### O-008 / LOADING / 1280x800 / v1

![O-008 / LOADING / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__LOADING__1280x800__v1.png)

### O-008 / LOADING / 1440x1024 / v1

![O-008 / LOADING / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__LOADING__1440x1024__v1.png)

### O-008 / EMPTY / 1280x800 / v1

![O-008 / EMPTY / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__EMPTY__1280x800__v1.png)

### O-008 / EMPTY / 1440x1024 / v1

![O-008 / EMPTY / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__EMPTY__1440x1024__v1.png)

### O-008 / SUCCESS / 1280x800 / v1

![O-008 / SUCCESS / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__SUCCESS__1280x800__v1.png)

### O-008 / SUCCESS / 1440x1024 / v1

![O-008 / SUCCESS / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__SUCCESS__1440x1024__v1.png)

### O-008 / ERROR_RECOVERABLE / 1280x800 / v1

![O-008 / ERROR_RECOVERABLE / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__ERROR_RECOVERABLE__1280x800__v1.png)

### O-008 / ERROR_RECOVERABLE / 1440x1024 / v1

![O-008 / ERROR_RECOVERABLE / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__ERROR_RECOVERABLE__1440x1024__v1.png)

### O-008 / ERROR_BLOCKING / 1280x800 / v1

![O-008 / ERROR_BLOCKING / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__ERROR_BLOCKING__1280x800__v1.png)

### O-008 / ERROR_BLOCKING / 1440x1024 / v1

![O-008 / ERROR_BLOCKING / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__ERROR_BLOCKING__1440x1024__v1.png)

### O-008 / OFFLINE / 1280x800 / v1

![O-008 / OFFLINE / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__OFFLINE__1280x800__v1.png)

### O-008 / OFFLINE / 1440x1024 / v1

![O-008 / OFFLINE / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__OFFLINE__1440x1024__v1.png)

### O-008 / PERMISSION_DENIED / 1280x800 / v1

![O-008 / PERMISSION_DENIED / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__PERMISSION_DENIED__1280x800__v1.png)

### O-008 / PERMISSION_DENIED / 1440x1024 / v1

![O-008 / PERMISSION_DENIED / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__PERMISSION_DENIED__1440x1024__v1.png)

### O-008 / SESSION_EXPIRED / 1280x800 / v1

![O-008 / SESSION_EXPIRED / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__SESSION_EXPIRED__1280x800__v1.png)

### O-008 / SESSION_EXPIRED / 1440x1024 / v1

![O-008 / SESSION_EXPIRED / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__SESSION_EXPIRED__1440x1024__v1.png)

### O-008 / READ_ONLY / 1280x800 / v1

![O-008 / READ_ONLY / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__READ_ONLY__1280x800__v1.png)

### O-008 / READ_ONLY / 1440x1024 / v1

![O-008 / READ_ONLY / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__READ_ONLY__1440x1024__v1.png)

### O-008 / CONFIRMATION / 1280x800 / v1

![O-008 / CONFIRMATION / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__CONFIRMATION__1280x800__v1.png)

### O-008 / CONFIRMATION / 1440x1024 / v1

![O-008 / CONFIRMATION / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__CONFIRMATION__1440x1024__v1.png)

### O-008 / REDUCED_MOTION / 1280x800 / v1

![O-008 / REDUCED_MOTION / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__REDUCED_MOTION__1280x800__v1.png)

### O-008 / REDUCED_MOTION / 1440x1024 / v1

![O-008 / REDUCED_MOTION / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__REDUCED_MOTION__1440x1024__v1.png)

### O-008 / LARGE_TEXT / 1280x800 / v1

![O-008 / LARGE_TEXT / 1280x800 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__LARGE_TEXT__1280x800__v1.png)

### O-008 / LARGE_TEXT / 1440x1024 / v1

![O-008 / LARGE_TEXT / 1440x1024 / v1](../../design/screens/scan-recognition-linker/O-008/O-008__LARGE_TEXT__1440x1024__v1.png)
