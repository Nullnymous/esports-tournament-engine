// common.js - shared by every page: fetch helper, message box, login dialog, team badge

// one helper for every request. The browser sends the session cookie by itself.
async function api(method, url, body) {
  const opts = { method, headers: {} };
  if (body !== undefined) {
    opts.headers['Content-Type'] = 'application/json';
    opts.body = JSON.stringify(body);
  }
  const res = await fetch(url, opts);
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.error || `Request failed (${res.status})`);
  return data;
}

function showMsg(text, ok = true) {
  const box = document.getElementById('msg');
  box.textContent = text;
  box.className = ok ? 'ok' : 'err';
  clearTimeout(showMsg.t);
  showMsg.t = setTimeout(() => { box.className = ''; }, 3500);
}

// escape text before putting it into innerHTML (no HTML injection from data)
function esc(v) {
  return String(v ?? '').replace(/[&<>"']/g, (c) =>
    ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

// team name -> logo_url, filled once per page by loadTeamLogos()
const TEAM_LOGOS = {};
async function loadTeamLogos() {
  try {
    for (const t of await api('GET', '/teams')) if (t.logo_url) TEAM_LOGOS[t.name] = t.logo_url;
  } catch (e) { /* no logos: badges fall back to initials */ }
}

// team badge: the logo on a tile in the team's colour, or the initials if there is no logo.
// The colour comes from the name, so a team always gets the same colour.
function teamBadge(name) {
  if (!name) return '<span class="avatar tbd" aria-hidden="true">?</span>';
  let hash = 0;
  for (const ch of name) hash = (hash * 31 + ch.charCodeAt(0)) % 360;
  const logo = TEAM_LOGOS[name];
  if (logo) {
    return `<span class="avatar logo" style="--hue:${hash}" aria-hidden="true"><img src="${esc(logo)}" alt=""></span>`;
  }
  const initials = name.split(/\s+/).map((w) => w[0]).join('').slice(0, 3).toUpperCase();
  return `<span class="avatar" style="--hue:${hash}" aria-hidden="true">${esc(initials)}</span>`;
}

let currentUser = null;

// header: "Log in" button + a login dialog, or the logged-in user. Then onChange(user).
async function setupLogin(onChange) {
  const who = document.getElementById('who');
  try {
    currentUser = (await api('GET', '/auth/me')).user;
  } catch (e) {
    currentUser = null;
  }

  if (currentUser) {
    who.innerHTML = `${currentUser.profile_picture_url ? `<img class="who-avatar" src="${esc(currentUser.profile_picture_url)}" alt="" onerror="this.remove()">` : ''}<span class="who-name">${esc(currentUser.display_name || currentUser.username)}</span>
      <span class="role">${esc(currentUser.role)}</span>
      <a class="small light settings-link" href="settings.html">Settings</a>
      <button class="small light" id="logoutBtn">Log out</button>`;
    document.getElementById('logoutBtn').onclick = async () => {
      await api('POST', '/auth/logout');
      location.reload();
    };
  } else {
    who.innerHTML = '<button class="small" id="openLogin">Log in</button>';
    const dlg = document.createElement('dialog');
    dlg.className = 'login';
    dlg.setAttribute('aria-labelledby', 'loginTitle');
    dlg.innerHTML = `
      <form method="dialog" id="loginForm">
        <h2 id="loginTitle">Log in to MatchPoint</h2>
        <label class="field">Username <input id="u" autocomplete="username" required></label>
        <label class="field">Password <input id="p" type="password" autocomplete="current-password" required></label>
        <p class="form-error" id="loginError" role="alert"></p>
        <div class="dialog-actions">
          <button type="submit" id="loginBtn">Log in</button>
          <button type="button" class="light" id="regBtn">Create account</button>
          <button type="button" class="link" id="closeLogin">Cancel</button>
        </div>
      </form>`;
    document.body.appendChild(dlg);

    const err = (t) => { document.getElementById('loginError').textContent = t; };
    const read = () => ({ username: document.getElementById('u').value, password: document.getElementById('p').value });
    document.getElementById('openLogin').onclick = () => { err(''); dlg.showModal(); document.getElementById('u').focus(); };
    document.getElementById('closeLogin').onclick = () => dlg.close();
    document.getElementById('loginForm').onsubmit = async (e) => {
      e.preventDefault();
      try {
        await api('POST', '/auth/login', read());
        location.reload();
      } catch (ex) { err(ex.message); }
    };
    document.getElementById('regBtn').onclick = async () => {
      try {
        await api('POST', '/auth/register', read());
        err('');
        showMsg('Account created. Log in to continue.');
      } catch (ex) { err(ex.message); }
    };
  }
  if (onChange) onChange(currentUser);
}

// '2026-11-01' -> '1 Nov 2026'
function shortDate(d) {
  if (!d) return '';
  const M = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  const [y, m, day] = d.split('-').map(Number);
  return `${day} ${M[m - 1]} ${y}`;
}

// Custom dropdown on top of a normal <select>: the select keeps the value and still
// fires 'change', this only replaces how it looks (the native menu cannot be styled).
// Each <option> can have data-sub="..." for a second line. Returns a refresh() function.
function eventPicker(sel) {
  const wrap = document.createElement('div');
  wrap.className = 'picker';
  sel.after(wrap);
  sel.classList.add('visually-hidden');
  sel.tabIndex = -1;
  sel.setAttribute('aria-hidden', 'true');
  wrap.innerHTML = `
    <button type="button" class="picker-btn" aria-haspopup="listbox" aria-expanded="false">
      <span class="picker-label"></span>
      <svg width="18" height="18" viewBox="0 0 24 24" aria-hidden="true"><path d="M6 9l6 6 6-6" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></svg>
    </button>
    <ul class="picker-list" role="listbox" tabindex="-1" hidden></ul>`;
  const btn = wrap.querySelector('.picker-btn');
  const list = wrap.querySelector('.picker-list');
  btn.setAttribute('aria-label', sel.getAttribute('aria-label') || 'Choose');

  const items = () => [...list.querySelectorAll('[role="option"]')];

  function refresh() {
    const opts = [...sel.options];
    const cur = opts.find((o) => o.value === sel.value) || opts[0];
    wrap.querySelector('.picker-label').textContent = cur ? cur.textContent : '';
    list.innerHTML = opts.map((o) => `
      <li role="option" tabindex="-1" data-val="${esc(o.value)}" aria-selected="${o.value === sel.value}">
        <span class="opt-name">${esc(o.textContent)}</span>
        ${o.dataset.sub ? `<span class="opt-sub">${esc(o.dataset.sub)}</span>` : ''}
      </li>`).join('');
  }
  function open() {
    list.hidden = false;
    btn.setAttribute('aria-expanded', 'true');
    (items().find((li) => li.getAttribute('aria-selected') === 'true') || items()[0])?.focus();
  }
  function close(focusButton) {
    list.hidden = true;
    btn.setAttribute('aria-expanded', 'false');
    if (focusButton) btn.focus();
  }
  function choose(val) {
    close(true);
    if (val === sel.value) return;
    sel.value = val;
    refresh();
    sel.dispatchEvent(new Event('change'));
  }

  btn.onclick = () => (list.hidden ? open() : close());
  btn.onkeydown = (e) => { if (e.key === 'ArrowDown') { e.preventDefault(); open(); } };
  list.onclick = (e) => { const li = e.target.closest('[role="option"]'); if (li) choose(li.dataset.val); };
  list.onkeydown = (e) => {
    const all = items();
    const i = all.indexOf(document.activeElement);
    if (e.key === 'ArrowDown') { e.preventDefault(); all[Math.min(i + 1, all.length - 1)].focus(); }
    else if (e.key === 'ArrowUp') { e.preventDefault(); all[Math.max(i - 1, 0)].focus(); }
    else if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); if (all[i]) choose(all[i].dataset.val); }
    else if (e.key === 'Escape') { e.preventDefault(); close(true); }
    else if (e.key === 'Tab') close();
  };
  document.addEventListener('click', (e) => { if (!wrap.contains(e.target)) close(); });

  refresh();
  return refresh;
}
