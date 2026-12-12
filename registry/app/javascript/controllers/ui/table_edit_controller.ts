import { Controller } from '@hotwired/stimulus';

// Connects to data-controller="ui--table-edit"
//
// Editing for UI::Table. A field's saved value is its default value, so what
// has changed is read from the fields themselves, and rows added or replaced by
// Turbo need no setting up. Changed fields are sent to `url` as a PATCH: on
// "Save changes", or as each is left when autosave is on.
const FIELD = '[data-table-edit-field]';
const SAVED_FOR = 2000;

type Field = HTMLInputElement | HTMLSelectElement;
type Messages = Record<'one' | 'other' | 'saving' | 'saved' | 'failed' | 'leave' | 'row', string>;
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

    if (event.key === 'Enter' && field instanceof HTMLInputElement) {
      // Not the surrounding form's submit.
      event.preventDefault();
      if (this.autosaveValue) this.save(false);
    } else if (event.key === 'Escape' && this.changed(field)) {
      // Prevented, so it doesn't also clear a selection or close a dialog.
      event.preventDefault();
      this.revert(field);
      this.update();
    }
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
    const invalid = fields.filter((field) => !field.checkValidity());
    invalid.forEach((field) => this.showError(field, field.validationMessage));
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
    return target.matches(FIELD) ? (target as Field) : null;
  }

  private savedValue(field: Field): string {
    if (field instanceof HTMLInputElement) return field.defaultValue;

    const options = Array.from(field.options);
    return (options.find((option) => option.defaultSelected) ?? options[0])?.value ?? '';
  }

  private setSaved(field: Field, value: string) {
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
    return field.value !== this.savedValue(field) || field.validity.badInput;
  }

  private revert(field: Field) {
    field.value = this.savedValue(field);
    if (field instanceof HTMLSelectElement) field.dispatchEvent(new Event('ui--select:sync'));
    this.showError(field, '');
    this.setState(field, null);
  }

  // What the user sees and focuses: the field, or a select's button.
  private control(field: Field): HTMLElement {
    if (field instanceof HTMLInputElement) return field;

    return field.closest('td, th')?.querySelector<HTMLElement>('[role="combobox"]') ?? field;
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
