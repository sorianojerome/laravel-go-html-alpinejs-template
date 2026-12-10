export interface ThemeColorOption {
    id: string;
    label: string;
    swatch: string;
}

export const THEME_COLORS: ThemeColorOption[] = [
    { id: '', label: 'Violet', swatch: '#8c57ff' },
    { id: 'indigo', label: 'Indigo', swatch: '#4f46e5' },
    { id: 'blue', label: 'Blue', swatch: '#2563eb' },
    { id: 'sky', label: 'Sky', swatch: '#0369a1' },
    { id: 'teal', label: 'Teal', swatch: '#0f766e' },
    { id: 'green', label: 'Green', swatch: '#15803d' },
    { id: 'gold', label: 'Gold', swatch: '#a16207' },
    { id: 'orange', label: 'Orange', swatch: '#c2410c' },
    { id: 'red', label: 'Red', swatch: '#dc2626' },
    { id: 'rose', label: 'Rose', swatch: '#e11d48' },
    { id: 'brown', label: 'Brown', swatch: '#9c6644' },
    { id: 'mono', label: 'Mono', swatch: '#18181b' },
];

export function themeSwitcher() {
    return {
        dark: false,
        color: '',
        open: false,
        colors: THEME_COLORS,

        init() {
            this.dark = document.documentElement.classList.contains('dark');
            this.color = document.documentElement.getAttribute('data-theme-color') ?? '';
        },

        toggleMode() {
            this.dark = !this.dark;
            document.documentElement.classList.toggle('dark', this.dark);
            try {
                localStorage.setItem('kova-theme-mode', this.dark ? 'dark' : 'light');
            } catch {
                // Ignore storage errors in private browsing.
            }
        },

        setColor(id: string) {
            this.color = id;
            if (id) {
                document.documentElement.setAttribute('data-theme-color', id);
            } else {
                document.documentElement.removeAttribute('data-theme-color');
            }
            try {
                if (id) {
                    localStorage.setItem('kova-theme-color', id);
                } else {
                    localStorage.removeItem('kova-theme-color');
                }
            } catch {
                // Ignore storage errors in private browsing.
            }
        },
    };
}
