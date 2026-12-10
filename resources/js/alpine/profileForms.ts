type ActionPayload = {
    message?: string;
    errors?: Record<string, string[]>;
    redirect?: string;
};

function csrfToken(): string {
    return document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? '';
}

export function profileInfoForm(action: string, initialName: string, initialEmail: string) {
    return {
        name: initialName,
        email: initialEmail,
        submitting: false,
        savedMessage: '',
        generalError: '',
        errors: {} as Record<string, string[]>,

        firstError(field: string): string {
            return this.errors[field]?.[0] ?? '';
        },

        async submit() {
            this.submitting = true;
            this.savedMessage = '';
            this.generalError = '';
            this.errors = {};

            try {
                const response = await fetch(action, {
                    method: 'PATCH',
                    headers: {
                        'Content-Type': 'application/json',
                        Accept: 'application/json',
                        'X-CSRF-TOKEN': csrfToken(),
                    },
                    body: JSON.stringify({
                        name: this.name,
                        email: this.email,
                    }),
                });

                const data = (await response.json().catch(() => ({}))) as ActionPayload;

                if (response.ok) {
                    this.savedMessage = data.message ?? 'Profile updated.';
                    return;
                }

                if (response.status === 422 && data.errors) {
                    this.errors = data.errors;
                    return;
                }

                this.generalError = data.message ?? 'Unable to update profile.';
            } catch {
                this.generalError = 'Network error. Please try again.';
            } finally {
                this.submitting = false;
            }
        },
    };
}

export function passwordUpdateForm(action: string) {
    return {
        current_password: '',
        password: '',
        password_confirmation: '',
        submitting: false,
        savedMessage: '',
        generalError: '',
        errors: {} as Record<string, string[]>,

        firstError(field: string): string {
            return this.errors[field]?.[0] ?? '';
        },

        async submit() {
            this.submitting = true;
            this.savedMessage = '';
            this.generalError = '';
            this.errors = {};

            try {
                const response = await fetch(action, {
                    method: 'PUT',
                    headers: {
                        'Content-Type': 'application/json',
                        Accept: 'application/json',
                        'X-CSRF-TOKEN': csrfToken(),
                    },
                    body: JSON.stringify({
                        current_password: this.current_password,
                        password: this.password,
                        password_confirmation: this.password_confirmation,
                    }),
                });

                const data = (await response.json().catch(() => ({}))) as ActionPayload;

                if (response.ok) {
                    this.current_password = '';
                    this.password = '';
                    this.password_confirmation = '';
                    this.savedMessage = data.message ?? 'Password updated.';
                    return;
                }

                if (response.status === 422 && data.errors) {
                    this.errors = data.errors;
                    return;
                }

                this.generalError = data.message ?? 'Unable to update password.';
            } catch {
                this.generalError = 'Network error. Please try again.';
            } finally {
                this.submitting = false;
            }
        },
    };
}

export function deleteAccountForm(action: string) {
    return {
        open: false,
        password: '',
        submitting: false,
        generalError: '',
        errors: {} as Record<string, string[]>,

        firstError(field: string): string {
            return this.errors[field]?.[0] ?? '';
        },

        async submit() {
            this.submitting = true;
            this.generalError = '';
            this.errors = {};

            try {
                const response = await fetch(action, {
                    method: 'DELETE',
                    headers: {
                        'Content-Type': 'application/json',
                        Accept: 'application/json',
                        'X-CSRF-TOKEN': csrfToken(),
                    },
                    body: JSON.stringify({
                        password: this.password,
                    }),
                });

                const data = (await response.json().catch(() => ({}))) as ActionPayload;

                if (response.ok && data.redirect) {
                    window.location.assign(data.redirect);
                    return;
                }

                if (response.status === 422 && data.errors) {
                    this.errors = data.errors;
                    return;
                }

                this.generalError = data.message ?? 'Unable to delete account.';
            } catch {
                this.generalError = 'Network error. Please try again.';
            } finally {
                this.submitting = false;
            }
        },
    };
}
