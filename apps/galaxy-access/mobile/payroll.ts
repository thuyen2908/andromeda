import { exactText, openProtectedPage, waitForText } from "./menu.ts";
import { find, middle, type Phone } from "./phone.ts";

const formulas = [
  "Product Sale + Service Sale",
  "Cash X Tax Withheld on Cash %",
  "Total Sales - Service Deductions",
  "(Product Commission + Service Commission) - Daily Maintenance Fee",
  "Net Non-Cash Tip + Check (50.00%)",
  "Cash (50.00%) - Tax Withheld on Cash",
  "Total Sales W Tip - Total Discount - Total Payout",
];

export class Payroll {
  readonly #app: Phone;
  constructor(app: Phone) {
    this.#app = app;
  }

  async open(pin: string, quick = false): Promise<void> {
    await openProtectedPage(this.#app, "Manager", quick ? "Quick Payroll" : "Payroll", pin);
  }

  async select(name: string): Promise<void> {
    const search = (await this.#app.screen()).find(({ kind }) => kind.endsWith("EditText"));
    if (!search) throw new Error("Payroll does not have an employee search field.");
    await this.#app.tap(...middle(search));
    await this.#app.run({ inputText: name }, { pressKey: "Back" });
    const screen = await this.#app.screen();
    const { left: panelLeft } = find(screen, "SINGLE PAYROLL");
    const result = find(
      screen.filter(({ left, top }) => left < panelLeft && top >= search.bottom),
      name,
    );
    await this.#app.tap(...middle(result));

    const views = screen.filter(
      ({ clickable, left, right, bottom }) =>
        clickable && left <= search.left && right < panelLeft && bottom <= search.top,
    );
    const selector = views.toSorted((a, b) => b.bottom - a.bottom)[0];
    if (!selector) throw new Error("Payroll does not have a view selector.");
    await this.#app.tap(...middle(selector));
    await this.#app.tapText("Owner View");
  }

  async checkOwnerView(): Promise<void> {
    await this.check("Payroll Date:", "Commission");
    for (const formula of formulas) {
      // oxlint-disable-next-line no-await-in-loop -- each formula starts where the previous one was found
      await this.#app.run({
        scrollUntilVisible: { element: { text: exactText(formula) }, direction: "DOWN" },
      });
    }
  }

  async choose(tab: string): Promise<void> {
    await this.#app.tapText(tab);
  }

  async check(...labels: string[]): Promise<void> {
    await this.#app.run(...labels.map((label) => ({ assertVisible: exactText(label) })));
  }

  async preview(): Promise<void> {
    await this.#app.tapText("PREVIEW SUMMARY");
    await waitForText(this.#app, "Preview Summary");
  }
}
