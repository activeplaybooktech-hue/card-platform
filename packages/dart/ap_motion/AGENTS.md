# Motion package local rules

- Renderer defaults to native; Lottie, Rive, and video remain ports only until separately approved.
- Autoplay is false, decorative infinite loops are prohibited, and signature motion requires a reduced-motion fallback.
- Remote assets require immutable version and checksum fields.
- This package cannot call an AI/media provider or select business content.
