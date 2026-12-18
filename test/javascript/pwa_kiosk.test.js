// Tests for assets/javascripts/pwa_kiosk.js. @see _FEATUREBOOK/src/PWA_PwaTad.ts: feature_LNK_links_kiosk()
// Run (no dependencies, Node >= 21), from the plugin root: node --test 'test/javascript/**/*.test.js'  (or: cd _FEATUREBOOK && yarn test-js)
const { describe, it } = require("node:test");
const assert = require("node:assert/strict");
const kiosk = require("../../assets/javascripts/pwa_kiosk.js");

const ORIGIN = "https://redmine.example.com";

// ---------- minimal fakes ----------

/** A fake <a>, enough for pwaKioskUrlToOpenForClick(). */
function fakeLink(href, attrs = {}) {
    const all = Object.assign({ href }, attrs);
    return {
        href: new URL(href, ORIGIN).href,
        getAttribute: (name) => (name in all ? all[name] : null),
        hasAttribute: (name) => name in all,
        closest: function (selector) { return selector === "a[href]" ? this : null; },
    };
}

/** A fake element inside a link, e.g. the <svg class="icon"> of <a><svg/> Title</a>. */
function fakeChildOf(link) {
    return { closest: (selector) => (selector === "a[href]" ? link : null) };
}

function fakeClick(target, overrides = {}) {
    const event = Object.assign({ target, button: 0, defaultPrevented: false }, overrides);
    event.preventDefault = () => { event.defaultPrevented = true; };
    return event;
}

/** A fake window; `withNavigationApi` = Chromium vs. the others. */
function fakeWindow({ withNavigationApi = true, isIframe = false } = {}) {
    const win = { location: { origin: ORIGIN }, opened: [], listeners: {} };
    win.top = isIframe ? {} : win;
    win.open = (url, target, features) => { win.opened.push({ url: String(url), target, features }); };
    win.addEventListener = (type, fn) => { (win.listeners[type] ||= []).push(fn); };
    win.dispatch = (type, event) => (win.listeners[type] || []).forEach((fn) => fn(event));
    if (withNavigationApi) {
        win.navigation = {
            listeners: [],
            addEventListener(type, fn) { if (type === "navigate") this.listeners.push(fn); },
            dispatch(event) { this.listeners.forEach((fn) => fn(event)); },
        };
    }
    return win;
}

function fakeNavigate(url, overrides = {}) {
    const event = Object.assign({
        destination: { url: new URL(url, ORIGIN).href },
        navigationType: "push", cancelable: true, hashChange: false, downloadRequest: null, formData: null, prevented: false,
    }, overrides);
    event.preventDefault = () => { event.prevented = true; };
    return event;
}

// ---------- tests ----------

describe("pwaKioskIsStartPage", () => {
    it("recognizes My page, ignoring query, hash and trailing slash", () => {
        for (const url of ["/my/page", "/my/page/", "/my/page?x=1", "/my/page#note", `${ORIGIN}/my/page`]) {
            assert.equal(kiosk.pwaKioskIsStartPage(url, ORIGIN), true, url);
        }
    });

    it("rejects other pages and other sites, even if their URL ends with /my/page", () => {
        for (const url of ["/issues/1", "/my/account", "/my/pages", "/projects/x/my/page", "https://other.example.com/my/page"]) {
            assert.equal(kiosk.pwaKioskIsStartPage(url, ORIGIN), false, url);
        }
    });
});

describe("pwaKioskShouldOpenExternally", () => {
    it("opens externally everything but My page", () => {
        assert.equal(kiosk.pwaKioskShouldOpenExternally("/issues/123#note-4", ORIGIN), true);
        assert.equal(kiosk.pwaKioskShouldOpenExternally("https://github.com", ORIGIN), true);
        assert.equal(kiosk.pwaKioskShouldOpenExternally("/my/page", ORIGIN), false);
    });

    it("leaves non http(s) URLs to the browser", () => {
        for (const url of ["mailto:a@b.c", "javascript:void(0)", "tel:123"]) {
            assert.equal(kiosk.pwaKioskShouldOpenExternally(url, ORIGIN), false, url);
        }
    });
});

describe("pwaKioskInstall, with Navigation API", () => {
    it("opens a link to another page in the browser, w/ noopener, and cancels the in-app navigation", () => {
        const win = fakeWindow();
        assert.equal(kiosk.pwaKioskInstall(win), "navigation");
        const event = fakeNavigate("/issues/123");
        win.navigation.dispatch(event);
        assert.equal(event.prevented, true);
        assert.deepEqual(win.opened, [{ url: `${ORIGIN}/issues/123`, target: "_blank", features: "noopener" }]);
    });

    it("also catches GET forms and JS navigations (same event), e.g. the quick search", () => {
        const win = fakeWindow();
        kiosk.pwaKioskInstall(win);
        const event = fakeNavigate("/search?q=foo");
        win.navigation.dispatch(event);
        assert.equal(event.prevented, true);
        assert.equal(win.opened.length, 1);
    });

    it("lets through: My page, reload, back/forward, hash changes, downloads, POST forms, non cancelable", () => {
        const win = fakeWindow();
        kiosk.pwaKioskInstall(win);
        const allowed = [
            fakeNavigate("/my/page"),
            fakeNavigate("/my/page?refresh=1"),
            fakeNavigate("/issues/1", { navigationType: "reload" }),
            fakeNavigate("/issues/1", { navigationType: "traverse" }),
            fakeNavigate("/my/page#x", { hashChange: true }),
            fakeNavigate("/attachments/download/1", { downloadRequest: "file.pdf" }),
            fakeNavigate("/logout", { formData: {} }),
            fakeNavigate("/issues/1", { cancelable: false }),
        ];
        allowed.forEach((event) => win.navigation.dispatch(event));
        assert.deepEqual(allowed.map((e) => e.prevented), allowed.map(() => false));
        assert.deepEqual(win.opened, []);
    });

    it("does not register the click fallback (otherwise links would open twice)", () => {
        const win = fakeWindow();
        kiosk.pwaKioskInstall(win);
        assert.equal(win.listeners.click, undefined);
    });
});

describe("pwaKioskInstall, fallback on click (no Navigation API)", () => {
    function setup() {
        const win = fakeWindow({ withNavigationApi: false });
        assert.equal(kiosk.pwaKioskInstall(win), "click");
        return win;
    }

    it("opens a link to another page in the browser", () => {
        const win = setup();
        const event = fakeClick(fakeLink("/issues/123"));
        win.dispatch("click", event);
        assert.equal(event.defaultPrevented, true);
        assert.deepEqual(win.opened, [{ url: `${ORIGIN}/issues/123`, target: "_blank", features: "noopener" }]);
    });

    it("also when the click lands on a child of the link (e.g. an icon); the old mechanism missed this", () => {
        const win = setup();
        const event = fakeClick(fakeChildOf(fakeLink("/issues/123")));
        win.dispatch("click", event);
        assert.equal(event.defaultPrevented, true);
        assert.equal(win.opened.length, 1);
    });

    it("leaves alone: links to My page, #/ajax/data-method/download links, already handled clicks, modifier and middle clicks, non links", () => {
        const win = setup();
        const ignored = [
            fakeClick(fakeLink("/my/page")),
            fakeClick(fakeLink("/my/page#x")),
            fakeClick(fakeLink("#")),
            fakeClick(fakeLink("/issues/1/watch", { "data-remote": "true" })),
            fakeClick(fakeLink("/logout", { "data-method": "post" })),
            fakeClick(fakeLink("/attachments/download/1", { download: "" })),
            fakeClick(fakeLink("/issues/1"), { defaultPrevented: true }),
            fakeClick(fakeLink("/issues/1"), { ctrlKey: true }),
            fakeClick(fakeLink("/issues/1"), { button: 1 }),
            fakeClick({ closest: () => null }),
        ];
        ignored.forEach((event) => win.dispatch("click", event));
        assert.deepEqual(win.opened, []);
    });
});

describe("pwaKioskInstall, in an iframe", () => {
    it("does nothing: only the top level page is the kiosk", () => {
        const win = fakeWindow({ isIframe: true });
        assert.equal(kiosk.pwaKioskInstall(win), "none");
        assert.equal(win.navigation.listeners.length, 0);
        assert.equal(win.listeners.click, undefined);
    });
});
