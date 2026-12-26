(function () {
  var KEY = "qing_docs_lang";
  var params = new URLSearchParams(window.location.search);
  var explicit = params.get("lang");
  if (explicit === "en") {
    try { sessionStorage.setItem(KEY, "en"); } catch (e) {}
    return;
  }
  try {
    if (sessionStorage.getItem(KEY) === "en") return;
  } catch (e) {}

  var path = window.location.pathname;
  if (path.indexOf("/zh_CN/") !== -1) return;

  var langs = navigator.languages && navigator.languages.length
    ? navigator.languages
    : [navigator.language || navigator.userLanguage || ""];
  var primary = String(langs[0] || "").toLowerCase();
  if (primary.indexOf("zh") !== 0) return;

  // Insert /zh_CN/ immediately after the GitHub Pages repo base (or root).
  var base = "/qing-audio-docs/";
  var idx = path.indexOf(base);
  var target;
  if (idx !== -1) {
    var rest = path.slice(idx + base.length);
    if (!rest || rest.endsWith("/")) rest += "index.html";
    target = path.slice(0, idx + base.length) + "zh_CN/" + rest;
  } else {
    // Local file/dev server fallback
    var parts = path.split("/");
    var file = parts.pop() || "index.html";
    if (file === "index.html" && (parts.length === 0 || parts[parts.length - 1] === "")) {
      target = "zh_CN/index.html";
    } else {
      return;
    }
  }
  window.location.replace(target + window.location.search + window.location.hash);
})();
