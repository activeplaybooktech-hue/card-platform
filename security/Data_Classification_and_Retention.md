# Phân loại dữ liệu và lưu giữ

| Class | Examples | Default handling |
|---|---|---|
| PUBLIC | Published catalogue, public product pages | CDN/public |
| INTERNAL | Draft specs, non-sensitive analytics | Authenticated workforce |
| CONFIDENTIAL | Card candidates, provider prompts, pricing, production packages | Private storage, least privilege |
| PERSONAL | Adult account, order, address, family membership | Encryption, purpose limitation |
| CHILD_RELATED | Age band, play history linked to child profile | Minimize, no ads, short retention, dependent profile |
| SECRET | API keys, signing keys, activation-code material | Secret Manager/HSM path, never database plaintext |

Retention periods must be approved by Privacy/Legal before launch. Until approved, production configuration must fail closed and disallow indefinite retention. Exact dates of birth, child media, voice and precise location are out of scope for v1.
