(function () {
  'use strict';

  const money = new Intl.NumberFormat('vi-VN', { notation: 'compact', maximumFractionDigits: 1 });
  const charts = Array.from(document.querySelectorAll('[data-chart]'));
  const dataSets = new Map();
  const chartSources = new Map();
  document.querySelectorAll('.dashboard-chart-source').forEach((container) => {
    const setName = container.dataset.chartSet || 'default';
    chartSources.set(setName, container);
    const totals = new Map();
    container.querySelectorAll('[data-chart-row]').forEach((row) => {
      const key = row.dataset.date;
      if (!key) return;
      const value = totals.get(key) || { date: key, orders: 0, revenue: 0, profit: 0 };
      value.orders += Number(row.dataset.orders || 0);
      value.revenue += Number(row.dataset.revenue || 0);
      value.profit += Number(row.dataset.profit || 0);
      totals.set(key, value);
    });
    dataSets.set(setName, Array.from(totals.values()));
  });

  function draw(chart) {
    const canvas = chart.querySelector('canvas');
    const empty = chart.querySelector('.dashboard-chart-empty');
    if (!canvas) return;
    const key = chart.dataset.chart;
    const setName = chart.dataset.chartSet || 'default';
    let days = dataSets.get(setName) || [];
    if (setName === 'weekly') {
      const byDate = new Map(days.map((day) => [day.date, day]));
      days = [];
      const endDate = chartSources.get(setName)?.dataset.chartEnd;
      const [, year, month, dayOfMonth] = /^(\d{4})-(\d{2})-(\d{2})$/.exec(endDate || '') || [];
      const today = year ? new Date(Number(year), Number(month) - 1, Number(dayOfMonth)) : new Date();
      for (let offset = 6; offset >= 0; offset -= 1) {
        const date = new Date(today);
        date.setDate(today.getDate() - offset);
        const label = `${String(date.getDate()).padStart(2, '0')}/${String(date.getMonth() + 1).padStart(2, '0')}`;
        days.push(byDate.get(label) || { date: label, orders: 0, revenue: 0, profit: 0 });
      }
    }
    const values = days.map((day) => Number(day[key] || 0));
    const hasData = values.some((value) => value !== 0);
    canvas.hidden = !hasData;
    if (empty) empty.hidden = hasData;
    if (!hasData) return;

    const rect = canvas.getBoundingClientRect();
    const ratio = window.devicePixelRatio || 1;
    const width = Math.max(280, rect.width);
    const height = 220;
    canvas.width = width * ratio;
    canvas.height = height * ratio;
    canvas.style.height = `${height}px`;
    const context = canvas.getContext('2d');
    context.scale(ratio, ratio);

    const style = getComputedStyle(document.documentElement);
    const ink = style.getPropertyValue('--ink-3').trim() || '#5a6a63';
    const grid = style.getPropertyValue('--line').trim() || '#dce7e1';
    const accent = key === 'orders' ? '#3684c5' : key === 'profit' ? '#8764c2' : '#0e9470';
    const left = key === 'orders' ? 34 : 50;
    const right = 12;
    const top = 14;
    const bottom = 34;
    const plotWidth = width - left - right;
    const plotHeight = height - top - bottom;
    const max = Math.max(...values, 1);
    const ceiling = max * 1.15;

    context.font = '11px Inter, sans-serif';
    context.textBaseline = 'middle';
    context.lineWidth = 1;
    for (let line = 0; line <= 3; line += 1) {
      const y = top + (plotHeight * line) / 3;
      context.strokeStyle = grid;
      context.beginPath();
      context.moveTo(left, y);
      context.lineTo(width - right, y);
      context.stroke();
      const tickValue = ceiling * (1 - line / 3);
      context.fillStyle = ink;
      context.textAlign = 'right';
      context.fillText(key === 'orders' ? String(Math.round(tickValue)) : money.format(tickValue), left - 8, y);
    }

    const pointX = (index) => left + (plotWidth * index) / Math.max(days.length - 1, 1);
    const pointY = (value) => top + plotHeight * (1 - value / ceiling);

    if (key === 'orders') {
      const slot = plotWidth / days.length;
      values.forEach((value, index) => {
        const barWidth = Math.min(28, slot * 0.48);
        const barHeight = (value / ceiling) * plotHeight;
        const x = left + slot * index + (slot - barWidth) / 2;
        const y = top + plotHeight - barHeight;
        context.fillStyle = accent;
        context.beginPath();
        context.roundRect(x, y, barWidth, Math.max(2, barHeight), [5, 5, 2, 2]);
        context.fill();
      });
    } else {
      context.beginPath();
      values.forEach((value, index) => {
        const x = pointX(index);
        const y = pointY(value);
        if (index === 0) context.moveTo(x, y);
        else context.lineTo(x, y);
      });
      context.lineTo(pointX(days.length - 1), top + plotHeight);
      context.lineTo(pointX(0), top + plotHeight);
      context.closePath();
      context.fillStyle = key === 'profit' ? 'rgb(135 100 194 / 0.10)' : 'rgb(14 148 112 / 0.10)';
      context.fill();

      context.beginPath();
      values.forEach((value, index) => {
        const x = pointX(index);
        const y = pointY(value);
        if (index === 0) context.moveTo(x, y);
        else context.lineTo(x, y);
      });
      context.strokeStyle = accent;
      context.lineWidth = 2.5;
      context.lineJoin = 'round';
      context.stroke();
      values.forEach((value, index) => {
        context.beginPath();
        context.arc(pointX(index), pointY(value), 3.5, 0, Math.PI * 2);
        context.fillStyle = accent;
        context.fill();
        context.strokeStyle = style.getPropertyValue('--card').trim() || '#fff';
        context.lineWidth = 2;
        context.stroke();
      });
    }

    const slot = plotWidth / days.length;
    context.fillStyle = ink;
    context.textAlign = 'center';
    days.forEach((day, index) => {
      const x = key === 'orders' ? left + slot * index + slot / 2 : pointX(index);
      context.fillText(day.date, x, height - 12);
    });
  }

  if (!charts.length) return;
  const redraw = () => charts.forEach(draw);
  if ('ResizeObserver' in window) {
    const observer = new ResizeObserver(redraw);
    charts.forEach((chart) => observer.observe(chart));
  } else {
    window.addEventListener('resize', redraw, { passive: true });
  }
  redraw();
})();
