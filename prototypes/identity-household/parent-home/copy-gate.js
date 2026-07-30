(() => {
  const root = document.querySelector("#app");
  if (!root) return;

  const blocked = [
    /\b(?:section|state|actor|fixture|token|screen(?:\s+id)?|backend|frontend|api|payload|telemetry|session|recovery|fallback|challenge|factor|registry|policy|scope|role|viewport|prototype|production)\b/iu,
    /\b(?:DEFAULT|LOADING|EMPTY|SUCCESS|ERROR_RECOVERABLE|ERROR_BLOCKING|OFFLINE|PERMISSION_REQUIRED|PERMISSION_DENIED|SESSION_EXPIRED|READ_ONLY|CONFIRMATION|DESTRUCTIVE_CONFIRMATION|REDUCED_MOTION|LARGE_TEXT)\b/u,
    /\b(?:PROVISIONAL_PENDING_[A-Z0-9_]+|ODG?-\d+|BR-[A-Z0-9-]+|API-[A-Z0-9-]+|EVT-[A-Z0-9-]+|R-[A-Z0-9-]+)\b/u,
    /\[OWNER DECISION REQUIRED\]/u,
  ];

  const samples = [{ source: "document.title", text: document.title }];
  const visibleText = root.innerText.replace(/\s+/gu, " ").trim();
  if (visibleText) samples.push({ source: "visible text", text: visibleText });

  for (const element of root.querySelectorAll("[aria-label], [alt], [title], [placeholder]")) {
    for (const attribute of ["aria-label", "alt", "title", "placeholder"]) {
      const text = element.getAttribute(attribute)?.trim();
      if (text) samples.push({ source: attribute, text });
    }
  }

  const violations = [];
  for (const sample of samples) {
    for (const pattern of blocked) {
      const match = sample.text.match(pattern);
      if (match) violations.push({ source: sample.source, term: match[0] });
    }
  }

  if (violations.length) {
    document.documentElement.dataset.userLanguageGate = "failed";
    window.__USER_LANGUAGE_GATE__ = { status: "FAILED", violations };
    root.innerHTML = `
      <article class="parent-home">
        <div class="main-rail">
          <section class="state-card" role="alert">
            <h1>Bản thiết kế này chưa sẵn sàng để xem</h1>
            <p class="state-copy">Nội dung cần được viết lại để mọi người dễ hiểu hơn.</p>
          </section>
        </div>
      </article>`;
    return;
  }

  document.documentElement.dataset.userLanguageGate = "passed";
  window.__USER_LANGUAGE_GATE__ = { status: "PASSED", violations: [] };
})();
