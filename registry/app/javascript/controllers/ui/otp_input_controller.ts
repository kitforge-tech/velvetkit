import { Controller } from '@hotwired/stimulus';

// Connects to data-controller="ui--otp-input"
//
// One real <input> sits over the boxes, so typing, paste, autofill and
// backspace are the browser's. This keeps what the input holds clean, copies it
// into the boxes, and marks the box the next character will land in. The caret
// always sits at the end: a code is typed in order, and a box in the middle is
// not worth a click.
const PATTERNS = {
  numeric: /[^0-9]/g,
  alphanumeric: /[^a-zA-Z0-9]/g,
} as const;

type CodeType = keyof typeof PATTERNS;

export default class extends Controller<HTMLElement> {
  static targets = ['input', 'slot'];
  static values = {
    length: { type: Number, default: 6 },
    type: { type: String, default: 'numeric' },
    submit: Boolean,
  };

  declare readonly inputTarget: HTMLInputElement;
  declare readonly slotTargets: HTMLElement[];
  declare readonly lengthValue: number;
  declare readonly typeValue: string;
  declare readonly submitValue: boolean;

  private completed = '';

  connect() {
    this.element.closest('form')?.addEventListener('reset', this.afterReset);
    this.render();
  }

  disconnect() {
    this.element.closest('form')?.removeEventListener('reset', this.afterReset);
  }

  sync() {
    const clean = this.clean(this.inputTarget.value);
    if (clean !== this.inputTarget.value) this.inputTarget.value = clean;
    this.toEnd();
    this.render();
    this.finish(clean);
  }

  // The field is cleaned after maxlength has already cut a paste short, so
  // "123 456" would lose its last digit. Take the paste over instead.
  paste(event: ClipboardEvent) {
    const text = event.clipboardData?.getData('text');
    if (text === undefined) return;

    event.preventDefault();
    const input = this.inputTarget;
    const before = input.value.slice(0, input.selectionStart ?? input.value.length);
    const after = input.value.slice(input.selectionEnd ?? input.value.length);
    input.value = this.clean(before + text + after).slice(0, this.lengthValue);
    input.dispatchEvent(new Event('input', { bubbles: true }));
  }

  // A click anywhere on the boxes focuses the field with the caret at the end.
  pointerdown(event: PointerEvent) {
    if (this.inputTarget.disabled) return;

    event.preventDefault();
    this.inputTarget.focus();
    this.toEnd();
    this.render();
  }

  // Arrow keys and Home would move the caret away from the end.
  keydown(event: KeyboardEvent) {
    if (['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'Home', 'End'].includes(event.key)) event.preventDefault();
  }

  private render() {
    const value = this.inputTarget.value;
    const focused = document.activeElement === this.inputTarget;
    const active = Math.min(value.length, this.lengthValue - 1);

    this.slotTargets.forEach((slot, index) => {
      const char = value[index] ?? '';
      const current = focused && index === active;
      slot.querySelector<HTMLElement>('[data-char]')!.textContent = char;
      slot.querySelector<HTMLElement>('[data-caret]')!.hidden = !(current && !char);
      if (current) slot.setAttribute('data-active', '');
      else slot.removeAttribute('data-active');
    });
  }

  private finish(value: string) {
    if (value.length < this.lengthValue) {
      this.completed = '';
      return;
    }
    if (value === this.completed) return;

    this.completed = value;
    this.dispatch('complete', { detail: { value } });
    if (this.submitValue) this.element.closest('form')?.requestSubmit();
  }

  private clean(value: string): string {
    const pattern = PATTERNS[this.typeValue as CodeType] ?? PATTERNS.numeric;
    return value.replace(pattern, '').slice(0, this.lengthValue);
  }

  private toEnd() {
    const end = this.inputTarget.value.length;
    this.inputTarget.setSelectionRange(end, end);
  }

  private afterReset = () => {
    window.setTimeout(() => {
      this.completed = '';
      this.render();
    });
  };
}
