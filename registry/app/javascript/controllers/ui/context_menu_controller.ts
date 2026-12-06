import { Controller } from '@hotwired/stimulus';
import { useFloating } from './_internal/use_floating.js';

// Connects to data-controller="ui--context-menu"
//
// Opens the menu at the pointer on right-click, on a long press (iOS has no
// contextmenu event for one, Android has), or from the keyboard (the menu key
// and Shift+F10 fire contextmenu with no pointer). The menu is placed against a
// zero-size anchor moved to that point, so Floating UI keeps it on screen.
//
// Two events tell the page which thing was clicked, for one menu over many
// things (the rows of a table, which can't each hold a wrapper element):
// `ui--context-menu:open`, cancelable, before it opens, and
// `ui--context-menu:select`, when an item is picked. Both carry the clicked
// element as detail.target. Cancelling `open` leaves the browser's own menu.
//
// Dismissing is done here, on pointerdown rather than click: a long press opens
// the menu while the finger is still down, and the click that follows lifting
// it must not close it again.
const LONG_PRESS = 500;
const MOVE_LIMIT = 10;

export default class extends Controller<HTMLElement> {
  static targets = ['trigger', 'anchor', 'content'];
  static values = { disabled: Boolean };

  declare readonly triggerTarget: HTMLElement;
  declare readonly anchorTarget: HTMLElement;
  declare readonly contentTarget: HTMLElement;
  declare readonly disabledValue: boolean;

  private floatingCleanup: (() => void) | null = null;
  private pressTimer: number | null = null;
  private pressFrom: { x: number; y: number } | null = null;
  private returnFocus: HTMLElement | null = null;
  private clicked: HTMLElement | null = null;
  private isOpen = false;

  connect() {
    this.hide();
  }

  disconnect() {
    this.cancelPress();
    this.hide();
  }

  // ── Opening ──────────────────────────────────────────────────────────────

  contextmenu(event: MouseEvent) {
    if (this.disabledValue || event.defaultPrevented) return;

    const target = event.target as HTMLElement;
    const opening = this.dispatch('open', { detail: { target, x: event.clientX, y: event.clientY }, cancelable: true });
    if (opening.defaultPrevented) return;

    event.preventDefault();
    this.clicked = target;
    // The menu key has no pointer: its event has no position, or a pointerType
    // of ''. Then the menu opens at the element, and focus goes into it.
    const keyboard = (event as PointerEvent).pointerType === '' || (event.clientX === 0 && event.clientY === 0);
    if (keyboard) {
      const rect = (event.target as HTMLElement).getBoundingClientRect();
      this.show(rect.left + 8, rect.bottom, true);
    } else {
      this.show(event.clientX, event.clientY, false);
    }
  }

  pressStart(event: PointerEvent) {
    if (this.disabledValue || event.pointerType !== 'touch') return;

    this.cancelPress();
    this.pressFrom = { x: event.clientX, y: event.clientY };
    this.pressTimer = window.setTimeout(() => {
      this.pressTimer = null;
      // Android sends contextmenu for a long press itself, at about this time.
      if (this.isOpen) return;

      const target = event.target as HTMLElement;
      const opening = this.dispatch('open', { detail: { target, x: event.clientX, y: event.clientY }, cancelable: true });
      if (opening.defaultPrevented) return;

      this.clicked = target;
      this.show(event.clientX, event.clientY, false);
    }, LONG_PRESS);
  }

  // A finger that moves is scrolling, not pressing.
  pressMove(event: PointerEvent) {
    if (!this.pressFrom) return;

    if (Math.hypot(event.clientX - this.pressFrom.x, event.clientY - this.pressFrom.y) > MOVE_LIMIT) this.cancelPress();
  }

  pressEnd() {
    this.cancelPress();
  }

  private show(x: number, y: number, focusFirst: boolean) {
    this.cancelPress();
    if (this.isOpen) this.hide(false);

    this.returnFocus = document.activeElement as HTMLElement | null;
    Object.assign(this.anchorTarget.style, { left: `${x}px`, top: `${y}px` });
    // Fixed, so the menu leaves any clipped or scrolling box it sits in.
    this.floatingCleanup = useFloating(this.anchorTarget, this.contentTarget, {
      placement: 'bottom-start',
      strategy: 'fixed',
      offset: 2,
      flip: true,
      shift: true,
    }).destroy;
    this.contentTarget.removeAttribute('hidden');
    this.contentTarget.dataset.state = 'open';
    this.isOpen = true;

    document.addEventListener('pointerdown', this.outside, true);
    document.addEventListener('contextmenu', this.outside, true);
    document.addEventListener('keydown', this.escape);
    window.addEventListener('scroll', this.dismiss, true);
    window.addEventListener('resize', this.dismiss);
    window.addEventListener('blur', this.dismiss);

    // Without scrolling: the menu is placed a moment later, and a scroll here
    // would close it.
    if (focusFirst) this.items[0]?.focus({ preventScroll: true });
    else this.contentTarget.focus({ preventScroll: true });
  }

  // ── Closing ──────────────────────────────────────────────────────────────

  // Picking an item closes the menu and puts focus back.
  pick(event: Event) {
    const item = (event.target as HTMLElement).closest<HTMLElement>('[role="menuitem"]');
    if (!item || item.hasAttribute('data-disabled')) return;

    this.dispatch('select', { detail: { item, target: this.clicked } });
    this.hide();
  }

  private hide(restoreFocus = true) {
    document.removeEventListener('pointerdown', this.outside, true);
    document.removeEventListener('contextmenu', this.outside, true);
    document.removeEventListener('keydown', this.escape);
    window.removeEventListener('scroll', this.dismiss, true);
    window.removeEventListener('resize', this.dismiss);
    window.removeEventListener('blur', this.dismiss);

    this.floatingCleanup?.();
    this.floatingCleanup = null;
    const wasOpen = this.isOpen;
    this.contentTarget.setAttribute('hidden', '');
    this.contentTarget.dataset.state = 'closed';
    this.isOpen = false;

    if (wasOpen && restoreFocus) this.returnFocus?.focus?.();
    this.returnFocus = null;
  }

  private dismiss = (event?: Event) => {
    // A scroll inside the menu itself isn't a reason to close it.
    if (event?.type === 'scroll' && this.contentTarget.contains(event.target as Node)) return;

    this.hide();
  };

  private outside = (event: Event) => {
    if (this.contentTarget.contains(event.target as Node)) return;

    this.hide(false);
  };

  private escape = (event: KeyboardEvent) => {
    if (event.key === 'Escape') this.hide();
  };

  // ── Keys ─────────────────────────────────────────────────────────────────

  keydown(event: KeyboardEvent) {
    const items = this.items;
    const index = items.indexOf(document.activeElement as HTMLElement);

    switch (event.key) {
      case 'ArrowDown':
        event.preventDefault();
        items[index >= 0 && index < items.length - 1 ? index + 1 : 0]?.focus({ preventScroll: true });
        break;
      case 'ArrowUp':
        event.preventDefault();
        items[index > 0 ? index - 1 : items.length - 1]?.focus({ preventScroll: true });
        break;
      case 'Home':
        event.preventDefault();
        items[0]?.focus({ preventScroll: true });
        break;
      case 'End':
        event.preventDefault();
        items[items.length - 1]?.focus({ preventScroll: true });
        break;
      case 'Tab':
        this.hide();
        break;
      case 'Enter':
      case ' ':
        event.preventDefault();
        (document.activeElement as HTMLElement)?.click();
        break;
    }
  }

  private get items(): HTMLElement[] {
    return Array.from(this.contentTarget.querySelectorAll<HTMLElement>('[role="menuitem"]:not([data-disabled])'));
  }

  private cancelPress() {
    if (this.pressTimer !== null) window.clearTimeout(this.pressTimer);
    this.pressTimer = null;
    this.pressFrom = null;
  }
}
