// laboratorio.cjs · ejecuta en Chromium los ejemplos del laboratorio, con R (webR) en el navegador, un error y un bucle sin fin
const { chromium } = require('playwright');
(async () => { const b = await chromium.launch(process.env.HTTPS_PROXY ? { proxy: { server: process.env.HTTPS_PROXY, bypass: 'localhost,127.0.0.1' } } : {});
  for (const w of [1280, 390]) {
  const ctx = await b.newContext({ viewport: { width: w, height: 1000 }, ignoreHTTPSErrors: true }); const p = await ctx.newPage();
  p.on('console', m => { if (m.type() === 'error') console.log('  consola:', m.text().slice(0, 200)); });
  await p.goto('http://localhost:8123/en/chapters/lab'); await p.waitForTimeout(1500);
  const n = await p.locator('.lab select option').count();
  for (let i = 0; i < (w === 1280 ? n - 1 : 3); i++) {
    await p.locator('.lab select').selectOption(String(i));
    const nombre = await p.locator('.lab select option').nth(i + 1).textContent();
    await p.locator('.lab-run').click();
    const t0 = Date.now(); let est = '';
    while (Date.now() - t0 < 150000) { await p.waitForTimeout(400); est = await p.locator('.lab-estado').textContent(); const err = await p.locator('.lab-error').count(); if (err) { est = 'ERROR ' + await p.locator('.lab-error').innerText(); break; } if (/Press/.test(est)) break; }
    let fin = '';
    if (/Press/.test(est)) fin = await p.locator('.lab-salida .tz-sig').evaluate(el => { const c = el.closest('.tz'); let k = 0; while (!el.disabled && k++ < 900) el.click(); return c.querySelector('.tz-cuenta').textContent + ' | ' + c.querySelector('.tz-consola').textContent.trim().split('\n').slice(0, 3).join(' ⏎ ') + ' | ' + c.querySelector('.tz-narr').textContent.slice(0, 120) + (c.scrollWidth > c.clientWidth + 1 ? ' SE SALE' : ''); });
    console.log(w, nombre, '→', est, '|', fin);
  }
  // un error y un bucle sin fin
  for (const cod of ['x <- 3\ny <- z + 1', 'f <- function(x) x +', 'i <- 0\nwhile (TRUE) i <- i + 1']) {
    await p.locator('.lab textarea').fill(cod); await p.locator('.lab-run').click(); await p.waitForTimeout(500);
    for (let k = 0; k < 60 && await p.locator('.lab-run').isDisabled(); k++) await p.waitForTimeout(500);
    console.log(w, JSON.stringify(cod), '→', (await p.locator('.lab-salida').innerText()).slice(0, 300).replace(/\n+/g, ' ⏎ '));
  }
  console.log(w, 'desborde', await p.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth));
  await ctx.close(); }
  await b.close(); })();
