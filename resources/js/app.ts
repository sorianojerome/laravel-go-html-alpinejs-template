import { registerDevReloadCleanup } from './devReload';
import Alpine from 'alpinejs';
import { adminShell } from './alpine/adminShell';
import { loginForm, registerForm } from './alpine/authForm';
import { deleteAccountForm, passwordUpdateForm, profileInfoForm } from './alpine/profileForms';
import { themeSwitcher } from './alpine/theme';

declare global {
    interface Window {
        Alpine: typeof Alpine;
    }
}

registerDevReloadCleanup();

Alpine.data('themeSwitcher', themeSwitcher);
Alpine.data('adminShell', adminShell);
Alpine.data('loginForm', loginForm);
Alpine.data('registerForm', registerForm);
Alpine.data('profileInfoForm', profileInfoForm);
Alpine.data('passwordUpdateForm', passwordUpdateForm);
Alpine.data('deleteAccountForm', deleteAccountForm);

window.Alpine = Alpine;
Alpine.start();
