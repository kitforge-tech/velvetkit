import { Controller } from '@hotwired/stimulus';
import { arrange, flip, still } from './_internal/flip.js';

// Connects to data-controller="ui--table-columns"
//
// Shows and hides UI::Table's columns. A cell that spans several, a total's
// label say, narrows by the hidden ones and hides when none is left.

// By table id, for the life of the page, as the resize controller keeps widths.
const remembered = new Map<string, number[]>();

export default class extends Controller<HTMLElement> {
  private hidden = new Set<number>();
  private observer?: MutationObserver;

  connect() {
    const table = this.table;
    if (!table) return;

    this.hidden = new Set(table.id ? remembered.get(table.id) : []);
    this.element.querySelectorAll<HTMLInputElement>('[data-ui--table-columns-index-param]').forEach((box) => {
      box.checked = !this.hidden.has(Number(box.getAttribute('data-ui--table-columns-index-param')));
    });
    this.element.addEventListener('ui--table-reorder:move', this.moved);
    this.apply();
    this.order();
    this.observer = new MutationObserver(() => this.apply());
    this.observer.observe(table, { childList: true, subtree: true });
  }

  disconnect() {
    this.observer?.disconnect();
    this.element.removeEventListener('ui--table-reorder:move', this.moved);
  }

  toggle(event: Event & { params: { index: number } }) {
    const box = event.target as HTMLInputElement;
    if (box.checked) this.hidden.delete(event.params.index);
    else this.hidden.add(event.params.index);

    const id = this.table?.id;
    if (id) remembered.set(id, [...this.hidden]);
    const cells = Array.from(this.table?.querySelectorAll<HTMLElement>('th, td') ?? []);
    const gone = cells.filter((cell) => cell.hidden);
    flip(cells, () => this.apply());
    // A column coming back fades in.
    if (!still()) gone.filter((cell) => !cell.hidden).forEach((cell) => cell.animate([{ opacity: 0 }, { opacity: 1 }], 200));
    this.dispatch('change', { detail: { hidden: [...this.hidden] } });
  }

  private moved = () => {
    this.apply();
    this.order();
  };

  // The menu's list, in the order the columns are in.
  private order() {
    const list = this.element.querySelector('[data-table-column-list] ul');
    if (!list) return;

    const items = Array.from(list.children) as HTMLElement[];
    const keys = Array.from(this.table?.tHead?.rows[0]?.cells ?? [], (cell) => cell.dataset.column);
    const sorted = [...items].sort((a, b) => keys.indexOf(a.dataset.value) - keys.indexOf(b.dataset.value));
    // Only when it differs, so focus isn't lost for nothing.
    if (sorted.every((item, index) => item === items[index])) return;

    const held = items.find((item) => item.contains(document.activeElement)) ?? sorted[0]!;
    flip(items, () => arrange(sorted, held));
  }

  private apply() {
    // Where each hidden column is now: a move leaves its number behind.
    const headers = Array.from(this.table?.tHead?.rows[0]?.cells ?? []);
    headers.forEach((cell, index) => (cell.dataset.column ??= String(index)));
    const gone = new Set(headers.flatMap((cell, index) => (this.hidden.has(Number(cell.dataset.column)) ? [index] : [])));

    this.table?.querySelectorAll<HTMLTableRowElement>(':scope > * > tr').forEach((row) => {
      // A row under a row is one cell across the table, whatever is hidden.
      if (row.hasAttribute('data-detail')) return;

      let column = 0;
      Array.from(row.cells).forEach((cell) => {
        const span = Number(cell.dataset.span ?? cell.colSpan);
        let shown = 0;
        for (let i = column; i < column + span; i++) if (!gone.has(i)) shown++;
        column += span;
        if (span > 1) cell.dataset.span = String(span);
        if (shown > 0 && cell.colSpan !== shown) cell.colSpan = shown;
        if (cell.hidden !== (shown === 0)) cell.hidden = shown === 0;
      });
    });
  }

  private get table(): HTMLTableElement | null {
    return this.element.querySelector('table');
  }
}
