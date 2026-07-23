# Font and Localization

The default locale is Vietnamese (`vi`); English (`en`) is supplementary. ARB catalogues must have the same semantic keys and cover parameters/plurals. User-facing or accessibility copy must not be hard-coded in widgets.

Tests cover:

- missing translations;
- Vietnamese diacritics;
- plural/parameters;
- long text;
- text scales `1.0`, `1.3`, and `2.0`.

The canonical font is Be Vietnam Pro Variable. No approved mobile binary is present, so Flutter uses the documented system-font fallback. See `design/fonts/FONT_ASSET_REQUIRED.md` and `design/fonts/FONT_LICENSES.md`. Runtime font fetching is prohibited.
