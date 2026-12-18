const PWA_START_URL = "/my/page";
const PWA_BADGE_VALUE = "PWA_BADGE_VALUE";
const PWA_DISPLAYED_NOTIFICATIONS = "PWA_DISPLAYED_NOTIFICATIONS";
const PWA_READ_BRIEFLY_NOTIFICATIONS_COUNT = "PWA_READ_BRIEFLY_NOTIFICATIONS_COUNT";
// Since Redmine 6 the PWA files are served by AdvancedMessengerPwaController (stable URL, no asset digest)
const PWA_RELATIVE_PATH = "/advanced_messenger/pwa/service-worker.js";

// register service worker
function registerPWAServiceWorker() {
    if (!checkPWA()) {
        return;
    }
    if (navigator.serviceWorker) {
        window.addEventListener("load", async function () {
            try {
                navigator.serviceWorker.register(PWA_RELATIVE_PATH)
                    .then((registration) => {
                        console.log("Service worker registration succeeded:", registration);
                        // fired any time the ServiceWorkerRegistration.installing property acquires a new service worker, including first install
                        registration.onupdatefound = (event) => {
                            console.log("Service worker was updated!");
                        }
                        // maintains SW updated with the latest source code
                        registration.update();
                    })
                askUserForNotificationPermission();
            } catch (error) {
                console.log("service worker not registered", error);
            }
        });
    }

    // kiosk mode: links etc. open in the OS browser, the app stays on My page. @see pwa_kiosk.js
    pwaKioskInstall(window);

    /**
     * Receive a message from the service worker when the button 'markAndSubmitAnswer' is clicked with the notification data. 
     * In this way is easier to make the corresponding API requests from here because Rails.ajax() supplies authorization and CSRF token automatically.
     */
    listenOnBroadcastChannel('markAsReadAndSubmitAnswer', (event) => {
        const eventNotification = event.data;
        const isForum = eventNotification.notificationData.url.includes("boards");
        markNoteOrMessageAsRead(eventNotification.notificationData.notificationId, isForum);
        submitAnswerToIssueOrForum(eventNotification.reply, eventNotification.notificationData.taskId, isForum, eventNotification.notificationData.parentTaskId, eventNotification.notificationData.taskSubject)
    });
}

function listenOnBroadcastChannel(channel, onMessageCallback) {
    new BroadcastChannel(channel).onmessage = (event) => onMessageCallback(event);
}

/**
 * Create a note/message for a issue/forum.
 * @param answer - note/message content mandatory.
 * @param taskId - issue/forum id mandatory.
 * @param isForum - check what url to use, by default issue url.
 * @param parentTaskId - if is forum mandatory.
 * @param taskSubject - if is forum mandatory.
 */
function submitAnswerToIssueOrForum(answer, taskId, isForum, parentTaskId, taskSubject) {
    if ((!answer || !taskId)) {
        return;
    }
    if (isForum && (!parentTaskId || !taskSubject)) {
        return;
    }
    Rails.ajax({
        url: window.location.origin + (isForum ? `/boards/${parentTaskId}/topics/${taskId}/replies` : `/issues/${taskId}`),
        type: "POST",
        beforeSend: function (xhr, options) {
            /** 
             * Set the data (body) from here because if I set as a option then the 'Content-Type' will be automatically set to 'application/x-www-form-urlencoded; charset=UTF-8' and I cannot override it
             * 'Content-Type' will be automatically set by XHR to 'multipart/form-data; boundary=----WebKitFormBoundaryIBQAeTAzVuAHFrtF'
            */
            const formData = new FormData();
            if (isForum) {
                formData.append("reply[content]", answer);
                formData.append("reply[subject]", taskSubject);
            } else {
                formData.append("issue[notes]", answer);
                // NOT WORKING WITHOUT THIS because: POST doesn't exists for '/issues/:id' but in this way the form override method type and enforce the request to be a PATCH
                formData.append("_method", "patch");
            }
            options.data = formData
            return true;
        }
    });
}

function markNoteOrMessageAsRead(messageId, isForum) {
    if (!messageId) {
        return;
    }
    Rails.ajax({ url: window.location.origin + `/advanced_messenger/${messageId}/1/update_${isForum ? "message" : "journal"}_read_by_users`, type: "POST" });
}

// c.f https://stackoverflow.com/a/41749865 check manifest display, needs to update this method if it will be change
function checkPWA() {
    return window.matchMedia('(display-mode: standalone)').matches
}

function refreshPWA(badgeValue, unreadNotifications, notificationActions, readBrieflyNotificationCount) {
    if (!checkPWA()) {
        return;
    }
    // needs to refresh and redirect to PWA start url if somehow the user succeeded to navigate to another url
    if (!pwaKioskIsStartPage(window.location.href, window.location.origin)) {
        window.location.href = PWA_START_URL;
        return;
    }

    // change app badge if the value was changed
    // use session storage in order to don't have the stored value, in this way when the app will be open the code will be trigger for remaining unread notifications
    const currentBadgeValue = sessionStorage.getItem(PWA_BADGE_VALUE);
    const badgeChanged = currentBadgeValue != badgeValue;
    if (badgeChanged) {
        // check for support first and set the value displayed for PWA badge
        if (navigator.setAppBadge) {
            navigator.setAppBadge(badgeValue);
        }
        sessionStorage.setItem(PWA_BADGE_VALUE, badgeValue);
    }

    // On the first run, skip sending unread notifications and add all in session storage to be considered as sent
    if (!sessionStorage.getItem(PWA_DISPLAYED_NOTIFICATIONS)) {
        sessionStorage.setItem(PWA_DISPLAYED_NOTIFICATIONS, JSON.stringify(unreadNotifications));
    } else {
        let delay = 0;
        const displayedNotifications = JSON.parse(sessionStorage.getItem(PWA_DISPLAYED_NOTIFICATIONS) || '[]');
        // Set current unread notifications received in session storage so they won't be resent at the next refresh
        sessionStorage.setItem(PWA_DISPLAYED_NOTIFICATIONS, JSON.stringify(unreadNotifications));
        unreadNotifications.forEach(function (notification) {
            // choose unread notifications which are not included in session storage
            if (!displayedNotifications.find(displayedNotification => displayedNotification.notificationId == notification.notificationId)) {
                // Increase the delay by 1 second for each subsequent notification
                // Without this delay, unread notifications would be sent one after another too quickly, causing only the last one to be received
                // e.g., if the delay is 500ms, only the odd unread notifications would be shown
                setTimeout(() => showNotification(notification.title, notification.message, notification, notificationActions), delay);
                delay += 1000;
            }
        });

        const readBrieflyNotificationsCountStored = sessionStorage.getItem(PWA_READ_BRIEFLY_NOTIFICATIONS_COUNT);
        let readBrieflyNotificationsCountChanged = false;
        if (readBrieflyNotificationsCountStored != readBrieflyNotificationCount) {
            sessionStorage.setItem(PWA_READ_BRIEFLY_NOTIFICATIONS_COUNT, readBrieflyNotificationCount);
            readBrieflyNotificationsCountChanged = true;
        }
        // if badgeChanged or if at least one notification was sent the page needs refresh
        if (badgeChanged || delay > 0 || readBrieflyNotificationsCountChanged) {
            // Delay the page refresh to happen after all unread notifications have been shown
            // Without this delay, the page refresh would interrupt the notifications from being sent
            setTimeout(() => window.location.href = PWA_START_URL, delay);
        }
    }
}

function askUserForNotificationPermission() {
    if (Notification && !["denied", "granted"].includes(Notification.permission)) {
        Notification.requestPermission().then((permission) => {
            console.log("Request permission for notifications! User permission for notifications was:", permission);
        })
    }
}

/** 
 * Notification sent through service-worker.
 * @param title - Notification title.
 * @param body - Notification content.
 * @param data - Notification data (any) which can be used by notificationclick event listener in service-worker. For example { url: "issueUrl"}.
 * @param actions - Notification action list. E.g: [{ action: "like", title: "Like", type: "button"}, { action: "Comment", title: "Comment", type: "text", placeholder: "Type your comment here"}]
*/
function showNotification(title, body, data, actions = []) {
    if (Notification.permission != "granted") {
        console.log("Notification cannot be shown! User permission for notifications is not granted! Instead was:", Notification.permission);
        return;
    }
    navigator.serviceWorker.getRegistration(PWA_RELATIVE_PATH)
        .then((registration) => {
            registration.showNotification(title, {
                body: body,
                tag: "RedmineAdvancedMessengerNotification_" + new Date().getTime().toString(),
                icon: "/advanced_messenger/pwa/favicon.ico",
                data: data,
                // disable notification being displayed until is clicked
                // requireInteraction: true,
                actions: actions,
            });
        });
}
// ============= My page: display (group by projects / display as table) & table sort =============
// @see _FEATUREBOOK/src/MP_MyPageTad.ts: feature_DAT_display_as_table()

const RAM_LS_GROUP_BY_PROJECTS = 'ram_group_by_projects';
const RAM_LS_DISPLAY_AS_TABLE = 'ram_display_as_table';
const RAM_LS_TABLE_SORT = 'ram_table_sort';
const RAM_LS_FILTER_USERS = 'ram_filter_users';
const RAM_LS_FILTER_USERS_MODE = 'ram_filter_users_mode';
const RAM_LS_FILTER_USERS_TEXT = 'ram_filter_users_text';
// @see _FEATUREBOOK/src/MP_MyPageTad.ts: feature_DM_dev_mode()
const RAM_LS_DEV_MODE = 'ram_dev_mode';
const RAM_LS_DEV_GO_MARK_READ = 'ram_dev_go_mark_read';
const RAM_DEFAULT_TABLE_SORT = [{ col: 'last_note_at', dir: 'desc' }];
// Columns that default to DESC when a criteria is moved to them (more useful for counts and dates)
const RAM_DESC_BY_DEFAULT = ['unread', 'last_note_at'];

let ramTableConfig = null;
// extra params for the notifications_content call, e.g. { user_id: 123 }
let ramContentParams = {};
let ramContentRequest = null;
// "Show all" pressed => kept until the page is reloaded (e.g. also when toggling the display options). @see feature_PAG_pagination()
let ramShowAll = false;

function ramIsGroupByProjects() {
    return localStorage.getItem(RAM_LS_GROUP_BY_PROJECTS) === '1';
}

function ramIsDisplayAsTable() {
    // default = true
    return localStorage.getItem(RAM_LS_DISPLAY_AS_TABLE) !== '0';
}

function ramGetTableSort() {
    try {
        const sort = JSON.parse(localStorage.getItem(RAM_LS_TABLE_SORT));
        const validCols = ramTableConfig.columns.map(c => c.key);
        if (Array.isArray(sort) && sort.length > 0 && sort.every(c => c && validCols.includes(c.col) && (c.dir === 'asc' || c.dir === 'desc'))) {
            return sort;
        }
    } catch (e) {
        // invalid => default
    }
    return RAM_DEFAULT_TABLE_SORT.map(c => Object.assign({}, c));
}

function ramSetTableSort(sort) {
    localStorage.setItem(RAM_LS_TABLE_SORT, JSON.stringify(sort));
    ramApplyTableSort();
}

function ramColumn(key) {
    return ramTableConfig.columns.find(c => c.key === key);
}

function ramApplyMyPageDisplay() {
    const grouped = ramIsGroupByProjects();
    const asTable = ramIsDisplayAsTable();
    $('#group-by-projects-toggle').prop('checked', grouped);
    $('#display-as-table-toggle').prop('checked', asTable);
    $('#ram-table-sort-bar').toggle(asTable);
    ramApplyUsersFilter();
    ramApplyDevMode();
}

/**
 * The drawer under `Dev mode` + the enabled actions. The icons are always in the HTML (for admins); a class on <body> shows them.
 * An action is active only while `Dev mode` is checked (like `Filter users`).
 * @see _FEATUREBOOK/src/MP_MyPageTad.ts: feature_DM_dev_mode()
 */
function ramApplyDevMode() {
    const devMode = localStorage.getItem(RAM_LS_DEV_MODE) === '1';
    const goMarkRead = localStorage.getItem(RAM_LS_DEV_GO_MARK_READ) === '1';
    $('#dev-mode-toggle').prop('checked', devMode);
    $('#ram-dev-mode-bar').css('display', devMode ? 'flex' : 'none');
    $('#ram-dev-go-mark-read-toggle').prop('checked', goMarkRead);
    // no header w/ `Dev mode` (e.g. user not admin) => nothing active
    $('body').toggleClass('ram-dev-go-mark-read-on', $('#dev-mode-toggle').length > 0 && devMode && goMarkRead);
}

// `Filter users` enabled => no limit; otherwise people would filter, and forget that there are hidden issues. @see feature_PAG_pagination()
function ramIsShowAll() {
    return ramShowAll || localStorage.getItem(RAM_LS_FILTER_USERS) === '1';
}

/**
 * The server renders only the variant needed (table or lines; flat or grouped by projects).
 * @see _FEATUREBOOK/src/MP_MyPageTad.ts: feature_AJX_render_only_needed_variant()
 */
function ramLoadNotificationsContent() {
    const params = Object.assign({
        as_table: ramIsDisplayAsTable() ? '1' : '0',
        group_by_projects: ramIsGroupByProjects() ? '1' : '0',
        show_all: ramIsShowAll() ? '1' : '0',
    }, ramContentParams);
    // e.g. 2 quick toggles => only the latest response counts
    if (ramContentRequest) ramContentRequest.abort();
    ramContentRequest = $.ajax({
        url: '/advanced_messenger/notifications_content',
        data: params,
        dataType: 'html',
        success: function (html) {
            $('#ram-notifications-content').html(html);
            ramApplyMyPageDisplay();
            ramApplyTableSort();
        },
        error: function (xhr, status) {
            if (status === 'abort') return;
            $('#ram-notifications-content').text('Error while loading the notifications (' + xhr.status + ').');
        },
        complete: function (xhr) {
            if (ramContentRequest === xhr) ramContentRequest = null;
        }
    });
}

// @see _FEATUREBOOK/src/MP_MyPageTad.ts: feature_FU_filter_users()
// `authors` = logins of the authors of ALL the counted notes (not only of the last one), comma separated (i.e. `data-authors`).
// `text` may contain several patterns, separated by spaces or commas; a login matches if it contains (case insensitive) any of them.
// - `hide`: hidden if ALL the logins match (e.g. `bot` hides the reminders; a mix bot/human remains visible)
// - `show_only`: visible if AT LEAST ONE login matches
// No patterns => visible. No logins => visible (nothing to match against).
function ramUsersFilterIsVisible(mode, text, authors) {
    const patterns = (text || '').toLowerCase().split(/[\s,]+/).filter(p => p.length > 0);
    if (patterns.length === 0) return true;
    const logins = (authors || '').toLowerCase().split(',').map(l => l.trim()).filter(l => l.length > 0);
    if (logins.length === 0) return true;
    const matches = login => patterns.some(p => login.includes(p));
    return mode === 'show_only' ? logins.some(matches) : !logins.every(matches);
}

// @see _FEATUREBOOK/src/MP_MyPageTad.ts: feature_FU_filter_users()
function ramApplyUsersFilter() {
    const enabled = localStorage.getItem(RAM_LS_FILTER_USERS) === '1';
    const mode = localStorage.getItem(RAM_LS_FILTER_USERS_MODE) === 'show_only' ? 'show_only' : 'hide';
    const text = localStorage.getItem(RAM_LS_FILTER_USERS_TEXT) || '';
    $('#filter-users-toggle').prop('checked', enabled);
    $('#ram-filter-users-bar').css('display', enabled ? 'flex' : 'none');
    $('#ram-filter-users-mode').val(mode);
    const $text = $('#ram-filter-users-text');
    if ($text.val() !== text) $text.val(text);

    $('[data-authors]').each(function () {
        const visible = !enabled || ramUsersFilterIsVisible(mode, text, this.getAttribute('data-authors'));
        $(this).toggleClass('ram-hidden', !visible);
    });
    // hide the project groups that remain w/o visible lines/rows
    $('.my-page-project-group').each(function () {
        const $items = $(this).find('[data-authors]');
        $(this).toggleClass('ram-hidden', $items.length > 0 && $items.not('.ram-hidden').length === 0);
    });
    ramRestripeTables();
}

function ramRestripeTables() {
    $('table.ram-notifications-table > tbody').each(function () {
        $(this).children('tr').not('.ram-hidden').each((i, row) => {
            $(row).removeClass('odd even').addClass(i % 2 === 0 ? 'odd' : 'even');
        });
    });
}

function ramRenderSortBar() {
    const sort = ramGetTableSort();
    const labels = ramTableConfig.labels;
    const criteria = sort.map(c => $('<span>').text(ramColumn(c.col).label).prop('outerHTML')).join(', ');
    $('#ram-table-sort-bar').html(
        '<span style="font-weight: bold; color: #2A5685;">' + $('<span>').text(labels.sort_by).html() + ':</span> ' + criteria +
        ' | <a href="#" id="ram-table-sort-add">' + $('<span>').text(labels.add).html() + '</a>' +
        (sort.length > 1 ? ' | <a href="#" id="ram-table-sort-remove">' + $('<span>').text(labels.remove).html() + '</a>' : '')
    );
}

function ramRenderTableHeaders() {
    const sort = ramGetTableSort();
    $('table.ram-notifications-table th.ram-sortable').each(function () {
        const $th = $(this);
        const col = $th.data('col');
        const index = sort.findIndex(c => c.col === col);
        $th.find('.ram-sort-indicator').remove();
        if (index >= 0) {
            const arrow = sort[index].dir === 'asc' ? '▲' : '▼';
            // show the level only when there are several criteria
            $th.append($('<span class="ram-sort-indicator">').text(' ' + arrow + (sort.length > 1 ? (index + 1) : '')));
        }
    });
}

function ramCompareRows(a, b, sort) {
    for (const c of sort) {
        const attr = 'data-sort-' + c.col.replace(/_/g, '-');
        const va = a.getAttribute(attr);
        const vb = b.getAttribute(attr);
        let result;
        if (ramColumn(c.col).numeric) {
            result = (Number(va) || 0) - (Number(vb) || 0);
        } else {
            result = String(va ?? '').localeCompare(String(vb ?? ''), undefined, { sensitivity: 'base', numeric: true });
        }
        if (result !== 0) {
            return c.dir === 'asc' ? result : -result;
        }
    }
    return 0;
}

function ramApplyTableSort() {
    if (!ramTableConfig) return;
    const sort = ramGetTableSort();
    $('table.ram-notifications-table > tbody').each(function () {
        const $tbody = $(this);
        // Array.prototype.sort is stable => equal rows keep the server order
        const rows = $tbody.children('tr').get().sort((a, b) => ramCompareRows(a, b, sort));
        rows.forEach(row => $tbody.append(row));
    });
    ramRestripeTables();
    ramRenderTableHeaders();
    ramRenderSortBar();
}

/**
 * Called once per page (My page and "Notifications for user"), after the header and `#ram-notifications-content` are in the DOM.
 * @param config cf. ram_table_config_json() in advanced_messenger_helper.rb
 * @param contentParams extra params for the notifications_content call, e.g. { user_id: 123 }
 */
function ramInitMyPageDisplay(config, contentParams) {
    ramTableConfig = config;
    ramContentParams = contentParams || {};
    ramApplyMyPageDisplay();
    ramLoadNotificationsContent();

    if (ramInitMyPageDisplay.listenersRegistered) return;
    ramInitMyPageDisplay.listenersRegistered = true;

    $(document).on('change', '#group-by-projects-toggle', function () {
        localStorage.setItem(RAM_LS_GROUP_BY_PROJECTS, this.checked ? '1' : '0');
        ramApplyMyPageDisplay();
        ramLoadNotificationsContent();
    });
    $(document).on('change', '#filter-users-toggle', function () {
        const showAllBefore = ramIsShowAll();
        localStorage.setItem(RAM_LS_FILTER_USERS, this.checked ? '1' : '0');
        ramApplyUsersFilter();
        if (ramIsShowAll() !== showAllBefore) ramLoadNotificationsContent();
    });
    $(document).on('change', '#dev-mode-toggle', function () {
        localStorage.setItem(RAM_LS_DEV_MODE, this.checked ? '1' : '0');
        ramApplyDevMode();
    });
    $(document).on('change', '#ram-dev-go-mark-read-toggle', function () {
        localStorage.setItem(RAM_LS_DEV_GO_MARK_READ, this.checked ? '1' : '0');
        ramApplyDevMode();
    });
    $(document).on('change', '#ram-filter-users-mode', function () {
        localStorage.setItem(RAM_LS_FILTER_USERS_MODE, $(this).val());
        ramApplyUsersFilter();
    });
    $(document).on('input', '#ram-filter-users-text', function () {
        localStorage.setItem(RAM_LS_FILTER_USERS_TEXT, $(this).val());
        ramApplyUsersFilter();
    });
    $(document).on('change', '#display-as-table-toggle', function () {
        localStorage.setItem(RAM_LS_DISPLAY_AS_TABLE, this.checked ? '1' : '0');
        ramApplyMyPageDisplay();
        ramLoadNotificationsContent();
    });
    // Click on column header: adjusts the latest criteria. Same column => toggle ASC/DESC; otherwise move the criteria to this column.
    $(document).on('click', 'table.ram-notifications-table th.ram-sortable', function () {
        const col = $(this).data('col');
        const sort = ramGetTableSort();
        const last = sort[sort.length - 1];
        if (last.col === col) {
            last.dir = last.dir === 'asc' ? 'desc' : 'asc';
        } else {
            // a column used by a previous level would be useless in the latest one; so we remove it from there
            const previousIndex = sort.findIndex(c => c.col === col);
            if (previousIndex >= 0) sort.splice(previousIndex, 1);
            last.col = col;
            last.dir = RAM_DESC_BY_DEFAULT.includes(col) ? 'desc' : 'asc';
        }
        ramSetTableSort(sort);
    });
    $(document).on('click', '.ram-show-all-button', function () {
        ramShowAll = true;
        $('.ram-show-all-button').prop('disabled', true);
        ramLoadNotificationsContent();
    });
    $(document).on('click', '#ram-table-sort-add', function (e) {
        e.preventDefault();
        const sort = ramGetTableSort();
        sort.push({ col: 'last_note_at', dir: RAM_DESC_BY_DEFAULT.includes('last_note_at') ? 'desc' : 'asc' });
        ramSetTableSort(sort);
    });
    $(document).on('click', '#ram-table-sort-remove', function (e) {
        e.preventDefault();
        const sort = ramGetTableSort();
        if (sort.length > 1) sort.pop();
        ramSetTableSort(sort);
    });
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = { ramUsersFilterIsVisible };
}
