import { Controller } from '@hotwired/stimulus';

// Connects to data-controller="ui--prompt-input"
//
// Enter sends the message and Shift+Enter starts a new line. A key that ends
// an input method composition does not send. While the agent works, Enter does
// nothing and the send button is Stop: a click dispatches `stop` for the app
// to act on. The button is off while the box is empty.
export default class extends Controller<HTMLFormElement> {
  static targets = ['textarea', 'submit'];
  static values = { status: { type: String, default: 'ready' } };

  declare readonly hasTextareaTarget: boolean;
  declare readonly hasSubmitTarget: boolean;
  declare readonly textareaTarget: HTMLTextAreaElement;
  declare readonly submitTarget: HTMLButtonElement;
  declare statusValue: string;

  connect() {
    this.statusValueChanged();
  }

  statusValueChanged() {
    this.element.dataset.status = this.statusValue;
    this.sync();
  }

  keydown(event: KeyboardEvent) {
    if (event.key !== 'Enter' || event.shiftKey) return;
    // keyCode 229 and isComposing both mean an input method is still composing.
    if (event.isComposing || event.keyCode === 229) return;

    event.preventDefault();
    if (this.active || !this.hasText) return;
    this.element.requestSubmit();
  }

  stop(event: Event) {
    if (!this.active) return;
    event.preventDefault();
    this.dispatch('stop');
  }

  // Block a second send while the agent still works.
  guard(event: Event) {
    if (this.active) event.preventDefault();
  }

  reset(event: Event) {
    if (!(event as CustomEvent).detail?.success) return;
    this.element.reset();
    this.sync();
  }

  sync() {
    if (!this.hasSubmitTarget) return;
    const button = this.submitTarget;
    const active = this.active;
    const send = button.dataset.sendLabel || 'Send';
    const stop = button.dataset.stopLabel || 'Stop';

    button.type = active ? 'button' : 'submit';
    button.setAttribute('aria-label', active ? stop : send);
    button.disabled = !active && !this.hasText;
  }

  private get active() {
    return this.statusValue === 'submitted' || this.statusValue === 'streaming';
  }

  private get hasText() {
    return this.hasTextareaTarget && this.textareaTarget.value.trim().length > 0;
  }
}
