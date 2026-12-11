// Chạy: node --test src/test/js/smart-table.test.js
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

function createMockElement(tagName, doc) {
  const tag = tagName.toUpperCase();
  const children = [];
  const listeners = new Map();
  const attrs = new Map();
  const classSet = new Set();
  const el = {
    nodeType: 1,
    tagName: tag,
    children,
    parentNode: null,
    parentElement: null,
    hidden: false,
    disabled: false,
    value: '',
    min: '',
    max: '',
    type: '',
    name: '',
    id: '',
    placeholder: '',
    autocomplete: '',
    title: '',
    _text: null,
    dataset: new Proxy({}, {
      get(_, prop) { return attrs.get('data-' + String(prop).replace(/[A-Z]/g, (m) => '-' + m.toLowerCase())); },
      set(_, prop, val) { attrs.set('data-' + String(prop).replace(/[A-Z]/g, (m) => '-' + m.toLowerCase()), String(val)); return true; },
      deleteProperty(_, prop) { attrs.delete('data-' + String(prop).replace(/[A-Z]/g, (m) => '-' + m.toLowerCase())); return true; }
    }),
    classList: {
      add(...cls) { cls.forEach((c) => c && classSet.add(c)); },
      remove(...cls) { cls.forEach((c) => classSet.delete(c)); },
      toggle(c, force) {
        if (force === undefined) return classSet.has(c) ? (classSet.delete(c), false) : (classSet.add(c), true);
        if (force) classSet.add(c); else classSet.delete(c);
        return Boolean(force);
      },
      contains(c) { return classSet.has(c); }
    },
    get className() { return Array.from(classSet).join(' '); },
    set className(val) {
      classSet.clear();
      String(val || '').split(/\s+/).filter(Boolean).forEach((c) => classSet.add(c));
    },
    get textContent() {
      if (children.length) return children.map((c) => typeof c === 'string' ? c : c.textContent).join('');
      return el._text || '';
    },
    set textContent(v) {
      children.length = 0;
      el._text = String(v ?? '');
    },
    set innerHTML(v) {
      children.length = 0;
      el._text = '';
      if (v && v.includes('<option')) {
        for (const [, val, label] of v.matchAll(/<option value="([^"]*)">([^<]*)<\/option>/g)) {
          const opt = createMockElement('option', doc);
          opt.value = val;
          opt.textContent = label;
          el.appendChild(opt);
        }
      }
    },
    get firstChild() { return children[0] || null; },
    get lastElementChild() {
      for (let i = children.length - 1; i >= 0; i--) if (children[i]?.nodeType === 1) return children[i];
      return null;
    },
    get nextElementSibling() {
      if (!el.parentNode) return null;
      const sibs = el.parentNode.children;
      const idx = sibs.indexOf(el);
      for (let i = idx + 1; i < sibs.length; i++) if (sibs[i]?.nodeType === 1) return sibs[i];
      return null;
    },
    get tHead() { return el.querySelector('thead'); },
    get tBodies() { return el.querySelectorAll('tbody'); },
    get rows() { return el.querySelectorAll('tr'); },
    get cells() { return children.filter((c) => c?.tagName === 'TD' || c?.tagName === 'TH'); },
    get options() { return children.filter((c) => c?.tagName === 'OPTION'); },
    get selectedOptions() { return el.options.filter((o) => o.value === el.value); },
    insertCell(pos) {
      const td = createMockElement('td', doc);
      if (pos === 0 && children.length) {
        td.parentNode = el;
        td.parentElement = el;
        children.unshift(td);
      } else {
        el.appendChild(td);
      }
      return td;
    },
    appendChild(child) {
      if (typeof child === 'string') {
        children.push(child);
        return child;
      }
      if (child.parentNode) {
        const idx = child.parentNode.children.indexOf(child);
        if (idx >= 0) child.parentNode.children.splice(idx, 1);
      }
      child.parentNode = el;
      child.parentElement = el;
      children.push(child);
      return child;
    },
    append(...items) { items.forEach((item) => el.appendChild(item)); },
    prepend(...items) {
      for (let i = items.length - 1; i >= 0; i--) {
        const child = items[i];
        if (typeof child === 'string') children.unshift(child);
        else {
          if (child.parentNode) {
            const idx = child.parentNode.children.indexOf(child);
            if (idx >= 0) child.parentNode.children.splice(idx, 1);
          }
          child.parentNode = el;
          child.parentElement = el;
          children.unshift(child);
        }
      }
    },
    insertBefore(newNode, refNode) {
      if (newNode.parentNode) {
        const oldIdx = newNode.parentNode.children.indexOf(newNode);
        if (oldIdx >= 0) newNode.parentNode.children.splice(oldIdx, 1);
      }
      const idx = refNode ? children.indexOf(refNode) : -1;
      newNode.parentNode = el;
      newNode.parentElement = el;
      if (idx >= 0) children.splice(idx, 0, newNode);
      else children.push(newNode);
      return newNode;
    },
    replaceChildren(...items) {
      children.forEach((c) => { if (c && typeof c === 'object') { c.parentNode = null; c.parentElement = null; } });
      children.length = 0;
      el._text = '';
      items.forEach((item) => el.appendChild(item));
    },
    remove() {
      if (!el.parentNode) return;
      const idx = el.parentNode.children.indexOf(el);
      if (idx >= 0) el.parentNode.children.splice(idx, 1);
      el.parentNode = null;
      el.parentElement = null;
    },
    setAttribute(k, v) {
      if (k === 'class') el.className = v;
      else if (k === 'id') el.id = v;
      else attrs.set(k, String(v));
    },
    getAttribute(k) {
      if (k === 'id') return el.id || null;
      if (k === 'class') return el.className || null;
      return attrs.has(k) ? attrs.get(k) : null;
    },
    hasAttribute(k) { return attrs.has(k); },
    addEventListener(type, fn) {
      if (!listeners.has(type)) listeners.set(type, []);
      listeners.get(type).push(fn);
    },
    dispatchEvent(event) {
      event.target = event.target || el;
      event.preventDefault = event.preventDefault || (() => {});
      event.stopPropagation = event.stopPropagation || (() => {});
      (listeners.get(event.type) || []).forEach((fn) => fn(event));
    },
    click() { el.dispatchEvent({ type: 'click' }); },
    focus() {},
    setSelectionRange() {},
    showModal() { el.open = true; },
    close() { el.open = false; },
    matches(selector) {
      if (selector === ':focus') return false;
      return selector.split(',').some((part) => {
        const s = part.trim();
        if (!s) return false;
        if (s.startsWith('.')) return classSet.has(s.slice(1));
        if (s.startsWith('#')) return el.id === s.slice(1);
        if (s.startsWith('[')) {
          const m = s.match(/^\[([^=\]]+)(?:="([^"]*)")?\]$/);
          if (!m) return false;
          return m[2] === undefined ? attrs.has(m[1]) : attrs.get(m[1]) === m[2];
        }
        const tagMatch = s.match(/^([a-zA-Z0-9]+)/);
        if (tagMatch && tagMatch[1].toUpperCase() !== tag) return false;
        for (const [, cls] of s.matchAll(/\.([a-zA-Z0-9_-]+)/g)) {
          if (!classSet.has(cls)) return false;
        }
        for (const [, attrName, attrVal] of s.matchAll(/\[([^=\]]+)(?:="([^"]*)")?\]/g)) {
          if (attrVal === undefined ? !attrs.has(attrName) : attrs.get(attrName) !== attrVal) return false;
        }
        return true;
      });
    },
    closest(selector) {
      let cur = el;
      while (cur) {
        if (cur.matches(selector)) return cur;
        cur = cur.parentElement;
      }
      return null;
    },
    querySelectorAll(selector) {
      const results = [];
      const selectors = selector.split(',').map((s) => s.trim()).filter(Boolean);
      const walk = (node) => {
        for (const child of node.children) {
          if (!child || typeof child !== 'object') continue;
          if (selectors.some((sel) => matchesComplex(child, sel, el))) results.push(child);
          walk(child);
        }
      };
      walk(el);
      return results;
    },
    querySelector(selector) { return el.querySelectorAll(selector)[0] || null; }
  };
  return el;
}

function matchesComplex(node, selector, root) {
  const parts = selector.trim().split(/\s+/);
  if (!node.matches(parts[parts.length - 1])) return false;
  if (parts.length === 1) return true;
  let cur = node.parentElement;
  let idx = parts.length - 2;
  while (cur && idx >= 0) {
    if (cur.matches(parts[idx])) idx--;
    if (cur === root) break;
    cur = cur.parentElement;
  }
  return idx < 0;
}

function buildRowsHtml(records) {
  return records.map((r) =>
    `<tr><td>${r.code}</td><td>${r.branch}</td><td><span class="badge">${r.status}</span></td></tr>`
  ).join('');
}

function parseMiniHtmlTable(html, doc) {
  const container = createMockElement('div', doc);
  const wrap = createMockElement('div', doc);
  wrap.className = 'table-wrap';
  const tbl = createMockElement('table', doc);
  tbl.className = 'tbl';
  const tbody = createMockElement('tbody', doc);
  for (const [, rowHtml] of html.matchAll(/<tr>([\s\S]*?)<\/tr>/g)) {
    const tr = createMockElement('tr', doc);
    for (const [, cellHtml] of rowHtml.matchAll(/<td>([\s\S]*?)<\/td>/g)) {
      const td = createMockElement('td', doc);
      const badgeMatch = cellHtml.match(/<span class="badge">([^<]*)<\/span>/);
      if (badgeMatch) {
        const badge = createMockElement('span', doc);
        badge.className = 'badge';
        badge.textContent = badgeMatch[1];
        td.appendChild(badge);
      } else {
        td.textContent = cellHtml;
      }
      tr.appendChild(td);
    }
    tbody.appendChild(tr);
  }
  tbl.appendChild(tbody);
  wrap.appendChild(tbl);
  container.appendChild(wrap);
  return container;
}

function createHarness(allRecords, pageSize = 12) {
  const totalPages = Math.ceil(allRecords.length / pageSize);
  const doc = {
    cookie: '',
    documentElement: null,
    body: null,
    createElement(tag) { return createMockElement(tag, doc); },
    createElementNS(_, tag) { return createMockElement(tag, doc); },
    importNode(node) { return node; },
    getElementById(id) { return doc.body.querySelector('#' + id); },
    querySelector(sel) { return doc.body.querySelector(sel); },
    querySelectorAll(sel) { return doc.body.querySelectorAll(sel); },
    addEventListener() {}
  };
  doc.documentElement = createMockElement('html', doc);
  doc.body = createMockElement('body', doc);

  const shell = createMockElement('div', doc);
  shell.className = 'app-shell';
  const host = createMockElement('div', doc);
  host.id = 'smartSearchHost';
  const ownContent = createMockElement('div', doc);
  ownContent.id = 'ownContent';

  const tableWrap = createMockElement('div', doc);
  tableWrap.className = 'table-wrap';
  const table = createMockElement('table', doc);
  table.className = 'tbl';
  const thead = createMockElement('thead', doc);
  const headRow = createMockElement('tr', doc);
  ['Mã đơn', 'Chi nhánh', 'Trạng thái'].forEach((label) => {
    const th = createMockElement('th', doc);
    th.textContent = label;
    headRow.appendChild(th);
  });
  thead.appendChild(headRow);
  const tbody = createMockElement('tbody', doc);
  allRecords.slice(0, pageSize).forEach((r) => {
    const tr = createMockElement('tr', doc);
    const td1 = createMockElement('td', doc); td1.textContent = r.code;
    const td2 = createMockElement('td', doc); td2.textContent = r.branch;
    const td3 = createMockElement('td', doc);
    const badge = createMockElement('span', doc); badge.className = 'badge'; badge.textContent = r.status;
    td3.appendChild(badge);
    tr.append(td1, td2, td3);
    tbody.appendChild(tr);
  });
  table.append(thead, tbody);
  tableWrap.appendChild(table);

  const foot = createMockElement('div', doc);
  foot.className = 'table-foot';
  foot.setAttribute('data-page-base', '/staff/sales/orders?');
  foot.setAttribute('data-page-param', 'page');
  foot.setAttribute('data-page-offset', '0');
  foot.setAttribute('data-page-size', String(pageSize));
  foot.setAttribute('data-page-current', '1');
  foot.setAttribute('data-page-total', String(totalPages));
  foot.setAttribute('data-total-elements', String(allRecords.length));
  const info = createMockElement('p', doc);
  info.className = 'table-foot-info';
  info.textContent = `${allRecords.length} bản ghi · Trang 1 / ${totalPages}`;
  const nav = createMockElement('nav', doc);
  nav.className = 'pager';
  foot.append(info, nav);

  ownContent.append(tableWrap, foot);
  shell.append(host, ownContent);
  doc.body.appendChild(shell);

  const fetchedPages = [];
  const context = {
    URL,
    Intl,
    console,
    setTimeout,
    clearTimeout,
    document: doc,
    location: { href: 'http://localhost:8081/staff/sales/orders', protocol: 'http:', hostname: 'localhost', assign() {} },
    HTMLFormElement: function () {},
    HTMLIFrameElement: function () {},
    Event: function (type) { this.type = type; },
    MouseEvent: function (type) { this.type = type; },
    MutationObserver: class { observe() {} disconnect() {} },
    DOMParser: class {
      parseFromString(html) { return parseMiniHtmlTable(html, doc); }
    },
    fetch: async (url) => {
      const pageNum = Number(new URL(url).searchParams.get('page'));
      fetchedPages.push(pageNum);
      const slice = allRecords.slice(pageNum * pageSize, (pageNum + 1) * pageSize);
      return { ok: true, status: 200, text: async () => `<table><tbody>${buildRowsHtml(slice)}</tbody></table>` };
    },
    localStorage: { getItem: () => null, setItem() {} }
  };
  context.window = context;
  context.window.addEventListener = () => {};
  context.window.setTimeout = setTimeout;
  vm.createContext(context);
  vm.runInContext(
    fs.readFileSync(path.join(__dirname, '../../main/resources/static/js/app.js'), 'utf8'),
    context
  );
  return { context, doc, host, tbody, foot, fetchedPages };
}

test('classifyFilterType, parseNumber and parseDate handle Vietnamese table columns accurately', () => {
  const { context } = createHarness([{ code: 'LS-1', branch: 'Hà Đông', status: 'COMPLETED' }], 12);
  const utils = context.LapSmartTableUtils;

  assert.equal(utils.classifyFilterType('Mã đơn'), 'text');
  assert.equal(utils.classifyFilterType('Đơn'), 'text');
  assert.equal(utils.classifyFilterType('Số đơn'), 'amount');
  assert.equal(utils.classifyFilterType('Tổng'), 'amount');
  assert.equal(utils.classifyFilterType('Tồn / giữ'), 'amount');
  assert.equal(utils.classifyFilterType('Trạng thái'), 'select');
  assert.equal(utils.classifyFilterType('Ngày'), 'date');

  assert.equal(utils.parseNumber('20.990.000 ₫'), 20990000);
  assert.equal(utils.parseNumber('5 / 1'), 5);
  assert.equal(utils.parseNumber('-50.000 ₫'), -50000);

  const d1 = utils.parseDate('11/12/2026');
  assert.equal(d1.getFullYear(), 2026);
  assert.equal(d1.getMonth(), 11);
  assert.equal(d1.getDate(), 11);
  const d2 = utils.parseDate('11/12/2026 kho01');
  assert.equal(d2.getFullYear(), 2026);
  assert.equal(d2.getDate(), 11);
});

test('filtering a 37-record 4-page table filters across ALL 37 records, recalculates pages, and keeps filter when changing pages', async () => {
  // 37 records: 15 of them are at "Cầu Giấy" scattered across all 4 pages, 22 at "Hà Đông"
  const records = Array.from({ length: 37 }, (_, i) => ({
    code: `LS-${String(i + 1).padStart(3, '0')}`,
    branch: i % 5 === 0 || i % 5 === 2 ? 'Cầu Giấy' : 'Hà Đông',
    status: i % 3 === 0 ? 'COMPLETED' : 'NEW'
  }));
  const expectedMatchCount = records.filter((r) => r.branch === 'Cầu Giấy').length;
  assert.equal(expectedMatchCount, 15);

  const { host, tbody, foot, fetchedPages } = createHarness(records, 12);
  const searchInput = host.querySelector('.smart-filter-search');
  assert.ok(searchInput, 'smart search input should exist');

  // Apply filter for "Cầu Giấy"
  searchInput.value = 'Cầu Giấy';
  searchInput.dispatchEvent({ type: 'input' });

  // Wait for async hydration of pages 1, 2, 3
  await new Promise((resolve) => setTimeout(resolve, 25));

  assert.deepEqual(fetchedPages.sort((a, b) => a - b), [1, 2, 3]);
  assert.equal(foot.dataset.clientPaginated, 'true');
  assert.equal(foot.querySelector('.table-foot-info').textContent, '15 bản ghi · Trang 1 / 2');

  const visiblePage1 = tbody.rows.filter((tr) => !tr.hidden);
  assert.equal(visiblePage1.length, 12);
  assert.equal(visiblePage1[0].cells[0].textContent, '1');
  assert.equal(visiblePage1[11].cells[0].textContent, '12');
  assert.ok(visiblePage1.every((tr) => tr.cells[2].textContent === 'Cầu Giấy'));

  // Switch to Page 2: filter MUST persist and show the remaining 3 matching records
  const pagerButtons = foot.querySelectorAll('.pager-btn');
  const nextBtn = pagerButtons[pagerButtons.length - 1];
  nextBtn.click();

  assert.equal(foot.querySelector('.table-foot-info').textContent, '15 bản ghi · Trang 2 / 2');
  const visiblePage2 = tbody.rows.filter((tr) => !tr.hidden);
  assert.equal(visiblePage2.length, 3);
  assert.equal(visiblePage2[0].cells[0].textContent, '13');
  assert.equal(visiblePage2[2].cells[0].textContent, '15');
  assert.ok(visiblePage2.every((tr) => tr.cells[2].textContent === 'Cầu Giấy'));

  // Clear filter: should restore all 37 records across 4 pages
  searchInput.value = '';
  searchInput.dispatchEvent({ type: 'input' });

  assert.equal(foot.querySelector('.table-foot-info').textContent, '37 bản ghi · Trang 1 / 4');
  assert.equal(tbody.rows.filter((tr) => !tr.hidden).length, 12);
});
