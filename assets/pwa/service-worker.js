const CACHE_NAME = "RedmineAdvancedMessenger"

self.addEventListener("install", event => {
    // activate a new version right away, i.e. w/o waiting for all the PWA windows / My page tabs to be closed
    // (this SW is stateless: network pass-through + notification clicks, so old and new versions can't conflict)
    self.skipWaiting();
    event.waitUntil(
        // returned, so that the install waits until offline.html is cached
        caches.open(CACHE_NAME).then(cache => cache.addAll(["offline.html"]))
    );
})

self.addEventListener("activate", event => {
    // take control of the already open pages too (otherwise only from their next load)
    event.waitUntil(self.clients.claim());
})

self.addEventListener('fetch', (event) => {
    event.respondWith(
        caches.match(event.request)
            .then(async () => {
                try {
                    // display the page from network, normal flow when the app have connection
                    return await fetch(event.request);
                } catch {
                    // display the page taken from cache for offline mode
                    return await caches.match('offline.html');
                }
            }));
})

self.addEventListener('notificationclick', (event) => {
    event.notification.close();
    if (event.action == 'markAsReadAndOpenMessage') {
        var url = new URL(event.notification.data.url, self.location.origin);
        url.searchParams.append("markNoteAsRead", event.notification.data.notificationId);
        event.waitUntil(openUrlInBrowserWindow(url.href));
    } else if (event.action == "markAsReadAndSubmitAnswer") {
        // post a message to the channel which will be received in the main page, in this way we don't need to deal about the authorization for the requests
        event.waitUntil(postMessageToBroadcastChannel('markAsReadAndSubmitAnswer', { reply: event.reply, notificationData: event.notification.data }));
    } else if (!event.action) {
        event.waitUntil(openUrlInBrowserWindow(event.notification.data.url));
    } else {
        console.log(`Unknown action clicked: '${event.action}'`);
    }
});

function postMessageToBroadcastChannel(channel, message) {
    if (!channel) {
        return;
    }
    new BroadcastChannel(channel).postMessage(message);
}

function openUrlInBrowserWindow(url) {
    const urlToOpen = new URL(url, self.location.origin).href;
    return clients.matchAll({
        type: 'window',
        includeUncontrolled: true
    }).then(() => {
        if (clients.openWindow) {
            return clients.openWindow(urlToOpen);
        } else {
            console.log('clients.openWindow is not supported by this browser');
        }
    });
}