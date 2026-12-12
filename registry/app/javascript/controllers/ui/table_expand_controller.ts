import { Controller } from '@hotwired/stimulus';
import { still } from './_internal/flip.js';

// Connects to data-controller="ui--table-expand"
//
// Shows and hides the row under a UI::Table row, growing and shrinking it.
export default class extends Controller<HTMLElement> {
  toggle(event: Event) {
    const button = event.currentTarget as HTMLElement;
    const detail = document.getElementById(button.getAttribute('aria-controls') ?? '');
    const content = detail?.querySelector<HTMLElement>('[data-detail-content]');
    if (!detail || !content) return;

    const open = button.getAttribute('aria-expanded') !== 'true';
    button.setAttribute('aria-expanded', String(open));
    content.getAnimations().forEach((animation) => animation.cancel());
    if (open) detail.hidden = false;
    if (still()) {
      detail.hidden = !open;
      return;
    }

    const shut = { height: '0px', opacity: 0 };
    const full = { height: `${content.offsetHeight}px`, opacity: 1 };
    const animation = content.animate(open ? [shut, full] : [full, shut], { duration: 200, easing: 'ease-out' });
    if (!open) animation.finished.then(() => (detail.hidden = true), () => {});
  }
}
