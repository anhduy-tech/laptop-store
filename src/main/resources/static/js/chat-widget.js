/* Guest chat: REST writes, WebSocket notifications, authoritative snapshot recovery. */
(function (root) {
  'use strict';
  function statusText(mode, status) {
    if (status === 'CLOSED') return 'Đã kết thúc';
    if (status === 'WAITING') return 'AI đang tìm sản phẩm và trả lời…';
    return mode === 'AI' ? 'Trợ lý AI · Có thể gặp nhân viên' : 'Đang chat với nhân viên';
  }
  function parts(content) {
    // Only relative links to real product routes are made clickable. Everything else remains text.
    var out = [], re = /\[([^\]\n]{1,100})\]\((\/shop\/products\/[1-9]\d*)\)|(\/shop\/products\/[1-9]\d*)(?![\w/?#])/g;
    var last = 0, m;
    while ((m = re.exec(content))) {
      if (m.index > last) out.push({ text: content.slice(last, m.index) });
      out.push({ text: m[1] || 'Xem sản phẩm', href: m[2] || m[3] }); last = re.lastIndex;
    }
    if (last < content.length) out.push({ text: content.slice(last) });
    return out;
  }
  function tableCells(line) {
    return line.trim().replace(/^\|/, '').replace(/\|$/, '').split(/(?<!\\)\|/).map(function (s) { return s.trim().replace(/\\\|/g, '|'); });
  }
  function blocks(content) {
    var lines = String(content || '').replace(/\r\n?/g, '\n').split('\n'), result = [], i = 0;
    function tableAt(index) {
      if (!lines[index] || !lines[index].includes('|') || !lines[index + 1]) return false;
      var cells = tableCells(lines[index + 1]);
      return cells.length > 1 && cells.length === tableCells(lines[index]).length && cells.every(function (c) { return /^:?-{3,}:?$/.test(c); });
    }
    function listItem(line) { return /^\s*([-*+]|\d+[.)])\s+(.+)$/.exec(line); }
    while (i < lines.length) {
      if (!lines[i].trim()) { i++; continue; }
      if (tableAt(i)) {
        var headers = tableCells(lines[i]), rows = []; i += 2;
        while (i < lines.length && lines[i].includes('|') && tableCells(lines[i]).length === headers.length) rows.push(tableCells(lines[i++]));
        result.push({ type: 'cards', headers: headers, rows: rows }); continue;
      }
      var heading = /^\s{0,3}#{1,6}\s+(.+?)\s*#*\s*$/.exec(lines[i]);
      if (heading) { result.push({ type: 'heading', text: heading[1] }); i++; continue; }
      var item = listItem(lines[i]);
      if (item) {
        var ordered = /^\d/.test(item[1]), items = [], startNumber = ordered ? parseInt(item[1], 10) : null;
        while (i < lines.length && (item = listItem(lines[i])) && /^\d/.test(item[1]) === ordered) { items.push(item[2]); i++; }
        result.push({ type: 'list', ordered: ordered, start: startNumber, items: items }); continue;
      }
      if (/^\s*([-*_])(?:\s*\1){2,}\s*$/.test(lines[i])) { i++; continue; }
      var paragraph = [lines[i++]];
      while (i < lines.length && lines[i].trim() && !tableAt(i) && !listItem(lines[i]) && !/^\s{0,3}#{1,6}\s+/.test(lines[i])) paragraph.push(lines[i++]);
      result.push({ type: 'paragraph', text: paragraph.join('\n') });
    }
    return result;
  }
  function appendInline(doc, parent, text) {
    parts(text).forEach(function (part) {
      var target = parent;
      if (part.href) { target = doc.createElement('a'); target.href = part.href; parent.appendChild(target); }
      var re = /\*\*([^*\n]+)\*\*|__([^_\n]+)__|`([^`\n]+)`/g, last = 0, m;
      while ((m = re.exec(part.text))) {
        if (m.index > last) target.appendChild(doc.createTextNode(part.text.slice(last, m.index)));
        var node = doc.createElement(m[3] ? 'code' : 'strong'); node.textContent = m[1] || m[2] || m[3]; target.appendChild(node);
        last = re.lastIndex;
      }
      if (last < part.text.length) target.appendChild(doc.createTextNode(part.text.slice(last)));
    });
  }
  function renderContent(doc, content, formatted) {
    var container = doc.createElement('div'); container.className = 'chat-message';
    (formatted ? blocks(content) : [{ type: 'paragraph', text: content }]).forEach(function (block) {
      if (block.type === 'cards') {
        block.rows.forEach(function (cells) {
          var card = doc.createElement('article'); card.className = 'chat-product-card';
          var title = doc.createElement('h3'); appendInline(doc, title, cells[0]); card.appendChild(title);
          var details = doc.createElement('dl');
          cells.slice(1).forEach(function (value, index) {
            if (!value || value === '-') return;
            var field = doc.createElement('div'), label = doc.createElement('dt'), description = doc.createElement('dd');
            appendInline(doc, label, block.headers[index + 1]); appendInline(doc, description, value);
            field.appendChild(label); field.appendChild(description); details.appendChild(field);
          });
          card.appendChild(details); container.appendChild(card);
        });
      } else if (block.type === 'list') {
        var list = doc.createElement(block.ordered ? 'ol' : 'ul');
        if (block.ordered) list.setAttribute('start', block.start);
        block.items.forEach(function (text) { var li = doc.createElement('li'); appendInline(doc, li, text); list.appendChild(li); });
        container.appendChild(list);
      } else {
        var node = doc.createElement(block.type === 'heading' ? 'h3' : 'p');
        if (formatted) appendInline(doc, node, block.text); else node.textContent = block.text;
        container.appendChild(node);
      }
    });
    return container;
  }
  if (typeof module !== 'undefined' && module.exports) {
    module.exports = { parts: parts, statusText: statusText, blocks: blocks, renderContent: renderContent }; return;
  }
  var doc = root.document;
  if (!doc || !doc.getElementById('chatFab')) return;
  var $ = function (id) { return doc.getElementById(id); };
  var fab = $('chatFab'), panel = $('chatPanel'), log = $('chatLog'), start = $('chatStart'), send = $('chatSend');
  var input = $('chatText'), state = $('chatState'), notice = $('chatNotice'), actions = $('chatActions');
  var handoff = $('chatHandoff'), newChat = $('chatNew'), KEY = 'lap_chat_token';
  var token = null, ws = null, timer = null, retry = 0, generation = 0, mode = 'HUMAN', status = 'OPEN';
  var seen = new Set(), posting = false, syncing = false, syncAgain = false, ready = false;
  function saved(value) { try { if (value) root.sessionStorage.setItem(KEY, value); else root.sessionStorage.removeItem(KEY); } catch (_) {} }
  function error(text) { notice.textContent = text || ''; notice.hidden = !text; }
  function controls() {
    start.hidden = !!token; log.hidden = !token; actions.hidden = !token;
    send.hidden = !token || status === 'CLOSED';
    input.disabled = !ready || posting || status === 'WAITING';
    send.querySelector('button').disabled = input.disabled;
    handoff.hidden = mode !== 'AI' || status === 'CLOSED';
    newChat.hidden = false;
    state.textContent = token ? statusText(mode, status) : 'Chào bạn!';
  }
  function add(message) {
    if (message.id != null && seen.has(String(message.id))) return;
    if (message.id != null) seen.add(String(message.id));
    var row = doc.createElement('div');
    row.className = message.sender === 'SYSTEM' ? 'chat-note' : 'bubble ' +
      (message.sender === 'GUEST' ? 'bubble-staff' : message.sender === 'AI' ? 'bubble-ai' : 'bubble-guest');
    row.appendChild(renderContent(doc, message.content || '', message.sender === 'AI'));
    if (message.time && message.sender !== 'SYSTEM') {
      var time = doc.createElement('p'); time.className = 'chat-time';
      time.textContent = (message.sender === 'AI' ? 'AI · ' : message.sender === 'STAFF' ? 'Nhân viên · ' : '') + message.time;
      row.appendChild(time);
    }
    log.appendChild(row); log.scrollTop = log.scrollHeight;
  }
  function stopSocket() { clearTimeout(timer); timer = null; if (ws) { ws.onclose = null; ws.close(); ws = null; } }
  function reset() {
    generation++; stopSocket(); token = null; saved(null); seen.clear(); log.replaceChildren();
    posting = false; syncing = false; syncAgain = false; ready = false; mode = 'HUMAN'; status = 'OPEN';
    error(''); controls(); $('chatName').focus();
  }
  function post(path, data) {
    var csrf = (doc.querySelector('meta[name=_csrf]') || {}).content || '';
    var header = (doc.querySelector('meta[name=_csrf_header]') || {}).content || 'X-CSRF-TOKEN';
    var headers = { 'Content-Type': 'application/x-www-form-urlencoded' }; headers[header] = csrf;
    return root.fetch(path, { method: 'POST', headers: headers, body: new URLSearchParams(data) }).then(function (r) {
      return r.json().catch(function () { return {}; }).then(function (body) {
        if (!r.ok) throw new Error(body.message || 'Yêu cầu chưa thực hiện được. Vui lòng thử lại.');
        return body;
      });
    });
  }
  function sync() {
    if (!token) return Promise.resolve();
    if (syncing) { syncAgain = true; return Promise.resolve(); }
    syncing = true; var version = generation, current = token;
    return root.fetch('/shop/chat/state?token=' + encodeURIComponent(current), { cache: 'no-store' }).then(function (r) {
      if (version !== generation) return null;
      if (r.status === 404) { reset(); error('Phiên cũ không còn tồn tại. Bạn hãy bắt đầu cuộc trò chuyện mới.'); return null; }
      if (!r.ok) throw new Error('Chưa tải được hội thoại. Hệ thống sẽ thử kết nối lại.');
      return r.json();
    }).then(function (snapshot) {
      if (!snapshot || version !== generation) return;
      snapshot.messages.forEach(add); mode = snapshot.mode; status = snapshot.status; ready = true;
      controls();
      if (status === 'CLOSED') stopSocket();
    }).catch(function (e) { if (version === generation) error(e.message || 'Mất kết nối. Hệ thống sẽ thử lại.'); })
      .finally(function () {
        if (version !== generation) return;
        syncing = false;
        if (syncAgain) { syncAgain = false; sync(); }
      });
  }
  function connect() {
    if (!token || status === 'CLOSED' || ws) return;
    var version = generation;
    ws = new root.WebSocket((root.location.protocol === 'https:' ? 'wss://' : 'ws://') + root.location.host + '/ws/chat?token=' + encodeURIComponent(token));
    ws.onopen = function () { if (version === generation) { retry = 0; sync(); } };
    ws.onmessage = function (e) {
      if (version !== generation) return;
      try { var m = JSON.parse(e.data); if (m.type === 'message' || m.type === 'state') sync(); } catch (_) {}
    };
    ws.onclose = function (e) {
      ws = null;
      if (version !== generation || status === 'CLOSED') return;
      if (e.code === 1008) { ready = false; controls(); sync(); return; }
      timer = setTimeout(connect, Math.min(15000, 1000 * Math.pow(2, retry++)));
    };
  }
  fab.addEventListener('click', function () {
    panel.hidden = false; fab.setAttribute('aria-expanded', 'true'); fab.classList.add('chat-fab-hidden');
    if (!token) { try { token = root.sessionStorage.getItem(KEY); } catch (_) {} }
    controls(); if (token) { sync().then(connect); } else $('chatName').focus();
  });
  $('chatClose').addEventListener('click', function () { panel.hidden = true; fab.setAttribute('aria-expanded', 'false'); fab.classList.remove('chat-fab-hidden'); });
  start.addEventListener('submit', function (e) {
    e.preventDefault(); if (posting) return; posting = true; error('');
    var button = start.querySelector('button'); button.disabled = true;
    post('/shop/chat/start', { name: $('chatName').value, phone: $('chatPhone').value }).then(function (body) {
      generation++; token = body.token; saved(token); status = 'OPEN'; ready = false; seen.clear(); log.replaceChildren();
      controls(); return sync().then(connect);
    }).catch(function (e) { error(e.message); }).finally(function () { posting = false; button.disabled = false; controls(); });
  });
  send.addEventListener('submit', function (e) {
    e.preventDefault(); var text = input.value.trim();
    if (!text || !token || posting || !ready || status === 'WAITING' || status === 'CLOSED') return;
    posting = true; controls(); error(''); var version = generation;
    post('/shop/chat/send', { token: token, content: text }).then(function (message) {
      if (version !== generation) return;
      input.value = ''; add(message); if (mode === 'AI') status = 'WAITING'; return sync();
    }).catch(function (e) { if (version === generation) error(e.message); })
      .finally(function () { if (version === generation) { posting = false; controls(); if (!input.disabled) input.focus(); } });
  });
  handoff.addEventListener('click', function () {
    if (!token || handoff.disabled) return;
    handoff.disabled = true; error(''); var version = generation;
    post('/shop/chat/handoff', { token: token }).then(function () { if (version === generation) return sync(); })
      .catch(function (e) { if (version === generation) error(e.message); }).finally(function () { handoff.disabled = false; });
  });
  newChat.addEventListener('click', function () {
    if (!token || status === 'CLOSED') { reset(); return; }
    newChat.disabled = true;
    post('/shop/chat/end', { token: token }).then(reset).catch(function (e) { error(e.message); })
      .finally(function () { newChat.disabled = false; });
  });
  root.setInterval(function () { if (token && (!panel.hidden || status === 'WAITING') && status !== 'CLOSED') sync(); }, 4000);
  controls();
})(typeof window !== 'undefined' ? window : globalThis);
