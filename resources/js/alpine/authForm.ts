type ValidationPayload = {
    message?: string;
    errors?: Record<string, string[]>;
    redirect?: string;
};

function csrfToken(): string {
    return document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? '';
}

export function loginForm(action: string) {
    return {
        email: '',
        password: '',
        remember: false,
        showPassword: false,
        submitting: false,
        errors: {} as Record<string, string[]>,
        generalError: '',

        firstError(field: string): string {
            return this.errors[field]?.[0] ?? '';
        },

        async submit() {
            this.submitting = true;
            this.errors = {};
            this.generalError = '';

            try {
                const response = await fetch(action, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                        Accept: 'application/json',
                        'X-CSRF-TOKEN': csrfToken(),
                    },
                    body: JSON.stringify({
                        email: this.email,
                        password: this.password,
                        remember: this.remember,
                    }),
                });

                const data = (await response.json().catch(() => ({}))) as ValidationPayload;

                if (response.ok && data.redirect) {
                    window.location.assign(data.redirect);
                    return;
                }

                if (response.status === 422 && data.errors) {
                    this.errors = data.errors;
                    return;
                }

                this.generalError = data.message ?? 'Unable to sign in. Please try again.';
            } catch {
                this.generalError = 'Network error. Please check your connection and try again.';
            } finally {
                this.submitting = false;
            }
        },
    };
}

export function registerForm(action: string) {
    return {
        name: '',
        email: '',
        password: '',
        password_confirmation: '',
        showPassword: false,
        submitting: false,
        errors: {} as Record<string, string[]>,
        generalError: '',

        firstError(field: string): string {
            return this.errors[field]?.[0] ?? '';
        },

        async submit() {
            this.submitting = true;
            this.errors = {};
            this.generalError = '';

            try {
                const response = await fetch(action, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                        Accept: 'application/json',
                        'X-CSRF-TOKEN': csrfToken(),
                    },
                    body: JSON.stringify({
                        name: this.name,
                        email: this.email,
                        password: this.password,
                        password_confirmation: this.password_confirmation,
                    }),
                });

                const data = (await response.json().catch(() => ({}))) as ValidationPayload;

                if (response.ok && data.redirect) {
                    window.location.assign(data.redirect);
                    return;
                }

                if (response.status === 422 && data.errors) {
                    this.errors = data.errors;
                    return;
                }

                this.generalError = data.message ?? 'Unable to create account. Please try again.';
            } catch {
                this.generalError = 'Network error. Please check your connection and try again.';
            } finally {
                this.submitting = false;
            }
        },
    };
}
