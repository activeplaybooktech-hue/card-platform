(() => {
  const root = document.querySelector("#app");
  if (!root) return;

  const blocked = [
    /\b(?:section|state|actor|fixture|token|screen(?:\s+id)?|backend|frontend|api|payload|telemetry|session|recovery|fallback|challenge|factor|registry|policy|scope|role|viewport|prototype|production)\b/iu,
    /\b(?:DEFAULT|LOADING|EMPTY|SUCCESS|ERROR_RECOVERABLE|ERROR_BLOCKING|OFFLINE|PERMISSION_REQUIRED|PERMISSION_DENIED|SESSION_EXPIRED|READ_ONLY|CONFIRMATION|DESTRUCTIVE_CONFIRMATION|REDUCED_MOTION|LARGE_TEXT)\b/u,
    /\b(?:PROVISIONAL_PENDING_[A-Z0-9_]+|ODG?-\d+|BR-[A-Z0-9-]+|API-[A-Z0-9-]+|EVT-[A-Z0-9-]+|R-[A-Z0-9-]+)\b/u,
    /\[OWNER DECISION REQUIRED\]/u,
  ];
  const samples = [
    { source: "document.title", text: document.title },
    { source: "visible text", text: root.innerText.replace(/\s+/gu, " ").trim() },
  ];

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

  document.documentElement.dataset.userLanguageGate =
    violations.length ? "failed" : "passed";
  window.__USER_LANGUAGE_GATE__ = {
    status: violations.length ? "FAILED" : "PASSED",
    violations,
  };

  if (violations.length) {
    root.innerHTML = `
      <section class="parent-home" role="alert">
        <div class="shell">
          <h1>Bản thiết kế này chưa sẵn sàng để xem</h1>
          <p>Nội dung cần được viết lại để mọi người dễ hiểu hơn.</p>
        </div>
      </section>
    `;
  }
})();
