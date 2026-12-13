import { Controller } from '@hotwired/stimulus';
import { arrange, flip, layoutRect, still } from './_internal/flip.js';

// Connects to data-controller="ui--sortable"
//
// Items are siblings marked data-ui--sortable-target="item". One is dragged by
// its [data-ui--sortable-handle], or by any of it when it has none. The others
// make way as it passes over them. Pointer events, so touch works too.
//
// Listeners are its own, not data-action, so markup needs only the targets.
const START_AFTER = 4;
const CONTROLS = 'input, select, textarea, button, a, label, [contenteditable]';

interface Drag {
  item: HTMLElement;
  start: { x: number; y: number };
  // Where in the item the pointer took hold.
  grip: { x: number; y: number };
  order: HTMLElement[];
  moving: boolean;
  from: number;
}

export default class extends Controller<HTMLElement> {
  static targets = ['item', 'status'];
  // `axis: "y"` keeps the item in hand from drifting sideways, as table rows
  // and other full-width things shouldn't.
  static values = { moved: { type: String, default: '%{label}, %{position} of %{total}' }, axis: String };

  declare readonly itemTargets: HTMLElement[];
  declare readonly hasStatusTarget: boolean;
  declare readonly statusTarget: HTMLElement;
  declare readonly movedValue: string;
  declare readonly axisValue: string;

  private drag: Drag | null = null;

  connect() {
    this.element.addEventListener('pointerdown', this.down);
    this.element.addEventListener('keydown', this.key);
  }

  disconnect() {
    this.element.removeEventListener('pointerdown', this.down);
    this.element.removeEventListener('keydown', this.key);
    this.release();
  }

  private down = (event: PointerEvent) => {
    if (event.button !== 0 || this.drag) return;

    const item = this.itemFor(event.target);
    if (!item) return;

    const handle = item.querySelector('[data-ui--sortable-handle]');
    const target = event.target as Element;
    if (handle ? !handle.contains(target) : target.closest(CONTROLS)) return;

    // Or the drag selects the text it passes over.
    event.preventDefault();
    (handle as HTMLElement | null ?? item).focus({ preventScroll: true });
    const rect = item.getBoundingClientRect();
    const order = this.siblings(item);
    this.drag = {
      item,
      start: { x: event.clientX, y: event.clientY },
      grip: { x: event.clientX - rect.left, y: event.clientY - rect.top },
      order,
      moving: false,
      from: order.indexOf(item),
    };
    window.addEventListener('pointermove', this.moveTo);
    window.addEventListener('pointerup', this.up);
    window.addEventListener('pointercancel', this.cancel);
    window.addEventListener('keydown', this.escape, true);
  };

  private moveTo = (event: PointerEvent) => {
    const drag = this.drag;
    if (!drag) return;

    if (!drag.moving) {
      if (Math.hypot(event.clientX - drag.start.x, event.clientY - drag.start.y) < START_AFTER) return;

      drag.moving = true;
      drag.item.dataset.dragging = '';
    }

    // The item under the pointer, if it isn't the one in hand.
    const items = this.siblings(drag.item);
    const over = items.find((item) => {
      if (item === drag.item) return false;

      const rect = layoutRect(item);
      const across = this.axisValue === 'y' || (event.clientX >= rect.left && event.clientX <= rect.right);
      return across && event.clientY >= rect.top && event.clientY <= rect.bottom;
    });
    if (over) this.place(drag.item, items.indexOf(over));
    this.follow(event.clientX, event.clientY);
  };

  // Under the pointer: its offset from where the layout now has it.
  private follow(x: number, y: number) {
    const drag = this.drag!;
    drag.item.style.transform = '';
    const rect = drag.item.getBoundingClientRect();
    const across = this.axisValue === 'y' ? 0 : x - drag.grip.x - rect.left;
    drag.item.style.transform = `translate(${across}px, ${y - drag.grip.y - rect.top}px)`;
  }

  private up = () => {
    const drag = this.drag;
    this.release();
    if (!drag?.moving) return;

    this.settle(drag.item);
    this.announce(drag.item, drag.from);
  };

  private cancel = () => {
    const drag = this.drag;
    this.release();
    if (!drag?.moving) return;

    flip(drag.order.filter((item) => item !== drag.item), () => arrange(drag.order, drag.item));
    this.settle(drag.item);
  };

  private escape = (event: KeyboardEvent) => {
    if (event.key !== 'Escape') return;

    // Only the drag: not a popover or a dialog the list may sit in.
    event.preventDefault();
    event.stopPropagation();
    this.cancel();
  };

  private release() {
    window.removeEventListener('pointermove', this.moveTo);
    window.removeEventListener('pointerup', this.up);
    window.removeEventListener('pointercancel', this.cancel);
    window.removeEventListener('keydown', this.escape, true);
    this.drag = null;
  }

  // Glides from where it was let go to its place.
  private settle(item: HTMLElement) {
    const from = item.style.transform;
    item.style.transform = '';
    const done = () => delete item.dataset.dragging;
    if (!from || still()) return done();

    item.animate([{ transform: from }, { transform: 'translate(0, 0)' }], { duration: 150, easing: 'ease-out' }).finished.then(done, done);
  }

  private key = (event: KeyboardEvent) => {
    const direction = { ArrowUp: -1, ArrowLeft: -1, ArrowDown: 1, ArrowRight: 1 }[event.key];
    const item = this.itemFor(event.target);
    if (!direction || !item || this.drag || event.altKey || event.ctrlKey || event.metaKey) return;

    // From the handle, or the item itself when it has none: keys in the
    // item's own fields are theirs.
    const handle = item.querySelector<HTMLElement>('[data-ui--sortable-handle]');
    if (event.target !== (handle ?? item)) return;

    event.preventDefault();
    const items = this.siblings(item);
    const from = items.indexOf(item);
    const to = from + direction;
    if (to < 0 || to >= items.length) return;

    this.place(item, to);
    this.announce(item, from);
  };

  // Puts the item at `to`, the others sliding to make room.
  private place(item: HTMLElement, to: number) {
    const order = this.siblings(item);
    const from = order.indexOf(item);
    if (from === to) return;

    order.splice(from, 1);
    order.splice(to, 0, item);
    flip(order.filter((other) => other !== item), () => arrange(order, item));
  }

  private announce(item: HTMLElement, from: number) {
    const items = this.siblings(item);
    const to = items.indexOf(item);
    if (to === from) return;

    if (this.hasStatusTarget) {
      this.statusTarget.textContent = this.movedValue
        .replace('%{label}', item.dataset.label ?? item.textContent?.trim() ?? '')
        .replace('%{position}', String(to + 1))
        .replace('%{total}', String(items.length));
    }
    this.dispatch('move', { detail: { value: item.dataset.value, from, to, order: items.map((other) => other.dataset.value) } });
  }

  private itemFor(target: EventTarget | null): HTMLElement | null {
    const item = (target as Element | null)?.closest<HTMLElement>('[data-ui--sortable-target~="item"]') ?? null;
    return item && this.itemTargets.includes(item) ? item : null;
  }

  private siblings(item: HTMLElement): HTMLElement[] {
    return this.itemTargets.filter((other) => other.parentElement === item.parentElement);
  }
}
