import { Controller } from '@hotwired/stimulus';

// Connects to data-controller="ui--prompt-input"
//
// Enter sends the message and Shift+Enter starts a new line. A key that ends
// an input method composition does not send. While the agent works, Enter does
// nothing and the send button is Stop: a click dispatches `stop` for the app
// to act on. The button is off while the box is empty.
//
// With Turbo, the box empties when a message is sent, so what the person types
// next is a new draft and stays. A send that fails puts the message back, and
// until the send ends a second one waits. This holds while the same form stays
// on the page: a new form, or a morph, starts with the text the server gives.
export default class extends Controller<HTMLFormElement> {
  static targets = ['textarea', 'submit'];
  static values = { status: { type: String, default: 'ready' } };

  declare readonly hasTextareaTarget: boolean;
  declare readonly hasSubmitTarget: boolean;
  declare readonly textareaTarget: HTMLTextAreaElement;
  declare readonly submitTarget: HTMLButtonElement;
  declare statusValue: string;

  private sending = false;
  private sent = '';

  connect() {
    this.sending = false;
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
    if (this.active || this.sending || !this.hasText) return;
    this.element.requestSubmit();
  }

  stop(event: Event) {
    if (!this.active) return;
    event.preventDefault();
    this.dispatch('stop');
  }

  // Block a second send while the first is on its way or the agent still works.
  guard(event: Event) {
    if (this.active || this.sending) event.preventDefault();
  }

  // Turbo has read the fields by now. A UI::Suggestion sends its own text in
  // place of the box's, so a draft in the box was not sent and is left alone.
  started(event: Event) {
    this.sending = true;
    this.sent = '';
    const submitter = (event as CustomEvent).detail?.formSubmission?.submitter as HTMLButtonElement | undefined;
    if (this.hasTextareaTarget && submitter?.name !== this.textareaTarget.name) {
      this.sent = this.textareaTarget.value;
      this.textareaTarget.value = '';
    }
    this.sync();
  }

  reset(event: Event) {
    this.sending = false;
    const draft = this.hasTextareaTarget ? this.textareaTarget.value : '';
    if ((event as CustomEvent).detail?.success) {
      this.element.reset();
      this.write(draft);
    } else {
      this.write([this.sent, draft].filter((text) => text.trim()).join('\n'));
    }
    this.sent = '';
    this.sync();
  }

  // Also runs after a morph, which copies the server's attributes to the button.
  sync() {
    if (!this.hasSubmitTarget) return;
    const button = this.submitTarget;
    const active = this.active;
    const send = button.dataset.sendLabel || 'Send';
    const stop = button.dataset.stopLabel || 'Stop';

    button.type = active ? 'button' : 'submit';
    button.setAttribute('aria-label', active ? stop : send);
    button.disabled = !active && (this.sending || !this.hasText);
  }

  private write(text: string) {
    if (this.hasTextareaTarget && this.textareaTarget.value !== text) this.textareaTarget.value = text;
  }

  private get active() {
    return this.statusValue === 'submitted' || this.statusValue === 'streaming';
  }

  private get hasText() {
    return this.hasTextareaTarget && this.textareaTarget.value.trim().length > 0;
  }
}
