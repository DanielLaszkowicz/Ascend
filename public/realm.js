let realmMode = 'world',
  focusId = 1,
  scrollTree = 0
const positionsWorld = {
  face: [28, 22],
  body: [16, 46],
  style: [26, 70],
  hard: [50, 77],
  social: [72, 22],
  dating: [84, 46],
  sales: [74, 70],
}
const groupTopics = (k) => topics.filter((t) => t.area === k)
const unlocked = (t) => t.requires.every((i) => complete(by(topics, i)))
const pickNext = (ts) =>
  ts.find((t) => !complete(t) && unlocked(t) && count(t)) ||
  ts.find((t) => !complete(t) && unlocked(t)) ||
  ts.find((t) => !complete(t)) ||
  ts[0]
function crest(k) {
  let n = keys.indexOf(k)
  return `<span class="seal"><span style="background-position:${((n % 4) * 100) / 3}% ${n > 3 ? 100 : 0}%"></span></span>`
}
function sky(preview = false) {
  let lines = '',
    nodes = ''
  let points = Object.entries(positionsWorld)
  const arc = (a, b, bend = 0) => {
    let [x, y] = a,
      [u, v] = b
    let d = `M${x} ${y} Q${(x + u) / 2} ${(y + v) / 2 + bend} ${u} ${v}`
    lines += `<path d="${d}"/><path class="sparkline" d="${d}"/>`
  }
  const order = ['face', 'body', 'style', 'hard', 'sales', 'dating', 'social']
  order
    .slice(1)
    .forEach((k, i) =>
      arc(positionsWorld[order[i]], positionsWorld[k], i < 3 ? [-5, 4, 4][i] : [4, 4, -5][i - 3]),
    )
  points.forEach(([k, [x, y]], i) => {
    let ts = groupTopics(k),
      n = ts.map(count).reduce((a, b) => a + b, 0)
    let stars = ''
    for (let side of [-1, 1]) {
      let prev = [x, y]
      const group = ts.filter((_, j) => j % 2 === (side === 1 ? 1 : 0))
      group.forEach((t, j) => {
        const s = (j + 1) / group.length,
          sign = x > 50 ? -1 : 1
        let px = x + side * (4 + 9 * s) * sign,
          py = y - 2 - Math.sin(s * 3) * 6 - ((j * 7) % 4)
        if (k === 'hard') py = y + 2 + Math.sin(s * 3) * 3 + j * 0.6
        if (k === 'body' || k === 'dating') py = y - 2 - 9 * s + Math.sin(s * 9) * 2
        if (!preview) arc(prev, [px, py])
        prev = [px, py]
        stars += `<button class="star ${pathTo(destination()).includes(t) ? 'tracked' : ''} ${complete(t) ? 'earned' : unlocked(t) ? 'lit' : ''}" style="left:${px}%;top:${py}%" data-act="skill" data-id="${t.id}" aria-label="${esc(t.title)}"><span>${esc(t.title)}</span></button>`
      })
    }
    const inside =
      crest(k) + `<span class="siglabel">${areas[k].name}<small>${n} / ${ts.length * 3}</small></span>`
    nodes += preview
      ? `<span class="sig" style="left:${x}%;top:${y}%">${inside}</span>`
      : stars +
        `<button class="sig ${destination()?.area === k ? 'marked' : ''}" data-act="branch" data-id="${k}" style="left:${x}%;top:${y}%">${inside}</button>`
  })
  return `<svg class="threads" viewBox="0 0 100 100" preserveAspectRatio="none">${lines}</svg>${nodes}`
}
function miniGraph() {
  return `<span class="previewSky">${sky(true)}</span>`
}
function mapView() {
  if (realmMode === 'graph') return fullGraphView()
  let done = topics.reduce((s, t) => s + count(t), 0),
    last = by(topics, Number(localStorage.getItem('last-skill'))),
    next = pathTo(destination())[0] || (last && !complete(last) ? last : pickNext(topics))
  let world = realmMode === 'world'
  return `<section class="atlasgame ${world ? 'overworld' : 'branchview'}">
 <div class="gamebar">
 ${btn(world ? 'menu' : 'world', I(world ? 'menu' : 'arrow-left', 21), '', 'hudicon', world ? 'Menu' : 'Wróć do mapy')}
 <div class="worldTitle"><small>${world ? 'Danny Ascending' : 'Mapa wiedzy'}</small><h1>${world ? 'Drzewo rozwoju' : areas[by(topics, focusId).area].name}</h1></div>
 <div class="spacer"></div>
 <div class="xp"><b>Poziom ${pad(1 + Math.floor(done / 10))}</b><span>${done * 10} XP</span><i style="--pct:${(done % 10) * 10}%"></i></div>
 ${ib('search', 'search', '', 'Szukaj')}${ib('rules', 'circle-help', '', 'Jak grać?')}
 </div>
 ${world ? `<div class="land">${sky()}</div><div class="embers">${Array.from({ length: 34 }, (_, i) => `<i style="left:${(i * 53) % 99}%;top:${30 + ((i * 37) % 70)}%;animation-delay:-${i * 0.73}s"></i>`).join('')}</div>` : skillTree()}
 <div class="gamefoot">${btn('world', I('compass') + ' Mapa', '', 'footbtn ' + (world ? 'on' : ''))}${btn('graph', I('network') + ' Pełny graf', '', 'footbtn')}${btn('go', I('calendar-days') + ' Dzisiaj', 'home', 'footbtn')}
 <div class="spacer"></div>${destination() ? journey() : '<small>' + done + ' / 234 kroków</small>'}${btn('skill', (done === 234 ? 'Przegląd' : destination() || last || done ? 'Kontynuuj' : 'Rozpocznij') + I('chevron-right'), next.id, 'quest')}</div></section>`
}
function skillTree() {
  const t = by(topics, focusId),
    ts = groupTopics(t.area)
  const coords = new Map(ts.map((u, i) => [u.id, [50 + [-4, 19, -16, 10, -10, 17][i % 6], 80 + i * 113]]))
  const road = pathTo(destination() || t)
  let paths = '',
    nodes = ''
  ts.forEach((v, i) => {
    let [x, y] = coords.get(v.id)
    const parents = v.requires.filter((id) => coords.has(id))
    parents.forEach((id, j) => {
      let [px, py] = coords.get(id),
        bend = y - py > 120 ? (j % 2 ? 96 : 4) : 50
      paths += `<path d="M${px} ${py} C${bend} ${py + 65} ${bend} ${y - 65} ${x} ${y}" class="${complete(by(topics, id)) ? 'activepath' : road.includes(v) && road.includes(by(topics, id)) ? 'road' : ''}"/>`
    })
    let status = complete(v) ? 'won' : unlocked(v) ? 'open' : 'waiting'
    nodes += `<button class="skillnode ${road.includes(v) ? 'enroute' : ''} ${status} ${v === t ? 'chosen' : ''}" style="left:${x}%;top:${y}px" data-act="skill" data-id="${v.id}">${progressGlyph(v)}<b>${esc(v.title)}<small>${count(v)} / 3</small></b></button>`
  })
  let h = ts.length * 113 + 85
  const dep = (id) => {
    let v = by(topics, id)
    return btn(
      'skill',
      I(complete(v) ? 'circle-check' : 'diamond', 14) + esc(v.title) + I('chevron-right', 13),
      id,
      'dep',
    )
  }
  const after = topics.filter((u) => u.requires.includes(t.id))
  return `<div class="gamegrid">
 <div class="skillpanel"><div class="switcher">${keys.map((k) => btn('branch', crest(k), k, k === t.area ? 'here' : '', areas[k].name)).join('')}</div>
 <div class="skillscroll"><div class="track" style="height:${h}px"><svg viewBox="0 0 100 ${h}" preserveAspectRatio="none">${paths}</svg>${nodes}</div></div></div>
 <section class="skillinfo"><div class="topnote">Tydzień ${pad(t.week)}　/　${count(t)} z 3　/　30 XP</div>
 <h2>${esc(t.title)}</h2>
 ${!complete(t) ? btn('follow', I('flag', 15) + (destination() === t ? ' Przestań śledzić' : ' Śledź misję'), t.id, 'follow') : kicker('Ukończono · 30 XP')}
 ${destination() === t && !unlocked(t) ? btn('itinerary', 'Cała droga ' + I('route', 14), '', 'follow') : ''}
 ${
   !unlocked(t) && !complete(t)
     ? `<p>Najpierw ukończ poniższe tematy, żeby odblokować tę ścieżkę.</p>${t.requires
         .filter((id) => !complete(by(topics, id)))
         .map(dep)
         .join('')}`
     : ''
 }
 ${t.steps.map((s, i) => `<div class="skilltask">${S.done[s.id] || (unlocked(t) && t.steps.slice(0, i).every((a) => S.done[a.id])) ? btn('tick', S.done[s.id] ? I('check', 16) : '+', s.id, 'check ' + (S.done[s.id] ? 'checked' : ''), S.done[s.id] ? 'Cofnij krok' : 'Ukończ krok') : I('lock-keyhole', 16)}<div><b>${esc(s.title)}</b><p>${esc(s.body)}</p>${!S.done[s.id] && unlocked(t) && t.steps.slice(0, i).every((a) => S.done[a.id]) ? btn('pin', S.daily[day].includes(s.id) ? 'Na dziś ✓' : 'Dodaj na dziś', s.id, 'ghost') : ''}</div></div>`).join('')}
 ${after.length ? kicker('Kolejne tematy') + after.map((u) => dep(u.id)).join('') : ''}
 ${kicker('Materiały') + recommended(t)}</section></div>`
}
function mountRealm() {
  if (realmMode === 'graph') {
    bindGraph()
    return
  }
  if (realmMode === 'tree') {
    let el = $('.skillscroll')
    el.scrollTop = $('.chosen').offsetTop - el.clientHeight * 0.42
  }
}
document.addEventListener(
  'click',
  (e) => {
    const hit = e.target.closest('[data-act]')
    if (!hit) return
    const { act: a, id } = hit.dataset
    if (a === 'go' && id === 'map') realmMode = 'world'
    if (route !== 'map') return
    if (a === 'itinerary') return itinerary()
    if (a === 'follow') {
      S.targetSkill = destination()?.id === +id ? null : +id
      save()
      dlg.close()
      render()
      if (destination()) itinerary()
      else flash('Śledzenie wyłączone')
      return
    }
    if (a === 'rules')
      return modal(
        heading(
          'Danny Ascending',
          'Jak działa mapa?',
          'Wybierz emblemat, aby otworzyć ścieżkę. Każda gwiazda odpowiada jednemu tematowi. Jasne gwiazdy są dostępne, przygaszone czekają na wcześniejsze zadania.',
        ) +
          txt(
            'Postęp',
            'Ukończenie kroku daje 10 XP. Co 100 XP zdobywasz poziom. Cofnięcie kroku odejmuje punkty. Liczą się wykonane działania, także świadoma decyzja o rezygnacji z zabiegu.',
          ) +
          txt(
            'Sterowanie',
            'W ścieżce przewijaj listę tematów i wybierz węzeł. Plus zalicza krok. Plan rozwoju pozwala zmieniać kolejność poza ścieżką. Pełny graf obsługuje przeciąganie, przybliżanie i eksport SVG.',
          ),
      )
    if (['skill', 'branch', 'world', 'graph'].includes(a)) {
      realmMode = ['world', 'graph'].includes(a) ? a : 'tree'
      if (a === 'skill') focusId = +id
      if (a === 'branch')
        focusId = (pathTo(destination()).find((t) => t.area === id) || pickNext(groupTopics(id))).id
      if (realmMode === 'tree') localStorage.setItem('last-skill', focusId)
      document.body.classList.remove('expanded', 'menu')
      dlg.close()
      render()
      window.scrollTo(0, 0)
    }
    if (a === 'tick' && realmMode === 'tree' && !dlg.open) {
      let before = new Set(topics.filter(unlocked).map((t) => t.id)),
        was = S.done[id],
        v = topicOf(id),
        old = $('.skillinfo').scrollTop
      requestAnimationFrame(() => {
        let el = $('.skillinfo')
        if (!el) return
        el.scrollTop = old
        if (!was) {
          milestone(v, before)
          el.classList.add('reward')
        }
      })
    }
  },
  true,
)
document.addEventListener(
  'keydown',
  (e) => {
    if (
      e.key === 'Escape' &&
      route === 'map' &&
      !dlg.open &&
      !document.body.classList.contains('menu') &&
      realmMode === 'tree'
    ) {
      realmMode = 'world'
      render()
    }
  },
  true,
)

function pathTo(t) {
  const routeSet = new Set()
  function visit(v) {
    if (routeSet.has(v) || complete(v)) return
    v.requires.forEach((id) => visit(by(topics, id)))
    routeSet.add(v)
  }
  if (t) visit(t)
  return [...routeSet]
}
function destination() {
  let selected = by(topics, S.targetSkill)
  return selected && !complete(selected) ? selected : null
}
function journey() {
  const goal = destination()
  if (!goal) return ''
  const list = pathTo(goal),
    next = list[0]
  return `<div class="journey">${btn('itinerary', I('flag', 15) + ' ' + esc(goal.title) + ' · ' + list.length, '', 'trailname', 'Pokaż drogę do celu')}${btn('skill', 'Teraz · ' + esc(next.title) + I('arrow-right', 14), next.id, 'trailstep')}</div>`
}
function itinerary() {
  const goal = destination()
  if (!goal) return
  const path = pathTo(goal)
  modal(
    heading(
      'Wybrana misja',
      goal.title,
      `Zostało ${path.reduce((sum, t) => sum + 3 - count(t), 0)} kroków. Wspólne wymagania liczą się tylko raz.`,
    ) +
      path
        .map((t, i) =>
          row(
            'skill',
            t.id,
            pad(i + 1) + ' · ' + t.title,
            areas[t.area].name + '  /  ' + count(t) + ' z 3',
            unlocked(t) ? 'arrow-right' : 'lock-keyhole',
          ),
        )
        .join('') +
      btn('follow', 'Przestań śledzić', goal.id),
  )
}
function milestone(v, before) {
  const done = topics.reduce((s, t) => s + count(t), 0)
  const gained = topics.filter((t) => !complete(t) && unlocked(t) && !before.has(t.id))
  const level = done % 10 === 0
  if (!complete(v) && !level) return flash('+10 XP   ·   Krok ukończony')
  const chosen = destination()
  const next = pathTo(chosen)[0] || gained[0] || pickNext(topics)
  modal(
    `<div class="victory">${crest(v.area)}${kicker((level ? 'Poziom ' + pad(1 + done / 10) : 'Temat ukończony') + '　✦　+10 XP')}<h2>${esc(complete(v) ? v.title : 'Awans')}</h2><p>${done} / 234 kroków · ${done * 10} XP</p></div>` +
      (gained.length
        ? kicker('Odblokowane tematy') +
          gained.map((t) => row('skill', t.id, t.title, areas[t.area].name, 'unlock')).join('')
        : '') +
      (done === 234
        ? btn('world', 'Powrót do mapy', '', 'primary')
        : btn('skill', 'Dalej · ' + esc(next.title) + I('arrow-right'), next.id, 'primary')),
    'loot',
  )
}
function progressGlyph(t) {
  const icons = [
    'camera',
    'shirt',
    'mic',
    'moon',
    'utensils',
    'droplet',
    'scissors',
    'eye',
    'aperture',
    'ruler',
    'person-standing',
    'audio-lines',
    'wind',
    'brush',
    'flask-conical',
    'dumbbell',
    'bed',
    'smile',
    'sun',
    'layers',
    'heart',
    'image',
    'pen-line',
    'globe',
    'messages-square',
    'chart-column',
    'utensils',
    'handshake',
    'message-circle',
    'users',
    'clapperboard',
    'video',
    'palette',
    'clipboard-list',
    'eye',
    'bone',
    'camera',
    'coins',
    'zap',
  ]
  const glyph = icons[t.id - 1] || areas[t.area].icon
  return `<span class="glyph" style="--sweep:${count(t) * 120}deg">${I(complete(t) ? 'check' : glyph, 20)}${!complete(t) && !unlocked(t) ? '<i>' + I('lock-keyhole', 11) + '</i>' : ''}</span>`
}
