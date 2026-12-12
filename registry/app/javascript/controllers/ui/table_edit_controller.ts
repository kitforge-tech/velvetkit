import { Controller } from '@hotwired/stimulus';

// Connects to data-controller="ui--table-edit"
//
// Editing for UI::Table. A field's saved value is its default value, so what
// has changed is read from the fields themselves, and rows added or replaced by
// Turbo need no setting up. Changed fields are sent to `url` as a PATCH: on
// "Save changes", or as each is left when autosave is on.
// A date's value is in the date picker's hidden input.
const FIELD = '[data-table-edit-field], [data-table-edit-date] input[type="hidden"]';
const SAVED_FOR = 2000;

type Field = HTMLInputElement | HTMLSelectElement;
type Messages = Record<'one' | 'other' | 'saving' | 'saved' | 'failed' | 'leave' | 'row' | 'badDate', string>;
interface TurboGlobal { renderStreamMessage: (html: string) => void }

export default class extends Controller<HTMLElement> {
  static targets = ['status', 'save', 'discard'];
  static values = { url: String, autosave: Boolean, messages: Object };

  declare readonly statusTarget: HTMLElement;
  declare readonly saveTarget: HTMLButtonElement;
  declare readonly discardTarget: HTMLButtonElement;
  declare readonly urlValue: string;
  declare autosaveValue: boolean;
  declare readonly messagesValue: Messages;

  private observer?: MutationObserver;
  private saving = false;
  private again = false;
  private result: 'saved' | 'failed' | null = null;

  connect() {
    this.label();
    this.observer = new MutationObserver(() => {
      this.label();
      this.update();
    });
    const table = this.element.querySelector('table');
    if (table) this.observer.observe(table, { childList: true, subtree: true });

    window.addEventListener('beforeunload', this.unload);
    document.addEventListener('turbo:before-visit', this.visit);
    document.addEventListener('turbo:click', this.frameClick);
    this.update();
  }

  disconnect() {
    this.observer?.disconnect();
    window.removeEventListener('beforeunload', this.unload);
    document.removeEventListener('turbo:before-visit', this.visit);
    document.removeEventListener('turbo:click', this.frameClick);
  }

  // ── Editing ──────────────────────────────────────────────────────────────

  track(event: Event) {
    const field = this.fieldFor(event);
    if (!field) return;

    this.result = null;
    this.showError(field, '');
    this.setState(field, this.changed(field) ? 'dirty' : null);
    this.update();
  }

  commit(event: Event) {
    const field = this.fieldFor(event);
    if (!field) return;

    this.track(event);
    if (this.autosaveValue) this.save(false);
  }

  keydown(event: KeyboardEvent) {
    // A select's keys are heard on its button, not on the field behind it.
    const button = (event.target as HTMLElement).closest('[role="combobox"]');
    const field = this.fieldFor(event) ?? button?.closest('td, th')?.querySelector<Field>(FIELD);
    if (!field || event.isComposing) return;

    if (!button && this.move(event, field)) return;

    if (event.key === 'Enter' && field instanceof HTMLInputElement) {
      // Not the surrounding form's submit.
      event.preventDefault();
      if (this.autosaveValue) this.save(false);
    } else if (event.key === 'Escape' && this.changed(field) && !this.calendarOpen(field)) {
      // Prevented, so it doesn't also clear a selection or close a dialog.
      event.preventDefault();
      this.revert(field);
      this.update();
    }
  }

  // Up and Down go to the field above or below; Left and Right, at either end
  // of a text field, to the one beside it. (A date's Down opens its calendar.)
  private move(event: KeyboardEvent, field: Field): boolean {
    if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey || event.defaultPrevented) return false;

    const target = event.target as HTMLInputElement;
    const cell = field.closest<HTMLTableCellElement>('td, th');
    if (!cell) return false;

    let next: Field | undefined;
    if ((event.key === 'ArrowUp' || event.key === 'ArrowDown') && field.type !== 'hidden') {
      const column = this.fields.filter((other) => other.closest<HTMLTableCellElement>('td, th')?.cellIndex === cell.cellIndex);
      next = column[column.indexOf(field) + (event.key === 'ArrowUp' ? -1 : 1)];
    } else if ((event.key === 'ArrowLeft' || event.key === 'ArrowRight') && target.type === 'text') {
      const back = event.key === 'ArrowLeft';
      const edge = back ? 0 : target.value.length;
      if (target.selectionStart !== edge || target.selectionEnd !== edge) return false;

      const row = this.fields.filter((other) => other.closest('tr') === cell.closest('tr') && !other.closest('td, th')?.hasAttribute('hidden'));
      next = row[row.indexOf(field) + (back ? -1 : 1)];
    }
    if (!next) return false;

    event.preventDefault();
    const control = this.control(next);
    control.focus();
    if (control instanceof HTMLInputElement) control.select();
    return true;
  }

  // Cells copied from a spreadsheet fill the fields from the one pasted into,
  // rightwards and down. Plain cells and hidden columns are passed over.
  paste(event: ClipboardEvent) {
    const start = this.fieldFor(event)?.closest<HTMLTableCellElement>('td, th');
    const text = event.clipboardData?.getData('text/plain').replace(/\r/g, '').replace(/\n$/, '') ?? '';
    if (!start || !/[\t\n]/.test(text)) return;

    event.preventDefault();
    const rows = Array.from(start.closest('tbody, tfoot')?.querySelectorAll<HTMLTableRowElement>(':scope > tr:not([data-detail])') ?? []);
    const shown = (row: HTMLTableRowElement) => Array.from(row.cells).filter((cell) => !cell.hidden);
    const from = rows.indexOf(start.closest('tr')!);
    const column = shown(rows[from]!).indexOf(start);
    text.split('\n').forEach((line, down) => {
      const row = rows[from + down];
      if (!row) return;

      line.split('\t').forEach((value, across) => {
        const field = shown(row)[column + across]?.querySelector<Field>(FIELD);
        if (field) this.fill(field, value.trim());
      });
    });
    this.update();
    if (this.autosaveValue) this.save(false);
  }

  private fill(field: Field, value: string) {
    if (field instanceof HTMLSelectElement) {
      const wanted = value.toLowerCase();
      const option = Array.from(field.options).find((o) => o.value.toLowerCase() === wanted || o.text.trim().toLowerCase() === wanted);
      if (!option) return;

      field.value = option.value;
      field.dispatchEvent(new Event('ui--select:sync'));
    } else if (field.type === 'hidden') {
      // Typed into the picker, which reads it in its own written format.
      const typed = this.control(field) as HTMLInputElement;
      typed.value = value;
      typed.dispatchEvent(new Event('input', { bubbles: true }));
      return;
    } else {
      // A number field refuses the thousands commas a spreadsheet writes.
      field.value = field.type === 'number' ? value.replace(/,/g, '') : value;
    }
    this.showError(field, '');
    this.setState(field, this.changed(field) ? 'dirty' : null);
  }

  discard() {
    this.fields.filter((field) => this.changed(field)).forEach((field) => this.revert(field));
    this.result = null;
    this.update();
  }

  toggleAutosave(event: Event) {
    this.autosaveValue = (event.target as HTMLInputElement).checked;
    this.update();
    if (this.autosaveValue) this.save(false);
  }

  // ── Saving ───────────────────────────────────────────────────────────────

  saveAll() {
    this.save(true);
  }

  // `retry` sends the fields that failed too. Autosave leaves those until
  // they're edited again, or it would send them over and over.
  private async save(retry: boolean) {
    if (this.saving) {
      this.again = true;
      return;
    }

    let fields = this.fields.filter((field) => this.changed(field) && (retry || !this.failed(field)));
    const invalid = fields.filter((field) => !field.checkValidity() || this.badDate(field));
    invalid.forEach((field) => this.showError(field, this.badDate(field) ? this.messagesValue.badDate : field.validationMessage));
    // "Save changes" saves them all or none; autosave saves what it can.
    if (invalid.length > 0) fields = retry ? [] : fields.filter((field) => !invalid.includes(field));
    if (fields.length === 0) {
      this.update();
      return;
    }

    const sent = new Map(fields.map((field) => [field, field.value]));
    const body = new FormData();
    sent.forEach((value, field) => body.append(field.name, value));

    this.saving = true;
    this.result = null;
    fields.forEach((field) => {
      this.showError(field, '');
      this.setState(field, 'saving');
    });
    this.update();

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

      if (response.ok) {
        await this.succeeded(response, sent);
      } else {
        const errors = response.status === 422 ? await this.errorsFrom(response) : {};
        this.rejected(sent, errors);
      }
    } catch {
      this.rejected(sent, {});
    }

    this.saving = false;
    this.update();
    this.dispatch('saved', { detail: { ok: this.result === 'saved' } });

    if (this.again) {
      this.again = false;
      if (this.autosaveValue) this.save(false);
    }
  }

  private async succeeded(response: Response, sent: Map<Field, string>) {
    sent.forEach((value, field) => {
      this.setSaved(field, value);
      // Changed again while it was on its way.
      this.setState(field, this.changed(field) ? 'dirty' : 'saved');
      window.setTimeout(() => {
        if (field.closest<HTMLElement>('td, th')?.dataset.state === 'saved') this.setState(field, null);
      }, SAVED_FOR);
    });
    this.result = 'saved';

    const turbo = (window as unknown as { Turbo?: TurboGlobal }).Turbo;
    if (turbo && response.headers.get('Content-Type')?.includes('turbo-stream')) {
      turbo.renderStreamMessage(await response.text());
    }
  }

  private rejected(sent: Map<Field, string>, errors: Record<string, string | string[]>) {
    sent.forEach((_, field) => {
      const error = errors[field.name];
      if (error) this.showError(field, [error].flat().join(', '));
      else this.setState(field, 'dirty');
    });
    this.result = 'failed';
  }

  private async errorsFrom(response: Response): Promise<Record<string, string | string[]>> {
    try {
      return (await response.json()).errors ?? {};
    } catch {
      return {};
    }
  }

  // ── Leaving ──────────────────────────────────────────────────────────────

  private unload = (event: BeforeUnloadEvent) => {
    if (this.pending) event.preventDefault();
  };

  private visit = (event: Event) => {
    if (this.pending && !window.confirm(this.messagesValue.leave)) event.preventDefault();
  };

  // A link that loads the frame the table is in (sort, pages) is no page
  // visit, so it's asked about here.
  private frameClick = (event: Event) => {
    const link = event.target as HTMLElement;
    const id = link.getAttribute('data-turbo-frame');
    const frame = id ? document.getElementById(id) : link.closest('turbo-frame');
    if (!frame?.contains(this.element) || !this.pending || window.confirm(this.messagesValue.leave)) return;

    event.preventDefault();
    (event as CustomEvent<{ originalEvent?: Event }>).detail.originalEvent?.preventDefault();
  };

  private get pending(): boolean {
    return this.saving || this.fields.some((field) => this.changed(field));
  }

  // ── Fields ───────────────────────────────────────────────────────────────

  private get fields(): Field[] {
    return Array.from(this.element.querySelectorAll<Field>(FIELD));
  }

  private fieldFor(event: Event): Field | null {
    const target = event.target as HTMLElement;
    if (target.matches(FIELD)) return target as Field;

    return target.closest('[data-table-edit-date]')?.querySelector<Field>(FIELD) ?? null;
  }

  // Something typed that isn't a date: the picker leaves its value empty.
  private badDate(field: Field): boolean {
    return field.type === 'hidden' && field.value === '' && (this.control(field) as HTMLInputElement).value.trim() !== '';
  }

  private savedValue(field: Field): string {
    // A hidden input's default follows its value, so it's kept aside.
    if (field.type === 'hidden') return (field.dataset.saved ??= field.value);
    if (field instanceof HTMLInputElement) return field.defaultValue;

    const options = Array.from(field.options);
    return (options.find((option) => option.defaultSelected) ?? options[0])?.value ?? '';
  }

  private setSaved(field: Field, value: string) {
    if (field.type === 'hidden') {
      field.dataset.saved = value;
      return;
    }
    if (field instanceof HTMLInputElement) {
      field.defaultValue = value;
      return;
    }

    // Changing the default can move the choice, so it's put back.
    const chosen = field.value;
    Array.from(field.options).forEach((option) => (option.defaultSelected = option.value === value));
    field.value = chosen;
  }

  // A number field holding "1e" has an empty value, so badInput counts too.
  private changed(field: Field): boolean {
    return field.value !== this.savedValue(field) || field.validity.badInput || this.badDate(field);
  }

  private revert(field: Field) {
    field.value = this.savedValue(field);
    if (field instanceof HTMLSelectElement) field.dispatchEvent(new Event('ui--select:sync'));
    if (field.type === 'hidden') field.dispatchEvent(new Event('ui--date-picker:sync', { bubbles: true }));
    this.showError(field, '');
    this.setState(field, null);
  }

  // What the user sees and focuses: the field, or a select's button.
  private control(field: Field): HTMLElement {
    if (field.type === 'hidden') {
      return field.closest('td, th')?.querySelector<HTMLElement>('[data-ui--date-picker-target="field"]') ?? field;
    }
    if (field instanceof HTMLInputElement) return field;

    return field.closest('td, th')?.querySelector<HTMLElement>('[role="combobox"]') ?? field;
  }

  // Escape closes an open calendar first; the next one puts the value back.
  private calendarOpen(field: Field): boolean {
    return field.closest('td, th')?.querySelector<HTMLElement>('[data-ui--date-picker-target="panel"]')?.hidden === false;
  }

  private failed(field: Field): boolean {
    return this.control(field).getAttribute('aria-invalid') === 'true';
  }

  private setState(field: Field, state: 'dirty' | 'saving' | 'saved' | 'error' | null) {
    const cell = field.closest<HTMLElement>('td, th');
    if (!cell) return;

    if (state) cell.dataset.state = state;
    else delete cell.dataset.state;
  }

  private showError(field: Field, message: string) {
    const error = field.closest('td, th')?.querySelector<HTMLElement>('[data-table-edit-error]');
    if (!error) return;

    error.textContent = message;
    error.hidden = !message;
    const control = this.control(field);
    if (message) {
      control.setAttribute('aria-invalid', 'true');
      control.setAttribute('aria-describedby', error.id);
      this.setState(field, 'error');
    } else {
      control.removeAttribute('aria-invalid');
      control.removeAttribute('aria-describedby');
    }
  }

  // A field without `label:` is named by its column and its row.
  private label() {
    this.fields.forEach((field) => {
      // Noted before anything can change it.
      this.savedValue(field);
      const control = this.control(field);
      if (control.hasAttribute('aria-label')) return;

      const cell = field.closest<HTMLTableCellElement>('td, th');
      const row = cell?.closest('tr');
      if (!cell || !row) return;

      const column = cell.closest('table')?.tHead?.rows[0]?.cells[cell.cellIndex]?.textContent?.trim();
      const name =
        row.querySelector('th[scope="row"]')?.textContent?.trim() ||
        row.dataset.rowLabel ||
        this.messagesValue.row.replace('%{number}', String(row.sectionRowIndex + 1));
      control.setAttribute('aria-label', [column, name].filter(Boolean).join(', '));
    });
  }

  private update() {
    const count = this.fields.filter((field) => this.changed(field)).length;
    const failed = this.result === 'failed' || this.fields.some((field) => this.failed(field));
    const messages = this.messagesValue;

    let status = '';
    if (this.saving) status = messages.saving;
    else if (failed) status = messages.failed;
    else if (count > 0) status = (count === 1 ? messages.one : messages.other).replace('%{count}', String(count));
    else if (this.result === 'saved') status = messages.saved;
    // Only when it changes, so it isn't read out again.
    if (this.statusTarget.textContent !== status) this.statusTarget.textContent = status;

    // With autosave on there's nothing to press, unless a save failed.
    const buttons = count > 0 && (!this.autosaveValue || failed);
    this.saveTarget.hidden = !buttons;
    this.discardTarget.hidden = !buttons;
    this.saveTarget.disabled = this.saving;
  }
}
