import Alpine from 'alpinejs';
import { counter } from './alpine/counter';

declare global {
    interface Window {
        Alpine: typeof Alpine;
    }
}

Alpine.data('counter', counter);
window.Alpine = Alpine;
Alpine.start();
