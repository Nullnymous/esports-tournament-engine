// Knockout bracket, shown in the Bracket tab of index.html.
// loadBracket(eventId) gets the bracket of one event and draws it into #brackets.
// drawWires() needs the boxes to be on screen, so call it again when the tab is opened.

// name of a round counted from the end: last = Final
function roundName(r, total) {
  const fromEnd = total - r;
  if (fromEnd === 0) return 'Final';
  if (fromEnd === 1) return 'Semi-finals';
  if (fromEnd === 2) return 'Quarter-finals';
  return `Round ${r}`;
}

function teamRow(m, name, score, won) {
  if (!name) return `<div class="bt tbd"><span>To be decided</span><b></b></div>`;
  const cls = !m || !m.winner ? '' : (won ? 'won' : 'lost');
  const showScore = m && m.status !== 'scheduled';
  return `<div class="bt ${cls}">${teamBadge(name)}<span>${esc(name)}</span><b>${showScore ? score : ''}</b></div>`;
}

// one match box. m can be undefined = a slot that has no match yet
function matchBox(m, round, slot) {
  // date / status shows as a tooltip, the box itself only has the two teams
  const tip = !m ? 'Waiting for earlier matches'
    : m.status === 'finished' ? 'Final result'
    : m.status === 'live' ? 'Live now'
    : (m.scheduled_at ? 'Starts ' + m.scheduled_at.slice(0, 16) : 'Time not set');
  return `
    <div class="bm ${m && m.status === 'live' ? 'is-live' : ''}" title="${esc(tip)}" data-round="${round}" data-slot="${slot}" data-done="${m && m.winner ? 1 : 0}">
      ${teamRow(m, m && m.team1, m && m.team1_score, m && m.winner && m.winner === m.team1)}
      ${teamRow(m, m && m.team2, m && m.team2_score, m && m.winner && m.winner === m.team2)}
    </div>`;
}

function drawStage(st) {
  const R = st.rounds;
  const find = (r, s) => st.matches.find((m) => m.bracket_round === r && m.bracket_slot === s);
  const cols = [];

  // left half: rounds 1..R-1, first half of the slots
  for (let r = 1; r < R; r++) {
    const n = st.first_round_slots / 2 ** (r - 1);
    let html = '';
    for (let s = 1; s <= n / 2; s++) html += matchBox(find(r, s), r, s);
    cols.push({ title: roundName(r, R), html, side: 'left' });
  }
  // the final in the middle
  const final = find(R, 1);
  cols.push({ title: 'Final', html: matchBox(final, R, 1), side: 'center' });
  // right half: rounds R-1..1, second half of the slots
  for (let r = R - 1; r >= 1; r--) {
    const n = st.first_round_slots / 2 ** (r - 1);
    let html = '';
    for (let s = n / 2 + 1; s <= n; s++) html += matchBox(find(r, s), r, s);
    cols.push({ title: roundName(r, R), html, side: 'right' });
  }

  const champion = final && final.winner
    ? `<div class="champion"><span>Champion</span><strong>${esc(final.winner)}</strong></div>` : '';
  const perSide = Math.max(1, st.first_round_slots / 2);

  return `
    <section class="card bracket-card">
      <h2>${esc(st.stage)}</h2>
      ${champion}
      <div class="bracket-scroll">
        <div class="bracket" style="--cols:${cols.length}; --height:${perSide * 120}px" data-stage="${st.stage_id}">
          <svg class="wires" aria-hidden="true"></svg>
          ${cols.map((c) => `
            <div class="bcol ${c.side}">
              <h3>${c.title}</h3>
              <div class="bcol-body">${c.html}</div>
            </div>`).join('')}
        </div>
      </div>
    </section>`;
}

// connector lines: from each match to the match its winner goes to
function drawWires() {
  document.querySelectorAll('.bracket').forEach((br) => {
    const svg = br.querySelector('svg.wires');
    const base = br.getBoundingClientRect();
    svg.setAttribute('width', br.scrollWidth);
    svg.setAttribute('height', br.scrollHeight);
    const boxes = [...br.querySelectorAll('.bm')];
    const at = (r, s) => boxes.find((b) => +b.dataset.round === r && +b.dataset.slot === s);
    // winners' lines are drawn last, so a shared segment is never painted over by a grey one
    let grey = '';
    let lit = '';
    boxes.forEach((b) => {
      const r = +b.dataset.round;
      const s = +b.dataset.slot;
      const next = at(r + 1, Math.ceil(s / 2));
      if (!next) return;
      const a = b.getBoundingClientRect();
      const n = next.getBoundingClientRect();
      const goesRight = n.left > a.left;
      const x1 = (goesRight ? a.right : a.left) - base.left;
      const y1 = a.top + a.height / 2 - base.top;
      const x2 = (goesRight ? n.left : n.right) - base.left;
      const y2 = n.top + n.height / 2 - base.top;
      const xm = (x1 + x2) / 2;
      const d = `M${x1} ${y1} H${xm} V${y2} H${x2}`;
      if (b.dataset.done === '1') lit += `<path class="lit" d="${d}" />`;
      else grey += `<path d="${d}" />`;
    });
    svg.innerHTML = grey + lit;
  });
}

async function loadBracket(eventId) {
  const box = document.getElementById('brackets');
  const stages = await api('GET', `/events/${eventId}/bracket`);
  box.innerHTML = stages.length ? stages.map(drawStage).join('')
    : `<div class="card"><h2>No bracket yet</h2>
         <p class="muted">This event has no knockout matches. An admin can add first-round matches with a bracket round and slot on the Manage page.</p></div>`;
  drawWires();
}

let wireTimer;
window.addEventListener('resize', () => { clearTimeout(wireTimer); wireTimer = setTimeout(drawWires, 100); });
if (document.fonts) document.fonts.ready.then(drawWires);   // boxes change size once the font loads
