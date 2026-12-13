import { Controller } from '@hotwired/stimulus';
import { arrange, flip, layoutRect, still } from './_internal/flip.js';

// Connects to data-controller="ui--table-reorder"
//
// Moves UI::Table's columns: a header's grip is dragged, the other columns
// making way as it goes, or moved one place with the arrow keys. The cells move
// in every row. A cell that
// spans columns can't be split, so those columns stay where they are.

// By table id, for the life of the page: the order, by each column's first place.
const remembered = new Map<string, string[]>();

const START_AFTER = 4;

interface Drag {
  header: HTMLTableCellElement;
  // Where the pointer took hold, from the header's left edge.
  grab: number;
  start: number;
  order: string[];
  moving: boolean;
}

export default class extends Controller<HTMLElement> {
  static targets = ['grip'];

  private drag: Drag | null = null;

  connect() {
    this.element.addEventListener('ui--sortable:move', this.listed);
    this.stamp();
    const id = this.table?.id;
    const order = id ? remembered.get(id) : undefined;
    if (!order || order.length !== this.headers.length) return;

    this.restore(order);
  }

  disconnect() {
    this.element.removeEventListener('ui--sortable:move', this.listed);
    this.release();
  }

  // The "Columns" list was put in a new order: the table follows. A move the
  // table can't make is announced anyway, so the list goes back.
  private listed = (event: Event) => {
    if (!(event.target as HTMLElement).hasAttribute('data-table-column-list')) return;

    const { value, to, from, order } = (event as CustomEvent<{ value: string; to: number; from: number; order: string[] }>).detail;
    // It goes after the one now before it, or before the one now after it.
    const neighbour = order[to > from ? to - 1 : to + 1];
    const column = (key: string | undefined) => this.headers.findIndex((cell) => cell.dataset.column === key);
    this.move(column(value), column(neighbour));
    this.announce();
  };

  gripTargetConnected(grip: HTMLElement) {
    const name = grip.closest('th')?.textContent?.trim();
    const label = grip.getAttribute('aria-label');
    if (name && label && !label.includes(name)) grip.setAttribute('aria-label', `${label} ${name}`);
  }

  start(event: PointerEvent) {
    const header = (event.currentTarget as HTMLElement).closest('th');
    if (!header || event.button !== 0 || this.drag) return;

    // Or the drag selects the text it passes over.
    event.preventDefault();
    (event.currentTarget as HTMLElement).focus({ preventScroll: true });
    this.drag = {
      header,
      grab: event.clientX - header.getBoundingClientRect().left,
      start: event.clientX,
      order: this.keys,
      moving: false,
    };
    window.addEventListener('pointermove', this.pointerMoved);
    window.addEventListener('pointerup', this.up);
    window.addEventListener('pointercancel', this.cancel);
    window.addEventListener('keydown', this.escape, true);
  }

  private pointerMoved = (event: PointerEvent) => {
    const drag = this.drag;
    if (!drag || (!drag.moving && Math.abs(event.clientX - drag.start) < START_AFTER)) return;

    drag.moving = true;
    this.makeWay(drag, event.clientX);
    this.column(drag.header).forEach((cell) => {
      cell.dataset.dragging = '';
      cell.style.transform = '';
    });
    const x = Math.max(event.clientX - drag.grab, this.fixedEdge) - drag.header.getBoundingClientRect().left;
    this.column(drag.header).forEach((cell) => (cell.style.transform = `translateX(${x}px)`));
  };

  // Past a neighbour only once the pointer is over it, and over where the
  // column would then be: with unequal widths it would otherwise swap back and
  // forth.
  private makeWay(drag: Drag, x: number) {
    for (const direction of [1, -1]) {
      for (;;) {
        const from = drag.header.cellIndex;
        let to = from + direction;
        while (this.headers[to]?.hidden) to += direction;
        const next = this.headers[to];
        if (!next || !this.allowed(from, to)) break;

        const own = layoutRect(drag.header);
        const other = layoutRect(next);
        const past = direction > 0 ? x > other.left && x > own.left + other.width : x < other.right && x < other.left + own.width;
        if (!past) break;

        const others = this.rows.flatMap((row) => Array.from(row.cells)).filter((cell) => cell.cellIndex !== from);
        flip(others, () => this.shift(from, to));
      }
    }
  }

  // Where the columns before any that moves end (the grips, the checkboxes, a
  // sticky column): the one in hand stops there instead of covering them.
  private get fixedEdge(): number {
    let edge = -Infinity;
    for (const header of this.headers) {
      if (header.querySelector('[data-ui--table-reorder-target="grip"]')) break;
      if (!header.hidden) edge = Math.max(edge, header.getBoundingClientRect().right);
    }
    return edge;
  }

  private up = () => {
    const drag = this.release();
    if (!drag?.moving) return;

    this.settle(drag.header);
    if (drag.order.join() !== this.keys.join()) this.keep();
  };

  private cancel = () => {
    const drag = this.release();
    if (!drag?.moving) return;

    this.restore(drag.order);
    this.settle(drag.header);
  };

  private escape = (event: KeyboardEvent) => {
    if (event.key !== 'Escape') return;

    event.preventDefault();
    event.stopPropagation();
    this.cancel();
  };

  private release(): Drag | null {
    const drag = this.drag;
    this.drag = null;
    window.removeEventListener('pointermove', this.pointerMoved);
    window.removeEventListener('pointerup', this.up);
    window.removeEventListener('pointercancel', this.cancel);
    window.removeEventListener('keydown', this.escape, true);
    return drag;
  }

  // The column glides from where it was let go into its place.
  private settle(header: HTMLTableCellElement) {
    const cells = this.column(header);
    const from = header.style.transform;
    const done = () => cells.forEach((cell) => delete cell.dataset.dragging);
    cells.forEach((cell) => (cell.style.transform = ''));
    if (!from || still()) return done();

    const slides = cells.map((cell) => cell.animate([{ transform: from }, { transform: 'translateX(0)' }], { duration: 150, easing: 'ease-out' }).finished);
    Promise.all(slides).then(done, done);
  }

  // The header's cell and those under it.
  private column(header: HTMLTableCellElement): HTMLTableCellElement[] {
    const index = header.cellIndex;
    return this.rows.flatMap((row) => {
      let seen = 0;
      return Array.from(row.cells).filter((cell) => {
        const found = seen === index && this.span(cell) === 1;
        seen += this.span(cell);
        return found;
      });
    });
  }

  private restore(order: string[]) {
    order.forEach((key, to) => {
      const from = this.keys.indexOf(key);
      if (from >= 0 && from !== to) this.shift(from, to);
    });
  }

  key(event: KeyboardEvent) {
    const direction = { ArrowLeft: -1, ArrowRight: 1 }[event.key];
    const grip = event.currentTarget as HTMLElement;
    const from = grip.closest('th')?.cellIndex;
    if (!direction || from === undefined) return;

    event.preventDefault();
    // To the next column that shows.
    let to = from + direction;
    while (this.headers[to]?.hidden) to += direction;
    this.move(from, to);
  }

  private move(from: number, to: number) {
    if (from === to || !this.allowed(from, to)) return;

    flip(this.rows.flatMap((row) => Array.from(row.cells)), () => this.shift(from, to));
    this.keep();
  }

  private keep() {
    const id = this.table?.id;
    if (id) remembered.set(id, this.keys);
    this.announce();
  }

  private announce() {
    this.dispatch('move', { detail: { order: this.headers.map((cell) => cell.dataset.column) } });
  }

  private shift(from: number, to: number) {
    this.rows.forEach((row) => {
      const cells = Array.from(row.cells);
      // Counted in columns, so cells after a span are still found.
      const at = (column: number) => {
        let seen = 0;
        return cells.find((cell) => {
          const found = seen === column;
          seen += this.span(cell);
          return found;
        });
      };
      const moving = at(from);
      const target = at(to);
      if (!moving || !target) return;

      const order = cells.filter((cell) => cell !== moving);
      order.splice(order.indexOf(target) + (from < to ? 1 : 0), 0, moving);
      arrange(order, moving);
    });
  }

  // Only among columns that have a grip, and across none that is part of a span.
  private allowed(from: number, to: number): boolean {
    const headers = this.headers;
    if (![from, to].every((index) => headers[index]?.querySelector('[data-ui--table-reorder-target="grip"]'))) return false;

    const [low, high] = [Math.min(from, to), Math.max(from, to)];
    return this.rows.every((row) => {
      let column = 0;
      return Array.from(row.cells).every((cell) => {
        const span = this.span(cell);
        const clear = span === 1 || column + span <= low || column > high;
        column += span;
        return clear;
      });
    });
  }

  private span(cell: HTMLTableCellElement) {
    return Number(cell.dataset.span ?? cell.colSpan);
  }

  private get keys(): string[] {
    return this.headers.map((cell) => cell.dataset.column!);
  }

  private stamp() {
    this.headers.forEach((cell, index) => (cell.dataset.column ??= String(index)));
  }

  private get table(): HTMLTableElement | null {
    return this.element.querySelector('table');
  }

  private get headers(): HTMLTableCellElement[] {
    return Array.from(this.table?.tHead?.rows[0]?.cells ?? []);
  }

  private get rows(): HTMLTableRowElement[] {
    return Array.from(this.table?.querySelectorAll<HTMLTableRowElement>(':scope > * > tr:not([data-detail])') ?? []);
  }
}
