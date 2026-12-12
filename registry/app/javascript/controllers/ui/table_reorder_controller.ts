import { Controller } from '@hotwired/stimulus';
import { flip } from './_internal/flip.js';

// Connects to data-controller="ui--table-reorder"
//
// Moves UI::Table's columns: a header's grip is dragged onto another column, or
// moved one place with the arrow keys. The cells move in every row. A cell that
// spans columns can't be split, so those columns stay where they are.

// By table id, for the life of the page: the order, by each column's first place.
const remembered = new Map<string, string[]>();

export default class extends Controller<HTMLElement> {
  static targets = ['grip'];

  private from: number | null = null;

  connect() {
    this.element.addEventListener('ui--sortable:move', this.listed);
    this.stamp();
    const id = this.table?.id;
    const order = id ? remembered.get(id) : undefined;
    if (!order || order.length !== this.headers.length) return;

    order.forEach((key, to) => {
      const from = this.headers.findIndex((cell) => cell.dataset.column === key);
      if (from >= 0 && from !== to) this.shift(from, to);
    });
  }

  disconnect() {
    this.element.removeEventListener('ui--sortable:move', this.listed);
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

  start(event: DragEvent) {
    const cell = (event.currentTarget as HTMLElement).closest('th');
    if (!cell || !event.dataTransfer) return;

    this.from = cell.cellIndex;
    event.dataTransfer.effectAllowed = 'move';
    // Firefox starts no drag without data.
    event.dataTransfer.setData('text/plain', cell.textContent?.trim() ?? '');
    event.dataTransfer.setDragImage(cell, 16, 16);
  }

  over(event: DragEvent) {
    const cell = event.currentTarget as HTMLTableCellElement;
    if (this.from === null || !this.allowed(this.from, cell.cellIndex)) return;

    event.preventDefault();
    cell.dataset.over = '';
  }

  leave(event: DragEvent) {
    delete (event.currentTarget as HTMLElement).dataset.over;
  }

  drop(event: DragEvent) {
    const cell = event.currentTarget as HTMLTableCellElement;
    delete cell.dataset.over;
    if (this.from === null) return;

    event.preventDefault();
    this.move(this.from, cell.cellIndex);
    this.from = null;
  }

  finish() {
    this.from = null;
    this.headers.forEach((cell) => delete cell.dataset.over);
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
    // Moving an element takes the focus off it.
    grip.focus();
  }

  private move(from: number, to: number) {
    if (from === to || !this.allowed(from, to)) return;

    flip(this.rows.flatMap((row) => Array.from(row.cells)), () => this.shift(from, to));
    const id = this.table?.id;
    if (id) remembered.set(id, this.headers.map((cell) => cell.dataset.column!));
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
      if (moving && target) row.insertBefore(moving, from < to ? target.nextSibling : target);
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
