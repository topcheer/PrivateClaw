import { applyTranslations, bindLocaleSelect, onLocaleChange, t } from "./i18n.js?v=20261126-1";

function renderSupport() {
  applyTranslations();
  const description = document.querySelector('meta[name="description"]');
  if (description) {
    description.setAttribute("content", t("support.metaDescription"));
  }
  document.title = t("support.documentTitle");
}

const localeSelect = document.getElementById("locale-select");
if (localeSelect) {
  bindLocaleSelect(localeSelect);
}

onLocaleChange(renderSupport);
renderSupport();
