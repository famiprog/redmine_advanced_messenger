// ============= PWA kiosk mode: the installed app always shows `My page`; everything else opens in the OS browser =============
// @see _FEATUREBOOK/src/PWA_PwaTad.ts: feature_LNK_links_kiosk()
//
// Loaded in the browser as a plain script (globals) AND in Node by test/javascript/pwa_kiosk.test.js (module.exports at the bottom).
// Keep it free of jQuery / Redmine dependencies.

const PWA_KIOSK_START_PATH = "/my/page";

function pwaKioskNormalizePath(pathname) {
    return pathname.length > 1 && pathname.endsWith("/") ? pathname.slice(0, -1) : pathname;
}

/**
 * @returns true if `url` is the kiosk page (`My page`) of this Redmine. Query string and hash are ignored.
 */
function pwaKioskIsStartPage(url, currentOrigin) {
    let parsed;
    try {
        parsed = new URL(url, currentOrigin);
    } catch (e) {
        return false;
    }
    return parsed.origin === currentOrigin && pwaKioskNormalizePath(parsed.pathname) === PWA_KIOSK_START_PATH;
}

/**
 * @returns true if navigating to `url` would leave the kiosk page, hence it should be opened in the OS browser instead.
 * Non http(s) URLs (e.g. `mailto:`, `javascript:`) are left to the browser.
 */
function pwaKioskShouldOpenExternally(url, currentOrigin) {
    let parsed;
    try {
        parsed = new URL(url, currentOrigin);
    } catch (e) {
        return false;
    }
    if (parsed.protocol !== "http:" && parsed.protocol !== "https:") {
        return false;
    }
    return !pwaKioskIsStartPage(parsed.href, currentOrigin);
}

/**
 * Used only when the Navigation API is not available.
 * @returns the URL to open externally for this click, or null if the click should be left alone.
 */
function pwaKioskUrlToOpenForClick(event, currentOrigin) {
    // already handled by someone else, e.g. rails-ujs (`data-remote`, `data-method`) or Redmine's `href="#"` toggles
    if (event.defaultPrevented) {
        return null;
    }
    // plain left click only: middle click and ctrl/shift/meta + click already open a new browser tab/window natively
    if (event.button !== 0 || event.ctrlKey || event.shiftKey || event.metaKey || event.altKey) {
        return null;
    }
    const target = event.target;
    // the click target may be a child of the link, e.g. <a><svg class="icon">...</svg> Title</a>
    const link = target && typeof target.closest === "function" ? target.closest("a[href]") : null;
    if (!link) {
        return null;
    }
    const rawHref = (link.getAttribute("href") || "").trim();
    if (rawHref === "" || rawHref.startsWith("#") || link.hasAttribute("download")
        || link.hasAttribute("data-remote") || link.hasAttribute("data-method")) {
        return null;
    }
    return pwaKioskShouldOpenExternally(link.href, currentOrigin) ? link.href : null;
}

/**
 * Installs the kiosk behavior on `win`.
 *
 * * Navigation API available (Chromium, i.e. where PWAs are typically installed): a single `navigate` listener sees all
 *   the navigations: links (incl. clicks on a child of a link), GET forms, `location.href = ...` etc.
 * * Otherwise: fallback on click, registered on `window` so that it runs after the other handlers (e.g. rails-ujs).
 *
 * Left alone: reloads, back/forward, hash changes, downloads and POST forms (e.g. logout; they redirect anyway).
 * The periodic check in refreshPWA() remains as a last resort.
 */
function pwaKioskInstall(win) {
    // only the top level page; not e.g. an iframe shown inside My page
    if (win.top && win.top !== win) {
        return "none";
    }
    const open = (url) => win.open(url, "_blank", "noopener");

    if (win.navigation && typeof win.navigation.addEventListener === "function") {
        win.navigation.addEventListener("navigate", (event) => {
            if (!event.cancelable || event.hashChange || event.downloadRequest != null || event.formData
                || event.navigationType === "reload" || event.navigationType === "traverse") {
                return;
            }
            const url = event.destination && event.destination.url;
            if (!url || !pwaKioskShouldOpenExternally(url, win.location.origin)) {
                return;
            }
            event.preventDefault();
            open(url);
        });
        return "navigation";
    }

    const onClick = (event) => {
        const url = pwaKioskUrlToOpenForClick(event, win.location.origin);
        if (url) {
            event.preventDefault();
            open(url);
        }
    };
    win.addEventListener("click", onClick);
    return "click";
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        PWA_KIOSK_START_PATH, pwaKioskIsStartPage, pwaKioskShouldOpenExternally, pwaKioskUrlToOpenForClick, pwaKioskInstall
    };
}
