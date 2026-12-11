/* Lapstore – JS nhỏ, không phụ thuộc thư viện */
(function () {
  const vnd = (n) => new Intl.NumberFormat('vi-VN').format(n) + ' ₫';
  const actionIcons = {
    add: 'M12 5v14M5 12h14',
    edit: 'M12 20h9M16.5 3.5a2.12 2.12 0 013 3L8 18l-4 1 1-4 11.5-11.5z',
    delete: 'M3 6h18M8 6V4h8v2m-11 0 1 14h12l1-14M10 10v6m4-6v6',
    open: 'M14 3h7v7m0-7L10 14M19 13v6a2 2 0 01-2 2H5a2 2 0 01-2-2V7a2 2 0 012-2h6',
  };
  const normalized = (text) => text.normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd').replace(/Đ/g, 'D').toLowerCase().replace(/\s+/g, ' ').trim();
  const MAX_HYDRATE_PAGES = 60;

  function classifyFilterType(headerText) {
    const header = normalized(headerText || '');
    if (/(ngay|date|time|thoi gian|luc|at)$/.test(header) || /ngay|date|time|thoi gian/.test(header)) return 'date';
    if (/\b(tien|gia|tong|amount|revenue|profit|cost|so don|so may|so san pham|so bien the|ton|giu|kha dung|quantity|phi|lai|da dung|dang giu|gioi han|thieu|du|du kien|da dem|chenh lech)\b/.test(header)) return 'amount';
    return /(trang thai|tinh trang|status|ket qua)/.test(header) ? 'select' : 'text';
  }

  function parseNumber(value) {
    const raw = String(value || '').split('/')[0];
    const text = raw.replace(/[^\d,.-]/g, '');
    if (!text) return NaN;
    if (text.includes('.') && text.includes(',')) {
      return Number(text.lastIndexOf(',') > text.lastIndexOf('.') ? text.replace(/\./g, '').replace(',', '.') : text.replace(/,/g, ''));
    }
    return Number(text.replace(/[.,](?=\d{3}(?:\D|$))/g, '').replace(',', '.'));
  }

  function parseDate(value) {
    const text = String(value || '').trim();
    const local = text.match(/(\d{1,2})\/(\d{1,2})\/(\d{4})(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?)?/);
    if (local) return new Date(+local[3], +local[2] - 1, +local[1], +(local[4] || 0), +(local[5] || 0), +(local[6] || 0));
    const iso = text.match(/(\d{4})-(\d{2})-(\d{2})(?:[T\s](\d{1,2}):(\d{2})(?::(\d{2}))?)?/);
    if (iso) return new Date(+iso[1], +iso[2] - 1, +iso[3], +(iso[4] || 0), +(iso[5] || 0), +(iso[6] || 0));
    const parsed = new Date(text);
    return Number.isNaN(parsed.getTime()) ? null : parsed;
  }

  function cellText(cell) {
    if (!cell) return '';
    const inputs = cell.querySelectorAll('input:not([type="hidden"]):not([type="submit"]):not([type="button"]):not([type="checkbox"]):not([type="radio"])');
    if (inputs.length) {
      return Array.from(inputs).map((input) => input.value || '').join(' ').trim();
    }
    return cell.textContent.trim();
  }

  function cellBadgeText(cell) {
    if (!cell) return '';
    const badge = cell.querySelector('.badge');
    if (badge) return badge.textContent.trim();
    return cellText(cell);
  }

  function rowSearchText(row) {
    return Array.from(row.cells || [])
      .filter((cell) => !cell.classList.contains('table-serial-number'))
      .map((cell) => cellText(cell))
      .join(' ');
  }

  window.LapSmartTableUtils = {
    normalized,
    classifyFilterType,
    parseNumber,
    parseDate
  };

  function toast(message, kind, timeout) {
    let host = document.getElementById('toasts');
    if (!host) {
      host = document.createElement('div');
      host.id = 'toasts';
      host.className = 'toasts';
      host.setAttribute('aria-live', 'polite');
      document.body.appendChild(host);
    }
    const item = document.createElement('div');
    item.className = 'toast toast-' + (kind || 'success');
    item.setAttribute('role', kind === 'error' ? 'alert' : 'status');
    const text = document.createElement('span');
    text.className = 'toast-message';
    text.textContent = message;
    const close = document.createElement('button');
    close.className = 'toast-close';
    close.type = 'button';
    close.setAttribute('aria-label', 'Đóng thông báo');
    close.textContent = '×';
    close.addEventListener('click', () => dismiss());
    item.append(text, close);
    host.appendChild(item);
    const dismiss = () => {
      if (!item.isConnected) return;
      item.classList.add('toast-leave');
      window.setTimeout(() => item.remove(), 180);
    };
    window.setTimeout(dismiss, timeout || (kind === 'error' ? 8000 : 5000));
    return dismiss;
  }

  window.LapToast = toast;

  function confirmAction(message, title) {
    let dialog = document.getElementById('confirmDialog');
    if (!dialog) {
      dialog = document.createElement('dialog');
      dialog.id = 'confirmDialog';
      dialog.className = 'confirm-dialog';
      dialog.innerHTML = '<form method="dialog" class="confirm-dialog-body"><span class="confirm-icon">!</span><h2 id="confirmTitle"></h2><p id="confirmMessage"></p><div class="confirm-actions"><button value="cancel" class="btn-secondary">Hủy</button><button value="confirm" class="btn-primary">Tiếp tục</button></div></form>';
      document.body.appendChild(dialog);
    }
    const heading = dialog.querySelector('#confirmTitle');
    const copy = dialog.querySelector('#confirmMessage');
    if (heading) heading.textContent = title || 'Xác nhận thao tác';
    if (copy) copy.textContent = message;
    return new Promise((resolve) => {
      dialog.addEventListener('close', () => resolve(dialog.returnValue === 'confirm'), { once: true });
      dialog.showModal();
      const cancel = dialog.querySelector('[value="cancel"]');
      if (cancel) cancel.focus();
    });
  }

  window.LapConfirm = confirmAction;

  function initializeTheme() {
    const root = document.documentElement;
    const updateControls = (dark) => {
      document.querySelectorAll('[data-act="toggleTheme"]').forEach((button) => {
        const label = dark ? 'Giao diện sáng' : 'Giao diện tối';
        button.title = label;
        button.setAttribute('aria-label', label);
        const span = button.querySelector('.theme-label');
        if (span) span.textContent = label;
        const path = button.querySelector('svg path');
        if (path) path.setAttribute('d', dark
          ? 'M12 3v2m0 14v2m9-9h-2M5 12H3m15.36 6.36-1.42-1.42M7.06 7.06 5.64 5.64m12.72 0-1.42 1.42M7.06 16.94l-1.42 1.42M16 12a4 4 0 11-8 0 4 4 0 018 0z'
          : 'M20.9 13A9 9 0 1111 3.1 7 7 0 0020.9 13z');
      });
    };
    // Áp theme lên trang này; nếu đây là trang chứa các tab (iframe cùng origin) thì áp luôn lên từng tab đang mở,
    // kể cả tab đang ẩn, để không phải tải lại hay đóng tab thủ công.
    const applyTheme = (theme) => {
      root.dataset.theme = theme;
      updateControls(theme === 'dark');
      document.querySelectorAll('iframe').forEach((frame) => {
        try { frame.contentDocument.documentElement.dataset.theme = theme; } catch (e) { /* iframe khác origin: bỏ qua */ }
      });
    };
    document.addEventListener('click', (event) => {
      const toggle = event.target.closest('[data-act="toggleTheme"]');
      if (!toggle) return;
      const theme = root.dataset.theme !== 'dark' ? 'dark' : 'light';
      document.cookie = 'lap_theme=' + theme + '; Path=/; Max-Age=31536000; SameSite=Lax';
      try { localStorage.setItem('lap_theme', theme); } catch (e) { /* storage may be disabled */ }
      applyTheme(theme);
    });
    // Phương án dự phòng: đổi theme ở cửa sổ/tab trình duyệt khác (hoặc ở khung cha) thì trang này tự cập nhật theo.
    window.addEventListener('storage', (event) => {
      if (event.key !== 'lap_theme' || (event.newValue !== 'dark' && event.newValue !== 'light')) return;
      if (root.dataset.theme !== event.newValue) applyTheme(event.newValue);
    });
    // Tab mới nạp xong sau khi đã đổi theme: đồng bộ lại theo theme hiện tại của khung cha.
    document.addEventListener('load', (event) => {
      const frame = event.target;
      if (!(frame instanceof HTMLIFrameElement)) return;
      try { frame.contentDocument.documentElement.dataset.theme = root.dataset.theme; } catch (e) { /* bỏ qua */ }
    }, true);
    updateControls(root.dataset.theme === 'dark');
  }

  function initializeFlashToasts() {
    document.querySelectorAll('.alert[role="status"], .alert[role="alert"]').forEach((alert) => {
      const message = alert.textContent.trim();
      if (!message) return;
      const kind = alert.classList.contains('alert-error') || alert.getAttribute('role') === 'alert' ? 'error' : 'success';
      if (kind === 'error') document.documentElement.dataset.flashError = '1';
      alert.remove();
      toast(message, kind);
    });
  }

  function initializeActionIcons() {
    const nodes = document.querySelectorAll('button, a');
    nodes.forEach((node) => {
      if (node.hasAttribute('data-keep-label') || node.closest('.nav-link, .shop-nav, .pager, .tab-strip')) return;
      const label = node.textContent.trim().replace(/\s+/g, ' ');
      const key = normalized(label).replace(/^[+＋]\s*/, '');
      let action;
      if (/^(don moi|mo don|mo$)/.test(key)) action = 'open';
      else if (/^(sua|chinh sua|cap nhat)/.test(key)) action = 'edit';
      else if (/^xoa(?! loc| bo loc| bo loc)/.test(key)) action = 'delete';
      else if (/^them/.test(key)) action = 'add';
      if (!action || !node.classList.contains('btn-primary') && !node.classList.contains('btn-secondary')
          && !node.classList.contains('btn-danger') && !node.classList.contains('btn-ghost')) return;

      let icon = node.querySelector('svg');
      if (!icon) {
        icon = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        icon.setAttribute('viewBox', '0 0 24 24');
        icon.setAttribute('fill', 'none');
        icon.setAttribute('stroke', 'currentColor');
        icon.setAttribute('stroke-width', '2');
        icon.setAttribute('stroke-linecap', 'round');
        icon.setAttribute('stroke-linejoin', 'round');
        icon.setAttribute('aria-hidden', 'true');
        const path = document.createElementNS('http://www.w3.org/2000/svg', 'path');
        path.setAttribute('d', actionIcons[action]);
        icon.appendChild(path);
        node.prepend(icon);
      }
      icon.classList.add('action-icon-svg');
      node.setAttribute('aria-label', label);
    });
  }

  function initializeSmartFilters() {
    if (!document.querySelector('.app-shell')) return;
    const tables = Array.from(document.querySelectorAll('.table-wrap .tbl'));
    if (!tables.some((table) => table.closest('.table-wrap')?.dataset.smartFilter !== 'ready')) return;
    const host = document.getElementById('smartSearchHost');
    let toolbarContainer = host?.querySelector('.smart-filter-toolbars');
    let searchScope = host?.querySelector('.smart-filter-scope');
    let scopeSelect = searchScope?.querySelector('select');
    if (!toolbarContainer) {
      toolbarContainer = document.createElement('div');
      toolbarContainer.className = 'smart-filter-toolbars';
      searchScope = document.createElement('label');
      searchScope.className = 'smart-filter-scope';
      searchScope.setAttribute('aria-label', 'Chọn bảng cần tìm kiếm');
      const scopeIcon = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
      scopeIcon.setAttribute('viewBox', '0 0 24 24');
      scopeIcon.setAttribute('fill', 'none');
      scopeIcon.setAttribute('stroke', 'currentColor');
      scopeIcon.setAttribute('stroke-width', '1.8');
      scopeIcon.setAttribute('aria-hidden', 'true');
      const scopePath = document.createElementNS('http://www.w3.org/2000/svg', 'path');
      scopePath.setAttribute('d', 'M12 8.5a3.5 3.5 0 1 0 0 7 3.5 3.5 0 0 0 0-7Zm7.4 4.5a7.4 7.4 0 0 0 0-2l1.5-1.2-1.5-2.6-1.8.7a7.5 7.5 0 0 0-2.1-1.2L15.1 4h-3l-.4 2.7a7.5 7.5 0 0 0-2.1 1.2l-1.8-.7-1.5 2.6L7.8 11a7.4 7.4 0 0 0 0 2l-1.5 1.2 1.5 2.6 1.8-.7a7.5 7.5 0 0 0 2.1 1.2l.4 2.7h3l.4-2.7a7.5 7.5 0 0 0 2.1-1.2l1.8.7 1.5-2.6-1.5-1.2Z');
      scopeIcon.appendChild(scopePath);
      scopeSelect = document.createElement('select');
      scopeSelect.className = 'input-field';
      scopeSelect.setAttribute('aria-label', 'Tìm kiếm trong bảng');
      searchScope.append(scopeIcon, scopeSelect);
      scopeSelect.addEventListener('change', () => {
        toolbarContainer.querySelectorAll('.smart-filter').forEach((toolbar) => {
          toolbar.hidden = toolbar.dataset.tableIndex !== scopeSelect.value;
        });
      });
      if (host) {
        host.replaceChildren();
        host.append(searchScope, toolbarContainer);
      }
    }
    searchScope.hidden = tables.length < 2;
    tables.forEach((table, tableIndex) => {
      const tableWrap = table.closest('.table-wrap');
      if (!tableWrap || tableWrap.dataset.smartFilter === 'ready') return;
      const serverPagination = tableWrap.nextElementSibling?.classList.contains('table-foot')
        ? tableWrap.nextElementSibling
        : null;
      const tbody = table.tBodies[0];
      let headerCells = Array.from(table.querySelectorAll('thead th'));
      const firstHeader = normalized(headerCells[0]?.textContent || '');
      const hasSerialNumber = /^(#|stt|so thu tu)$/.test(firstHeader);
      if (!hasSerialNumber && tbody) {
        const serialHeader = document.createElement('th');
        serialHeader.className = 'table-serial-number';
        serialHeader.textContent = 'STT';
        table.tHead?.rows[0]?.insertBefore(serialHeader, table.tHead.rows[0].firstChild);
        let serial = 0;
        Array.from(tbody.rows).forEach((row) => {
          if (!row.cells.length || row.querySelector('td[colspan]')) return;
          const serialCell = row.insertCell(0);
          serialCell.className = 'table-serial-number';
          serialCell.textContent = String(++serial);
        });
        headerCells = Array.from(table.querySelectorAll('thead th'));
      } else if (hasSerialNumber && tbody) {
        headerCells[0].classList.add('table-serial-number');
        Array.from(tbody.rows).forEach((row, index) => {
          if (!row.cells.length || row.querySelector('td[colspan]')) return;
          row.cells[0].classList.add('table-serial-number');
          row.cells[0].textContent = String(index + 1);
        });
      }
      const headers = headerCells.map((th) => th.textContent.trim());
      let rows = Array.from(tbody ? tbody.querySelectorAll('tr') : []).filter((row) =>
        row.querySelectorAll('td').length && !row.querySelector('td[colspan]'));
      if (!headers.length || !tbody) return;
      tableWrap.dataset.smartFilter = 'ready';
      const pageFilterForms = tableIndex === 0
        ? Array.from(document.querySelectorAll('#ownContent form.filter-bar[method="get"]:not([data-keep-inline-filter])'))
        : [];
      const serverTotalPages = serverPagination ? Math.max(1, Number(serverPagination.dataset.pageTotal || 1)) : 1;
      const serverCurrentPage = serverPagination ? Math.max(1, Number(serverPagination.dataset.pageCurrent || 1)) : 1;
      const serverBase = serverPagination?.dataset.pageBase || '';
      const serverParam = serverPagination?.dataset.pageParam || 'page';
      const serverTotalElements = serverPagination ? Number(serverPagination.dataset.totalElements || rows.length) : rows.length;
      const pageSize = serverPagination
        ? (Number(serverPagination.dataset.pageSize) || (serverCurrentPage < serverTotalPages && rows.length ? rows.length : 12))
        : 12;
      let allPagesLoaded = !serverPagination || serverTotalPages <= 1 || !serverBase;
      let isHydrating = false;
      let hydrationPromise = null;
      let isMutatingRows = false;

      const outer = document.createElement('div');
      outer.className = 'smart-table-wrap';
      tableWrap.parentNode.insertBefore(outer, tableWrap);
      const toolbar = document.createElement('div');
      toolbar.className = 'smart-filter';
      const firstDataHeader = headers.find((header) => header && !/^(#|stt|so thu tu|thao tác|hành động)$/i.test(normalized(header)));
      toolbar.dataset.tableIndex = String(tableIndex);
      toolbar.hidden = tableIndex !== Number(scopeSelect.value || 0);
      const scopeOption = document.createElement('option');
      scopeOption.value = String(tableIndex);
      scopeOption.textContent = firstDataHeader || 'Bảng ' + (tableIndex + 1);
      scopeSelect.appendChild(scopeOption);

      const aliases = new Map();
      headers.forEach((header, index) => {
        if (!header || /^(#|stt|thao tác|hành động)$/i.test(header)) return;
        const alias = normalized(header).replace(/[^\p{L}\p{N}]+/gu, '_').replace(/^_|_$/g, '');
        if (alias) aliases.set(alias, index);
      });

      const search = document.createElement('input');
      search.type = 'search';
      search.className = 'input-field smart-filter-search';
      search.placeholder = 'Tìm kiếm... dùng AND / OR để ghép điều kiện';
      search.setAttribute('aria-label', 'Tìm kiếm nâng cao trong toàn bộ bảng');
      search.autocomplete = 'off';
      search.dataset.stateKey = 'table-search-' + tableIndex;
      const searchWrap = document.createElement('div');
      searchWrap.className = 'smart-filter-search-wrap';
      searchWrap.appendChild(search);
      const suggestions = document.createElement('div');
      suggestions.className = 'smart-filter-suggestions';
      suggestions.hidden = true;
      suggestions.setAttribute('role', 'listbox');
      searchWrap.appendChild(suggestions);
      const searchError = document.createElement('p');
      searchError.className = 'smart-filter-error';
      searchError.hidden = true;
      searchError.setAttribute('role', 'alert');
      searchWrap.appendChild(searchError);
      toolbar.appendChild(searchWrap);
      const clear = document.createElement('button');
      clear.type = 'button';
      clear.className = 'app-icon-btn smart-filter-clear';
      clear.setAttribute('aria-label', 'Xóa lọc');
      clear.title = 'Xóa lọc';
      const clearIcon = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
      clearIcon.setAttribute('viewBox', '0 0 24 24');
      clearIcon.setAttribute('fill', 'none');
      clearIcon.setAttribute('stroke', 'currentColor');
      clearIcon.setAttribute('stroke-width', '1.8');
      clearIcon.setAttribute('stroke-linecap', 'round');
      clearIcon.setAttribute('aria-hidden', 'true');
      const clearPath = document.createElementNS('http://www.w3.org/2000/svg', 'path');
      clearPath.setAttribute('d', 'M6 6l12 12M18 6 6 18');
      clearIcon.appendChild(clearPath);
      clear.appendChild(clearIcon);
      function hasActiveServerFilters() {
        if (!pageFilterArea) return false;
        return Array.from(pageFilterArea.querySelectorAll('input, select, textarea')).some((control) => {
          if (['hidden', 'submit', 'button', 'reset', 'password'].includes(control.type) || !control.name) return false;
          if (control.type === 'checkbox' || control.type === 'radio') return control.checked;
          return String(control.value || '').trim() !== '';
        });
      }

      clear.addEventListener('click', () => {
        const shouldReloadServer = hasActiveServerFilters();
        search.value = '';
        clearFilterValues(filterFields);
        if (pageFilterArea) clearFilterValues(pageFilterArea);
        resetColumnFilters();
        localPage = 1;
        const filterForm = pageFilterArea?.querySelector('form');
        if (filterForm && shouldReloadServer) filterForm.requestSubmit();
        else apply();
      });
      toolbar.appendChild(clear);

      const advanced = document.createElement('button');
      advanced.type = 'button';
      advanced.className = 'btn-secondary btn-sm smart-filter-advanced';
      advanced.textContent = 'Lọc nâng cao';
      const filterDialog = document.createElement('dialog');
      filterDialog.className = 'smart-filter-dialog';
      filterDialog.setAttribute('aria-labelledby', 'smart-filter-title-' + tableIndex);
      const dialogHeader = document.createElement('div');
      dialogHeader.className = 'smart-filter-dialog-header';
      const dialogTitle = document.createElement('h2');
      dialogTitle.id = 'smart-filter-title-' + tableIndex;
      dialogTitle.textContent = 'Lọc dữ liệu';
      const closeDialog = document.createElement('button');
      closeDialog.type = 'button';
      closeDialog.className = 'app-icon-btn';
      closeDialog.setAttribute('aria-label', 'Đóng bộ lọc');
      closeDialog.textContent = '×';
      closeDialog.addEventListener('click', () => filterDialog.close());
      dialogHeader.append(dialogTitle, closeDialog);
      const dialogDescription = document.createElement('p');
      dialogDescription.className = 'hint';
      dialogDescription.textContent = 'Kết hợp điều kiện theo từng cột. Kết quả lọc áp dụng trên toàn bộ dữ liệu của bảng.';
      let pageFilterArea = null;
      if (pageFilterForms.length) {
        pageFilterArea = document.createElement('section');
        pageFilterArea.className = 'smart-page-filter-area';
        const pageFilterTitle = document.createElement('h3');
        pageFilterTitle.textContent = 'Bộ lọc dữ liệu';
        pageFilterArea.appendChild(pageFilterTitle);
        pageFilterForms.forEach((form) => {
          form.dataset.filterModal = 'moved';
          pageFilterArea.appendChild(form);
        });
      }
      const filterFields = document.createElement('div');
      filterFields.className = 'smart-filter-fields';
      const dialogFooter = document.createElement('div');
      dialogFooter.className = 'smart-filter-dialog-footer';
      const resetDialog = document.createElement('button');
      resetDialog.type = 'button';
      resetDialog.className = 'btn-ghost btn-sm';
      resetDialog.textContent = 'Xóa điều kiện';
      resetDialog.addEventListener('click', () => {
        clearFilterValues(filterFields);
        resetColumnFilters();
        localPage = 1;
        apply();
      });
      const doneDialog = document.createElement('button');
      doneDialog.type = 'button';
      doneDialog.className = 'btn-primary btn-sm';
      doneDialog.textContent = 'Hoàn tất';
      doneDialog.addEventListener('click', () => filterDialog.close());
      let applyPageFiltersBtn = null;
      if (pageFilterForms.length) {
        applyPageFiltersBtn = document.createElement('button');
        applyPageFiltersBtn.type = 'button';
        applyPageFiltersBtn.className = 'btn-secondary btn-sm';
        applyPageFiltersBtn.textContent = 'Áp dụng';
        applyPageFiltersBtn.addEventListener('click', () => pageFilterForms[0].requestSubmit());
        dialogFooter.append(resetDialog, applyPageFiltersBtn, doneDialog);
      } else dialogFooter.append(resetDialog, doneDialog);
      filterDialog.append(dialogHeader, dialogDescription);
      if (pageFilterArea) filterDialog.appendChild(pageFilterArea);
      filterDialog.append(filterFields, dialogFooter);
      document.body.appendChild(filterDialog);
      advanced.addEventListener('click', () => {
        ensureAllPagesLoaded();
        filterFields.querySelectorAll('label').forEach((label) => { label.hidden = false; });
        if (pageFilterArea) pageFilterArea.hidden = false;
        if (applyPageFiltersBtn) applyPageFiltersBtn.hidden = false;
        dialogTitle.textContent = 'Lọc dữ liệu';
        filterDialog.showModal();
      });
      const controlsByColumn = new Map();
      const filterButtons = new Map();
      const columnFilters = Object.create(null);
      headers.forEach((header, index) => {
        if (!header || /^(#|stt|thao tác|hành động)$/i.test(header)) return;
        const label = document.createElement('label');
        label.className = 'smart-filter-field';
        const labelText = document.createElement('span');
        labelText.textContent = header;
        label.appendChild(labelText);
        const values = filterOptions(index);
        let control;
        const type = filterType(index);
        if (type === 'select') {
          control = document.createElement('select');
          const all = document.createElement('option');
          all.value = '';
          all.textContent = 'Tất cả';
          control.appendChild(all);
          values.sort((a, b) => a.localeCompare(b, 'vi')).forEach((value) => {
            const option = document.createElement('option');
            option.value = normalized(value);
            option.textContent = value;
            control.appendChild(option);
          });
        } else if (type === 'text') {
          control = document.createElement('input');
          control.type = 'search';
          control.placeholder = 'Nhập ' + header.toLocaleLowerCase('vi');
        } else {
          control = null;
        }
        if (type === 'date') {
          control = document.createElement('div');
          control.className = 'smart-date-fields';
          ['Từ ngày', 'Đến ngày'].forEach((caption, part) => {
            const dateInput = document.createElement('input');
            dateInput.type = 'date';
            dateInput.className = 'input-field';
            dateInput.dataset.part = part === 0 ? 'from' : 'to';
            dateInput.setAttribute('aria-label', caption + ' ' + header);
            control.appendChild(dateInput);
          });
        } else if (type === 'amount') {
          control = document.createElement('div');
          control.className = 'smart-amount-filter';
          const operator = document.createElement('select');
          operator.className = 'input-field';
          operator.innerHTML = '<option value="eq">Bằng</option><option value="gt">Lớn hơn</option><option value="gte">Lớn hơn hoặc bằng</option><option value="lt">Nhỏ hơn</option><option value="lte">Nhỏ hơn hoặc bằng</option><option value="range">Trong khoảng</option>';
          const amountGroup = document.createElement('div');
          amountGroup.className = 'smart-amount-fields';
          amountGroup.dataset.range = 'false';
          [
            { placeholder: 'Giá trị', part: 'value' },
            { placeholder: 'Từ', part: 'min' },
            { placeholder: 'Đến', part: 'max' }
          ].forEach((item) => {
            const input = document.createElement('input');
            input.type = 'number';
            input.step = 'any';
            input.className = 'input-field';
            input.placeholder = item.placeholder;
            input.dataset.part = item.part;
            input.setAttribute('aria-label', item.placeholder + ' ' + header);
            amountGroup.appendChild(input);
          });
          control.append(operator, amountGroup);
          control.dataset.operator = operator.value;
          operator.addEventListener('change', () => {
            amountGroup.dataset.range = String(operator.value === 'range');
            control.dataset.operator = operator.value;
            updateFilter(index, control);
          });
        }
        if (control?.matches('input, select')) control.classList.add('input-field');
        label.dataset.column = String(index);
        if (control?.matches('input, select')) {
          control.dataset.column = String(index);
          control.setAttribute('aria-label', 'Lọc theo ' + header);
        }
        label.appendChild(control);
        filterFields.appendChild(label);
        controlsByColumn.set(index, control);
        const filterInputs = control ? Array.from(control.matches('input, select') ? [control] : control.querySelectorAll('input, select')) : [];
        filterInputs.forEach((input) => {
          input.dataset.stateKey = 'table-filter-' + tableIndex + '-' + index + '-' + (input.dataset.part || 'value');
          input.addEventListener('input', () => updateFilter(index, control));
          input.addEventListener('change', () => updateFilter(index, control));
        });
      });
      toolbar.appendChild(advanced);
      if (host) toolbarContainer.appendChild(toolbar);
      else outer.appendChild(toolbar);
      outer.appendChild(tableWrap);

      const empty = document.createElement('div');
      empty.className = 'smart-filter-empty';
      empty.hidden = true;
      empty.textContent = 'Không có dòng nào khớp bộ lọc.';
      outer.appendChild(empty);

      const activeFilters = document.createElement('div');
      activeFilters.className = 'smart-active-filters';
      activeFilters.setAttribute('aria-live', 'polite');
      outer.insertBefore(activeFilters, tableWrap);

      let localPage = serverPagination ? serverCurrentPage : 1;
      let filteredRows = [];
      let pagination = null;
      let pageInput = null;
      let pageCountLabel = null;
      let serverPagerControls = null;

      function goToPage(requested) {
        const value = Number(requested);
        const totalPages = Math.max(1, Math.ceil(filteredRows.length / pageSize));
        if (!Number.isInteger(value)) {
          if (pageInput) pageInput.value = String(localPage);
          if (serverPagerControls) serverPagerControls.input.value = String(localPage);
          return;
        }
        localPage = Math.min(Math.max(value, 1), totalPages);
        apply();
      }

      function ensureServerPagerControls() {
        if (!serverPagination || serverPagerControls) return serverPagerControls;
        serverPagination.dataset.clientPaginated = 'true';
        let info = serverPagination.querySelector('.table-foot-info');
        if (!info) {
          info = document.createElement('p');
          info.className = 'table-foot-info';
          serverPagination.prepend(info);
        }
        let nav = serverPagination.querySelector('.pager');
        if (!nav) {
          nav = document.createElement('nav');
          nav.className = 'pager';
          nav.setAttribute('aria-label', 'Phân trang');
          serverPagination.appendChild(nav);
        }
        const prevBtn = document.createElement('button');
        prevBtn.type = 'button';
        prevBtn.className = 'pager-btn';
        prevBtn.textContent = 'Trước';
        prevBtn.setAttribute('aria-label', 'Trang trước');
        prevBtn.addEventListener('click', () => goToPage(localPage - 1));

        const inputLabel = document.createElement('label');
        inputLabel.className = 'table-foot-page-input';
        const srOnly = document.createElement('span');
        srOnly.className = 'sr-only';
        srOnly.textContent = 'Đến trang';
        const numInput = document.createElement('input');
        numInput.type = 'number';
        numInput.min = '1';
        numInput.value = String(localPage);
        numInput.setAttribute('aria-label', 'Nhập số trang');
        numInput.addEventListener('change', () => goToPage(numInput.value));
        numInput.addEventListener('keydown', (event) => {
          if (event.key === 'Enter') {
            event.preventDefault();
            goToPage(numInput.value);
          }
        });
        const totalSpan = document.createElement('span');
        totalSpan.textContent = '/ 1';
        inputLabel.append(srOnly, numInput, totalSpan);

        const nextBtn = document.createElement('button');
        nextBtn.type = 'button';
        nextBtn.className = 'pager-btn';
        nextBtn.textContent = 'Sau';
        nextBtn.setAttribute('aria-label', 'Trang sau');
        nextBtn.addEventListener('click', () => goToPage(localPage + 1));

        nav.replaceChildren(prevBtn, inputLabel, nextBtn);
        serverPagerControls = { info, prev: prevBtn, next: nextBtn, input: numInput, totalSpan };
        return serverPagerControls;
      }

      function updateServerPaginationUi() {
        if (!serverPagination) return;
        const controls = ensureServerPagerControls();
        if (!controls) return;
        if (isHydrating) {
          controls.info.textContent = `Đang tải toàn bộ dữ liệu (${serverTotalElements.toLocaleString('vi-VN')} bản ghi)…`;
          controls.prev.disabled = true;
          controls.prev.classList.add('pager-off');
          controls.next.disabled = true;
          controls.next.classList.add('pager-off');
          return;
        }
        const totalPages = Math.max(1, Math.ceil(filteredRows.length / pageSize));
        localPage = Math.min(Math.max(localPage, 1), totalPages);
        controls.info.innerHTML = '';
        const countEl = document.createElement('b');
        countEl.textContent = filteredRows.length.toLocaleString('vi-VN');
        const pageEl = document.createElement('b');
        pageEl.textContent = String(localPage);
        const totalEl = document.createElement('b');
        totalEl.textContent = String(totalPages);
        controls.info.append(countEl, ' bản ghi · Trang ', pageEl, ' / ', totalEl);
        controls.input.max = String(totalPages);
        controls.input.value = String(localPage);
        controls.totalSpan.textContent = '/ ' + totalPages;
        const atFirst = localPage <= 1;
        const atLast = localPage >= totalPages;
        controls.prev.disabled = atFirst;
        controls.prev.classList.toggle('pager-off', atFirst);
        controls.next.disabled = atLast;
        controls.next.classList.toggle('pager-off', atLast);
      }

      if (!serverPagination) {
        pagination = document.createElement('div');
        pagination.className = 'smart-table-pagination';
        const pageSummary = document.createElement('span');
        pageSummary.className = 'smart-table-pagination-summary';
        const pageControls = document.createElement('div');
        pageControls.className = 'smart-table-pagination-controls';
        const previous = document.createElement('button');
        previous.type = 'button';
        previous.className = 'pager-btn';
        previous.textContent = 'Trước';
        previous.setAttribute('aria-label', 'Trang trước');
        pageInput = document.createElement('input');
        pageInput.type = 'number';
        pageInput.min = '1';
        pageInput.value = '1';
        pageInput.className = 'smart-table-page-input';
        pageInput.setAttribute('aria-label', 'Nhập số trang');
        pageCountLabel = document.createElement('span');
        pageCountLabel.className = 'smart-table-page-count';
        const next = document.createElement('button');
        next.type = 'button';
        next.className = 'pager-btn';
        next.textContent = 'Sau';
        next.setAttribute('aria-label', 'Trang sau');
        previous.addEventListener('click', () => goToPage(localPage - 1));
        next.addEventListener('click', () => goToPage(localPage + 1));
        pageInput.addEventListener('change', () => goToPage(pageInput.value));
        pageInput.addEventListener('keydown', (event) => {
          if (event.key === 'Enter') {
            event.preventDefault();
            goToPage(pageInput.value);
          }
        });
        pageControls.append(previous, pageInput, pageCountLabel, next);
        pagination.append(pageSummary, pageControls);
        outer.appendChild(pagination);
        pagination._pageSummary = pageSummary;
        pagination._previous = previous;
        pagination._next = next;
      }

      function hasActiveClientCriteria() {
        if (search.value.trim()) return true;
        if (sortState) return true;
        return Object.values(columnFilters).some((filter) => {
          if (!filter) return false;
          if (filter.type === 'date') return Boolean(filter.from || filter.to);
          if (filter.type === 'amount') {
            return filter.operator === 'range'
              ? Boolean(filter.min !== '' || filter.max !== '')
              : Boolean(filter.value !== '');
          }
          return Boolean(filter.value);
        });
      }

      function refreshSelectOptions() {
        controlsByColumn.forEach((control, index) => {
          if (!control?.matches('select')) return;
          const previousValue = control.value;
          const knownValues = new Set(Array.from(control.options).map((option) => option.value));
          filterOptions(index).sort((a, b) => a.localeCompare(b, 'vi')).forEach((value) => {
            const optionValue = normalized(value);
            if (!optionValue || knownValues.has(optionValue)) return;
            const option = document.createElement('option');
            option.value = optionValue;
            option.textContent = value;
            control.appendChild(option);
            knownValues.add(optionValue);
          });
          control.value = previousValue;
        });
      }

      function applySortToRows(targetRows) {
        if (!sortState) return;
        const idx = sortState.index;
        const type = filterType(idx);
        targetRows.sort((a, b) => {
          const left = cellText(a.cells[idx]);
          const right = cellText(b.cells[idx]);
          let result = 0;
          if (type === 'amount') {
            const l = parseNumber(left);
            const r = parseNumber(right);
            if (Number.isNaN(l) && Number.isNaN(r)) result = 0;
            else if (Number.isNaN(l)) result = 1;
            else if (Number.isNaN(r)) result = -1;
            else result = l - r;
          } else if (type === 'date') {
            const l = parseDate(left);
            const r = parseDate(right);
            if (!l && !r) result = 0;
            else if (!l) result = 1;
            else if (!r) result = -1;
            else result = l.getTime() - r.getTime();
          } else {
            result = left.localeCompare(right, 'vi', { numeric: true, sensitivity: 'base' });
          }
          return sortState.descending ? -result : result;
        });
      }

      function ensureAllPagesLoaded() {
        if (allPagesLoaded || !serverPagination || !serverBase) return Promise.resolve(true);
        if (hydrationPromise) return hydrationPromise;
        isHydrating = true;
        updateServerPaginationUi();
        const maxPages = Math.min(serverTotalPages, MAX_HYDRATE_PAGES);
        const currentZeroIndex = serverCurrentPage - 1;
        const currentRows = Array.from(tbody.querySelectorAll('tr')).filter((row) =>
          row.querySelectorAll('td').length && !row.querySelector('td[colspan]'));
        const pageBuckets = new Array(maxPages);
        if (currentZeroIndex >= 0 && currentZeroIndex < maxPages) {
          pageBuckets[currentZeroIndex] = currentRows;
        }
        const pagesToFetch = [];
        for (let p = 0; p < maxPages; p++) {
          if (p !== currentZeroIndex) pagesToFetch.push(p);
        }
        const fetchPage = async (pageNum) => {
          const url = new URL(serverBase, location.href);
          url.searchParams.set(serverParam, String(pageNum));
          const response = await fetch(url.href, {
            credentials: 'same-origin',
            headers: { 'X-Requested-With': 'fetch' }
          });
          if (!response.ok) throw new Error('HTTP ' + response.status);
          const html = await response.text();
          const doc = new DOMParser().parseFromString(html, 'text/html');
          const matchedTable = doc.querySelectorAll('.table-wrap .tbl')[tableIndex];
          const matchedBody = matchedTable?.tBodies?.[0];
          if (!matchedBody) return [];
          return Array.from(matchedBody.querySelectorAll('tr'))
            .filter((tr) => tr.querySelectorAll('td').length && !tr.querySelector('td[colspan]'))
            .map((tr) => {
              const imported = document.importNode(tr, true);
              if (!hasSerialNumber) {
                const serialCell = imported.insertCell(0);
                serialCell.className = 'table-serial-number';
                serialCell.textContent = '';
              } else if (imported.cells[0]) {
                imported.cells[0].classList.add('table-serial-number');
              }
              return imported;
            });
        };
        hydrationPromise = (async () => {
          try {
            const concurrency = 6;
            let cursor = 0;
            const worker = async () => {
              while (cursor < pagesToFetch.length) {
                const pageNum = pagesToFetch[cursor++];
                pageBuckets[pageNum] = await fetchPage(pageNum);
              }
            };
            await Promise.all(Array.from({ length: Math.min(concurrency, pagesToFetch.length) }, worker));
            const merged = [];
            pageBuckets.forEach((bucket) => {
              if (bucket && bucket.length) merged.push(...bucket);
            });
            isMutatingRows = true;
            try {
              const preserved = Array.from(tbody.querySelectorAll('tr')).filter((row) =>
                !row.querySelectorAll('td').length || row.querySelector('td[colspan]'));
              if (sortState) applySortToRows(merged);
              tbody.replaceChildren(...merged, ...preserved);
            } finally {
              isMutatingRows = false;
            }
            allPagesLoaded = true;
            isHydrating = false;
            initializeActionIcons();
            apply();
            if (search.matches(':focus')) renderSuggestions();
            return true;
          } catch (error) {
            console.warn('Không thể tải đầy đủ các trang của bảng để lọc.', error);
            isHydrating = false;
            hydrationPromise = null;
            apply();
            return false;
          }
        })();
        return hydrationPromise;
      }

      function clearFilterValues(container) {
        if (!container) return;
        const targets = container.matches?.('input, select')
          ? [container]
          : Array.from(container.querySelectorAll('input, select'));
        targets.forEach((control) => {
          if (control.type === 'checkbox' || control.type === 'radio') control.checked = false;
          else if (control.tagName === 'SELECT' && control.closest('.smart-amount-filter')) control.value = 'eq';
          else control.value = '';
        });
        container.querySelectorAll?.('.smart-amount-fields').forEach((group) => { group.dataset.range = 'false'; });
      }

      function resetColumnFilters() {
        Object.keys(columnFilters).forEach((key) => delete columnFilters[key]);
        table.querySelectorAll('.smart-column-filter-active').forEach((button) => button.classList.remove('smart-column-filter-active'));
      }

      function renderActiveFilters() {
        activeFilters.replaceChildren();
        const entries = [];
        if (search.value.trim()) {
          entries.push({
            label: 'Tìm kiếm',
            value: search.value.trim(),
            remove: () => { search.value = ''; }
          });
        }
        Object.entries(columnFilters).forEach(([rawIndex, filter]) => {
          const index = Number(rawIndex);
          if (filter.type === 'amount'
              && (filter.operator === 'range' ? !filter.min && !filter.max : !filter.value)) return;
          const value = filter.type === 'date'
            ? [filter.from && 'Từ ' + filter.from, filter.to && 'đến ' + filter.to].filter(Boolean).join(' ')
            : filter.type === 'amount'
              ? filter.operator === 'range'
                ? `Từ ${filter.min || '—'} đến ${filter.max || '—'}`
                : `${{ eq: '=', gt: '>', gte: '≥', lt: '<', lte: '≤' }[filter.operator] || '='} ${filter.value}`
              : filter.value;
          if (!String(value || '').trim()) return;
          entries.push({
            label: headers[index],
            value,
            remove: () => {
              delete columnFilters[index];
              clearFilterValues(controlsByColumn.get(index));
              filterButtons.get(index)?.classList.remove('smart-column-filter-active');
            }
          });
        });
        if (pageFilterArea) {
          pageFilterArea.querySelectorAll('input, select, textarea').forEach((control) => {
            if (['hidden', 'submit', 'button', 'reset', 'password'].includes(control.type)) return;
            const value = control.type === 'checkbox'
              ? (control.checked ? control.closest('label')?.textContent.trim() || control.value : '')
              : control.tagName === 'SELECT'
                ? (control.value ? control.selectedOptions[0]?.textContent.trim() || '' : '')
                : String(control.value || '').trim();
            if (!value || !control.name) return;
            const label = control.labels?.[0]?.textContent.trim()
              || control.closest('div')?.querySelector('.label')?.textContent.trim()
              || control.name;
            entries.push({
              label,
              value,
              remove: () => {
                if (control.type === 'checkbox' || control.type === 'radio') control.checked = false;
                else control.value = '';
                control.form?.requestSubmit();
              }
            });
          });
        }
        if (!entries.length) return;
        const label = document.createElement('span');
        label.className = 'smart-active-filters-label';
        label.textContent = 'Đang lọc:';
        activeFilters.appendChild(label);
        entries.forEach((entry) => {
          const chip = document.createElement('span');
          chip.className = 'smart-active-filter-chip';
          const text = document.createElement('span');
          text.textContent = entry.label + ': ' + entry.value;
          const remove = document.createElement('button');
          remove.type = 'button';
          remove.textContent = '×';
          remove.setAttribute('aria-label', 'Xóa lọc ' + entry.label);
          remove.addEventListener('click', () => {
            entry.remove();
            localPage = 1;
            apply();
          });
          chip.append(text, remove);
          activeFilters.appendChild(chip);
        });
        const clearAll = document.createElement('button');
        clearAll.type = 'button';
        clearAll.className = 'smart-active-filter-clear';
        clearAll.textContent = 'Xóa tất cả';
        clearAll.addEventListener('click', () => {
          const shouldReloadServer = hasActiveServerFilters();
          search.value = '';
          clearFilterValues(filterFields);
          if (pageFilterArea) clearFilterValues(pageFilterArea);
          resetColumnFilters();
          localPage = 1;
          const form = pageFilterArea?.querySelector('form');
          if (form && shouldReloadServer) form.requestSubmit();
          else apply();
        });
        activeFilters.appendChild(clearAll);
      }

      function updateFilter(index, control) {
        const type = filterType(index);
        if (type === 'date') {
          columnFilters[index] = {
            type: 'date',
            from: control.querySelector('[data-part="from"]').value,
            to: control.querySelector('[data-part="to"]').value
          };
        } else if (type === 'amount') {
          const group = control.querySelector('.smart-amount-fields');
          columnFilters[index] = {
            type: 'amount',
            operator: control.querySelector('select').value,
            value: group.querySelector('[data-part="value"]').value,
            min: group.querySelector('[data-part="min"]').value,
            max: group.querySelector('[data-part="max"]').value
          };
        } else {
          const field = control.matches('input, select') ? control : control.querySelector('input, select');
          columnFilters[index] = { type: type, value: field?.value || '' };
        }
        const filter = columnFilters[index];
        const active = filter.type === 'date'
          ? Boolean(filter.from || filter.to)
          : filter.type === 'amount'
            ? Boolean(filter.value || filter.min || filter.max)
            : Boolean(filter.value);
        const button = filterButtons.get(index);
        if (button) button.classList.toggle('smart-column-filter-active', active);
        localPage = 1;
        if (active) ensureAllPagesLoaded();
        apply();
      }

      function openFilter(index) {
        ensureAllPagesLoaded();
        if (pageFilterArea) pageFilterArea.hidden = true;
        if (applyPageFiltersBtn) applyPageFiltersBtn.hidden = true;
        filterFields.querySelectorAll('label').forEach((label) => {
          label.hidden = Number(label.dataset.column) !== index;
        });
        dialogTitle.textContent = 'Lọc theo ' + headers[index];
        filterDialog.showModal();
      }

      function parseQuery(query) {
        const groups = [[]];
        const tokenPattern = /(-?[\p{L}\p{N}_.-]+):(?:"((?:\\.|[^"])*)"|(\S+))|"(.*?)"|(\S+)/gu;
        let match;
        while ((match = tokenPattern.exec(query)) !== null) {
          const field = match[1];
          const value = (match[2] ?? match[3] ?? match[4] ?? match[5] ?? '').replace(/\\"/g, '"').trim();
          if (!value) continue;
          if (!field && /^AND$/i.test(value)) continue;
          if (!field && /^OR$/i.test(value)) {
            groups.push([]);
            continue;
          }
          if (field) {
            const alias = normalized(field.replace(/^-/, '')).replace(/[^\p{L}\p{N}]+/gu, '_').replace(/^_|_$/g, '');
            if (!aliases.has(alias)) return { groups: [], error: 'Không nhận ra cột "' + field + '". Chọn tên cột từ gợi ý.' };
            const index = aliases.get(alias);
            const needle = normalized(value);
            const negative = field.startsWith('-');
            groups[groups.length - 1].push((row) => {
              const cell = normalized(cellText(row.cells[index]));
              const found = cell.includes(needle);
              return negative ? !found : found;
            });
          } else {
            const needle = normalized(value);
            groups[groups.length - 1].push((row) => normalized(rowSearchText(row)).includes(needle));
          }
        }
        return { groups: groups.filter((group) => group.length), error: '' };
      }

      function currentToken(value) {
        const tokens = value.match(/(?:-?[\w.-]+:)?"(?:\\.|[^"])*(?:"|$)|[^\s]+/g) || [];
        return tokens[tokens.length - 1] || '';
      }

      function renderSuggestions() {
        suggestions.replaceChildren();
        const raw = search.value;
        const trimmed = raw.trimEnd();
        const trailingSpace = /\s$/.test(raw);
        const token = currentToken(raw);
        const endsWithOperator = /\b(?:AND|OR)$/i.test(trimmed);
        let options = [];
        if (trailingSpace && trimmed && !endsWithOperator && !parseQuery(trimmed).error) {
          options = [
            { kind: 'operator', value: 'AND', description: 'Thỏa mãn điều kiện tiếp theo' },
            { kind: 'operator', value: 'OR', description: 'Một trong hai điều kiện đúng' },
          ];
        } else if (trailingSpace && endsWithOperator) {
          options = Array.from(aliases.keys()).slice(0, 8).map((alias) => ({ kind: 'field', value: alias + ':', description: headers[aliases.get(alias)] }));
        } else if (token.includes(':')) {
          const field = token.match(/^(-?[\w.-]+):(.*)$/);
          const alias = field ? normalized(field[1].replace(/^-/, '')).replace(/[^\p{L}\p{N}]+/gu, '_').replace(/^_|_$/g, '') : '';
          const index = aliases.get(alias);
          if (index !== undefined) {
            const prefix = normalized((field[2] || '').replace(/^"|"$/g, ''));
            options = filterOptions(index)
              .filter((value) => !prefix || normalized(value).includes(prefix))
              .slice(0, 8)
              .map((value) => ({ kind: 'value', value, description: headers[index] }));
          }
        } else if (!token) {
          options = Array.from(aliases.keys()).slice(0, 8).map((alias) => ({ kind: 'field', value: alias + ':', description: headers[aliases.get(alias)] }));
        } else {
          const prefix = normalized(token.replace(/^-/, '')).replace(/[^\p{L}\p{N}]+/gu, '_');
          options = Array.from(aliases.keys()).filter((alias) => alias.startsWith(prefix)).slice(0, 8)
            .map((alias) => ({ kind: 'field', value: alias + ':', description: headers[aliases.get(alias)] }));
        }
        if (!search.matches(':focus') || !options.length) {
          suggestions.hidden = true;
          return;
        }
        options.forEach((option) => {
          const item = document.createElement('button');
          item.type = 'button';
          item.className = 'smart-filter-suggestion';
          item.setAttribute('role', 'option');
          const value = document.createElement('span');
          value.className = 'smart-filter-suggestion-value';
          value.textContent = option.value;
          const description = document.createElement('span');
          description.className = 'smart-filter-suggestion-description';
          description.textContent = option.description;
          item.append(value, description);
          item.addEventListener('mousedown', (event) => {
            event.preventDefault();
            const current = currentToken(search.value);
            const operatorToken = ['AND', 'OR'].includes(current.toUpperCase());
            const replaceStart = current && !operatorToken ? search.value.lastIndexOf(current) : search.value.length;
            const before = search.value.slice(0, replaceStart);
            const insertion = option.kind === 'value'
              ? `${current.slice(0, current.indexOf(':') + 1)}${/\s/.test(option.value) || ['AND', 'OR'].includes(option.value.toUpperCase()) ? `"${option.value.replace(/"/g, '\\"')}"` : option.value}`
              : option.value;
            if (option.kind === 'operator') {
              const query = search.value.trimEnd();
              const hasOperator = /\b(?:AND|OR)$/i.test(query);
              search.value = hasOperator
                ? query.replace(/\b(?:AND|OR)$/i, option.value) + ' '
                : query + ' ' + option.value + ' ';
            } else {
              search.value = before + (before && !/\s$/.test(before) ? ' ' : '') + insertion;
            }
            search.focus();
            search.setSelectionRange(search.value.length, search.value.length);
            localPage = 1;
            apply();
            renderSuggestions();
          });
          suggestions.appendChild(item);
        });
        suggestions.hidden = false;
      }

      function filterType(index) {
        return classifyFilterType(headers[index]);
      }

      function filterOptions(index) {
        const type = filterType(index);
        const found = rows
          .map((row) => (type === 'select' ? cellBadgeText(row.cells[index]) : cellText(row.cells[index])))
          .filter(Boolean);
        return Array.from(new Set(found));
      }

      function createColumnFilter(index, cell) {
        if (!controlsByColumn.has(index)) return;
        const filterButton = document.createElement('button');
        filterButton.type = 'button';
        filterButton.className = 'smart-column-filter-button';
        filterButton.setAttribute('aria-label', 'Lọc theo ' + headers[index]);
        filterButton.setAttribute('aria-haspopup', 'dialog');
        const icon = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        icon.setAttribute('viewBox', '0 0 24 24');
        icon.setAttribute('fill', 'none');
        icon.setAttribute('stroke', 'currentColor');
        icon.setAttribute('stroke-width', '1.7');
        icon.setAttribute('aria-hidden', 'true');
        const path = document.createElementNS('http://www.w3.org/2000/svg', 'path');
        path.setAttribute('d', 'M3 5h18l-7 8v5l-4 2v-7L3 5z');
        icon.appendChild(path);
        filterButton.appendChild(icon);
        filterButton.addEventListener('click', (event) => {
          event.stopPropagation();
          openFilter(index);
          (controlsByColumn.get(index).matches('input, select')
            ? controlsByColumn.get(index)
            : controlsByColumn.get(index).querySelector('input, select'))?.focus();
        });
        filterButtons.set(index, filterButton);
        cell.classList.add('smart-filterable-header');
        cell.querySelector('.smart-table-heading')?.appendChild(filterButton);
      }

      let sortState = null;
      headerCells.forEach((th, index) => {
        const header = headers[index];
        if (!header || /^(#|stt|thao tác|hành động)$/i.test(header) || th.querySelector('input, button, a, select')) return;
        const heading = document.createElement('div');
        heading.className = 'smart-table-heading';
        const button = document.createElement('button');
        button.type = 'button';
        button.className = 'smart-sort-button';
        button.textContent = header;
        button.setAttribute('aria-label', 'Sắp xếp theo ' + header);
        const indicator = document.createElement('span');
        indicator.className = 'smart-sort-indicator';
        indicator.setAttribute('aria-hidden', 'true');
        button.appendChild(indicator);
        heading.appendChild(button);
        th.replaceChildren(heading);
        createColumnFilter(index, th);
        button.addEventListener('click', () => {
          sortState = sortState && sortState.index === index
            ? { index, descending: !sortState.descending }
            : { index, descending: false };
          localPage = 1;
          ensureAllPagesLoaded();
          rows = Array.from(tbody.querySelectorAll('tr')).filter((row) =>
            row.querySelectorAll('td').length && !row.querySelector('td[colspan]'));
          applySortToRows(rows);
          isMutatingRows = true;
          try {
            rows.forEach((row) => tbody.appendChild(row));
          } finally {
            isMutatingRows = false;
          }
          headerCells.forEach((cell, cellIndex) => {
            const sortButton = cell.querySelector('.smart-sort-button');
            if (!sortButton) return;
            const active = sortState.index === cellIndex;
            cell.setAttribute('aria-sort', active ? (sortState.descending ? 'descending' : 'ascending') : 'none');
            sortButton.lastElementChild.textContent = active ? (sortState.descending ? '↓' : '↑') : '';
          });
          apply();
        });
      });

      function apply() {
        rows = Array.from(tbody.querySelectorAll('tr')).filter((row) =>
          row.querySelectorAll('td').length && !row.querySelector('td[colspan]'));
        refreshSelectOptions();
        const parsed = parseQuery(search.value.trim());
        searchError.textContent = parsed.error || '';
        searchError.hidden = !parsed.error;
        const needleMatches = (row) => !parsed.groups.length || parsed.groups.some((group) => group.every((test) => test(row)));
        filteredRows = [];
        rows.forEach((row) => {
          const matchesSearch = needleMatches(row);
          const matchesColumns = Object.entries(columnFilters).every(([index, filter]) => {
            const cellEl = row.cells[Number(index)];
            const value = cellText(cellEl);
            if (filter.type === 'date') {
              if (!filter.from && !filter.to) return true;
              const actual = parseDate(value);
              if (!actual) return false;
              if (filter.from && actual < new Date(filter.from + 'T00:00:00')) return false;
              if (filter.to) {
                const end = new Date(filter.to + 'T23:59:59.999');
                if (actual > end) return false;
              }
              return true;
            }
            if (filter.type === 'amount') {
              const hasValue = filter.operator === 'range'
                ? (filter.min !== '' || filter.max !== '')
                : filter.value !== '';
              if (!hasValue) return true;
              const actual = parseNumber(value);
              if (Number.isNaN(actual)) return false;
              const expected = Number(filter.value);
              const min = Number(filter.min);
              const max = Number(filter.max);
              if (filter.operator === 'range') {
                return (filter.min === '' || actual >= min) && (filter.max === '' || actual <= max);
              }
              if (filter.operator === 'gt') return actual > expected;
              if (filter.operator === 'gte') return actual >= expected;
              if (filter.operator === 'lt') return actual < expected;
              if (filter.operator === 'lte') return actual <= expected;
              return actual === expected;
            }
            const filterValue = normalized(filter.value);
            if (!filterValue) return true;
            if (filter.type === 'select') {
              const badge = normalized(cellBadgeText(cellEl));
              const full = normalized(value);
              return badge === filterValue || full === filterValue;
            }
            return normalized(value).includes(filterValue);
          });
          if (matchesSearch && matchesColumns) filteredRows.push(row);
        });
        const activeClient = hasActiveClientCriteria();
        if (serverPagination && !allPagesLoaded && !activeClient && !isHydrating) {
          filteredRows.forEach((row, rowIndex) => {
            row.hidden = false;
            const serialCell = row.querySelector('.table-serial-number');
            if (serialCell) serialCell.textContent = String(Number(serverPagination.dataset.pageOffset || 0) + rowIndex + 1);
          });
          rows.forEach((row) => { if (!filteredRows.includes(row)) row.hidden = true; });
        } else {
          const totalPages = Math.max(1, Math.ceil(filteredRows.length / pageSize));
          localPage = Math.min(Math.max(localPage, 1), totalPages);
          const start = (localPage - 1) * pageSize;
          const pageSlice = filteredRows.slice(start, start + pageSize);
          const pageIndexByRow = new Map(pageSlice.map((row, idx) => [row, start + idx + 1]));
          rows.forEach((row) => {
            const serialNum = pageIndexByRow.get(row);
            row.hidden = serialNum === undefined;
            if (!row.hidden) {
              const serialCell = row.querySelector('.table-serial-number');
              if (serialCell) serialCell.textContent = String(serialNum);
            }
          });
          if (serverPagination) {
            updateServerPaginationUi();
          } else {
            pageInput.max = String(totalPages);
            pageInput.value = String(localPage);
            pageCountLabel.textContent = '/ ' + totalPages;
            pagination._pageSummary.textContent = `${filteredRows.length.toLocaleString('vi-VN')} bản ghi · Trang ${localPage} / ${totalPages}`;
            pagination._previous.disabled = localPage <= 1;
            pagination._next.disabled = localPage >= totalPages;
          }
        }
        empty.hidden = filteredRows.length !== 0 || isHydrating;
        renderActiveFilters();
      }

      search.addEventListener('input', () => {
        localPage = 1;
        if (search.value.trim()) ensureAllPagesLoaded();
        apply();
        renderSuggestions();
      });
      search.addEventListener('focus', () => {
        ensureAllPagesLoaded();
        renderSuggestions();
      });
      search.addEventListener('blur', () => window.setTimeout(() => { suggestions.hidden = true; }, 120));
      search.addEventListener('keydown', (event) => {
        if (event.key === 'Escape') suggestions.hidden = true;
        if (event.key === 'Enter' && !suggestions.hidden) {
          const first = suggestions.querySelector('button');
          if (first) { event.preventDefault(); first.dispatchEvent(new MouseEvent('mousedown', { bubbles: true })); }
        }
      });
      apply();
      const tableObserver = new MutationObserver(() => {
        if (isMutatingRows) return;
        apply();
      });
      tableObserver.observe(tbody, { childList: true });
    });
  }

  // 1) Sidebar: link sang portal khác (khác cổng) -> ghép host hiện tại + data-port
  document.querySelectorAll('a[data-port]').forEach((a) => {
    a.href = location.protocol + '//' + location.hostname + ':' + a.dataset.port + a.getAttribute('data-path');
  });

  // 2) SH-02: đổi variant -> cập nhật giá
  const sel = document.getElementById('variantId');
  const price = document.getElementById('variantPrice');
  const colorButtons = [...document.querySelectorAll('.store-color-option')];
  const colorName = document.querySelector('[data-selected-color-name]');
  const detailPlaceholder = document.querySelector('.store-placeholder-detail');
  const colorFor = (name, value) => {
    if (typeof value === 'string' && /^#[\da-f]{6}$/i.test(value)) return value;
    const key = normalized(name || '');
    const known = [
      [/silver|bac|titan|light gray/, '#c4d0c9'],
      [/forest|green|xanh la/, '#356c59'],
      [/black|graphite|den|xam|gray|grey/, '#424a46'],
      [/white|trang/, '#e7ece8'],
      [/blue|xanh duong|navy/, '#527c94'],
      [/gold|vang/, '#c8a86c'],
      [/rose|hong/, '#bd8290'],
    ];
    const match = known.find(([pattern]) => pattern.test(key));
    if (match) return match[1];
    let hash = 0;
    for (const char of key) hash = (hash * 31 + char.charCodeAt(0)) >>> 0;
    return ['#c4d0c9', '#356c59', '#424a46', '#527c94', '#c8a86c'][hash % 5];
  };
  const applyPlaceholderColor = (target, name, value) => {
    if (target) target.style.setProperty('--placeholder-chassis', colorFor(name, value));
  };
  colorButtons.forEach((button) => {
    const dot = button.querySelector('.store-color-dot');
    if (dot) dot.style.setProperty('--swatch-color', colorFor(button.dataset.colorName, button.dataset.colorHex));
  });
  document.querySelectorAll('[data-laptop-placeholder]:not(.store-placeholder-detail)').forEach((placeholder) => {
    applyPlaceholderColor(placeholder, placeholder.dataset.colorName || placeholder.dataset.productName,
      placeholder.dataset.colorHex);
  });
  if (sel && price) {
    const updateSelection = () => {
      const option = sel.selectedOptions[0];
      if (!option) return;
      price.textContent = vnd(option.dataset.price);
      colorButtons.forEach((button) => {
        const selected = button.dataset.colorId === option.dataset.colorId;
        button.classList.toggle('is-selected', selected);
        button.setAttribute('aria-pressed', String(selected));
      });
      if (colorName) colorName.textContent = option.dataset.colorName || '';
      applyPlaceholderColor(detailPlaceholder, option.dataset.colorName, option.dataset.colorHex);
    };
    sel.addEventListener('change', updateSelection);
    colorButtons.forEach((button) => button.addEventListener('click', () => {
      const matching = [...sel.options].filter((option) => option.dataset.colorId === button.dataset.colorId);
      const variant = matching.find((option) => option.dataset.available === 'true') || matching[0];
      if (variant && !variant.disabled) {
        sel.value = variant.value;
        sel.dispatchEvent(new Event('change', { bubbles: true }));
      }
    }));
    updateSelection();
  }

  // 3) SH-04: ẩn/hiện địa chỉ khi chọn hình thức nhận
  const box = document.getElementById('addressBox');
  if (box) {
    const pickupBox = document.getElementById('pickupBranchBox');
    const pickupBranch = document.getElementById('pickupBranchId');
    const radios = document.querySelectorAll('input[name=receiveMethod]');
    const upd = () => {
      const delivery = [...radios].some((r) => r.checked && r.value === 'DELIVERY');
      box.hidden = !delivery;
      box.querySelectorAll('textarea,input').forEach((i) => (i.required = delivery));
      if (pickupBox) pickupBox.hidden = delivery;
      if (pickupBranch) pickupBranch.required = !delivery && !pickupBranch.disabled;
    };
    radios.forEach((r) => r.addEventListener('change', upd)); upd();
  }

  // 4) CO-02: cuộn chat xuống cuối
  const log = document.getElementById('chatLog');
  if (log) log.scrollTop = log.scrollHeight;

  // 5) Confirm an action with the shared custom dialog.
  const confirmedForms = new WeakSet();
  document.addEventListener('submit', (event) => {
    const form = event.target;
    if (!(form instanceof HTMLFormElement) || !form.dataset.confirm) return;
    if (confirmedForms.has(form)) {
      confirmedForms.delete(form);
      return;
    }
    event.preventDefault();
    confirmAction(form.dataset.confirm).then((confirmed) => {
      if (!confirmed) return;
      if (!form.reportValidity()) return;
      confirmedForms.add(form);
      if (form.requestSubmit) form.requestSubmit();
      else form.submit();
    });
  }, true);

  function removeRedundantTableHeadings() {
    const content = document.getElementById('ownContent');
    if (!content) return;
    const headings = Array.from(content.querySelectorAll('h1.page-title'));
    if (!headings.length) return;
    content.classList.add('has-staff-page-title');
    const accessibleTitle = document.createElement('h1');
    accessibleTitle.className = 'sr-only';
    accessibleTitle.textContent = headings[0].textContent.trim();
    content.prepend(accessibleTitle);
    headings.forEach((heading) => {
      let parent = heading.parentElement;
      heading.remove();
      parent?.querySelectorAll(':scope > .page-sub').forEach((subtitle) => subtitle.remove());
      while (parent && parent !== content && !parent.children.length && !parent.textContent.trim()) {
        const next = parent.parentElement;
        parent.remove();
        parent = next;
      }
    });
  }

  function initializeServerTablePagination() {
    document.addEventListener('change', (event) => {
      const input = event.target.closest('.table-foot-page-input input');
      if (!input) return;
      const footer = input.closest('.table-foot');
      if (footer?.dataset.clientPaginated === 'true') return;
      const totalPages = Number(footer?.dataset.pageTotal);
      const requested = Number(input.value);
      if (!footer || !Number.isInteger(requested) || !Number.isInteger(totalPages) || totalPages < 1) {
        if (footer) input.value = footer.dataset.pageCurrent || '1';
        return;
      }
      const nextPage = Math.min(Math.max(requested, 1), totalPages);
      input.value = String(nextPage);
      if (nextPage === Number(footer.dataset.pageCurrent)) return;
      const destination = new URL(footer.dataset.pageBase, location.href);
      destination.searchParams.set(footer.dataset.pageParam || 'page', String(nextPage - 1));
      location.assign(destination.href);
    });
    document.addEventListener('keydown', (event) => {
      if (event.key !== 'Enter' || !event.target.matches('.table-foot-page-input input')) return;
      const footer = event.target.closest('.table-foot');
      if (footer?.dataset.clientPaginated === 'true') return;
      event.preventDefault();
      event.target.dispatchEvent(new Event('change', { bubbles: true }));
    });
  }

  initializeTheme();
  initializeFlashToasts();
  initializeActionIcons();
  removeRedundantTableHeadings();
  initializeSmartFilters();
  initializeServerTablePagination();

  const uiObserver = new MutationObserver((records) => {
    if (records.some((record) => Array.from(record.addedNodes).some((node) => node.nodeType === Node.ELEMENT_NODE))) {
      initializeActionIcons();
      initializeSmartFilters();
    }
  });
  uiObserver.observe(document.body, { childList: true, subtree: true });
})();
