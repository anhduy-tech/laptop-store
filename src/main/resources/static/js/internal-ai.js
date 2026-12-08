(() => {
  'use strict';
  const root = document.getElementById('internalAi');
  if (!root) return;
  const base = root.dataset.base, messages = document.getElementById('aiMessages');
  const input = document.getElementById('aiInput'), send = document.getElementById('aiSend');
  const status = document.getElementById('aiStatus'), newButton = document.getElementById('aiNew');
  const storageKey = `lap_internal_ai:${location.port}:${base}`;
  let conversation = null, pending = false, poll = null, generation = 0, request = null, lastCount = -1;
  const csrf = document.querySelector('meta[name="_csrf"]')?.content;
  const csrfHeader = document.querySelector('meta[name="_csrf_header"]')?.content || 'X-CSRF-TOKEN';
  const el = (tag, text, cls) => {
    const node = document.createElement(tag);
    if (text != null) node.textContent = text;
    if (cls) node.className = cls;
    return node;
  };
  function saved() { try { return sessionStorage.getItem(storageKey); } catch (_) { return null; } }
  function remember(id) { try { id ? sessionStorage.setItem(storageKey, id) : sessionStorage.removeItem(storageKey); } catch (_) {} }
  function show(text, error = false) { status.textContent = text; status.classList.toggle('is-error', error); }
  async function api(path, body) {
    const response = await fetch(base + path, {
      method: body === undefined ? 'GET' : 'POST', credentials: 'same-origin',
      headers: { 'Accept': 'application/json', ...(body === undefined ? {} : { 'Content-Type': 'application/json', [csrfHeader]: csrf }) },
      body: body === undefined ? undefined : JSON.stringify(body)
    });
    if (response.redirected || !(response.headers.get('Content-Type') || '').includes('application/json')) {
      const error = new Error('Phiên đăng nhập đã hết. Vui lòng đăng nhập lại.'); error.expired = true; throw error;
    }
    const data = await response.json();
    if (!response.ok) { const error = new Error(data.message || 'Chưa thực hiện được yêu cầu.'); error.status = response.status; throw error; }
    return data;
  }
  function render(snapshot) {
    conversation = snapshot.id; remember(conversation); pending = snapshot.status === 'WAITING'; send.disabled = pending;
    document.getElementById('aiNotice').textContent = snapshot.notice;
    show(pending ? 'Đang phân tích câu hỏi và tra cứu dữ liệu…' : '');
    if (lastCount !== snapshot.messages.length) {
      const fragment = document.createDocumentFragment();
      if (!snapshot.messages.length) fragment.append(el('p', 'Bạn muốn kiểm tra thông tin gì? Hãy hỏi bằng cách nói tự nhiên; tôi sẽ tra dữ liệu trong phạm vi quyền của bạn.', 'internal-ai-message'));
      for (const message of snapshot.messages) {
        const article = el('article', null, `internal-ai-message${message.sender === 'USER' ? ' is-user' : ''}`);
        article.append(el('strong', message.sender === 'USER' ? 'BẠN' : 'TRỢ LÝ AI'));
        if (message.content) article.append(el('p', message.content));
        if (message.result) {
          const result = message.result;
          article.append(el('h2', result.title), el('p', result.summary));
          if (result.rows.length) {
            const wrap = el('div', null, 'internal-ai-table-wrap'), table = el('table', null, 'internal-ai-table');
            const head = el('thead'), tr = el('tr');
            for (const name of ['#', ...result.columns, '']) tr.append(el('th', name));
            head.append(tr); table.append(head);
            const body = el('tbody');
            result.rows.forEach((row, index) => {
              const line = el('tr'); line.append(el('td', index + 1));
              row.cells.forEach(cell => line.append(el('td', cell)));
              const cell = el('td');
              if (typeof row.href === 'string' && /^\/(?:admin|staff\/(?:sales|warehouse))\/[A-Za-z0-9/?=&%._-]+$/.test(row.href)) {
                const link = el('a', 'Xem chi tiết'); link.href = row.href; cell.append(link);
              }
              line.append(cell); body.append(line);
            });
            table.append(body); wrap.append(table); article.append(wrap);
          }
          article.append(el('p', `${result.total} dòng phù hợp · Trang ${result.page + 1} · Tra lúc ${result.checkedAt}`, 'internal-ai-meta'));
          if ((result.page + 1) * 20 < result.total) article.append(el('p', 'Bạn có thể hỏi “xem tiếp” để xem trang sau.', 'internal-ai-meta'));
        }
        fragment.append(article);
      }
      messages.replaceChildren(fragment); messages.scrollTop = messages.scrollHeight; lastCount = snapshot.messages.length;
    }
    clearTimeout(poll); if (pending) schedule();
  }
  function schedule() {
    const current = generation;
    poll = setTimeout(async () => {
      try { const snapshot = await api(`/conversations/${conversation}`); if (current === generation) render(snapshot); }
      catch (error) {
        if (current !== generation) return;
        show(error.message, true);
        if (error.expired || error.status === 403 || error.status === 404) {
          pending = false; send.disabled = false; remember(null); conversation = null;
        } else schedule();
      }
    }, 1500);
  }
  async function start() { const snapshot = await api('/conversations', {}); lastCount = -1; render(snapshot); }
  document.getElementById('aiForm').addEventListener('submit', async event => {
    event.preventDefault(); const text = input.value.trim(); if (!text || pending) return;
    if (!request || request.content !== text) request = { requestId: crypto.randomUUID(), content: text };
    const current = generation; pending = true; send.disabled = true; show('Đang gửi câu hỏi…');
    try {
      if (!conversation) await start();
      pending = true; send.disabled = true;
      const snapshot = await api(`/conversations/${conversation}/messages`, request);
      if (current !== generation) return;
      input.value = ''; request = null; render(snapshot);
    } catch (error) {
      if (current !== generation) return;
      pending = false; send.disabled = false; show(error.message, true);
      if (error.status === 404 || error.expired) { conversation = null; remember(null); }
    }
  });
  input.addEventListener('keydown', event => {
    if (event.key === 'Enter' && !event.shiftKey && !event.isComposing) { event.preventDefault(); document.getElementById('aiForm').requestSubmit(); }
  });
  root.querySelectorAll('[data-question]').forEach(button => button.addEventListener('click', () => { input.value = button.dataset.question; input.focus(); }));
  newButton.addEventListener('click', async () => {
    newButton.disabled = true; generation++; clearTimeout(poll);
    try {
      if (conversation) { try { await api(`/conversations/${conversation}/end`, {}); } catch (error) { if (error.status !== 404) throw error; } }
      conversation = null; remember(null); request = null; pending = false; lastCount = -1;
      await start(); input.focus();
    } catch (error) { show(error.message, true); }
    finally { newButton.disabled = false; }
  });
  (async () => {
    const id = saved();
    try {
      if (id) { try { render(await api(`/conversations/${id}`)); return; } catch (error) { if (error.status !== 404 && error.status !== 403) throw error; remember(null); } }
      await start();
    } catch (error) { show(error.message, true); }
  })();
  window.addEventListener('pagehide', () => { generation++; clearTimeout(poll); });
})();
