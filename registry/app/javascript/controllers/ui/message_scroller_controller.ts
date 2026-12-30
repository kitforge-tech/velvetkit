import { Controller } from '@hotwired/stimulus';

// Connects to data-controller="ui--message-scroller"
//
// Keeps the end of a list of messages in view while the reader is at the end.
// A scroll up stops it, and a return to the end (or the jump button) starts
// it again. The jump button shows only while the reader is away from the end.
export default class extends Controller<HTMLElement> {
  static targets = ['viewport', 'content', 'button'];

  declare readonly hasViewportTarget: boolean;
  declare readonly hasContentTarget: boolean;
  declare readonly hasButtonTarget: boolean;
  declare readonly viewportTarget: HTMLElement;
  declare readonly contentTarget: HTMLElement;
  declare readonly buttonTarget: HTMLElement;

  private following = true;
  private resizeObserver?: ResizeObserver;
  private mutationObserver?: MutationObserver;
  private lastTop = 0;

  connect() {
    if (!this.hasViewportTarget) return;
    this.toEnd();
    this.lastTop = this.viewportTarget.scrollTop;
    this.sync();

    if (this.hasContentTarget) {
      // A reply grows as it streams, and text changes inside a message do not
      // always change its size, so watch both.
      this.resizeObserver = new ResizeObserver(() => this.grew());
      this.resizeObserver.observe(this.contentTarget);
      this.mutationObserver = new MutationObserver(() => this.grew());
      this.mutationObserver.observe(this.contentTarget, { childList: true, subtree: true, characterData: true });
    }
  }

  disconnect() {
    this.resizeObserver?.disconnect();
    this.mutationObserver?.disconnect();
  }

  // The reader scrolled. Moving up stops the following; reaching the end starts it.
  scrolled() {
    const top = this.viewportTarget.scrollTop;
    if (this.atEnd) this.following = true;
    else if (top < this.lastTop) this.following = false;
    this.lastTop = top;
    this.sync();
  }

  jump() {
    this.following = true;
    const reduced = window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
    this.viewportTarget.scrollTo({ top: this.viewportTarget.scrollHeight, behavior: reduced ? 'auto' : 'smooth' });
  }

  private grew() {
    if (this.following) this.toEnd();
    this.sync();
  }

  private toEnd() {
    const viewport = this.viewportTarget;
    viewport.scrollTop = viewport.scrollHeight;
    this.lastTop = viewport.scrollTop;
  }

  private get atEnd() {
    const viewport = this.viewportTarget;
    return viewport.scrollHeight - viewport.scrollTop - viewport.clientHeight <= 8;
  }

  private sync() {
    if (!this.hasButtonTarget) return;
    // A button that hides loses the focus, so hand it to the box first.
    if (this.atEnd && document.activeElement === this.buttonTarget) this.viewportTarget.focus({ preventScroll: true });
    this.buttonTarget.hidden = this.atEnd;
  }
}
