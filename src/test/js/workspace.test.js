// Chạy: node src/test/js/workspace.test.js
const fs = require('fs');
const vm = require('vm');
const assert = require('assert');
const path = require('path');

const context = { URL };
context.globalThis = context;
vm.createContext(context);
vm.runInContext(
  fs.readFileSync(path.join(__dirname, '../../main/resources/static/js/workspace.js'), 'utf8'),
  context
);

const state = context.WorkspaceState;
const base = 'http://localhost:8083/staff/warehouse/products';

assert.strictEqual(state.pageKey('/staff/warehouse/products?brand=Acer&page=1#table', base), '/staff/warehouse/products?brand=Acer&page=1');
assert.strictEqual(
  state.pageKey('/staff/warehouse/products?page=1&brand=Acer', base),
  state.pageKey('/staff/warehouse/products?brand=Acer&page=1', base)
);
assert.notStrictEqual(
  state.pageKey('/staff/warehouse/products?page=1', base),
  state.pageKey('/staff/warehouse/products?page=2', base)
);

const textField = { tagName: 'INPUT', type: 'search', id: 'advancedSearch', name: '', dataset: { stateKey: 'table-search' } };
assert.strictEqual(state.controlKey(textField, 3, 1), 'input:search:table-search:1');
assert.strictEqual(state.isSensitive({ type: 'password', name: 'login' }), true);
assert.strictEqual(state.isSensitive({ type: 'text', name: 'newPassword' }), true);
assert.strictEqual(state.isSensitive({ type: 'search', name: 'product' }), false);
assert.strictEqual(state.isRestorable({ closest: () => null }), true);
assert.strictEqual(state.isRestorable({ closest: (selector) => selector.includes('form.filter-bar[method="get"]') }), false);
assert.strictEqual(state.isRestorable({ closest: (selector) => selector.includes('.smart-filter') }), false);

const templatesRoot = path.join(__dirname, '../../main/resources/templates');
function htmlFiles(directory) {
  return fs.readdirSync(directory, { withFileTypes: true }).flatMap((entry) => {
    const fullPath = path.join(directory, entry.name);
    return entry.isDirectory() ? htmlFiles(fullPath) : entry.name.endsWith('.html') ? [fullPath] : [];
  });
}
for (const file of htmlFiles(templatesRoot)) {
  const html = fs.readFileSync(file, 'utf8');
  for (const [, options] of html.matchAll(/<select\b[^>]*\bname="status"[^>]*>([\s\S]*?)<\/select>/g)) {
    const firstOption = /<option\b([^>]*)>/i.exec(options);
    assert.ok(firstOption, `${file} status selector should have an initial option`);
    assert.match(firstOption[1], /\bvalue=""/, `${file} status selector should start unfiltered`);
  }
}

console.log('OK all workspace state tests passed');
