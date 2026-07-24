# Mobile Data Classification

| Class | Examples | Mobile rule |
|---|---|---|
| Public | app version, public endpoint, public signing key | typed config |
| Internal | feature namespace, operation name | redact contextually |
| Sensitive | ChildProfile data, entitlement state | minimum local cache |
| Secret | credentials, activation secret, private key | never public config/log |
| Ephemeral | raw camera frame | never persist by default |
