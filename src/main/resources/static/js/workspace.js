(function (root) {
  'use strict';

  var STORAGE_KEY = 'lap_page_states_v1';
  var SENSITIVE_NAME = /password|passwd|secret|token|otp|pin/i;

  function pageKey(url, base) {
    try {
      var parsed = new URL(url, base);
      parsed.hash = '';
      parsed.searchParams.sort();
      return parsed.pathname + parsed.search;
    } catch (error) {
      return String(url || '').split('#')[0];
    }
  }

  function controlKey(control, index, occurrence) {
    var identity = control.dataset.stateKey || control.id || control.name || 'field';
    return control.tagName.toLowerCase() + ':' + control.type + ':' + identity + ':' + occurrence;
  }

  function isSensitive(control) {
    return control.type === 'password' || SENSITIVE_NAME.test(control.name || '') || SENSITIVE_NAME.test(control.id || '');
  }

  function isRestorable(control) {
    return !control.closest('form.filter-bar[method="get"], .smart-filter, .smart-filter-dialog');
  }

  root.WorkspaceState = { pageKey: pageKey, controlKey: controlKey, isSensitive: isSensitive, isRestorable: isRestorable };
  if (typeof document === 'undefined') return;

  var html = document.documentElement;
  var desktop = window.matchMedia('(min-width: 1024px)');
  var collapsed = localStorageValue('lap_collapsed') === '1' ? '1' : '0';
  html.dataset.layout = 'sidebar';
  html.dataset.collapsed = collapsed;

  function localStorageValue(key) {
    try {
      return localStorage.getItem(key);
    } catch (error) {
      console.warn('Không thể đọc cài đặt giao diện đã lưu.', error);
      return null;
    }
  }

  function save(key, value) {
    try {
      localStorage.setItem(key, value);
    } catch (error) {
      console.warn('Không thể lưu cài đặt giao diện.', error);
    }
  }

  function setDrawer(open) {
    if (open) html.dataset.drawer = 'open';
    else delete html.dataset.drawer;
  }

  function stateControls() {
    var occurrences = Object.create(null);
    return Array.from(document.querySelectorAll('input, textarea, select')).filter(function (control) {
      return !['hidden', 'button', 'submit', 'reset', 'file', 'image'].includes(control.type)
        && !control.disabled && !isSensitive(control)
        && isRestorable(control);
    }).map(function (control, index) {
      var identity = control.dataset.stateKey || control.id || control.name || 'field';
      occurrences[identity] = (occurrences[identity] || 0) + 1;
      return { control: control, key: controlKey(control, index, occurrences[identity]) };
    });
  }

  function loadStates() {
    try {
      var parsed = JSON.parse(sessionStorage.getItem(STORAGE_KEY) || '{}');
      return parsed && typeof parsed === 'object' && !Array.isArray(parsed) ? parsed : {};
    } catch (error) {
      console.warn('Không thể đọc trạng thái trang đã lưu.', error);
      return {};
    }
  }

  var pageStates = loadStates();
  var currentPageKey = pageKey(location.href, location.href);

  function persistStates() {
    try {
      sessionStorage.setItem(STORAGE_KEY, JSON.stringify(pageStates));
    } catch (error) {
      console.warn('Không thể lưu trạng thái trang.', error);
    }
  }

  function savePageState() {
    var fields = {};
    stateControls().forEach(function (item) {
      var control = item.control;
      var value;
      if (control.type === 'checkbox' || control.type === 'radio') value = { checked: control.checked };
      else if (control.tagName === 'SELECT' && control.multiple) {
        value = { selected: Array.from(control.selectedOptions).map(function (option) { return option.value; }) };
      } else value = { value: control.value };
      fields[item.key] = value;
    });
    pageStates[currentPageKey] = {
      fields: fields,
      scrollX: window.scrollX,
      scrollY: window.scrollY,
      contentScrollTop: document.querySelector('.app-content')?.scrollTop || 0
    };
    persistStates();
  }

  function restorePageState() {
    var state = pageStates[currentPageKey];
    if (!state || !state.fields) return;
    stateControls().forEach(function (item) {
      var saved = state.fields[item.key];
      var control = item.control;
      if (!saved) return;
      if (Object.prototype.hasOwnProperty.call(saved, 'checked')) {
        control.checked = saved.checked;
        control.dispatchEvent(new Event('change', { bubbles: true }));
      } else if (Object.prototype.hasOwnProperty.call(saved, 'selected')) {
        Array.from(control.options).forEach(function (option) {
          option.selected = saved.selected.includes(option.value);
        });
        control.dispatchEvent(new Event('input', { bubbles: true }));
        if (control.closest('.smart-filter-dialog')) control.dispatchEvent(new Event('change', { bubbles: true }));
      } else if (Object.prototype.hasOwnProperty.call(saved, 'value')) {
        control.value = saved.value;
        control.dispatchEvent(new Event('input', { bubbles: true }));
        if (control.tagName === 'SELECT' && control.closest('.smart-filter-dialog')) {
          control.dispatchEvent(new Event('change', { bubbles: true }));
        }
      }
    });
    requestAnimationFrame(function () {
      window.scrollTo(state.scrollX || 0, state.scrollY || 0);
      var content = document.querySelector('.app-content');
      if (content) content.scrollTop = state.contentScrollTop || 0;
    });
  }

  function movePageFiltersToToolbar() {
    var host = document.getElementById('smartSearchHost');
    var forms = Array.from(document.querySelectorAll('#ownContent form.filter-bar[method="get"]:not([data-filter-modal]):not([data-keep-inline-filter])'));
    if (!host || !forms.length) return;

    var button = document.createElement('button');
    button.type = 'button';
    button.className = 'btn-secondary btn-sm smart-filter-advanced';
    button.textContent = 'Lọc nâng cao';
    var dialog = document.createElement('dialog');
    dialog.className = 'smart-filter-dialog';
    dialog.setAttribute('aria-labelledby', 'page-filter-title');
    var header = document.createElement('div');
    header.className = 'smart-filter-dialog-header';
    var title = document.createElement('h2');
    title.id = 'page-filter-title';
    title.textContent = 'Lọc dữ liệu';
    var close = document.createElement('button');
    close.type = 'button';
    close.className = 'app-icon-btn';
    close.setAttribute('aria-label', 'Đóng bộ lọc');
    close.textContent = '×';
    close.addEventListener('click', function () { dialog.close(); });
    header.append(title, close);
    var description = document.createElement('p');
    description.className = 'hint';
    description.textContent = 'Chọn điều kiện và áp dụng để tải lại dữ liệu.';
    var area = document.createElement('section');
    area.className = 'smart-page-filter-area';
    forms.forEach(function (form) {
      form.dataset.filterModal = 'moved';
      area.appendChild(form);
    });
    var footer = document.createElement('div');
    footer.className = 'smart-filter-dialog-footer';
    var apply = document.createElement('button');
    apply.type = 'button';
    apply.className = 'btn-primary btn-sm';
    apply.textContent = 'Áp dụng';
    apply.addEventListener('click', function () { forms[0].requestSubmit(); });
    footer.appendChild(apply);
    dialog.append(header, description, area, footer);
    document.body.appendChild(dialog);
    button.addEventListener('click', function () { dialog.showModal(); });
    host.appendChild(button);
  }

  movePageFiltersToToolbar();
  restorePageState();
  window.addEventListener('pagehide', savePageState);
  window.addEventListener('beforeunload', savePageState);

  document.addEventListener('click', function (event) {
    var clearButton = event.target.closest('[data-clear-target]');
    if (clearButton) {
      var target = document.querySelector(clearButton.dataset.clearTarget);
      if (target instanceof HTMLInputElement || target instanceof HTMLTextAreaElement) {
        target.value = '';
        target.dispatchEvent(new Event('input', { bubbles: true }));
        target.focus();
      }
      return;
    }

    var link = event.target.closest('a[href]');
    if (!link || link.target || link.hasAttribute('download') || event.ctrlKey || event.metaKey || event.shiftKey || event.button !== 0) return;
    var destination;
    try {
      destination = new URL(link.href, location.href);
    } catch (error) {
      return;
    }
    if (destination.origin === location.origin) savePageState();
    setDrawer(false);
  });

  document.addEventListener('click', function (event) {
    var action = event.target.closest('[data-act="toggleCollapse"]');
    if (action) {
      if (html.dataset.layout !== 'sidebar') return;
      html.dataset.collapsed = html.dataset.collapsed === '1' ? '0' : '1';
      save('lap_collapsed', html.dataset.collapsed);
      return;
    }
    if (event.target.closest('#navToggle')) {
      if (desktop.matches) {
        html.dataset.collapsed = html.dataset.collapsed === '1' ? '0' : '1';
        save('lap_collapsed', html.dataset.collapsed);
      } else setDrawer(html.dataset.drawer !== 'open');
    }
  });

  var backdrop = document.getElementById('navBackdrop');
  if (backdrop) backdrop.addEventListener('click', function () { setDrawer(false); });
  desktop.addEventListener('change', function () { setDrawer(false); });

  root.Workspace = {
    open: function (url) { location.assign(url); },
    saveState: savePageState
  };
})(typeof window !== 'undefined' ? window : globalThis);
