export function counter(initial = 0) {
    return {
        count: initial,
        increment() {
            this.count += 1;
        },
        reset() {
            this.count = initial;
        },
    };
}
