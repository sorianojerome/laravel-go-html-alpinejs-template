export function adminShell() {
    return {
        sidebarOpen: false,
        userMenuOpen: false,
        navQuery: '',

        matchesNav(label: string): boolean {
            const q = this.navQuery.trim().toLowerCase();
            return q === '' || label.toLowerCase().includes(q);
        },
    };
}
