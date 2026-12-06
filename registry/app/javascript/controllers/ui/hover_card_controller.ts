import { Controller } from '@hotwired/stimulus';
import { useFloating, type Placement } from './_internal/use_floating.js';

// Connects to data-controller="ui--hover-card"
//
// Pointer and focus events are heard on the whole root, so the card is part of
// the trigger: moving the pointer from the link onto the card never leaves it.
// It opens after a delay and closes after one, and either timer is cancelled
// by the pointer or focus coming back. Touch doesn't open it; a tap follows
// the link.
export default class extends Controller<HTMLElement> {
  static targets = ['trigger', 'content'];
  static values = {
    openDelay: { type: Number, default: 700 },
    closeDelay: { type: Number, default: 300 },
  };

  declare readonly triggerTarget: HTMLElement;
  declare readonly contentTarget: HTMLElement;
  declare readonly openDelayValue: number;
  declare readonly closeDelayValue: number;

  private floatingCleanup: (() => void) | null = null;
  private timer: number | null = null;
  private isOpen = false;

  connect() {
    this.hideContent();
  }

  disconnect() {
    this.clearTimer();
    this.hideContent();
  }

  enter(event: Event) {
    if ((event as PointerEvent).pointerType === 'touch') return;

    this.clearTimer();
    if (this.isOpen) return;

    this.timer = window.setTimeout(() => this.showContent(), this.openDelayValue);
  }

  // Focus moving from the link to the card fires focusout with the card as
  // the next target: still inside, so nothing to close.
  leave(event: Event) {
    if ((event as PointerEvent).pointerType === 'touch') return;
    if (event.type === 'focusout' && this.element.contains((event as FocusEvent).relatedTarget as Node | null)) return;

    this.clearTimer();
    this.timer = window.setTimeout(() => this.hideContent(), this.closeDelayValue);
  }

  // Closes at once, without moving focus.
  escape() {
    this.clearTimer();
    this.hideContent();
  }

  private showContent() {
    if (this.isOpen) return;

    const side = this.contentTarget.dataset.side || 'bottom';
    const align = this.contentTarget.dataset.align || 'center';
    // Fixed, so a card inside a clipped box still shows in full beside it.
    this.floatingCleanup = useFloating(this.triggerTarget, this.contentTarget, {
      placement: (align === 'center' ? side : `${side}-${align}`) as Placement,
      strategy: 'fixed',
      offset: 8,
      flip: true,
      shift: true,
    }).destroy;
    this.contentTarget.removeAttribute('hidden');
    this.contentTarget.dataset.state = 'open';
    this.isOpen = true;
  }

  private hideContent() {
    this.floatingCleanup?.();
    this.floatingCleanup = null;
    this.contentTarget.setAttribute('hidden', '');
    this.contentTarget.dataset.state = 'closed';
    this.isOpen = false;
  }

  private clearTimer() {
    if (this.timer !== null) window.clearTimeout(this.timer);
    this.timer = null;
  }
}
