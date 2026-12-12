import { Controller } from '@hotwired/stimulus';

// Connects to data-controller="ui--table-expand"
//
// Shows and hides the row under a UI::Table row.
export default class extends Controller<HTMLElement> {
  toggle(event: Event) {
    const button = event.currentTarget as HTMLElement;
    const detail = document.getElementById(button.getAttribute('aria-controls') ?? '');
    if (!detail) return;

    detail.hidden = !detail.hidden;
    button.setAttribute('aria-expanded', String(!detail.hidden));
  }
}
