// Tests for ramUsersFilterIsVisible() in assets/javascripts/redmine_advanced_messenger.js. @see _FEATUREBOOK/src/MP_MyPageTad.ts: feature_FU_filter_users()
// Run (no dependencies, Node >= 21), from the plugin root: node --test 'test/javascript/**/*.test.js'  (or: cd _FEATUREBOOK && yarn test-js)
const { describe, it } = require("node:test");
const assert = require("node:assert/strict");
const { ramUsersFilterIsVisible: visible } = require("../../assets/javascripts/redmine_advanced_messenger.js");

describe("ramUsersFilterIsVisible: hide (if all notifications match)", () => {
    it("hides when all the authors match (e.g. only reminders from bots)", () => {
        assert.equal(visible("hide", "bot", "bot_reminder"), false);
        assert.equal(visible("hide", "bot", "bot_reminder,bot_email"), false);
    });

    it("shows when bots and humans are mixed", () => {
        assert.equal(visible("hide", "bot", "bot_reminder,john"), true);
    });

    it("shows when no author matches", () => {
        assert.equal(visible("hide", "bot", "john,mary"), true);
    });

    it("all authors must match, but each may match a different pattern", () => {
        assert.equal(visible("hide", "bot, email", "bot_reminder,email_gw"), false);
        assert.equal(visible("hide", "bot email", "bot_reminder,email_gw,john"), true);
    });

    it("unknown/missing mode behaves like hide", () => {
        assert.equal(visible(undefined, "bot", "bot_reminder"), false);
        assert.equal(visible(undefined, "bot", "bot_reminder,john"), true);
    });
});

describe("ramUsersFilterIsVisible: show (if at least one notification matches)", () => {
    it("shows when at least one author matches (e.g. tasks of type email)", () => {
        assert.equal(visible("show_only", "email", "email_gw"), true);
        assert.equal(visible("show_only", "email", "email_gw,john"), true);
    });

    it("hides when no author matches", () => {
        assert.equal(visible("show_only", "email", "john,mary"), false);
    });

    it("several patterns: any of them", () => {
        assert.equal(visible("show_only", "email,bot", "bot_reminder"), true);
        assert.equal(visible("show_only", "email,bot", "john"), false);
    });
});

describe("ramUsersFilterIsVisible: matching details", () => {
    it("%like%: substring, case insensitive", () => {
        assert.equal(visible("show_only", "BOT", "robot_x"), true);
        assert.equal(visible("show_only", "bot", "Bot_Reminder"), true);
    });

    it("patterns separated by commas and/or spaces; blanks ignored", () => {
        assert.equal(visible("hide", " bot , , email  ", "bot_a,email_b"), false);
    });

    it("no patterns => everything visible", () => {
        for (const mode of ["hide", "show_only"]) {
            assert.equal(visible(mode, "", "bot_reminder"), true);
            assert.equal(visible(mode, " , ", "bot_reminder"), true);
            assert.equal(visible(mode, null, "bot_reminder"), true);
        }
    });

    it("no authors => visible (nothing to match against)", () => {
        for (const mode of ["hide", "show_only"]) {
            assert.equal(visible(mode, "bot", ""), true);
            assert.equal(visible(mode, "bot", null), true);
        }
    });
});
