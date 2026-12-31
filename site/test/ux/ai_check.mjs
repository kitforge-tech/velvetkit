// UX checks of the AI components with real keys and clicks in headless Chrome:
// sending from the prompt input, focus rings, and long text on a phone.
//   bin/ux-check ai_check
//   UX_BASE_URL=http://localhost:3311 bin/ux-check ai_check
const [, , wsUrl] = process.argv;
const BASE = process.env.UX_BASE_URL || "http://localhost:3000";
setTimeout(() => { console.log("TIMED OUT"); process.exit(1); }, 90000);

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
const until = async (expr, ms = 4000) => { for (let t = 0; t < ms; t += 50) { if (await run(expr)) return true; await sleep(50); } return false; };
const visit = async (path) => {
  await send("Page.navigate", { url: BASE + path });
  await sleep(200);
  await until(`document.readyState === "complete" && !!window.Turbo`, 15000);
  await sleep(300);
};
const key = async (key, code, vk) => {
  await send("Input.dispatchKeyEvent", { type: "keyDown", key, code, windowsVirtualKeyCode: vk, text: key === "Enter" ? "\r" : undefined });
  await send("Input.dispatchKeyEvent", { type: "keyUp", key, code, windowsVirtualKeyCode: vk });
};
const type = (text) => send("Input.insertText", { text });
const size = (width, height) => send("Emulation.setDeviceMetricsOverride", { width, height, deviceScaleFactor: 1, mobile: false });
const ring = (expr) => run(`(() => { const m = [...getComputedStyle(${expr}).boxShadow.matchAll(/0px 0px 0px ([\\d.]+)px/g)].map(x => +x[1]); return m.length ? Math.max(...m) : 0; })()`);

// Answers the posts to /ux-chat in the page, in place of a server: the reply
// waits until the check calls __reply(status, body, type).
const CHAT = `(() => { const real = window.fetch; window.__posts = [];
  window.fetch = (url, options) => String(url.url || url).includes("/ux-chat")
    ? new Promise((resolve) => { window.__posts.push([...options.body.entries()].filter(([k]) => k === "message").map(([, v]) => v));
        window.__reply = (status, body = "", type = "text/vnd.turbo-stream.html") => { const r = new Response(body, { status, headers: { "Content-Type": type } }); Object.defineProperty(r, "url", { value: location.href }); resolve(r); }; })
    : real(url, options); })()`;
const useChat = () => run(`(() => { const f = document.getElementById("chat"); f.action = "/ux-chat"; f.removeAttribute("onsubmit"); window.__posts.length = 0; const b = f.querySelector("textarea"); b.value = ""; b.focus(); return true; })()`);
const box = () => run(`document.querySelector("#chat textarea").value`);
const sendButton = () => run(`(() => { const b = document.querySelector("#chat [data-slot=prompt-input-submit]"); return { off: b.disabled, label: b.getAttribute("aria-label") }; })()`);
const posts = async () => JSON.stringify(await run("window.__posts"));
const suggestion = (n) => run(`(document.querySelectorAll("[data-slot=suggestion][form=chat]")[${n}]).click()`);

ws.onopen = async () => {
  try {
    await send("Page.enable");
    await send("Emulation.setFocusEmulationEnabled", { enabled: true });
    await send("Page.addScriptToEvaluateOnNewDocument", { source: CHAT });
    await size(1280, 900);

    // 1. Sending. The box empties at once, and what is typed next stays.
    await visit("/docs/components/suggestion");
    await useChat();
    await type("first");
    await key("Enter", "Enter", 13);
    await until("window.__posts.length === 1");
    check("Enter sends the text and empties the box", (await posts()) === '[["first"]]' && (await box()) === "", await posts());
    await type("second");
    check("a second send waits for the first", (await sendButton()).off);
    await key("Enter", "Enter", 13);
    await suggestion(0);
    await sleep(200);
    check("Enter and a suggestion do nothing while the first send runs", (await posts()) === '[["first"]]' && (await box()) === "second", await posts());
    await run("window.__reply(200)");
    await until(`!document.querySelector("#chat [data-slot=prompt-input-submit]").disabled`);
    const after = await sendButton();
    check("text typed during a send stays", (await box()) === "second" && !after.off && after.label === "Send", await box());

    // 2. A suggestion sends its own text and leaves the draft.
    await suggestion(1);
    await until("window.__posts.length === 2");
    const sentSuggestion = await run("window.__posts[1].at(-1)");
    await run("window.__reply(200)");
    await sleep(200);
    check("a suggestion does not delete a draft", sentSuggestion === "List what is overdue" && (await box()) === "second", `${sentSuggestion} / ${await box()}`);

    // 3. A send that fails gives the text back, with what was typed since.
    await key("Enter", "Enter", 13);
    await until("window.__posts.length === 3");
    await run("window.__reply(422)");
    await until(`document.querySelector("#chat textarea").value !== ""`);
    check("a failed send keeps the text", (await box()) === "second" && !(await sendButton()).off, await box());
    await key("Enter", "Enter", 13);
    await until("window.__posts.length === 4");
    await type("third");
    await run("window.__reply(500)");
    await until(`document.querySelector("#chat textarea").value !== "third"`);
    check("a failed send keeps the text typed since, too", (await box()) === "second\nthird", JSON.stringify(await box()));

    // 4. Without JavaScript the browser sends the fields in page order and Rails
    //    keeps the last "message". FormData with a submitter is that same list.
    const native = await run(`(() => { document.querySelector("#chat textarea").value = ""; const b = document.querySelector("[data-slot=suggestion][form=chat]"); return new FormData(b.form, b).getAll("message").at(-1) === b.value; })()`);
    check("without JavaScript a suggestion outside the form is the message the app reads", native);
    const above = await run(`(() => { const s = document.querySelector("[data-slot=suggestion][form=chat]").getBoundingClientRect(); return s.bottom <= document.getElementById("chat").getBoundingClientRect().top; })()`);
    check("the suggestions still show above the box", above);

    // 4b. The pattern in the notes: its own code sets the status, and the form
    //     and the text in it stay.
    await visit("/docs/components/prompt_input");
    const js = await run(`document.querySelector("#notes ~ * .whitespace-pre-wrap, section:has(#notes) .whitespace-pre-wrap").textContent.match(/Turbo\\.StreamActions[\\s\\S]*?\\n  }\\n/)[0]`);
    await visit("/docs/components/suggestion");
    await useChat();
    await run(`(() => { ${js}\n const f = document.getElementById("chat"); f.__same = true; f.insertAdjacentHTML("beforebegin", '<div id="messages"></div>'); })()`);
    const stream = (status, text) => `<turbo-stream action="append" target="messages"><template><p>${text}</p></template></turbo-stream><turbo-stream action="prompt_status" target="chat" status="${status}"><template></template></turbo-stream>`;
    const state = () => run(`(() => { const f = document.getElementById("chat"); return [f.__same === true, f.dataset.status, document.getElementById("messages").textContent, f.querySelector("textarea").value].join("|"); })()`);
    const before = await run("window.__posts.length");
    await type("first");
    await key("Enter", "Enter", 13);
    await until(`window.__posts.length === ${before + 1}`);
    await type("second");
    await run(`window.__reply(200, ${JSON.stringify(stream("submitted", "first"))})`);
    await until(`document.getElementById("chat").dataset.status === "submitted"`);
    await sleep(100);
    const waiting = await state();
    check("the code in the notes: the message is added, the form and a draft stay", waiting === "true|submitted|first|second" && (await sendButton()).label === "Stop", waiting);
    await run(`Turbo.renderStreamMessage(${JSON.stringify(stream("ready", " reply"))})`);
    await until(`document.getElementById("chat").dataset.status === "ready"`);
    const done = await state();
    check("the code in the notes: ready again, and the draft can be sent", done === "true|ready|first reply|second" && !(await sendButton()).off && (await sendButton()).label === "Send", done);

    // 4c. A page with status 422 gives the sent text back with a value.
    const page422 = (value) => run(`(() => { const d = new DOMParser().parseFromString(document.documentElement.outerHTML, "text/html"); const f = d.getElementById("chat"); f.__same = undefined; f.querySelector("textarea").textContent = ${JSON.stringify(value)}; window.__reply(422, "<!DOCTYPE html>" + d.documentElement.outerHTML, "text/html; charset=utf-8"); })()`);
    await key("Enter", "Enter", 13);
    await until(`window.__posts.length === ${before + 2}`);
    await page422("second");
    await until(`document.getElementById("chat").__same !== true`);
    await until(`!document.querySelector("#chat [data-slot=prompt-input-submit]").disabled`);
    const given = await state();
    check("a 422 page gives the text back with value:", given.startsWith("false|ready|") && given.endsWith("|second") && !(await sendButton()).off, given);

    // 4d. A morph copies the server's attributes, and the button stays off
    //     while the box is empty.
    const morphed = await run(`(async () => { const f = document.getElementById("chat"); const b = f.querySelector("textarea"); b.value = ""; b.dispatchEvent(new Event("input", { bubbles: true }));
      const off = f.querySelector("[data-slot=prompt-input-submit]").disabled; const copy = f.cloneNode(true); copy.querySelector("[data-slot=prompt-input-submit]").removeAttribute("disabled"); copy.querySelector("textarea").textContent = "";
      window.__morphs = 0; f.addEventListener("turbo:morph-element", () => window.__morphs++); f.__kept = true;
      Turbo.renderStreamMessage('<turbo-stream action="replace" method="morph" target="chat"><template>' + copy.outerHTML + '</template></turbo-stream>');
      await new Promise((r) => setTimeout(r, 300)); const now = document.getElementById("chat"); return [off, now.__kept === true, window.__morphs > 0, now.querySelector("[data-slot=prompt-input-submit]").disabled].join(); })()`);
    check("the send button stays off after a morph with an empty box", morphed === "true,true,true,true", morphed);

    // 4e. The questionnaire: Send needs an answer, Skip does not.
    await visit("/docs/components/radio_group");
    const asked = await run(`(() => { const f = document.querySelector("form:has(input[name=answer])"); const by = (t) => [...f.querySelectorAll("button")].find((b) => b.textContent.trim() === t); const log = { submits: 0, invalid: 0, skips: 0 };
      f.addEventListener("submit", (e) => { e.preventDefault(); log.submits++; }); f.addEventListener("invalid", () => log.invalid++, true); by("Skip").addEventListener("click", () => log.skips++);
      by("Skip").click(); const skip = { ...log }; by("Send answer").click(); const empty = { ...log }; f.querySelector("input[name=answer]").click(); by("Send answer").click(); return JSON.stringify([skip, empty, log].map((l) => [l.skips, l.invalid > 0, l.submits])); })()`);
    check("skip works with no answer, and send needs one", asked === "[[1,false,0],[1,true,0],[1,true,1]]", asked);

    // 5a. Text that is cut with "…" keeps the bottom of its letters: the line is
    //     at least as high as the font.
    for (const [name, page, sel] of [["Context Chip", "badge", "[aria-labelledby=context-label] span.truncate"], ["Inline Citation", "inline_citation", "a[data-slot=inline-citation] > span.truncate"], ["Code Block title", "code_block", "[data-slot=code-block-title]"],
      ["Attachment", "attachment", "[data-slot=attachment-title], [data-slot=attachment-description]"], ["Trace title", "trace", "[data-slot=trace-title]"], ["Marker link", "marker", "a[data-slot=marker] [data-slot=marker-content]"]]) {
      await visit("/docs/components/" + page);
      const short = await run(`[...document.querySelectorAll(${JSON.stringify(sel)})].filter((e) => e.clientHeight).map((e) => { const s = getComputedStyle(e); const c = document.createElement("canvas").getContext("2d"); c.font = [s.fontWeight, s.fontSize, s.fontFamily].join(" "); const m = c.measureText("pg"); const line = parseFloat(s.lineHeight), a = m.fontBoundingBoxAscent, d = m.fontBoundingBoxDescent;
        return Math.round(((line - a - d) / 2 + d - m.actualBoundingBoxDescent) * 10) / 10; })`);
      check(`${name}: the letters are not cut at the bottom`, short.length > 0 && Math.min(...short) >= 0, `${short.length} texts, ${Math.min(...short)}px to spare`);
    }

    // 5. A focus ring has room: nothing that clips cuts its first item.
    const room = (list, item) => run(`(() => { const l = document.querySelector(${JSON.stringify(list)}); const a = l.getBoundingClientRect(), b = l.querySelector(${JSON.stringify(item)}).getBoundingClientRect(); return Math.min(b.left - a.left, b.top - a.top); })()`);
    await visit("/docs/components/suggestion");
    const row = await room("[data-slot=suggestion-list][data-orientation=horizontal]", "[data-slot=suggestion]");
    check("the scrolling row of suggestions has room for the ring", row >= 3, `${row}px`);
    await visit("/docs/components/attachment");
    const group = await room("[data-slot=attachment-group]", "[data-slot=attachment]");
    check("the attachment group has room for the ring", group >= 3, `${group}px`);
    const shimmer = await run(`["uploading", "processing", "done"].map((s) => getComputedStyle(document.querySelector("[data-state=" + s + "] [data-slot=attachment-title]")).animationName).join()`);
    check("the title shimmers during upload and processing only", shimmer === "velvetkit-shimmer,velvetkit-shimmer,none", shimmer);

    // 6. The message box and the code show the ring, and the jump button hands
    //    the focus to the box when it hides.
    await visit("/docs/components/message_scroller");
    await run(`(() => { const s = [...document.querySelectorAll("[data-slot=message-scroller]")].find((e) => e.querySelectorAll("[data-slot=message]").length > 5); s.id = "ux-scroller"; s.scrollIntoView({ block: "center" }); s.querySelector("[data-slot=message-scroller-viewport]").scrollTop = 0; })()`);
    await until(`!document.querySelector("#ux-scroller [data-slot=message-scroller-button]").hidden`);
    await run(`document.querySelector("#ux-scroller [data-slot=message-scroller-viewport]").focus()`);
    await sleep(300);
    const scrollerRing = await ring(`document.getElementById("ux-scroller")`);
    check("the message box shows a focus ring", scrollerRing >= 2, `${scrollerRing}px`);
    await key("Tab", "Tab", 9);
    const onButton = await run(`document.activeElement.dataset.slot`);
    await key("Enter", "Enter", 13);
    await until(`document.querySelector("#ux-scroller [data-slot=message-scroller-button]").hidden`);
    const focused = await run(`document.activeElement.dataset.slot`);
    check("the focus goes to the message box when the jump button hides", onButton === "message-scroller-button" && focused === "message-scroller-viewport", `${onButton} → ${focused}`);

    await visit("/docs/components/code_block");
    await run(`document.querySelector("pre[data-slot=code-block-content][tabindex]").focus()`);
    await sleep(300);
    const codeRing = await ring(`document.querySelector("pre[data-slot=code-block-content][tabindex]").closest("[data-slot=code-block]")`);
    check("the code shows a focus ring", codeRing >= 2, `${codeRing}px`);

    // 7. Long text on a phone: it stays in its part, and the page doesn't
    //    scroll sideways.
    await size(375, 800);
    const url = "https://example.com/" + "a-long-path-with-no-space/".repeat(8).replaceAll("-", "");
    const words = "a long line of plain words ".repeat(8);
    const long = async (name, page, sel, text, frame, kind = "fits") => {
      if ((await run("location.pathname")) !== page) await visit(page);
      const r = await run(`(() => { const e = document.querySelector(${JSON.stringify(sel)}); e.textContent = ${JSON.stringify(text)};
        const f = e.closest(${JSON.stringify(frame)}), a = f.getBoundingClientRect(), b = e.getBoundingClientRect(), s = getComputedStyle(e);
        return { page: document.documentElement.scrollWidth, over: Math.round(b.right - a.right), cut: e.scrollWidth - e.clientWidth, dots: s.textOverflow === "ellipsis" && s.display !== "flex" }; })()`);
      check(`${name}: long text stays in its part`, r.page <= 375 && r.over <= 0 && (kind === "dots" ? r.dots : r.cut <= 1), JSON.stringify(r));
    };
    await long("Message", "/docs/components/message", "[data-align=start] > [data-slot=message-content] > p", url, "[data-slot=message]");
    await long("Message with plain text", "/docs/components/message", "[data-align=start] > [data-slot=message-content]", url, "[data-slot=message]");
    await long("Message Scroller", "/docs/components/message_scroller", "[data-slot=message-scroller-content] p", url, "[data-slot=message-scroller]");
    await long("Suggestion, words", "/docs/components/suggestion", "[data-slot=suggestion-list][data-wrap] [data-slot=suggestion]", words, "[data-slot=suggestion-list]");
    await long("Suggestion, address", "/docs/components/suggestion", "[data-slot=suggestion-list][data-wrap] [data-slot=suggestion]", url, "[data-slot=suggestion-list]");
    await long("Marker link", "/docs/components/marker", "a[data-slot=marker] [data-slot=marker-content]", words, "a[data-slot=marker]", "dots");
    await long("Context Chip", "/docs/components/badge", "[aria-labelledby=context-label] span.truncate", words, "[aria-labelledby=context-label]", "dots");
    await long("Trace description", "/docs/components/trace", "[data-slot=trace-description]", words, "[data-slot=trace-line]");
    await long("Trace detail", "/docs/components/trace", "[data-slot=trace-collapsible][open] > div", url, "[data-slot=trace-collapsible]");
    await long("Item title", "/docs/components/item", "[data-slot=item] [data-slot=item-title]", url, "[data-slot=item-content]");
    await long("Inline Citation site name", "/docs/components/inline_citation", "a[data-slot=inline-citation] > span", "a-long-site-name.".repeat(8) + "example.org", "a[data-slot=inline-citation]", "dots");
    await long("Code Block title", "/docs/components/code_block", "[data-slot=code-block-title]", url, "[data-slot=code-block-header]", "dots");

    // A code block in a message scrolls in its own box.
    await run(`(() => { const block = document.querySelector("pre.whitespace-pre").closest("[data-slot=code-block]").cloneNode(true); block.querySelector("code").textContent = "x".repeat(300); window.__block = block.outerHTML; })()`);
    const html = await run("window.__block");
    await visit("/docs/components/message");
    const code = await run(`(() => { const c = document.querySelector("[data-align=start] > [data-slot=message-content]"); c.insertAdjacentHTML("afterbegin", ${JSON.stringify(html)}); const b = c.querySelector("[data-slot=code-block]");
      return { page: document.documentElement.scrollWidth, fits: b.getBoundingClientRect().width <= c.getBoundingClientRect().width, scrolls: b.querySelector("pre").scrollWidth > b.querySelector("pre").clientWidth }; })()`);
    check("a wide code block in a message scrolls in its own box", code.page <= 375 && code.fits && code.scrolls, JSON.stringify(code));

    // 8. The full stop follows the chip, with only the chip's own 2px margin.
    await visit("/docs/components/inline_citation");
    const gap = await run(`(() => { const root = document.querySelector("a[data-slot=inline-citation]").closest("[data-slot=hover-card]"); const chip = root.querySelector("a").getBoundingClientRect();
      let text = root.nextSibling; while (text.nodeType === Node.COMMENT_NODE) text = text.nextSibling;
      const range = document.createRange(); range.setStart(text, 0); range.setEnd(text, 1); return { next: range.toString(), px: Math.round((range.getBoundingClientRect().left - chip.right) * 10) / 10 }; })()`);
    check("no gap between a citation and the full stop", gap.next === "." && gap.px <= 2.1, JSON.stringify(gap));
  } catch (error) { check(`finished without an error: ${error.message}`, false); }
  console.log(`\n${results.filter(Boolean).length}/${results.length} passed`);
  process.exit(results.every(Boolean) ? 0 : 1);
};
