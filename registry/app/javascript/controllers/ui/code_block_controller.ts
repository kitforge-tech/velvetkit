import { Controller } from '@hotwired/stimulus';

// Connects to data-controller="ui--code-block"
//
// Copies the text of the code, or the button's `data-value`, and shows the
// result for two seconds: `data-copied` or `data-failed` on the block, and a
// word in the live region for a screen reader.
export default class extends Controller<HTMLElement> {
  static targets = ['content', 'status'];

  declare readonly hasContentTarget: boolean;
  declare readonly hasStatusTarget: boolean;
  declare readonly contentTarget: HTMLElement;
  declare readonly statusTarget: HTMLElement;

  private timer?: number;

  disconnect() {
    window.clearTimeout(this.timer);
  }

  async copy(event: Event) {
    const button = event.currentTarget as HTMLElement;
    const text = button.dataset.value ?? (this.hasContentTarget ? this.contentTarget.textContent ?? '' : '');

    try {
      await navigator.clipboard.writeText(text);
      this.show('copied', button.dataset.copiedLabel || 'Copied');
    } catch {
      this.show('failed', button.dataset.failedLabel || "Couldn't copy");
    }
  }

  private show(state: 'copied' | 'failed', message: string) {
    window.clearTimeout(this.timer);
    delete this.element.dataset.copied;
    delete this.element.dataset.failed;
    this.element.dataset[state] = '';
    if (this.hasStatusTarget) this.statusTarget.textContent = message;

    this.timer = window.setTimeout(() => {
      delete this.element.dataset[state];
      if (this.hasStatusTarget) this.statusTarget.textContent = '';
    }, 2000);
  }
}
