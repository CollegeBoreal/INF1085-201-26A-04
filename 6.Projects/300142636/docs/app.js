(() => {
  'use strict';
  const $ = (id) => document.getElementById(id);
  const history = { cpu: [], ram: [] };
  const maxSamples = 42;
  let isFetching = false;

  function text(id, value) { const el = $(id); if (el) el.textContent = String(value); }
  function pct(value) { return Number.isFinite(value) ? value.toFixed(1) + ' %' : '—'; }
  function safePct(value) { return Math.min(100, Math.max(0, Number(value) || 0)); }
  function classify(value) { return value >= 90 ? 'bad' : value >= 75 ? 'warning' : 'good'; }
  function setTag(id, value) {
    const el = $(id); if (!el) return;
    const c = classify(value);
    el.className = 'tag ' + c;
    el.textContent = c === 'bad' ? 'Critique' : c === 'warning' ? 'Élevé' : 'Normal';
  }
  function ring(name, value) {
    const n = safePct(value);
    $(name + '-donut').style.setProperty('--value', String(n));
    text(name + '-ring', Math.round(n) + '%');
    text(name + '-value', pct(value));
    setTag(name + '-tag', n);
  }
  function serviceChip(id, status) {
    const el = $(id); if (!el) return;
    const known = ['active','inactive','failed'].includes(status) ? status : 'unknown';
    el.className = 'status-chip ' + known;
    el.textContent = known === 'active' ? 'Actif' : known === 'inactive' ? 'Inactif' : known === 'failed' ? 'Échec' : 'Inconnu';
  }
  function uptimeLabel(seconds) {
    const s = Math.max(0, Number(seconds) || 0);
    const days = Math.floor(s / 86400);
    const hours = Math.floor((s % 86400) / 3600);
    const mins = Math.floor((s % 3600) / 60);
    return days ? `${days} j ${hours} h` : hours ? `${hours} h ${mins} min` : `${mins} min`;
  }
  function addHistory(cpu, ram) {
    history.cpu.push(safePct(cpu)); history.ram.push(safePct(ram));
    if (history.cpu.length > maxSamples) history.cpu.shift();
    if (history.ram.length > maxSamples) history.ram.shift();
    const xy = (values) => {
      const points = values.length < 2 ? [values[0], values[0]] : values;
      return points.map((v, index) => ({x: index * 640 / (points.length - 1), y: 220 - v * 2.12}));
    };
    for (const name of ['cpu', 'ram']) {
      const points = xy(history[name]);
      $(name + '-line').setAttribute('points', points.map(p => `${p.x.toFixed(1)},${p.y.toFixed(1)}`).join(' '));
      const last = points[points.length - 1];
      $(name + '-point').setAttribute('cx', last.x.toFixed(1));
      $(name + '-point').setAttribute('cy', last.y.toFixed(1));
      $(name + '-point').setAttribute('opacity', '1');
    }
    text('samples-count', `${history.cpu.length} mesure${history.cpu.length > 1 ? 's' : ''}`);
  }

  function timeLength(seconds) {
    const n = Number(seconds);
    if (!Number.isFinite(n)) return '—';
    return n % 60 === 0 ? `${n / 60} min` : `${n} s`;
  }
  function renderFail2ban(data) {
    const status = $('f2b-status');
    if (!data || !data.available) {
      status.textContent = 'Données indisponibles';
      status.className = 'f2b-status warn';
      text('f2b-updated', 'Vérifier le collecteur');
      return;
    }
    text('f2b-current-failed', data.currently_failed);
    text('f2b-total-failed', data.total_failed);
    text('f2b-current-banned', data.currently_banned);
    text('f2b-total-banned', data.total_banned);
    text('f2b-maxretry', data.maxretry);
    text('f2b-findtime', timeLength(data.findtime));
    text('f2b-bantime', timeLength(data.bantime));
    status.className = 'f2b-status ' + (data.stale ? 'warn' : 'ok');
    status.textContent = data.stale ? 'Collecte ancienne' : 'Collecte active';
    text('f2b-updated', 'Données fictives');
  }

  function render(data) {
    ring('cpu', data.cpu.percent);
    ring('ram', data.ram.percent);
    ring('disk', data.disk.percent);
    text('cpu-sub', `${data.cpu.logical_cores} cœurs logiques`);
    text('cpu-foot', 'Charge simulée — exemple');
    text('ram-sub', `${data.ram.used_gib} / ${data.ram.total_gib} GiB`);
    text('disk-sub', `${data.disk.used_gib} / ${data.disk.total_gib} GiB`);

    const entries = Object.entries(data.services);
    const active = entries.filter(([, status]) => status === 'active').length;
    text('services-value', `${active} / ${entries.length}`);
    const servicesTag = $('services-tag');
    servicesTag.className = 'tag ' + (active === entries.length ? 'good' : 'warning');
    servicesTag.textContent = active === entries.length ? 'Tous actifs' : 'À vérifier';
    for (const [name, status] of entries) serviceChip('service-' + name, status);

    text('hero-host', data.hostname);
    text('hero-os', data.os);
    text('infra-host', data.hostname);
    text('infra-os', data.os);
    text('infra-kernel', 'Noyau ' + data.kernel);
    text('uptime-value', uptimeLabel(data.uptime_seconds));
    text('ip-value', data.ip);
    text('kernel-value', data.kernel);
    text('cores-value', data.cpu.logical_cores);
    text('net-sent', data.network.sent_gib + ' GiB');
    text('net-received', data.network.received_gib + ' GiB');

    renderFail2ban(data.fail2ban_stats);

    const ufw = data.ufw_configuration;
    text('ufw-status', ufw === 'enabled' ? 'Activé (config.)' : ufw === 'disabled' ? 'Désactivé (config.)' : 'Statut inconnu');
    text('ufw-caption', 'Source : /etc/ufw/ufw.conf');
    text('overall-label', active === entries.length ? 'Services opérationnels' : 'Vérification nécessaire');
    text('overall-info', active === entries.length ? `${active} services contrôlés actifs` : `${active} service(s) actif(s) sur ${entries.length}`);
    text('last-update', 'Simulation actualisée : ' + new Date(data.timestamp).toLocaleTimeString('fr-CA'));
    text('connection-label', 'Mode démonstration');
    document.querySelector('.live-pill').classList.remove('offline');
    addHistory(data.cpu.percent, data.ram.percent);
  }

  // Démo entièrement statique : aucun fetch, appel réseau ou accès aux données réelles.
  let tick = 0;
  function simulatedStatus() {
    tick += 1;
    const cpu = Math.round((35 + 17 * Math.sin(tick * 0.73) + 6 * Math.cos(tick * 1.17)) * 10) / 10;
    const ram = Math.round((43 + 2 * Math.sin(tick * 0.22)) * 10) / 10;
    return {
      cpu: { logical_cores: 4, percent: cpu },
      ram: { percent: ram, total_gib: 3.9, used_gib: +(3.9 * ram / 100).toFixed(1) },
      disk: { percent: 42.2, total_gib: 28.9, used_gib: 12.2 },
      hostname: 'demo-linux',
      ip: '192.0.2.10', // Documentation IP TEST-NET-1 (RFC 5737)
      os: 'Linux Mint 22.3 — Exemple',
      kernel: '7.x (exemple)',
      network: { received_gib: 0.2, sent_gib: 0.1 },
      uptime_seconds: 86400 * 2 + tick * 10,
      services: { ssh: 'active', nginx: 'active', fail2ban: 'active', cyberlab: 'active' },
      ufw_configuration: 'enabled',
      fail2ban_stats: {
        available: true, stale: false, age_seconds: 0, jail: 'sshd',
        currently_failed: tick % 3, total_failed: 12 + Math.floor(tick / 8),
        currently_banned: 0, total_banned: 2, maxretry: 5, findtime: 600, bantime: 600
      },
      timestamp: new Date().toISOString()
    };
  }
  function refresh() {
    // L'utilisateur voit une simulation et non la VM de laboratoire.
    render(simulatedStatus());
  }
  $('refresh-button').addEventListener('click', refresh);
  refresh();
  setInterval(() => { if (!document.hidden) refresh(); }, 10000);
})();
