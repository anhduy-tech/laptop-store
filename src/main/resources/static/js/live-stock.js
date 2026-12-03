/* Cập nhật số tồn / đang giữ theo thời gian thực.
   Ô cần cập nhật khai báo bằng thuộc tính:
     data-stock-variant="ID"  data-stock-branch="ID"(tuỳ chọn)  data-stock-field="onHand|held|available|totalOnHand|totalHeld"
   Trường total* cộng mọi chi nhánh nên không cần data-stock-branch. Mỗi tin cũng phát sự kiện
   document 'lapstore:stock' (detail = tin) cho script khác (vd. pos.js). Nạp bằng:
     <script th:src="@{/js/live-stock.js}" data-ws="/staff/warehouse/ws/stock"></script> */
(function () {
  var self = document.currentScript;
  var path = self && self.getAttribute('data-ws');
  if (!path || !('WebSocket' in window)) return;

  var retry = 0, ws, closedByPage = false;
  var badge = document.querySelector('[data-live-indicator]');

  function status(on) {
    if (!badge) return;
    badge.classList.toggle('is-live', on);
    badge.textContent = on ? 'Trực tiếp' : 'Mất kết nối…';
  }

  function flash(el) {
    el.classList.remove('live-flash');
    void el.offsetWidth; // chạy lại animation
    el.classList.add('live-flash');
  }

  function apply(m) {
    document.querySelectorAll('[data-stock-variant="' + m.variantId + '"]').forEach(function (el) {
      var field = el.getAttribute('data-stock-field');
      if (!field || m[field] === undefined) return;
      if (field.indexOf('total') !== 0 && String(el.getAttribute('data-stock-branch')) !== String(m.branchId)) return;
      var text = String(m[field]);
      if (el.textContent !== text) { el.textContent = text; flash(el); }
    });
    document.dispatchEvent(new CustomEvent('lapstore:stock', { detail: m }));
  }

  function connect() {
    ws = new WebSocket((location.protocol === 'https:' ? 'wss://' : 'ws://') + location.host + path);
    ws.onopen = function () { retry = 0; status(true); };
    ws.onmessage = function (e) {
      try { var m = JSON.parse(e.data); if (m.type === 'stock') apply(m); } catch (x) { /* bỏ tin lỗi */ }
    };
    ws.onclose = function () {
      status(false);
      if (!closedByPage) setTimeout(connect, Math.min(15000, 1000 * Math.pow(2, retry++)));
    };
  }
  window.addEventListener('beforeunload', function () { closedByPage = true; if (ws) ws.close(); });
  connect();
})();
