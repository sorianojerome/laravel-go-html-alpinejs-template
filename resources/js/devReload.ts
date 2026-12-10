// Close dev live-reload EventSource connections immediately on page navigation
// so multi-page HTML navigation never saturates the browser's HTTP/1.1 connection pool.
export function registerDevReloadCleanup(): void {
    if (typeof window === 'undefined' || typeof window.EventSource !== 'function') {
        return;
    }

    const NativeEventSource = window.EventSource;
    const activeSources = new Set<EventSource>();

    class ManagedEventSource extends NativeEventSource {
        constructor(url: string | URL, eventSourceInitDict?: EventSourceInit) {
            super(url, eventSourceInitDict);
            activeSources.add(this);
        }

        override close(): void {
            activeSources.delete(this);
            super.close();
        }
    }

    window.EventSource = ManagedEventSource;

    const closeAll = () => {
        for (const source of activeSources) {
            source.close();
        }
        activeSources.clear();
    };

    window.addEventListener('pagehide', closeAll);
    window.addEventListener('beforeunload', closeAll);
}
