import { Controller } from '@hotwired/stimulus';

// Connects to data-controller="ui--table-resize"
//
// Column widths for UI::Table. Nothing is fixed until a column is first
// changed; then every column is held at the width it has, so only the one
// being changed moves, and the table grows or shrinks by as much.
const MIN = 64;
const STEP = 10;
const BIG_STEP = 50;

// By table id, for the life of the page: a sort or a page change in a Turbo
// Frame brings a new table, which takes up the widths of the one it replaces.
const remembered = new Map<string, { width: number; initial: number }[]>();

export default class extends Controller<HTMLElement> {
  static targets = ['handle'];

  private drag: { handle: HTMLElement; cell: HTMLTableCellElement; x: number; width: number } | null = null;

  connect() {
    this.element.addEventListener('ui--table-columns:change', this.onColumns);
    const table = this.table;
    const kept = table?.id ? remembered.get(table.id) : undefined;
    const cells = this.cells;
    if (!table || !kept || kept.length !== cells.length) return;

    cells.forEach((cell, index) => {
      cell.dataset.initialWidth = String(kept[index]!.initial);
      cell.style.width = `${kept[index]!.width}px`;
    });
    table.dataset.resized = '';
    this.fit();
  }

  disconnect() {
    this.stop();
    this.element.removeEventListener('ui--table-columns:change', this.onColumns);
  }

  handleTargetConnected(handle: HTMLElement) {
    const name = handle.closest('th')?.textContent?.trim();
    const label = handle.getAttribute('aria-label');
    if (name && label && !label.includes(name)) handle.setAttribute('aria-label', `${label} ${name}`);
  }

  start(event: PointerEvent) {
    const handle = event.currentTarget as HTMLElement;
    const cell = handle.closest('th');
    if (!cell || event.button !== 0) return;

    // Or the drag selects the text it passes over.
    event.preventDefault();
    handle.focus({ preventScroll: true });
    this.freeze();
    this.drag = { handle, cell, x: event.clientX, width: cell.offsetWidth };
    handle.setPointerCapture(event.pointerId);
    handle.addEventListener('pointermove', this.move);
    handle.addEventListener('pointerup', this.stop);
    handle.addEventListener('pointercancel', this.stop);
  }

  reset(event: Event) {
    const cell = (event.currentTarget as HTMLElement).closest('th');
    if (cell?.dataset.initialWidth) this.resize(cell, Number(cell.dataset.initialWidth));
  }

  // Each column as wide as the longest thing in it: the table is laid out with
  // nothing wrapping or held, measured, and fixed at what it came to.
  fitColumns() {
    const table = this.table;
    if (!table) return;

    this.freeze();
    const cells = this.cells;
    delete table.dataset.resized;
    cells.forEach((cell) => (cell.style.width = ''));
    table.style.width = 'max-content';
    table.style.maxWidth = 'none';
    const widths = cells.map((cell) => Math.ceil(cell.getBoundingClientRect().width));
    table.dataset.resized = '';
    cells.forEach((cell, index) => {
      // A hidden column measures nothing: it keeps the width it had.
      if (!cell.hidden) cell.style.width = `${Math.max(MIN, widths[index]!)}px`;
      else cell.style.width = `${cell.dataset.initialWidth}px`;
    });
    this.fit();
  }

  key(event: KeyboardEvent) {
    const cell = (event.currentTarget as HTMLElement).closest('th');
    const direction = { ArrowLeft: -1, ArrowRight: 1 }[event.key];
    if (!cell || !direction) return;

    event.preventDefault();
    this.freeze();
    this.resize(cell, cell.offsetWidth + direction * (event.shiftKey ? BIG_STEP : STEP));
  }

  private onColumns = () => this.refit();

  private move = (event: PointerEvent) => {
    if (this.drag) this.resize(this.drag.cell, this.drag.width + event.clientX - this.drag.x);
  };

  private stop = () => {
    const handle = this.drag?.handle;
    handle?.removeEventListener('pointermove', this.move);
    handle?.removeEventListener('pointerup', this.stop);
    handle?.removeEventListener('pointercancel', this.stop);
    this.drag = null;
  };

  // Measures every column before fixing any, as fixing one moves the rest.
  private freeze() {
    const table = this.table;
    if (!table || table.dataset.resized !== undefined) return;

    const cells = this.cells;
    const widths = cells.map((cell) => cell.offsetWidth);
    cells.forEach((cell, index) => {
      cell.dataset.initialWidth = String(widths[index]);
      cell.style.width = `${widths[index]}px`;
    });
    table.dataset.resized = '';
    this.fit();
  }

  // A column shown or hidden changes what the table adds up to.
  refit() {
    if (this.table?.dataset.resized !== undefined) this.fit();
  }

  private resize(cell: HTMLTableCellElement, width: number) {
    cell.style.width = `${Math.max(MIN, Math.round(width))}px`;
    this.fit();
  }

  // The table is as wide as its columns, past its own box if need be.
  private fit() {
    const table = this.table;
    if (!table) return;

    const widths = this.cells.map((cell) => parseFloat(cell.style.width));
    table.style.width = `${widths.reduce((sum, width, index) => sum + (this.cells[index]!.hidden ? 0 : width), 0)}px`;
    table.style.maxWidth = 'none';
    this.cells.forEach((cell, index) => {
      cell.querySelector('[role="separator"]')?.setAttribute('aria-valuenow', String(widths[index]));
    });
    if (table.id) {
      remembered.set(table.id, this.cells.map((cell, index) => ({ width: widths[index]!, initial: Number(cell.dataset.initialWidth) })));
    }
  }

  private get table(): HTMLTableElement | null {
    return this.element.querySelector('table');
  }

  private get cells(): HTMLTableCellElement[] {
    return Array.from(this.table?.tHead?.rows[0]?.cells ?? []);
  }
}
