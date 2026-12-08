const test = require('node:test');
const assert = require('node:assert/strict');
const vm = require('node:vm');
const fs = require('node:fs');
const path = require('node:path');
const widgetPath = path.join(__dirname, '../../main/resources/static/js/chat-widget.js');
const { parts, statusText, blocks, renderContent } = require(widgetPath);

test('only internal product links are clickable; markup stays plain text', () => {
  const chunks = parts('<img src=x onerror=alert(1)> [Máy A](/shop/products/12) [x](javascript:alert(1)) https://example.com');
  assert.deepEqual(chunks.filter(p => p.href), [{ text: 'Máy A', href: '/shop/products/12' }]);
  assert.ok(chunks.some(p => p.text.includes('<img')));
  assert.equal(parts('[x](/shop/products/1?redirect=evil)').filter(p => p.href).length, 0);
  assert.equal(parts('/shop/products/123abc').filter(p => p.href).length, 0);
});

test('processing, human handoff and closure have distinct status text', () => {
  assert.match(statusText('AI', 'WAITING'), /đang tìm/);
  assert.match(statusText('HUMAN', 'OPEN'), /nhân viên/);
  assert.equal(statusText('AI', 'CLOSED'), 'Đã kết thúc');
});

class Element {
  constructor(tagName) { this.tagName = tagName; this.children = []; this.handlers = {}; this.hidden = false; this.disabled = false; this.value = ''; this.textContent = ''; this.classList = { add() {}, remove() {} }; }
  addEventListener(name, callback) { this.handlers[name] = callback; }
  fire(name) { this.handlers[name]?.({ preventDefault() {} }); }
  querySelector() { return this.button ||= new Element(); }
  appendChild(child) { this.children.push(child); return child; }
  replaceChildren() { this.children = []; }
  setAttribute() {}
  focus() {}
}

test('turns existing Markdown product tables into labeled cards', () => {
  const parsed = blocks('Máy phù hợp:\n\n| Tên | RAM | Giá | Link |\n| --- | --- | ---: | --- |\n' +
    '| **ThinkPad** | 16GB | **19.990.000 ₫** | [Xem sản phẩm](/shop/products/12) |\n' +
    '| Dell | 32GB | 25.000.000 ₫ | /shop/products/13 |\n\nBạn thích máy nào?');
  assert.equal(parsed[1].type, 'cards');
  assert.deepEqual(parsed[1].headers, ['Tên', 'RAM', 'Giá', 'Link']);
  assert.equal(parsed[1].rows.length, 2);
  const doc = { createElement: tag => new Element(tag), createTextNode: text => ({ textContent: text }) };
  const rendered = renderContent(doc, '| Tên | RAM |\n| --- | --- |\n| **ThinkPad** | 16GB |', true);
  const card = rendered.children[0];
  assert.equal(card.tagName, 'article');
  assert.equal(card.children[0].children[0].tagName, 'strong');
  assert.equal(card.children[1].children[0].children[0].children[0].textContent, 'RAM');
  assert.equal(card.children[1].children[0].children[1].children[0].textContent, '16GB');
});

test('renders headings, lists and emphasis with safe DOM nodes', () => {
  const doc = { createElement: tag => new Element(tag), createTextNode: text => ({ textContent: text }) };
  const rendered = renderContent(doc, '### Gợi ý\n\n**ThinkPad**\n- RAM: **16GB**\n- [Xem máy](/shop/products/12)\n\n<img src=x onerror=alert(1)>', true);
  assert.equal(rendered.children[0].tagName, 'h3');
  assert.equal(rendered.children[1].children[0].tagName, 'strong');
  assert.equal(rendered.children[2].tagName, 'ul');
  assert.equal(rendered.children[2].children[1].children[0].href, '/shop/products/12');
  assert.equal(rendered.children[3].children[0].textContent, '<img src=x onerror=alert(1)>');
  assert.equal(blocks('3. Máy A\n4. Máy B')[0].start, 3);
});

test('ordinary pipes and escaped table separators remain readable text', () => {
  assert.equal(blocks('CPU | GPU')[0].type, 'paragraph');
  const parsed = blocks('Tên | Cấu hình\n--- | ---\nMáy A | CPU \\| GPU');
  assert.deepEqual(parsed[0].rows[0], ['Máy A', 'CPU | GPU']);
});
const drain = async () => { for (let i = 0; i < 8; i++) await new Promise(resolve => setImmediate(resolve)); };

function browser() {
  const nodes = Object.fromEntries(['chatFab', 'chatPanel', 'chatLog', 'chatStart', 'chatSend', 'chatText', 'chatState',
    'chatNotice', 'chatActions', 'chatHandoff', 'chatNew', 'chatClose', 'chatName', 'chatPhone'].map(id => [id, new Element()]));
  const storage = new Map();
  let snapshot = { mode: 'AI', status: 'OPEN', messages: [{ id: 1, sender: 'AI', content: 'Xin chào', time: '' }] };
  let failSend = false, interval;
  const sockets = [];
  const doc = { getElementById: id => nodes[id], querySelector: () => null,
    createElement: () => new Element(), createTextNode: text => ({ textContent: text }) };
  const window = { document: doc, location: { protocol: 'http:', host: 'localhost:8080' },
    sessionStorage: { setItem: (k, v) => storage.set(k, v), getItem: k => storage.get(k), removeItem: k => storage.delete(k) },
    setInterval: fn => { interval = fn; },
    WebSocket: class { constructor() { sockets.push(this); } close() {} },
    fetch: async (url, options) => {
      let body;
      if (url.includes('/state?')) body = structuredClone(snapshot);
      else if (url.endsWith('/start')) body = { token: 'session-token' };
      else if (url.endsWith('/send')) {
        if (failSend) throw new Error('Network unavailable');
        const message = { id: 2, sender: 'GUEST', content: new URLSearchParams(options.body).get('content'), time: '' };
        snapshot.messages.push(message); snapshot.status = 'WAITING'; body = message;
      } else if (url.endsWith('/handoff')) { snapshot.mode = 'HUMAN'; snapshot.status = 'OPEN'; body = { ok: true }; }
      else if (url.endsWith('/end')) { snapshot.status = 'CLOSED'; body = { ok: true }; }
      return { ok: true, status: 200, json: async () => body };
    }
  };
  vm.runInNewContext(fs.readFileSync(widgetPath, 'utf8'), { window, URLSearchParams, setTimeout: () => 0, clearTimeout() {} });
  return { nodes, sockets, storage, setSnapshot: value => { snapshot = value; }, failSend: () => { failSend = true; }, poll: () => interval() };
}

async function start(b) {
  b.nodes.chatFab.fire('click'); b.nodes.chatName.value = 'Khách'; b.nodes.chatStart.fire('submit'); await drain();
}

test('deduplicates history and socket recovery; SYSTEM note does not close an open session', async () => {
  const b = browser(); await start(b);
  assert.equal(b.nodes.chatLog.children.length, 1);
  b.sockets[0].onmessage({ data: JSON.stringify({ type: 'message' }) }); await drain();
  assert.equal(b.nodes.chatLog.children.length, 1);
  b.setSnapshot({ mode: 'HUMAN', status: 'OPEN', messages: [
    { id: 1, sender: 'AI', content: 'Xin chào' }, { id: 3, sender: 'SYSTEM', content: 'Đã chuyển nhân viên' }
  ] });
  b.poll(); await drain();
  assert.equal(b.nodes.chatLog.children.length, 2);
  assert.equal(b.nodes.chatSend.hidden, false);
  assert.equal(b.storage.get('lap_chat_token'), 'session-token');
  assert.match(b.nodes.chatState.textContent, /nhân viên/);
});

test('disables sending during AI work but handoff stays available', async () => {
  const b = browser(); await start(b);
  b.nodes.chatText.value = 'Laptop dưới 20 triệu'; b.nodes.chatSend.fire('submit'); await drain();
  assert.equal(b.nodes.chatText.disabled, true);
  assert.equal(b.nodes.chatHandoff.hidden, false);
  b.nodes.chatHandoff.fire('click'); await drain();
  assert.equal(b.nodes.chatText.disabled, false);
  assert.equal(b.nodes.chatHandoff.hidden, true);
  assert.equal(b.nodes.chatLog.children.length, 2);
});

test('network failure preserves unsent text and allows another send', async () => {
  const b = browser(); await start(b); b.failSend();
  b.nodes.chatText.value = 'Tin cần gửi'; b.nodes.chatSend.fire('submit'); await drain();
  assert.equal(b.nodes.chatText.value, 'Tin cần gửi');
  assert.equal(b.nodes.chatText.disabled, false);
  assert.equal(b.nodes.chatSend.hidden, false);
  assert.equal(b.nodes.chatNotice.hidden, false);
});

test('closed session can be replaced without reusing its token or transcript', async () => {
  const b = browser(); await start(b);
  b.setSnapshot({ mode: 'HUMAN', status: 'CLOSED', messages: [{ id: 1, sender: 'AI', content: 'Xin chào' }] });
  b.poll(); await drain(); assert.equal(b.nodes.chatSend.hidden, true);
  b.nodes.chatNew.fire('click');
  assert.equal(b.nodes.chatStart.hidden, false);
  assert.equal(b.storage.has('lap_chat_token'), false);
  assert.equal(b.nodes.chatLog.children.length, 0);
});
