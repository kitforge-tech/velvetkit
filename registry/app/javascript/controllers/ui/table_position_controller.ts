import { Controller } from '@hotwired/stimulus';
import { arrange, flip } from './_internal/flip.js';

// Connects to data-controller="ui--table-position"
//
// Saves the order of UI::Table's rows: each move the sortable body reports is
// sent to `url` as a PATCH, one at a time. If one isn't taken, the rows go back
// to the last order that was.
type Messages = Record<'moved' | 'saving' | 'saved' | 'failed', string>;
type Move = { value: string; to: number; order: string[] };
interface TurboGlobal { renderStreamMessage: (html: string) => void }

export default class extends Controller<HTMLElement> {
  static targets = ['status'];
  static values = { url: String, messages: Object };

  declare readonly statusTarget: HTMLElement;
  declare readonly urlValue: string;
  declare readonly messagesValue: Messages;

  // The order the server has, and the position numbers of its places.
  private saved: string[] = [];
  private places: string[] = [];
  private queue: Promise<void> = Promise.resolve();
  private generation = 0;

  connect() {
    this.saved = this.order;
    this.places = this.rows.map((row, index) => row.dataset.position ?? String(index + 1));
  }

  save(event: CustomEvent<Move>) {
    // Only the rows: a list in the "Columns" menu, or in a cell, reports moves too.
    if ((event.target as HTMLElement).tagName !== 'TBODY') return;

    const { value, to, order } = event.detail;
    const label = this.row(value)?.dataset.label ?? value;
    const moved = this.messagesValue.moved
      .replace('%{label}', label)
      .replace('%{position}', String(to + 1))
      .replace('%{total}', String(order.length));
    this.renumber();
    this.statusTarget.textContent = `${moved}. ${this.messagesValue.saving}`;

    const generation = this.generation;
    this.queue = this.queue.then(async () => {
      // A move before this one failed: this one was made on top of it.
      if (generation !== this.generation) return;

      if (await this.send(value, this.places[to]!, order)) {
        this.saved = order;
        this.statusTarget.textContent = `${moved}. ${this.messagesValue.saved}`;
        this.dispatch('saved', { detail: { value, position: this.places[to], order } });
      } else {
        this.generation++;
        this.restore();
        this.statusTarget.textContent = this.messagesValue.failed;
      }
    });
  }

  private async send(id: string, position: string, order: string[]): Promise<boolean> {
    const body = new FormData();
    body.append('id', id);
    body.append('position', position);
    order.forEach((value) => body.append('ids[]', value));

    try {
      const token = document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content;
      // A redirect (to a sign-in page, say) is not a save, so it isn't followed.
      const response = await fetch(this.urlValue, {
        method: 'PATCH',
        body,
        redirect: 'manual',
        credentials: 'same-origin',
        headers: {
          Accept: 'text/vnd.turbo-stream.html, application/json',
          ...(token ? { 'X-CSRF-Token': token } : {}),
        },
      });
      const turbo = (window as unknown as { Turbo?: TurboGlobal }).Turbo;
      if (response.ok && turbo && response.headers.get('Content-Type')?.includes('turbo-stream')) {
        turbo.renderStreamMessage(await response.text());
      }
      return response.ok;
    } catch {
      return false;
    }
  }

  private restore() {
    const rows = this.saved.map((value) => this.row(value)).filter((row): row is HTMLElement => !!row);
    if (rows.length) flip(rows, () => arrange(rows, rows[0]!));
    this.renumber();
  }

  // The places keep their numbers; the rows in them change.
  private renumber() {
    this.rows.forEach((row, index) => {
      row.dataset.position = this.places[index]!;
      const cell = row.querySelector('[data-row-position]');
      if (cell) cell.textContent = this.places[index]!;
    });
  }

  private row(value: string) {
    return this.rows.find((row) => row.dataset.value === value);
  }

  private get rows(): HTMLElement[] {
    return Array.from(this.element.querySelectorAll<HTMLElement>('tbody > tr[data-ui--sortable-target="item"]'));
  }

  private get order(): string[] {
    return this.rows.map((row) => row.dataset.value!);
  }
}
