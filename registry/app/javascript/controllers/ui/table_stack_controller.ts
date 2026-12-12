import { Controller } from '@hotwired/stimulus';

// Connects to data-controller="ui--table-stack"
//
// Gives each cell its column's header as data-label, which a stacked UI::Table
// writes before the value on a narrow screen.
export default class extends Controller<HTMLElement> {
  private observer?: MutationObserver;

  connect() {
    this.label();
    const table = this.element.querySelector('table');
    if (!table) return;

    this.observer = new MutationObserver(() => this.label());
    this.observer.observe(table, { childList: true, subtree: true });
  }

  disconnect() {
    this.observer?.disconnect();
  }

  private label() {
    const table = this.element.querySelector('table');
    const headers = Array.from(table?.tHead?.rows[0]?.cells ?? [], (cell) => cell.textContent?.trim() ?? '');
    table?.querySelectorAll<HTMLTableRowElement>(':scope > tbody > tr:not([data-detail])').forEach((row) => {
      Array.from(row.cells).forEach((cell) => {
        const text = headers[cell.cellIndex];
        // Not the narrow cells: a checkbox needs no heading of its own.
        if (cell.tagName === 'TD' && text && cell.colSpan === 1 && !cell.classList.contains('w-px')) cell.dataset.label = text;
      });
    });
  }
}
