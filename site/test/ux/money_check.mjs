// UX checks of the Money input with real keys, paste and drop in headless
// Chrome: what is typed is what's posted, and an amount that's too long is
// refused whole, never cut.
//   bin/ux-check money_check
//   UX_BASE_URL=http://localhost:3311 bin/ux-check money_check
const [, , wsUrl] = process.argv;
const BASE = process.env.UX_BASE_URL || "http://localhost:3000";
setTimeout(() => { console.log("TIMED OUT"); process.exit(1); }, 180000);

const ws = new WebSocket(wsUrl);
let id = 0;
const pending = new Map();
ws.onmessage = (m) => { const msg = JSON.parse(m.data); pending.get(msg.id)?.(msg); };
const send = (method, params = {}) => new Promise((r) => { const i = ++id; pending.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
const run = async (expr) => {
  const res = await send("Runtime.evaluate", { expression: expr, awaitPromise: true, returnByValue: true, userGesture: true });
  if (res.result.exceptionDetails) throw new Error((res.result.exceptionDetails.exception?.description || res.result.exceptionDetails.text) + " in: " + expr.slice(0, 120));
  return res.result.result.value;
};
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const results = [];
const check = (name, ok, detail = "") => { results.push(ok); console.log(`${ok ? "PASS" : "FAIL"}  ${name}${detail ? `  (${detail})` : ""}`); };
const until = async (expr, ms = 10000) => { for (let t = 0; t < ms; t += 25) { if (await run(expr).catch(() => false)) return true; await sleep(25); } throw new Error("waited for: " + expr); };

const FIELD = "[data-ui--money-input-target=field]";
const PATH = "/lookbook/preview/ui/money_input/playground";
// The playground's field, in a form that posts to the same page by GET.
const visit = async (params = {}) => {
  await run("window.__left = true");
  await send("Page.navigate", { url: `${BASE}${PATH}?${new URLSearchParams({ value: "", ...params })}` });
  await until(`!window.__left && document.readyState === "complete" && !!document.querySelector("${FIELD}")`);
  await wrap();
};
const wrap = async () => {
  await run(`(() => { const root = document.querySelector("[data-controller='ui--money-input']"); const form = document.createElement("form"); form.method = "get"; form.action = ${JSON.stringify(PATH)};
    form.dataset.turbo = "false"; root.before(form); form.append(root); form.insertAdjacentHTML("beforeend", "<button id=send name=sent value=1>Send</button><button id=reset type=reset>Reset</button>"); return true; })()`);
  await sleep(50);
  await run(`document.querySelector("${FIELD}").focus()`);
};
const press = async (key, vk, extra = {}) => {
  await send("Input.dispatchKeyEvent", { type: "keyDown", key, code: extra.code || key, windowsVirtualKeyCode: vk, ...extra });
  await send("Input.dispatchKeyEvent", { type: "keyUp", key, code: extra.code || key, windowsVirtualKeyCode: vk });
};
// "." is key 190; its character code is the Delete key's.
const type = async (text) => { for (const char of text) await press(char, char === "." ? 190 : char.charCodeAt(0), { text: char }); };
const paste = async (text) => { await run(`navigator.clipboard.writeText(${JSON.stringify(text)})`); await press("v", 86, { code: "KeyV", commands: ["paste"] }); };
const drop = async (text) => {
  const [x, y] = await run(`(() => { const r = document.querySelector("${FIELD}").getBoundingClientRect(); return [r.x + 20, r.y + r.height / 2]; })()`);
  const data = { items: [{ mimeType: "text/plain", data: text }], dragOperationsMask: 1 };
  for (const type of ["dragEnter", "dragOver", "drop"]) await send("Input.dispatchDragEvent", { type, x, y, data });
  await sleep(50);
};
// Autofill sets the field and fires input, with nothing before it.
const autofill = (text) => run(`(() => { const f = document.querySelector("${FIELD}"); f.value = ${JSON.stringify(text)}; f.dispatchEvent(new Event("input", { bubbles: true })); })()`);
const caret = (at) => run(`document.querySelector("${FIELD}").setSelectionRange(${at}, ${at})`);
const state = () => run(`(() => { const f = document.querySelector("${FIELD}"); return { shown: f.value, posted: document.querySelector("[data-ui--money-input-target=value]").value, at: f.selectionStart, end: f.selectionEnd }; })()`);
const leave = () => press("Tab", 9);
const submit = async () => {
  await run(`document.getElementById("send").click()`);
  await until(`new URLSearchParams(location.search).get("sent") === "1"`);
  return run(`new URLSearchParams(location.search).get("amount")`);
};
// Enter in the field, with the amount named "value": the preview then shows what
// was posted, as text, the way a form that failed is shown again.
const enter = async (params) => {
  await run(`(() => { window.__left = true; document.querySelector("[data-ui--money-input-target=value]").name = "value";
    const form = document.querySelector("${FIELD}").form; for (const [name, value] of Object.entries(${JSON.stringify(params)})) form.insertAdjacentHTML("beforeend", \`<input type=hidden name="\${name}" value="\${value}">\`); })()`);
  await press("Enter", 13, { text: "\r" });
  await until(`!window.__left && document.readyState === "complete" && !!document.querySelector("${FIELD}")`);
  const posted = await run(`new URLSearchParams(location.search).get("value")`);
  await wrap();
  return posted;
};
const group = (digits, size) => (size === 3 ? digits.replace(/\B(?=(\d{3})+$)/g, ",") : digits.length <= 3 ? digits : `${digits.slice(0, -3).replace(/\B(?=(\d{2})+$)/g, ",")},${digits.slice(-3)}`);
const digits = (n) => "1234567890".repeat(4).slice(0, n);
const same = (a, b) => a.shown === b.shown && a.posted === b.posted;

ws.onopen = async () => {
  try {
    await send("Browser.grantPermissions", { origin: BASE, permissions: ["clipboardReadWrite", "clipboardSanitizedWrite"] });
    await send("Page.enable");
    await send("Emulation.setFocusEmulationEnabled", { enabled: true });
    await send("Emulation.setDeviceMetricsOverride", { width: 900, height: 600, deviceScaleFactor: 1, mobile: false });

    // 1. What is typed is what's shown and posted.
    for (const [grouping, size] of [["thousands", 3], ["indian", 2]]) {
      for (const count of [15, 16, 20, 30]) {
        for (const decimals of ["", ".25"]) {
          await visit({ grouping });
          const typed = digits(count) + decimals;
          await type(typed);
          await leave();
          const { shown } = await state();
          const posted = await submit();
          const cents = decimals || ".00";
          check(`${count} digits${decimals && " and cents"}, ${grouping}`, shown === group(digits(count), size) + cents && posted === digits(count) + cents, `typed ${typed}, shown ${shown}, posted ${posted}`);
        }
      }
    }

    // 2. A value from the server that is only entered and left.
    for (const count of [20, 30]) {
      await visit({ value: digits(count) });
      const start = await state();
      await leave();
      const left = await state();
      const posted = await submit();
      check(`a value of ${count} digits stays when the field is left`, same(start, left) && posted === `${digits(count)}.00`, `posted ${posted}`);
    }

    // 3. One digit too many: refused at the end, in the middle, at the start.
    await visit();
    await type(digits(31));
    let now = await state();
    check("the 31st digit isn't taken", now.posted === `${digits(30)}.00` && now.at === now.shown.length, now.posted);
    for (const at of [0, 5, 20]) {
      await caret(at);
      const start = await state();
      await type("9");
      now = await state();
      check(`a digit too many at ${at} changes nothing, the caret included`, same(start, now) && now.at === at, `caret ${now.at}`);
    }
    await run(`document.querySelector("${FIELD}").setSelectionRange(4, 7)`);
    await type("9");
    now = await state();
    check("a digit over a selection is taken", now.posted === `1239${digits(30).slice(6)}.00`, now.posted);

    // 4. Decimals after a full amount, and taking its point out.
    await visit({ value: digits(30) });
    await caret((await state()).shown.length - 2);
    let start = await state();
    await press("Backspace", 8);
    now = await state();
    check("deleting the point of a full amount changes nothing", same(start, now) && now.at === start.at, `${now.posted}, caret ${now.at}`);

    // 5. Paste, drop and autofill: all of it or none of it.
    const ways = { paste, drop, autofill };
    for (const [name, put] of Object.entries(ways)) {
      await visit();
      await put(digits(31));
      now = await state();
      check(`${name} of 31 digits stays out of an empty field`, now.shown === "" && now.posted === "", JSON.stringify(now.shown));
      await put(digits(30));
      now = await state();
      check(`${name} of 30 digits goes in`, now.posted === `${digits(30)}.00`, now.posted);

      await visit({ value: "1234.5" });
      start = await state();
      await put(name === "autofill" ? digits(31) : digits(29));
      now = await state();
      check(`${name} that makes an amount too long leaves it as it was`, same(start, now), `${now.shown}, posts ${now.posted}`);
      check(`leaving the field after it posts the old amount`, (await leave(), await submit()) === "1234.50");
    }
    await visit({ value: "1234.5" });
    await caret(3);
    await paste(digits(29));
    now = await state();
    check("the caret stays where a refused paste was", now.at === 3 && now.end === 3, `caret ${now.at}`);
    await paste("99");
    now = await state();
    check("a paste that fits still goes in at the caret", now.posted === "129934.50" && now.at === 5, `${now.shown}, caret ${now.at}`);
    await visit({ unit: "₹" });
    await paste("₹1,23,456.789");
    now = await state();
    check("a pasted ₹1,23,456.789 is cleaned up", now.shown === "1,23,456.78" && now.posted === "123456.78", now.shown);

    // With a decimal comma, the old amount comes back written the same way.
    await run("window.__left = true");
    await send("Page.navigate", { url: `${BASE}/lookbook/preview/ui/money_input/currencies` });
    await until(`!window.__left && document.readyState === "complete" && !!document.querySelector("[name=eur]")`);
    await sleep(50);
    const euros = await run(`(() => { const hidden = document.querySelector("[name=eur]"); const f = hidden.closest("[data-controller='ui--money-input']").querySelector("${FIELD}");
      f.value = "${digits(31)}"; f.dispatchEvent(new Event("input", { bubbles: true })); return f.value + " " + hidden.value; })()`);
    check("an amount with a decimal comma comes back as it was", euros === "1.234,50 1234.50", euros);

    // 6. ↑ and ↓ at the limit.
    await visit({ value: "9".repeat(30) });
    start = await state();
    await press("ArrowUp", 38);
    await press("ArrowUp", 38, { modifiers: 8 });
    now = await state();
    check("↑ at the limit changes nothing", same(start, now), now.posted);
    await press("ArrowDown", 40);
    now = await state();
    check("↓ from the limit takes one away", now.posted === `${"9".repeat(29)}8.00`, now.posted);

    // 7. An amount that would round up to 31 digits.
    await visit({ value: `${"9".repeat(27)}.99`, precision: 1 });
    start = await state();
    await leave();
    now = await state();
    check("an amount rounded up by the server stays when the field is left", same(start, now) && now.posted === `1${"0".repeat(27)}.0`, now.posted);

    // 8. The caret among ordinary digits, and reset.
    await visit({ value: "123456.5" });
    await caret(2);
    await type("7");
    now = await state();
    check("the caret follows a digit typed in the middle", now.shown === "1,273,456.50" && now.at === 4, `${now.shown}, caret ${now.at}`);
    await run(`document.getElementById("reset").click()`);
    await sleep(100);
    now = await state();
    check("reset brings back the first amount", now.shown === "123,456.50" && now.posted === "123456.50", `${now.shown}, posts ${now.posted}`);
    await visit({ value: digits(30) });
    await run(`document.querySelector("${FIELD}").select()`);
    await type("5");
    await run(`document.getElementById("reset").click()`);
    await sleep(100);
    now = await state();
    check("reset brings back an amount of 30 digits", now.posted === `${digits(30)}.00`, now.posted);

    // 9. All the decimals are posted from the first digit, while the text and
    // the caret stay as typed. Each amount is sent with Enter, comes back from
    // the server as the text it posted, twice, and is then saved.
    for (const [precision, amounts] of [
      [0, [["1234", "1234"], ["-1234", "-1234"]]],
      [2, [["1234.5", "1234.50"], ["12.", "12.00"], ["1234", "1234.00"], ["1234.56", "1234.56"], ["-1234.5", "-1234.50"]]],
      [3, [["1234.5", "1234.500"], ["1.234", "1.234"], ["1234", "1234.000"], ["-1.2", "-1.200"]]],
    ]) {
      for (const comma of [false, true]) {
        const written = (text) => { const [whole, cents] = text.split("."); const grouped = whole.replace(/\B(?=(\d{3})+$)/g, comma ? "." : ","); return cents === undefined ? grouped : grouped + (comma ? "," : ".") + cents; };
        for (const [plain, expected] of amounts) {
          const params = { precision, negative: true, decimal_comma: comma };
          const typed = comma ? plain.replace(".", ",") : plain;
          await visit(params);
          await type(typed);
          const while_typed = await state();
          const sent = [await enter(params)];
          const shown = [(await state()).shown];
          for (let again = 0; again < 2; again += 1) {
            sent.push(await enter(params));
            shown.push((await state()).shown);
          }
          check(`${typed} with ${precision} decimals is ${expected}, sent with Enter, failed twice and saved`,
            while_typed.shown === written(plain) && while_typed.at === while_typed.shown.length && while_typed.posted === expected &&
            sent.every((posted) => posted === expected) && shown.every((text) => text === written(expected)),
            `shown ${while_typed.shown}, posted ${sent.join(" ")}, then shown ${shown.at(-1)}`);
        }
      }
    }
    for (const typed of ["", "-"]) {
      await visit({ negative: true });
      await type(typed);
      check(`${typed ? "a minus alone" : "an empty field"} posts nothing`, (await enter({ negative: true })) === "");
    }

    // 10. The other ways in, and a refused change to an amount still being typed.
    for (const [name, put] of Object.entries(ways)) {
      await visit();
      await put("1234.5");
      now = await state();
      check(`${name} of 1234.5 posts its decimals`, now.shown === "1,234.5" && now.posted === "1234.50", `${now.shown}, posts ${now.posted}`);

      for (const [typed, at] of [["1234", 2], ["1234.", 4], ["1234.5", 3]]) {
        await visit();
        await type(typed);
        if (name === "paste") await caret(at);
        start = await state();
        await put(digits(31));
        await put(digits(31));
        now = await state();
        check(`a refused ${name} leaves ${typed} as typed`, same(start, now) && (name === "drop" || now.at === start.at), `${now.shown}, posts ${now.posted}, caret ${now.at}`);
      }
      await visit();
      await type("1234");
      await leave();
      start = await state();
      await put(digits(31));
      now = await state();
      check(`a refused ${name} after leaving keeps the decimals shown`, same(start, now) && now.shown === "1,234.00", now.shown);
    }
    await visit({ negative: true });
    await type("-");
    await autofill(digits(31));
    now = await state();
    check("a refused change leaves a minus alone", now.shown === "-" && now.posted === "", now.shown);
    await visit();
    await type("1234.5");
    await press("ArrowUp", 38);
    now = await state();
    check("↑ posts its decimals", now.shown === "1,235.50" && now.posted === "1235.50", now.posted);
    await visit();
    await type("1234.5");
    await press("Backspace", 8);
    await press("Backspace", 8);
    now = await state();
    check("taking the decimals out leaves the text as typed", now.shown === "1,234" && now.posted === "1234.00" && now.at === 5, `${now.shown}, posts ${now.posted}`);
  } catch (error) {
    console.log("ERROR", error.message);
    results.push(false);
  }
  console.log(`\n${results.filter(Boolean).length}/${results.length} passed`);
  ws.close();
  process.exit(results.every(Boolean) ? 0 : 1);
};
