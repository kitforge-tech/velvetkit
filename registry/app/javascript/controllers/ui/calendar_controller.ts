import { Controller } from '@hotwired/stimulus';

// Connects to data-controller="ui--calendar"
//
// A calendar that stays open in the page, over hidden ISO inputs the form
// submits. Picking a date, or the second end of a range, fills them, fires
// `change` on the last one, and fires `ui--calendar:select` with the dates.
//
// The calendar is Vanilla Calendar Pro, and its stylesheet, both loaded when
// the first calendar on the page connects.
type CalendarInstance = {
  init: () => void;
  destroy: () => void;
  context: { selectedDates: string[] };
};
type CalendarClass = new (element: HTMLElement, options: Record<string, unknown>) => CalendarInstance;
type Labels = { pickEnd: string; previous: string; next: string };

const WIDE = '(min-width: 640px)';
let calendarModule: Promise<{ Calendar: CalendarClass; months: unknown }> | null = null;
const stylesheets = new Map<string, Promise<void>>();

export default class extends Controller<HTMLElement> {
  static targets = ['calendar', 'hidden', 'status'];
  static values = {
    moduleUrl: String,
    styleUrl: String,
    range: Boolean,
    months: { type: Number, default: 1 },
    min: String,
    max: String,
    weekStartsOn: { type: Number, default: 1 },
    locale: { type: String, default: 'en-IN' },
    labels: Object,
  };

  declare readonly calendarTarget: HTMLElement;
  declare readonly hiddenTargets: HTMLInputElement[];
  declare readonly hasStatusTarget: boolean;
  declare readonly statusTarget: HTMLElement;
  declare readonly moduleUrlValue: string;
  declare readonly styleUrlValue: string;
  declare readonly rangeValue: boolean;
  declare readonly monthsValue: number;
  declare readonly minValue: string;
  declare readonly maxValue: string;
  declare readonly weekStartsOnValue: number;
  declare readonly localeValue: string;
  declare readonly labelsValue: Labels;

  private calendar: CalendarInstance | null = null;
  private gone = false;

  async connect() {
    this.gone = false;
    const [{ Calendar, months: monthsExtension }] = await Promise.all([this.loadModule(), this.loadStyles()]);
    if (this.gone) return;

    // Two months side by side need the width of a screen that isn't a phone.
    const months = this.monthsValue > 1 && window.matchMedia(WIDE).matches ? 2 : 1;
    const selected = this.hiddenTargets.map((h) => h.value).filter(Boolean);
    const first = selected[0] ? new Date(`${selected[0]}T00:00:00`) : null;

    this.calendar = new Calendar(this.calendarTarget, {
      ...(months > 1 ? { extensions: [monthsExtension] } : {}),
      type: months > 1 ? 'multiple' : 'default',
      displayMonthsCount: months,
      monthsToSwitch: 1,
      selectionDatesMode: this.rangeValue ? 'multiple-ranged' : 'single',
      enableEdgeDatesOnly: true,
      enableDateToggle: false,
      enableJumpToSelectedDate: true,
      displayDatesOutside: months === 1,
      selectedDates: this.rangeValue && selected.length < 2 ? [] : selected,
      ...(first ? { selectedMonth: first.getMonth(), selectedYear: first.getFullYear() } : {}),
      ...(this.minValue ? { dateMin: this.minValue } : {}),
      ...(this.maxValue ? { dateMax: this.maxValue } : {}),
      firstWeekday: this.weekStartsOnValue,
      locale: this.localeValue,
      // Weekends aren't marked: in a shop, Saturday is a working day.
      selectedWeekends: [],
      selectedTheme: 'light',
      themeAttrDetect: false,
      labels: { arrowPrev: { month: this.labelsValue.previous }, arrowNext: { month: this.labelsValue.next } },
      onClickDate: (self: CalendarInstance) => this.picked(self),
    });
    this.calendar.init();
  }

  disconnect() {
    this.gone = true;
    this.calendar?.destroy();
    this.calendar = null;
  }

  private picked(self: CalendarInstance) {
    const dates = [...self.context.selectedDates].sort();
    if (!this.rangeValue) {
      if (dates[0]) this.choose([dates[0]]);
      return;
    }

    if (dates.length >= 2) {
      this.choose([dates[0], dates[dates.length - 1]]);
    } else if (this.hasStatusTarget) {
      this.statusTarget.textContent = this.labelsValue.pickEnd;
    }
  }

  private choose(dates: string[]) {
    this.hiddenTargets.forEach((h, i) => (h.value = dates[i] ?? ''));
    if (this.hasStatusTarget) this.statusTarget.textContent = '';
    this.dispatch('select', { detail: { dates } });
    this.hiddenTargets[this.hiddenTargets.length - 1].dispatchEvent(new Event('change', { bubbles: true }));
  }

  private loadModule() {
    calendarModule ??= import(this.moduleUrlValue);
    return calendarModule;
  }

  // The stylesheet once per page, waited for, so the calendar never shows unstyled.
  private loadStyles(): Promise<void> {
    const url = this.styleUrlValue;
    if (!url) return Promise.resolve();
    if (!stylesheets.has(url)) {
      stylesheets.set(url, new Promise((resolve) => {
        const link = document.createElement('link');
        link.rel = 'stylesheet';
        link.href = url;
        link.onload = () => resolve();
        link.onerror = () => resolve();
        document.head.append(link);
      }));
    }
    return stylesheets.get(url)!;
  }
}
