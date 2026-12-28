(async () => {
  const fp = {
    is_touch: ('ontouchstart' in window || navigator.maxTouchPoints > 0),
    webdriver: !!navigator.webdriver, screen_w: screen.width, screen_h: screen.height,
    color_depth: screen.colorDepth, timezone: Intl.DateTimeFormat().resolvedOptions().timeZone,
    lang: navigator.language, platform: navigator.platform,
    hardware_concurrency: navigator.hardwareConcurrency || 0, device_memory: navigator.deviceMemory || 0,
    touch: 'ontouchstart' in window, has_webgl: false, webgl_renderer: 'none', canvas_hash: 'err',
    behavior: { mouse_events: 0, raf_jitter_ms: 0, visibility_ms: 0 },
  };
  try {
    const gl = document.createElement('canvas').getContext('webgl');
    const dbg = gl.getExtension('WEBGL_debug_renderer_info');
    fp.webgl_renderer = dbg ? gl.getParameter(dbg.UNMASKED_RENDERER_WEBGL) : 'none';
    fp.has_webgl = !!fp.webgl_renderer && fp.webgl_renderer !== 'none';
  } catch (e) {}
  try {
    const c = document.createElement('canvas'); c.width = 200; c.height = 50;
    const ctx = c.getContext('2d');
    ctx.textBaseline = 'top'; ctx.font = '14px Arial';
    ctx.fillText('fp-' + (navigator.language || 'x'), 2, 2);
    fp.canvas_hash = c.toDataURL().slice(-32);
  } catch (e) {}
  let mouse_events = 0, raf_jitter = 0, last = performance.now(), vis_ms = 0, vis_start = performance.now();
  window.addEventListener('mousemove', () => { mouse_events++; }, { passive: true });
  window.addEventListener('touchstart', () => { mouse_events++; }, { passive: true });
  document.addEventListener('visibilitychange', () => {
    if (document.hidden) { vis_ms += performance.now() - vis_start; }
    else { vis_start = performance.now(); }
  });
  const raf = (t) => {
    const d = t - last; last = t;
    if (d > 0 && d < 50) raf_jitter += Math.abs(d - 16.67);
    if (performance.now() - vis_start < 600) requestAnimationFrame(raf);
  };
  requestAnimationFrame(raf);
  await new Promise(r => setTimeout(r, 600));
  fp.behavior.mouse_events = mouse_events;
  fp.behavior.raf_jitter_ms = raf_jitter / 30;
  fp.behavior.visibility_ms = vis_ms + (performance.now() - vis_start);
  try {
    const r = await fetch('/_gate', {
      method: 'POST', headers: {'content-type': 'application/json'},
      body: JSON.stringify(fp), credentials: 'same-origin',
    });
    const d = await r.json();
    if (d.decoy) { location.href = 'https://www.msn.com/'; return; }
    if (d.route === 'video') {
      const m = location.pathname.match(/\/g\/(.+)/);
      if (m) location.href = '/r/' + m[1] + (location.search || '');
    }
  } catch (e) {}
})();
