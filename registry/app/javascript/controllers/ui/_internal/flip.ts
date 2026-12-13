// Moves made by changing the DOM, shown as movement: note where the elements
// are, make the change, then slide each from where it was to where it is now.
export const still = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;

export function flip(elements: HTMLElement[], change: () => void, duration = 180) {
  const before = new Map(elements.map((element) => [element, element.getBoundingClientRect()]));
  change();
  if (still()) return;

  before.forEach((from, element) => {
    const to = element.getBoundingClientRect();
    const [dx, dy] = [from.left - to.left, from.top - to.top];
    // Nothing to show for what didn't move, or wasn't on screen.
    if ((!dx && !dy) || !from.width || !to.width) return;

    element.animate([{ transform: `translate(${dx}px, ${dy}px)` }, { transform: 'translate(0, 0)' }], { duration, easing: 'ease-out' });
  });
}

// Puts siblings in the order given by moving the others around `keep`, which
// stays in the document: an element that moves loses focus, and a popover it's
// in would take that as leaving and close.
export function arrange(order: HTMLElement[], keep: HTMLElement) {
  const at = order.indexOf(keep);
  if (at < 0) return;

  for (let i = at - 1; i >= 0; i--) order[i + 1]!.before(order[i]!);
  for (let i = at + 1; i < order.length; i++) order[i - 1]!.after(order[i]!);
}

// Where the layout has an element, whatever a slide or a drag shows.
export function layoutRect(element: HTMLElement): DOMRect {
  const rect = element.getBoundingClientRect();
  const { transform } = getComputedStyle(element);
  if (transform === 'none') return rect;

  const { m41, m42 } = new DOMMatrix(transform);
  return new DOMRect(rect.x - m41, rect.y - m42, rect.width, rect.height);
}
