const test = require('node:test');
const assert = require('node:assert/strict');
const vm = require('node:vm');
const fs = require('node:fs');
const path = require('node:path');
const source = fs.readFileSync(path.join(__dirname, '../../main/resources/static/js/internal-ai.js'), 'utf8');
class Element {
  constructor(tag = 'div') { this.tag = tag; this.children = []; this.handlers = {}; this.value = ''; this.dataset = {}; this.classList = { toggle() {} }; }
  addEventListener(event, fn) { this.handlers[event] = fn; }
  append(...nodes) { this.children.push(...nodes); }
  replaceChildren(...nodes) { this.children = nodes; }
  focus() {}
  querySelectorAll() { return []; }
  set innerHTML(_) { throw new Error('Unsafe HTML insertion'); }
}
function harness(snapshot, failSend = false) {
  const elements = Object.fromEntries(['internalAi', 'aiMessages', 'aiInput', 'aiSend', 'aiStatus', 'aiNew', 'aiForm', 'aiNotice'].map(id => [id, new Element()]));
  elements.internalAi.dataset.base = '/admin/ai';
  const calls = [], storage = new Map([['lap_internal_ai:8084:/admin/ai', snapshot.id]]);
  const context = {
    document: { getElementById: id => elements[id], querySelector: () => ({ content: 'csrf' }), createElement: tag => new Element(tag), createDocumentFragment: () => new Element('fragment') },
    location: { port: '8084' }, sessionStorage: { getItem: key => storage.get(key), setItem: (k, v) => storage.set(k, v), removeItem: k => storage.delete(k) },
    crypto: { randomUUID: () => 'request-0001' }, window: { addEventListener() {} }, setTimeout() {}, clearTimeout() {},
    fetch: async (url, options) => {
      calls.push({ url, options });
      if (failSend && url.endsWith('/messages')) throw new Error('Mất kết nối');
      return { ok: true, redirected: false, headers: { get: () => 'application/json' }, json: async () => snapshot };
    }
  };
  vm.runInNewContext(source, context);
  return { elements, calls };
}
const flush = () => new Promise(resolve => setImmediate(resolve));
function walk(element) { return [element, ...element.children.flatMap(walk)]; }
test('renders database strings as text and rejects unsafe links', async () => {
  const snapshot = { id: 'fake-id', status: 'OPEN', notice: 'temporary', messages: [{ sender: 'AI', result: {
    title: '<script>unsafe</script>', summary: '<img onerror=evil()>', columns: ['Sản phẩm'], total: 2, page: 0, checkedAt: 'now',
    rows: [{ cells: ['<svg onload=evil()>'], href: 'javascript:evil()' }, { cells: ['Máy giả'], href: '/admin/reports' }]
  } }] };
  const { elements } = harness(snapshot); await flush();
  const nodes = walk(elements.aiMessages);
  assert.ok(nodes.some(n => n.textContent === '<svg onload=evil()>'));
  assert.equal(nodes.filter(n => n.tag === 'a').length, 1);
  assert.equal(nodes.find(n => n.tag === 'a').href, '/admin/reports');
});
test('retains draft on network failure and reuses request ID on retry', async () => {
  const snapshot = { id: 'fake-id', status: 'OPEN', notice: 'temporary', messages: [] };
  const { elements, calls } = harness(snapshot, true); await flush();
  elements.aiInput.value = 'Tra máy thử nghiệm';
  await elements.aiForm.handlers.submit({ preventDefault() {} });
  await elements.aiForm.handlers.submit({ preventDefault() {} });
  assert.equal(elements.aiInput.value, 'Tra máy thử nghiệm');
  const sends = calls.filter(c => c.url.endsWith('/messages'));
  assert.equal(sends.length, 2);
  assert.equal(JSON.parse(sends[0].options.body).requestId, JSON.parse(sends[1].options.body).requestId);
});
