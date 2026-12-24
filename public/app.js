'use strict'
const $ = (q) => document.querySelector(q),
  $$ = (q) => [...document.querySelectorAll(q)]
const areas = {
  face: {
    name: 'Facecard',
    icon: 'scan-face',
    color: '#ff6238',
    pic: 0,
    info: 'Włosy, oprawa oczu, pielęgnacja, uśmiech i male makeup.',
  },
  body: {
    name: 'Sylwetka',
    icon: 'dumbbell',
    color: '#ffb150',
    pic: 2,
    info: 'Jedzenie, ruch, sen i postawa przy Twoim grafiku.',
  },
  style: {
    name: 'Styl',
    icon: 'shirt',
    color: '#f9dc88',
    pic: 1,
    info: 'Kroje, garderoba, dodatki i perfumy w realnych sytuacjach.',
  },
  hard: {
    name: 'Hardmaxxing',
    icon: 'bone',
    color: '#c7b2fc',
    pic: 3,
    info: 'Powieki, żuchwa, zgryz, implanty i zęby. Efekty, koszty, ryzyko i druga opinia.',
  },
  social: {
    name: 'Social media',
    icon: 'aperture',
    color: '#79bffc',
    pic: 5,
    info: 'Spójny wizerunek, content, dystrybucja i widownia, która wraca.',
  },
  dating: {
    name: 'Dating',
    icon: 'heart',
    color: '#fe8fa3',
    pic: 6,
    info: 'Aplikacje, sexcore, wzajemne zainteresowanie i spotkania na żywo.',
  },
  sales: {
    name: 'Sales',
    icon: 'audio-lines',
    color: '#86d4bc',
    pic: 4,
    info: 'Głos, obiekcje, domknięcie, zarobki i kolejna rola.',
  },
}
const keys = Object.keys(areas)
const routes = {
  home: ['Dzisiaj', 'layout-dashboard'],
  plan: ['Plan rozwoju', 'calendar-range'],
  map: ['Mapa wiedzy', 'network'],
  journal: ['Dziennik', 'notebook-pen'],
  feed: ['Feed', 'rss'],
  blackpill: ['Blackpill', 'pill'],
  library: ['Baza wiedzy', 'book-open'],
  hard: ['Hardmaxxing', 'scan-line'],
  products: ['Produkty', 'package'],
  money: ['Budżet', 'wallet'],
  gallery: ['Galeria', 'images'],
  settings: ['Mój profil', 'settings-2'],
}
const phases = [
  [4, 'Fundamenty'],
  [8, 'Wizerunek'],
  [13, 'Komunikacja'],
  [18, 'Widownia i relacje'],
  [22, 'Kariera i decyzje'],
  [26, 'Portfolio'],
]
const pictureTypes = [
  'Przód',
  'Lewy półprofil',
  'Prawy półprofil',
  'Lewy profil',
  'Prawy profil',
  'Włosy',
  'Sylwetka',
  'Outfit',
  'Inne',
]
const pad = (n, k = 2) => String(n).padStart(k, '0')
const esc = (v) =>
  String(v ?? '').replace(
    /[<>"'&]/g,
    (k) => ({ '<': '&lt;', '>': '&gt;', '&': '&amp;', '"': '&quot;', "'": '&#39;' })[k],
  )
const today = () => {
  let d = new Date()
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
}
const dateLabel = (v, short = false) =>
  new Date(v + 'T12:00:00').toLocaleDateString(
    'pl-PL',
    short
      ? { day: 'numeric', month: 'short' }
      : { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' },
  )
const cash = (x) =>
  x == null || x === ''
    ? 'Brak ceny'
    : Number(x).toLocaleString('pl-PL', { style: 'currency', currency: 'PLN' })
const I = (name, n = 18) => `<i data-lucide="${name}" width="${n}" height="${n}" aria-hidden="true"></i>`
const iconize = () => lucide.createIcons({ attrs: { 'stroke-width': 1.7 } })
const btn = (a, t, id = '', cls = 'secondary', label = '') =>
  `<button type="button" class="${cls}" data-act="${a}" data-id="${esc(id)}" ${label ? 'aria-label="' + esc(label) + '" title="' + esc(label) + '"' : ''}>${t}</button>`
const ib = (a, i, id, label) => btn(a, I(i), id, 'icon', label)
const link = (url, txt) =>
  /^https:\/\//.test(url)
    ? `<a href="${esc(url)}" target="_blank" rel="noreferrer noopener">${esc(txt)} ${I('arrow-up-right', 15)}</a>`
    : esc(txt)
const goBtn = (id, label, style = 'ghost') => btn('go', label + ' ' + I('arrow-right', 16), id, style)
const kicker = (s) => `<div class="eyebrow">${s}</div>`
const empty = (s) => `<div class="empty">${s}</div>`
const by = (list, id) => list.find((x) => x.id == id)
const complete = (t) => t.steps.every((s) => S.done[s.id])
const count = (t) => t.steps.filter((s) => S.done[s.id]).length
const allSteps = () => topics.flatMap((t) => t.steps)
const topicOf = (id) => topics[Number(id.split('-')[0]) - 1]
const task = (id) => by(allSteps(), id) || by(S.custom, id)
const related = (id) => by(sources, id)
const dlg = $('#dialog')
let starter,
  S,
  topics,
  weeks,
  cards,
  products,
  sources,
  day,
  dayNum,
  week,
  phase,
  route,
  rss = { items: [] },
  busy = false,
  month,
  logDay,
  compare = [],
  currentFilter = '',
  viewMode = '',
  searchText = '',
  toastTimer,
  queue = Promise.resolve(),
  saveFailed = false
function flash(s, error = false) {
  clearTimeout(toastTimer)
  let toast = $('#toast')
  toast.textContent = s
  toast.className = 'show' + (error ? ' fail' : '')
  if (!error) toastTimer = setTimeout(() => (toast.className = ''), 2700)
}
async function request(path, body, blob = false) {
  let r = await fetch(
    '/api/' + path,
    body === undefined ? {} : { method: 'POST', headers: { 'X-Local': 'danny' }, body },
  )
  if (!r.ok)
    throw Error(
      r.status === 409
        ? 'Dane zmieniły się w innej karcie. Odśwież stronę przed dalszą pracą.'
        : 'Operacja nie powiodła się. Sprawdź połączenie z lokalnym serwerem.',
    )
  return blob ? r.blob() : r.json()
}
function save() {
  const payload = structuredClone(S)
  queue = queue.then(async () => {
    if (saveFailed) {
      flash('Zapis jest wstrzymany. Odśwież stronę przed dalszą edycją.', true)
      return false
    }
    payload.rev = S.rev
    try {
      const r = await request('state', JSON.stringify(payload))
      S.rev = r.rev
      return true
    } catch (e) {
      saveFailed = true
      flash('Nie zapisano. ' + e.message, true)
      return false
    }
  })
  return queue
}
function schedule() {
  day = today()
  logDay = day
  month = day.slice(0, 7)
  dayNum = Math.max(1, 1 + Math.round((Date.parse(day) - Date.parse(S.start)) / 86400000))
  week = Math.min(26, Math.ceil(dayNum / 7))
  phase = phases.findIndex((p) => week <= p[0])
  if (!S.daily[day]) {
    // One new step per track. Dates are suggestions and unmet prerequisites stay visible.
    let pool = topics.filter((t) => !complete(t) && t.requires.every((i) => complete(by(topics, i))))
    let due = pool.filter((t) => t.week <= week)
    let candidates = [...due.filter((t) => t.week === week), ...due.filter((t) => t.week !== week)]
    if (!candidates.length && pool.length) candidates = pool.slice(0, 1)
    S.daily[day] = candidates.slice(0, 3).map((t) => t.steps.find((s) => !S.done[s.id]).id)
    save()
  }
}
function go(name) {
  if (!Object.hasOwn(routes, name)) name = 'home'
  document.body.classList.remove('expanded')
  if (location.hash !== '#' + name) location.hash = name
  else enter()
}
function enter() {
  let name = location.hash.slice(1) || 'map'
  route = Object.hasOwn(routes, name) ? name : 'home'
  document.body.classList.remove('menu')
  dlg.close()
  currentFilter = ''
  viewMode = ''
  searchText = ''
  logDay = day
  compare = []
  window.scrollTo(0, 0)
  render()
}
function modal(markup, cls = '') {
  dlg.className = cls
  dlg.innerHTML = ib('close', 'x', '', 'Zamknij') + markup
  if (!dlg.open) dlg.showModal()
  dlg.scrollTop = 0
  iconize()
}
function render() {
  document.body.classList.toggle('realm', route==='map' && realmMode!=='graph')
  document.title = routes[route][0] + ' · Danny Ascending'
  const nav = (ids) =>
    ids
      .map((id) =>
        btn('go', I(routes[id][1], 19) + routes[id][0], id, 'nav ' + (route === id ? 'active' : '')),
      )
      .join('')
  $('aside').innerHTML =
    `<a href="#home" class="brand"><img src="/mark.svg" alt=""> ASCEND</a><nav>${kicker('Twój plan')}${nav(['map', 'home', 'plan', 'journal'])}${kicker('Biblioteka')}${nav(['blackpill', 'feed', 'library', 'hard', 'products'])}${kicker('Prywatne')}${nav(['gallery', 'money'])}</nav>
 ${btn('go', `<span class="avatar">${esc(S.name[0].toUpperCase())}</span><span class="grow">${esc(S.name)}<small>${esc(S.age)} lat · ${esc(S.height)} cm</small></span>${I('settings-2')}`, 'settings', 'profile')}`
  $('header').innerHTML =
    `<div class="headinner">${ib('menu', 'menu', '', 'Menu')}<h1>${routes[route][0]}</h1><span class="date">${dateLabel(day)}</span><div class="spacer"></div>${btn('search', I('search', 17) + '<span>Szukaj</span><kbd>⌘ K</kbd>', '', 'searchbtn', 'Szukaj w projekcie')}<div class="private">${I('lock-keyhole', 14)} Prywatny</div></div>`
  $('main').innerHTML = {
    home,
    plan,
    map: mapView,
    journal,
    feed,
    blackpill,
    library,
    hard,
    products: shop,
    gallery,
    money,
    settings,
  }[route]()
  iconize()
  if(route==='map') mountRealm()
}
const picture = (key, n = areas[key].pic) =>
  `<span class="photo" style="--x:${((n % 4) * 100) / 3}%;--y:${n > 3 ? 100 : 0}%"></span>`
const sourceKind = (c) => (c.id.startsWith('clinic-') ? 'Kliniczne' : related(c.sources[0]).kind)
function picks() {
  let lead = ['field-hair', 'clinic-implant', 'field-clip', 'field-fit']
  let arr = [...lead.map((id) => by(cards, id)), ...starter.cards.filter((c) => !lead.includes(c.id))]
  return [0, 1, 2, 3].map((i) => arr[((dayNum - 1) * 4 + i) % arr.length])
}
function cardTile(c) {
  return btn(
    'card',
    `${picture(c.area, c.id === 'field-scent' ? 7 : areas[c.area].pic)}<span class="grow"><small>${areas[c.area].name} · ${sourceKind(c)}</small><b>${esc(c.title)}</b></span>${I('chevron-right', 16)}`,
    c.id,
    'tile',
  )
}
function stepRow(id) {
  let s = task(id)
  if (!s) return ''
  let t = topicOf(id),
    a = areas[t?.area || s.area],
    d = !!S.done[id]
  return `<div class="step ${d ? 'finished' : ''}">${btn('tick', d ? I('check', 16) : '', id, 'check', d ? 'Cofnij wykonanie' : 'Oznacz jako wykonane')}${btn('step', `<span class="grow"><b>${esc(s.title)}</b><small>${I(a.icon, 14)} ${a.name}<i class="middot"></i>${t?.mins || s.mins} min</small></span>${I('chevron-right', 16)}`, id, 'stepbody')} </div>`
}
function home() {
  let list = S.daily[day],
    n = list.filter((id) => S.done[id]).length
  return `<section class="hero">
 <div class="hero-in">${kicker(`<i></i>Dzień ${pad(dayNum, 3)} <em>/</em> Tydzień ${pad(week)} z 26`)}
 <h2>${esc(S.name)}<br>Ascending</h2>
 <div class="phase">Faza ${pad(phase + 1)}<span></span>${phases[phase][1]}</div>
 ${goBtn('plan', 'Zobacz plan', 'primary')}</div>
 <span class="serial">DA–01 <i></i></span></section>
 ${S.goal ? `<div class="goal">${I('target')} <span>${esc(S.goal)}</span>${ib('go', 'pencil', 'settings', 'Edytuj cel')}</div>` : ''}
 <div class="homegrid"><section class="box today">
 <div class="sect"><h2>Plan na dziś</h2><span class="tally">${n} / ${list.length}</span><span class="spacer"></span>${ib('new', 'plus', '', 'Dodaj zadanie')}</div>
 <div class="line"><i style="width:${(n * 100) / (list.length || 1)}%"></i></div>
 ${list.map(stepRow).join('') || empty('Plan jest otwarty. Dodaj własny krok na dziś.')}
 ${n === list.length && n > 0 ? goBtn('journal', 'Podsumuj dzień') : ''}</section>
 <section class="box mapbox"><div class="sect"><h2>Mapa wiedzy</h2>${ib('go', 'arrow-up-right', 'map', 'Otwórz mapę')}</div>
 ${btn('go', miniGraph(), 'map', 'mini', 'Otwórz interaktywną mapę wiedzy')}
 <div class="legend"><span>7 obszarów</span><i class="middot"></i>${topics.length} tematów<i class="middot"></i>${allSteps().length} kroków</div></section></div>
 ${activeTrials()}<div class="sect feedtitle"><h2>Twój feed</h2>${goBtn('feed', 'Zobacz wszystko')}</div><div class="tiles">${picks().map(cardTile).join('')}</div>
 <div class="sect feedtitle"><h2>Obszary rozwoju</h2>${goBtn('map', 'Cała mapa')}</div>${areaList()}`
}
function areaList() {
  return `<div class="areas">${keys
    .map((k) => {
      const ts = topics.filter((t) => t.area === k),
        done = ts.map(count).reduce((a, b) => a + b, 0)
      return btn(
        'area',
        `<span class="areaicon" style="color:${areas[k].color}">${I(areas[k].icon, 19)}</span><span class="grow"><b>${areas[k].name}</b><small>${done} / ${ts.length * 3} kroków</small></span>${I('chevron-right', 16)}`,
        k,
        'tile',
      )
    })
    .join('')}</div>`
}
const heading = (label, headline, sub = '') =>
  `<div class="intro">${kicker(label)}<h2>${esc(headline)}</h2>${sub ? `<p>${esc(sub)}</p>` : ''}</div>`
const row = (a, id, title, sub, ico = 'chevron-right') =>
  btn(a, `<span class="grow"><b>${esc(title)}</b><small>${esc(sub)}</small></span>${I(ico, 17)}`, id, 'row')
const topicRow = (t) =>
  row(
    'topic',
    t.id,
    `${pad(t.id)}. ${t.title}`,
    areas[t.area].name +
      ' · ' +
      count(t) +
      '/3' +
      (t.requires.length ? ' · Po ' + t.requires.map((d) => '#' + pad(d)).join(', ') : ''),
    complete(t) ? 'circle-check' : 'chevron-right',
  )
function tabs(items, sel, act) {
  return `<div class="tabs">${items.map(([id, text]) => btn(act, esc(text), id, 'tab ' + (sel == id ? 'selected' : ''))).join('')}</div>`
}
const filterAreas = () =>
  tabs([['', 'Wszystko'], ...keys.map((k) => [k, areas[k].name])], currentFilter, 'filter')
const filtered = (i) => !currentFilter || i.area === currentFilter
function plan() {
  const done = allSteps().filter((s) => S.done[s.id]).length
  return (
    heading(
      'Sezon 01 · 26 tygodni',
      S.goal || 'Twój plan na pół roku',
      'Tygodnie wyznaczają tempo. Każdy temat ma trzy kroki i pokazuje, z czego wynika. Możesz pracować we własnej kolejności.',
    ) +
    `<div class="box"><div class="sect"><b>${done} / ${allSteps().length} kroków</b>${goBtn('map', 'Pokaż powiązania')}</div><div class="line"><i style="width:${(done / allSteps().length) * 100}%"></i></div></div>` +
    filterAreas() +
    weeks
      .map((w, i) => {
        const ts = topics.filter((t) => t.week === i + 1 && filtered(t))
        if (!ts.length) return ''
        let j = phases.findIndex((p) => i < p[0])
        return `<details class="week box" ${i + 1 === week || currentFilter ? 'open' : ''}><summary>${kicker(`Tydzień ${pad(i + 1)} · ${phases[j][1]}`)}<strong>${esc(w)}</strong>${I('chevron-down')}</summary>${ts.map(topicRow).join('')}</details>`
      })
      .join('')
  )
}
function fullGraphView() {
  return btn('world','← Wróć do świata','','secondary')+`<div class="sect maptools"><b>${topics.length} tematów · ${allSteps().length} kroków</b><div class="tools">${ib('zoom', 'minus', '.8', 'Oddal')}${ib('zoom', 'plus', '1.25', 'Przybliż')}${ib('zoom', 'maximize', '0', 'Dopasuj')}${ib('expand', 'expand', '', 'Powiększ widok')}${ib('svg', 'download', '', 'Pobierz SVG')}</div></div><div class="canvas">${graphMarkup()}</div>
 <p class="hint">Przeciągaj i przybliżaj. Kliknij nazwę lub punkt. Od środka znajdziesz obszary, karty i produkty, tematy, a na końcu kroki. Linie przerywane łączą zależne tematy. Białe punkty oznaczają wykonane kroki i tematy.</p>${areaList()}`
}
function area(k) {
  modal(
    heading('Obszar ' + pad(keys.indexOf(k) + 1), areas[k].name, areas[k].info) +
      `<div class="tools">${btn('libArea', 'Materiały', k)}${products.some((p) => p.area === k) ? btn('prodArea', 'Produkty', k) : ''}</div>` +
      topics
        .filter((t) => t.area === k)
        .map(topicRow)
        .join(''),
  )
}

function recommended(t) {
  const list = t.products.map((id) => by(products, id))
  return (
    t.cards.map((id) => cardTile(by(cards, id))).join('') +
    (list.length
      ? kicker('Powiązane produkty') +
        list.map((p) => row('product', p.id, p.brand + ' · ' + p.name, cash(p.price))).join('')
      : '')
  )
}
function relatedTopics(id) {
  let list = topics.filter((t) => t.cards.includes(id) || t.products.includes(id))
  return list.length ? kicker('W planie') + list.map(topicRow).join('') : ''
}
function topic(id) {
  let t = by(topics, id),
    before = t.requires.map((v) => by(topics, v)),
    after = topics.filter((u) => u.requires.includes(t.id))
  modal(
    heading(areas[t.area].name + ' / Tydzień ' + pad(t.week), t.title, weeks[t.week - 1]) +
      t.steps.map((s) => stepRow(s.id)).join('') +
      (before.length ? kicker('Wcześniejsze tematy') + before.map(topicRow).join('') : '') +
      (after.length ? kicker('Kolejne tematy') + after.map(topicRow).join('') : '') +
      kicker('Warto sprawdzić') +
      recommended(t),
  )
}
function step(id) {
  let t = topicOf(id),
    s = task(id),
    todayList = S.daily[day].includes(id)
  let extra = t
    ? t.id === 1 || t.id === 37
      ? goBtn('gallery', 'Przejdź do galerii')
      : t.area === 'hard'
        ? goBtn('hard', 'Sprawdź materiały')
        : goBtn('journal', 'Zapisz obserwację')
    : ''
  modal(
    heading(t ? areas[t.area].name + ' / ' + esc(t.title) : 'Własne zadanie', s.title, s.body) +
      `<div class="tools">${btn('tick', S.done[id] ? 'Cofnij wykonanie' : I('check') + ' Zrobione', id, 'primary')}${btn('pin', todayList ? 'Zdejmij z dzisiaj' : 'Dodaj na dziś', id)}</div>${extra}` +
      (t
        ? row('topic', t.id, t.title, 'Cały temat i zależności') + recommended(t)
        : ib('delTask', 'trash-2', id, 'Usuń zadanie')),
  )
}
function library() {
  return (
    heading(
      'Biblioteka / 01',
      'Baza wiedzy',
      'Opinie z forów, obserwacje twórców i materiały kliniczne. Przy każdej karcie znajdziesz źródła i ograniczenia.',
    ) +
    btn('ownCard', I('plus') + ' Dodaj kartę') +
    tabs(
      [
        ['', 'Karty · ' + cards.length],
        ['forum', 'Fora i twórcy'],
        ['clinical', 'Kliniczne'],
        ['saved', 'Zapisane'],
        ['own', 'Własne'],
        ['sources', 'Źródła · ' + sources.length],
      ],
      viewMode,
      'mode',
    ) +
    (viewMode === 'sources'
      ? sources.map(sourceBox).join('')
      : filterAreas() +
        catalogGrid(
          cards.filter(
            (c) =>
              filtered(c) &&
              (!viewMode ||
                (viewMode === 'forum' && c.id.startsWith('field-')) ||
                (viewMode === 'clinical' && c.id.startsWith('clinic-')) ||
                (viewMode === 'own' && c.id.startsWith('local-')) ||
                (viewMode === 'saved' && S.saved.includes(c.id))),
          ),
        ))
  )
}
const catalogGrid = (list) =>
  list.length
    ? `<div class="catalog">${list.map(cardTile).join('')}</div>`
    : empty('Brak pozycji w tym widoku.')
function sourceBox(s) {
  return `<article class="source">${kicker(esc(s.kind) + ' / ' + esc(s.publisher))}${link(s.url, s.title)}<p>${esc(s.note)}</p></article>`
}
const txt = (lbl, val) => kicker(lbl) + `<p>${esc(val)}</p>`
const bookmark = (id) =>
  btn(
    'bookmark',
    I(S.saved.includes(id) ? 'bookmark-check' : 'bookmark') +
      (S.saved.includes(id) ? ' Zapisano' : ' Zapisz'),
    id,
  )
function card(id) {
  let c = by(cards, id)
  modal(
    heading(areas[c.area].name + ' / ' + sourceKind(c), c.title, c.summary) +
      `<p>${esc(c.body)}</p>` +
      txt('Praktyka', c.action) +
      txt('Ograniczenia', c.caution) +
      `<div class="tools">${bookmark(id)}${btn('assign', I('plus') + ' Na dziś', id)}</div>` +
      c.sources.map((s) => sourceBox(related(s))).join('') +
      btn('area', 'Otwórz obszar', c.area) +
      editPersonal(id) +
      relatedTopics(id),
  )
}
const priceFields = [
  'Konsultacje i diagnostyka',
  'Zabieg, znieczulenie i pobyt',
  'Leki i opieka po zabiegu',
  'Dojazdy i noclegi',
  'Kontrole',
  'Utracony dochód',
  'Rezerwa na wydłużenie przerwy',
]
function clinicGroup(name, icon, ids) {
  return (
    '<section class="box medgroup"><h3>' +
    I(icon, 21) +
    esc(name) +
    '</h3>' +
    ids
      .split(' ')
      .map((id) => {
        let c = by(cards, id)
        return row('card', id, c.title, c.summary)
      })
      .join('') +
    '</section>'
  )
}
function hard() {
  return (
    heading(
      'Research / decyzje',
      'Hardmaxxing',
      'Oddziel wygląd od funkcji. Porównaj oczekiwany efekt, ryzyko, koszty, dwie niezależne opinie i możliwość pozostania bez zabiegu. Każda decyzja jest dobrowolna.',
    ) +
    `<div class="tools">${btn('quote', I('calculator') + ' Porównaj wyceny', '', 'primary')}<a class="secondary" target="_blank" href="/konsultacja.html">Karta konsultacji ${I('arrow-up-right', 16)}</a>${btn('area', 'Pokaż kroki', 'hard')}</div>` +
    S.quotes.map((q) => row('quote', q.id, q.title, q.decision + ' · ' + q.date)).join('') +
    kicker('Źródła kliniczne i doświadczenia osobiste') +
    '<div class="clinicgroups">' +
    [
      clinicGroup('Powieki i okolica oka', 'eye', 'clinic-lid clinic-bleph'),
      clinicGroup('Broda, żuchwa i zgryz', 'bone', 'clinic-implant clinic-genio clinic-jaws'),
      clinicGroup('Zęby i uśmiech', 'smile', 'clinic-ortho clinic-whitening'),
      clinicGroup('Twarz i włosy', 'scan-face', 'clinic-filler clinic-nose clinic-transplant'),
      clinicGroup('Przed konsultacją', 'clipboard-check', 'clinic-decision clinic-check clinic-budget'),
      clinicGroup(
        'Relacje i wątki z forów',
        'messages-square',
        'field-uee field-hexum field-bimax field-stunt',
      ),
    ].join('') +
    '</div>'
  )
}
function feed() {
  let failed = rss.failed || []
  return (
    heading(
      'Selekcja na dziś',
      'Twój feed',
      'Cztery karty zmieniają się codziennie. Poniżej są nagłówki RSS z zewnętrznych serwisów. Ich autorzy odpowiadają za treść.',
    ) +
    catalogGrid(picks()) +
    `<div class="sect feedtitle"><h2>Nowe ze źródeł</h2>${btn('rss', I('refresh-cw', 16) + (busy ? ' Pobieram…' : ' Odśwież'))}</div>
 <p class="hint">${rss.fetched ? 'Pobrano ' + new Date(rss.fetched * 1000).toLocaleString('pl-PL') : 'Brak pobranych nagłówków.'} · Automatycznie ${S.auto ? 'raz dziennie przy otwarciu' : 'wyłączone'} · Przerwa między pobraniami 5 min. ${failed.length ? 'Zachowano poprzednie dane dla ' + esc(failed.join(', ')) : ''}</p>` +
    filterAreas() +
    (rss.items
      .filter(filtered)
      .map(
        (i) =>
          `<article class="source">${kicker(esc(i.publisher) + ' / ' + (i.stamp ? new Date(i.stamp * 1000).toLocaleDateString('pl-PL') : 'bez daty'))}${link(i.url, i.title)} ${S.myCards.some((c) => c.url === i.url) ? '<small>Zapisano w bazie</small>' : btn('clip', I('bookmark-plus', 15) + ' Do bazy', rss.items.indexOf(i), 'ghost clip')}</article>`,
      )
      .join('') || empty('Brak wpisów RSS w tym widoku. Własne materiały znajdziesz w Bazie wiedzy.'))
  )
}
async function refresh() {
  if (busy) return
  busy = true
  if (route === 'feed') render()
  try {
    rss = await request('rss', '')
  } catch (e) {
    flash('Nie udało się odświeżyć kanałów. Zachowano poprzednią listę.')
  }
  busy = false
  if (route === 'feed') render()
}
function shop() {
  const list = products.filter(
    (p) =>
      filtered(p) &&
      (!viewMode || (viewMode === 'saved' && S.saved.includes(p.id)) || p.category === viewMode),
  )
  return (
    heading(
      'Biblioteka / 02',
      'Produkty i książki',
      'Ceny odczytane 21.12.2026 dla wskazanych wariantów. Dostępność i promocje mogą się zmienić. Kolory dobieraj na żywo.',
    ) +
    `<div class="tools">${btn('ownProduct', I('plus') + ' Dodaj produkt')}<select id="category" aria-label="Kategoria">${[['', 'Wszystkie kategorie'], ['saved', 'Moja lista'], ...[...new Set(products.map((p) => p.category))].sort().map((v) => [v, v])].map(([v, n]) => `<option value="${esc(v)}" ${viewMode === v ? 'selected' : ''}>${esc(n)}</option>`).join('')}</select>${goBtn('money', 'Przejdź do budżetu')}</div>` +
    filterAreas() +
    `<div class="catalog">${list.map((p) => btn('product', `<span class="grow">${kicker(esc(p.category) + ' · ' + esc(p.priority))}<b>${esc(p.brand)}</b><span>${esc(p.name)}</span><strong>${cash(p.price)}</strong></span>${I(S.saved.includes(p.id) ? 'bookmark-check' : 'chevron-right')}`, p.id, 'product')).join('') || empty('Brak produktów przy tych filtrach.')}</div>`
  )
}
function product(id) {
  const p = by(products, id)
  modal(
    heading(p.category + ' / ' + p.priority, p.brand, p.name) +
      `<h3>${cash(p.price)}</h3>` +
      txt('Po co', p.why) +
      txt('Jak sprawdzić', p.test) +
      `<div class="tools">${bookmark(id)}${btn('expense', 'Wpisz wydatek', id)}</div>${p.url ? link(p.url, p.shop ? 'Sprawdź w ' + p.shop : 'Otwórz źródło') : ''}${editPersonal(id)}${relatedTopics(id)}`,
  )
}
const opts = (list, v) =>
  list
    .map(([id, n]) => `<option value="${esc(id)}" ${id === v ? 'selected' : ''}>${esc(n)}</option>`)
    .join('')
const areaOpts = () => keys.map((k) => [k, areas[k].name])
const field = (key, label, val = '', type = 'text', extra = '') =>
  `<label>${esc(label)}<input name="${key}" type="${type}" value="${esc(val)}" ${extra}></label>`
const select = (key, label, options, v) =>
  `<label>${esc(label)}<select name="${key}">${opts(options, v)}</select></label>`
const note = (key, label, value = '') =>
  `<label>${esc(label)}<textarea name="${key}" maxlength="5000" rows="3">${esc(value)}</textarea></label>`
const form = (name, body, submit = 'Zapisz', id = '') =>
  `<form data-form="${name}" data-id="${esc(id)}">${body}<button class="primary" type="submit">${I('check', 16)}${esc(submit)}</button></form>`
const number = (key, label, val, extra = '') =>
  field(key, label, val, 'number', 'min="0" max="99999999" ' + extra)
function newTask(id) {
  let c = by(cards, id)
  modal(
    heading('Lista dnia', 'Dodaj zadanie') +
      form(
        'new',
        field('title', 'Zadanie', c?.title, 'text', 'required maxlength="100"') +
          note('body', 'Wskazówka', c?.action) +
          select('area', 'Obszar', areaOpts(), c?.area) +
          number('mins', 'Czas w minutach', 10, 'required'),
        'Dodaj na dziś',
      ),
  )
}
function quote(id) {
  let q = by(S.quotes, id) || {}
  modal(
    heading(
      'Porównanie / PLN',
      'Dwie opinie',
      'Puste pole oznacza brak wyceny. Wpisz 0, jeśli pozycja jest w pakiecie. Suma obejmuje wyłącznie znane kwoty.',
    ) +
      form(
        'quote',
        field('title', 'Temat', q.title, 'text', 'required maxlength="90"') +
          `<div class="two">${['A', 'B'].map((z) => `<div>${kicker('Opinia ' + z)}${field('name' + z, 'Placówka', q['name' + z])}${priceFields.map((f, i) => number(z + i, f, q[z + i], 'step="0.01"')).join('')}<b id="total${z}"></b>${note('info' + z, 'Możliwe efekty i ryzyko', q['info' + z])}</div>`).join('')}</div>` +
          note('no', 'Co się stanie, jeśli nic nie zmienię?', q.no) +
          select(
            'decision',
            'Moja decyzja',
            [
              'Zbieram informacje',
              'Odkładam',
              'Bez zabiegu',
              'Potrzebuję drugiej opinii',
              'Rozważam kolejny etap',
            ].map((s) => [s, s]),
            q.decision,
          ),
        'Zapisz porównanie',
        id,
      ) +
      (id ? ib('delQuote', 'trash-2', id, 'Usuń porównanie') : ''),
    'wide',
  )
  calcQuote()
}
function calcQuote() {
  for (let z of ['A', 'B']) {
    let amounts = priceFields.map((_, i) => $('input[name="' + z + i + '"]').value).filter((v) => v !== '')
    $('#total' + z).textContent =
      (amounts.length < priceFields.length ? 'Częściowo · ' : 'Razem · ') +
      (amounts.length ? cash(amounts.reduce((sum, v) => sum + Number(v), 0)) : 'brak danych')
  }
}
function expense(id) {
  const p = by(products, id)
  modal(
    heading('Budżet', 'Nowy wydatek') +
      form(
        'expense',
        field('title', 'Co kupiłeś?', p?.name, 'text', 'required maxlength="150"') +
          number('amount', 'Zapłacono w zł', p?.price, 'step="0.01" required') +
          select('area', 'Obszar', areaOpts(), p?.area) +
          field('date', 'Data', day, 'date', 'required'),
      ),
  )
}
function money() {
  let bills = S.expenses.filter((e) => e.date.startsWith(month)),
    sum = bills.reduce((a, b) => a + Number(b.amount), 0),
    saved = products.filter((p) => S.saved.includes(p.id))
  let prices = saved.filter((p) => p.price != null),
    planned = prices.reduce((s, p) => s + p.price, 0)
  return (
    heading(
      'Finanse / PLN',
      'Budżet',
      'Zakładka oddziela pomysły zakupowe od faktycznych wydatków. Wyceny medyczne zostają w module Hardmaxxing.',
    ) +
    `<div class="tools"><input type="month" id="month" value="${month}" aria-label="Miesiąc">${btn('expense', I('plus') + ' Wydatek')}</div>
 <div class="catalog"><div class="box">${kicker('Wydano w miesiącu')}<h2>${cash(sum)}</h2>${S.limits[month] ? '<p>Pozostaje ' + cash(S.limits[month] - sum) + '</p>' : ''}${form('limit', number('limit', 'Limit w zł', S.limits[month], 'step="0.01"'), 'Ustaw limit')}</div>
 <div class="box">${kicker('Lista zakupów · ' + saved.length)}<h2>${cash(planned)}</h2><p>${saved.length - prices.length} bez ceny · po jednej sztuce</p>${goBtn('products', 'Katalog')}</div>
 <div class="box">${kicker('Osobny fundusz / konsultacje i zabiegi')}<h2>${S.fund ? cash(S.fund) : '—'}</h2>${form('fund', number('fund', 'Odłożone środki w zł', S.fund, 'step="0.01"'), 'Aktualizuj')}${goBtn('hard', 'Wyceny')}</div></div>` +
    kicker('Historia miesiąca') +
    (bills
      .map((b) =>
        row(
          'delExpense',
          b.id,
          b.title,
          b.date + ' · ' + areas[b.area].name + ' · ' + cash(b.amount),
          'trash-2',
        ),
      )
      .join('') || empty('Brak wpisanych wydatków.')) +
    kicker('Na liście') +
    saved.map((p) => row('product', p.id, p.name, p.brand + ' · ' + cash(p.price))).join('')
  )
}

function journal() {
  let e = S.logs[logDay] || {}
  const logs = Object.entries(S.logs).sort((a, b) => b[0].localeCompare(a[0]))
  let records = logs.filter(([d]) => d.slice(0, 7) === logDay.slice(0, 7)).map((x) => x[1])
  const sum = (k, l = records) => l.reduce((a, b) => a + Number(b[k] || 0), 0)
  const pairs = records.filter((b) => b.offers !== '' && b.sales !== '')
  const ratio = sum('offers', pairs)
    ? Math.round((100 * sum('sales', pairs)) / sum('offers', pairs)) + '%'
    : '—'
  return (
    heading(
      'Przegląd / ' + logDay.slice(0, 7),
      'Dziennik',
      'Zachowuj własne liczby i obserwacje bez danych klientów i osób z randek.',
    ) +
    `<div class="metrics">${[
      ['Rozmowy z potrzebą', sum('calls')],
      ['Oferty', sum('offers')],
      ['Sprzedaż / oferty', ratio],
      ['Publikacje', sum('posts')],
      ['Zapisy treści', sum('bookmarks')],
    ]
      .map(([k, v]) => `<div>${kicker(k)}<h2>${v}</h2></div>`)
      .join('')}</div>
 <div class="journal"><section class="box"><div class="sect"><h2>Wpis dnia</h2><input aria-label="Dzień wpisu" type="date" id="logDay" value="${logDay}" max="${day}"></div>
 ${form(
   'log',
   note('test', 'Co przetestowałem?', e.test) +
     note('result', 'Jaki był efekt?', e.result) +
     note('next', 'Co powtórzę lub zmienię?', e.next) +
     `<div class="three">${[
       ['calls', 'Rozmowy z potrzebą'],
       ['offers', 'Oferty'],
       ['sales', 'Sprzedaże'],
       ['posts', 'Publikacje'],
       ['views', 'Wyświetlenia'],
       ['bookmarks', 'Zapisy treści'],
     ]
       .map(([k, n]) => number(k, n, e[k]))
       .join('')}</div>` +
     note('dateNote', 'Relacje i spotkania', e.dateNote),
   'Zapisz wpis',
   logDay,
 )}${S.logs[logDay] ? ib('deleteLog', 'trash-2', logDay, 'Usuń wpis') : ''}</section><section><h2>Historia</h2>
 ${logs.map(([d, v]) => row('log', d, dateLabel(d, true), [v.test, v.result, v.next].find(Boolean)?.slice(0, 90) || 'Pomiary dnia')).join('') || empty('Tu pojawią się zapisane dni.')}
 ${kicker('Wykonano tego dnia')}${
   [...allSteps(), ...S.custom]
     .filter((s) => S.done[s.id] === logDay)
     .map((s) => row('step', s.id, s.title, 'Wykonano', 'check'))
     .join('') || empty('Nie ma zaznaczonych kroków.')
 }</section></div>`
  )
}
const imgElem = (p) => `<img loading="lazy" src="/api/photo/${esc(p.file)}" alt="${esc(p.view)}">`
function gallery() {
  let list = S.photos.filter((p) => !currentFilter || p.view === currentFilter)
  return (
    heading(
      'Archiwum / ' + S.photos.length + ' zdjęć',
      'Galeria prywatna',
      'Porównuj te same kadry i światło. Przy imporcie zapisuję lokalną kopię JPEG do 2400 px, bez metadanych aparatu. Oryginał zostaje u Ciebie.',
    ) +
    `<div class="tools">${btn('upload', I('image-plus') + ' Dodaj zdjęcia', '', 'primary')}${btn('compare', I('columns-2') + ' Porównaj · ' + compare.length + '/2')}${btn('topic', 'Jak zrobić serię?', '1')}</div>` +
    tabs([['', 'Wszystkie'], ...pictureTypes.map((k) => [k, k])], currentFilter, 'filter') +
    (list.length
      ? `<div class="photogrid">${list.map((p) => `<article>${btn('photo', imgElem(p), p.id, 'photopreview', p.view + ' • edytuj')}<div class="sect"><div><b>${esc(p.view)}</b><small>${p.date}</small></div>${ib('selectPhoto', compare.includes(p.id) ? 'circle-check' : 'circle', p.id, 'Wybierz do porównania')}</div></article>`).join('')}</div>`
      : btn(
          'upload',
          I('images', 34) +
            '<b>Dodaj pierwszą serię</b><span>Przód · półprofile · profile · pełna sylwetka</span>',
          '',
          'drop',
        ))
  )
}
const viewOptions = pictureTypes.map((v) => [v, v])
function photo(id) {
  const p = by(S.photos, id)
  modal(
    `<div class="preview">${imgElem(p)}</div>` +
      form(
        'photo',
        select('view', 'Ujęcie', viewOptions, p.view) +
          field('date', 'Data', p.date, 'date', 'required') +
          note('memo', 'Światło, odległość i obserwacje', p.memo),
        'Zapisz',
        id,
      ) +
      ib('removePhoto', 'trash-2', id, 'Usuń kopię'),
  )
}
function upload() {
  modal(
    heading(
      'Lokalny import',
      'Dodaj zdjęcia',
      'Zaznacz kilka plików. Ujęcie wybierzesz dla każdego z osobna. Limit 32 MB na plik.',
    ) +
      form(
        'upload',
        `<label>JPEG, PNG, WebP lub HEIC<input id="files" type="file" multiple required accept="image/jpeg,image/png,image/webp,image/heic,image/heif,.heic,.heif"></label><div id="importlist"></div>` +
          field('date', 'Data serii', day, 'date', 'required') +
          note('memo', 'Warunki sesji'),
        'Importuj',
      ),
  )
}
async function normalize(file) {
  if (file.size > 32 * 1024 * 1024) throw Error('Plik przekracza 32 MB.')
  let blob = file
  if (/\.hei[cf]$/i.test(file.name) || /hei[cf]/i.test(file.type)) blob = await request('heic', file, true)
  let img = new Image(),
    url = URL.createObjectURL(blob)
  try {
    img.src = url
    await img.decode()
    let canvas = document.createElement('canvas'),
      k = Math.min(1, 2400 / Math.max(img.width, img.height))
    canvas.width = Math.max(1, Math.round(k * img.width))
    canvas.height = Math.max(1, Math.round(k * img.height))
    canvas.getContext('2d').drawImage(img, 0, 0, canvas.width, canvas.height)
    let jpg = await new Promise((r) => canvas.toBlob(r, 'image/jpeg', 0.92))
    if (!jpg) throw Error('Brak pliku')
    return jpg
  } finally {
    URL.revokeObjectURL(url)
  }
}
async function importPhotos(f, data) {
  const files = [...f.querySelector('#files').files]
  let n = 0,
    failed = []
  f.querySelector('[type=submit]').disabled = true
  for (const [i, file] of files.entries()) {
    try {
      f.querySelector('[type=submit]').textContent = `Import ${i + 1} z ${files.length}`
      const response = await request('photo', await normalize(file))
      S.photos.unshift({
        id: crypto.randomUUID(),
        file: response.file,
        date: data.date,
        memo: data.memo,
        view: data['view' + i],
      })
      if (!(await save())) break
      n++
    } catch {
      failed.push(file.name)
    }
  }
  currentFilter = ''
  dlg.close()
  render()
  if (failed.length)
    modal(
      heading(
        'Import',
        'Dodano ' + n + ' zdjęć',
        'Nie udało się odczytać poniższych zdjęć. Spróbuj wyeksportować je jako JPEG do 32 MB.',
      ) + failed.map(esc).join('<br>'),
    )
  else flash('Dodano zdjęcia · ' + n)
}
function settings() {
  return (
    heading(
      'Profil lokalny',
      'Twoje ustawienia',
      'Parametry są edytowalne. Cel pojawi się na stronie dnia.',
    ) +
    `<div class="journal"><section class="box">${form('profile', field('name', 'Imię', S.name, 'text', 'required maxlength="14"') + `<div class="two">${number('age', 'Wiek', S.age, 'required')}${number('height', 'Wzrost w cm', S.height, 'required step="0.1"')}</div>` + field('hair', 'Włosy', S.hair, 'text', 'maxlength="70"') + field('goal', 'Cel na najbliższe 30 dni', S.goal, 'text', 'maxlength="140"') + field('start', 'Początek planu', S.start, 'date', `required max="${day}"`) + `<label class="inline"><input name="auto" type="checkbox" ${S.auto ? 'checked' : ''}> Odświeżaj RSS przy otwarciu raz dziennie</label>`, 'Zapisz profil')}</section><section><h2>Prywatność</h2>
 <p>Aplikacja działa na tym Macu i nie wymaga konta. Każdy z dostępem do Twojej sesji może zobaczyć dane. Pliki nie mają osobnego szyfrowania ani hasła.</p><p>Zdjęcia, ustawienia i wpisy znajdziesz w folderze</p><code>~/Library/Application Support/Danny Ascending</code><p>Kopię zapasową zrób po zamknięciu serwera, kopiując cały folder do prywatnego miejsca. Eksport JSON pomija pliki zdjęć.</p>
 ${btn('export', I('download') + ' Eksport JSON')}<p>RSS pobiera publiczne nagłówki po stronie serwera. Dostawcy widzą zwykłe zapytania sieciowe. Notatki i zdjęcia pozostają lokalne.</p></section></div>`
  )
}
function download(name, data, type) {
  const a = document.createElement('a')
  let url = URL.createObjectURL(new Blob([data], { type }))
  a.href = url
  a.download = name
  a.click()
  setTimeout(() => URL.revokeObjectURL(url), 2000)
}
function searchUI() {
  modal(
    `<input id="query" type="search" aria-label="Szukaj" placeholder="Wpisz np. brwi, Marlon, implanty, SPIN…" autocomplete="off"><div id="found"></div>`,
  )
  $('#query').focus()
  find('')
}
function find(q) {
  let norm = (s) =>
    s
      .toLowerCase()
      .normalize('NFD')
      .replace(/\p{Diacritic}/gu, '')
      .replaceAll('ł', 'l')
  let results = []
  let matches = (...s) => norm(s.join(' ')).includes(norm(q.trim()))
  if (!q.trim()) results = keys.map((k) => row('area', k, areas[k].name, areas[k].info))
  else {
    for (const t of S.trials)
      if (matches(t.title, t.hypothesis)) results.push(row('trial', t.id, t.title, 'Test · ' + t.result))
    for (const c of cards)
      if (matches(c.title, c.summary, c.body, c.action, c.id, areas[c.area].name))
        results.push(row('card', c.id, c.title, 'Karta · ' + sourceKind(c)))
    for (const t of topics)
      if (matches(t.title, areas[t.area].name, ...t.steps.flatMap((s) => [s.title, s.body])))
        results.push(topicRow(t))
    for (const p of products)
      if (matches(p.name, p.brand, p.category, p.why))
        results.push(row('product', p.id, p.brand + ' · ' + p.name, 'Produkt · ' + p.category))
    for (const s of sources) if (matches(s.publisher, s.title, s.note)) results.push(sourceBox(s))
  }
  $('#found').innerHTML = results.join('') || empty('Brak wyników. Spróbuj krótszego słowa.')
  iconize()
}

let destArea = ''
function refreshAfterChange() {
  dlg.close()
  render()
}
document.addEventListener('click', async (e) => {
  const el = e.target.closest('[data-act]')
  if (!el) return
  const { act: a, id } = el.dataset
  switch (a) {
    case 'menu':
      document.body.classList.toggle('menu')
      break
    case 'close':
      dlg.close()
      break
    case 'go':
      go(id)
      break
    case 'search':
      searchUI()
      break
    case 'topic':
      topic(id)
      break
    case 'area':
      area(id)
      break
    case 'card':
      card(id)
      break
    case 'product':
      product(id)
      break
    case 'step':
      step(id)
      break
    case 'trial':
      trial(id)
      break
    case 'delTrial':
      if (confirm('Usunąć zapis testu?')) {
        S.trials = S.trials.filter((t) => t.id !== id)
        save()
        refreshAfterChange()
      }
      break
    case 'ownCard':
    case 'ownProduct':
      collect(a, id)
      break
    case 'clip':
      collect('ownCard', '', rss.items[id])
      break
    case 'delOwn': {
      if (!confirm('Usunąć ten własny wpis z bazy?')) return
      S.myCards = S.myCards.filter((p) => p.id !== id)
      S.myProducts = S.myProducts.filter((p) => p.id !== id)
      S.saved = S.saved.filter((k) => k !== id)
      syncCustom()
      save()
      refreshAfterChange()
      break
    }
    case 'new':
      newTask()
      break
    case 'assign':
      newTask(id)
      break
    case 'expense':
      expense(id)
      break
    case 'quote':
      quote(id)
      break
    case 'photo':
      photo(id)
      break
    case 'upload':
      upload()
      break
    case 'selectPhoto':
      if (compare.includes(id)) compare = compare.filter((k) => k !== id)
      else if (compare.length < 2) compare.push(id)
      else return flash('Odznacz jedno z dwóch wybranych zdjęć.')
      render()
      break
    case 'compare':
      if (compare.length !== 2) return flash('Zaznacz kółka przy dwóch zdjęciach.')
      modal(
        heading('Porównanie', 'Dwa kadry') +
          `<div class="two compare">${compare
            .map((k) => {
              let p = by(S.photos, k)
              return `<div>${imgElem(p)}<b>${esc(p.view)} · ${p.date}</b><p>${esc(p.memo)}</p></div>`
            })
            .join('')}</div>`,
        'wide',
      )
      break
    case 'log':
      logDay = id
      render()
      window.scrollTo(0, 0)
      break
    case 'tick': {
      if (S.done[id]) delete S.done[id]
      else S.done[id] = day
      let inTopic = dlg.open && dlg.querySelector('.step')
      save()
      render()
      if (inTopic) topic(topicOf(id).id)
      else dlg.close()
      break
    }
    case 'pin': {
      const list = S.daily[day]
      if (list.includes(id)) S.daily[day] = list.filter((v) => v !== id)
      else list.push(id)
      save()
      refreshAfterChange()
      flash(S.daily[day].includes(id) ? 'Dodano na dziś.' : 'Zdjęto z dzisiejszej listy.')
      break
    }
    case 'bookmark': {
      S.saved = S.saved.includes(id) ? S.saved.filter((v) => v !== id) : [...S.saved, id]
      save()
      render()
      if (by(cards, id)) card(id)
      else product(id)
      break
    }
    case 'mode':
      viewMode = id
      currentFilter = ''
      render()
      break
    case 'filter':
      currentFilter = id
      render()
      break
    case 'libArea':
    case 'prodArea': {
      let dest = a === 'libArea' ? 'library' : 'products'
      if (route === dest) {
        dlg.close()
        currentFilter = id
        viewMode = ''
        render()
        window.scrollTo(0, 0)
      } else {
        destArea = id
        go(dest)
      }
      break
    }
    case 'zoom':
      adjustGraph(+id)
      break
    case 'expand':
      document.body.classList.toggle('expanded')
      break
    case 'svg':
      download('Danny-Ascending.svg', graphMarkup(), 'image/svg+xml')
      break
    case 'export':
      download('Danny-' + day + '.json', JSON.stringify(S, null, 2), 'application/json')
      break
    case 'rss':
      refresh()
      break
    case 'delTask':
    case 'delExpense':
    case 'delQuote':
    case 'deleteLog':
    case 'removePhoto': {
      if (
        !confirm(
          a === 'removePhoto'
            ? 'Usunąć lokalną kopię tego zdjęcia? Oryginał pozostanie bez zmian.'
            : 'Trwale usunąć ten wpis?',
        )
      )
        return
      let file
      if (a === 'deleteLog') delete S.logs[id]
      if (a === 'delTask') {
        S.custom = S.custom.filter((t) => t.id !== id)
        delete S.done[id]
        for (let d in S.daily) S.daily[d] = S.daily[d].filter((x) => x !== id)
      }
      if (a === 'delExpense') S.expenses = S.expenses.filter((p) => p.id !== id)
      if (a === 'delQuote') S.quotes = S.quotes.filter((p) => p.id !== id)
      if (a === 'removePhoto') {
        file = by(S.photos, id).file
        compare = compare.filter((i) => i !== id)
        S.photos = S.photos.filter((p) => p.id !== id)
      }
      if ((await save()) && file)
        try {
          await request('remove/' + file, '')
        } catch {
          flash('Nie udało się usunąć pliku ' + file, true)
        }
      refreshAfterChange()
      break
    }
  }
})
document.addEventListener('input', (e) => {
  if (e.target.id === 'query') find(e.target.value)
  if (e.target.closest('[data-form="quote"]')) calcQuote()
})
document.addEventListener('change', (e) => {
  const { id, value } = e.target
  if (id === 'files')
    $('#importlist').innerHTML = [...e.target.files]
      .map((f, i) => select('view' + i, f.name, viewOptions, pictureTypes[i] || 'Inne'))
      .join('')
  if (!value && id !== 'category') return
  if (id === 'logDay') {
    if (value > day) {
      e.target.value = day
      return
    }
    logDay = value
    render()
  }
  if (id === 'category') {
    viewMode = value
    currentFilter = ''
    render()
  }
  if (id === 'month') {
    month = value
    render()
  }
})
document.addEventListener('submit', async (e) => {
  e.preventDefault()
  const f = e.target,
    { form: name, id } = f.dataset,
    d = Object.fromEntries(new FormData(f).entries())
  let uid = crypto.randomUUID()
  if (d.title != null && !d.title.trim()) return flash('Wpisz tytuł.')
  switch (name) {
    case 'trial':
      S.trials = [{ ...d, id: id || uid }, ...S.trials.filter((t) => t.id !== id)]
      break
    case 'ownCard':
    case 'ownProduct': {
      if (d.url && !/^https:\/\//.test(d.url)) return flash('Podaj odnośnik HTTPS.')
      const product = name === 'ownProduct',
        key = id || 'local-' + (product ? 'p' : 'c') + uid
      if (product) {
        S.myProducts = [
          {
            ...d,
            id: key,
            price: d.price ? Number(d.price) : null,
            name: d.title,
            priority: 'Własne',
            shop: '',
          },
          ...S.myProducts.filter((p) => p.id !== key),
        ]
      } else {
        S.myCards = [
          {
            ...d,
            id: key,
            date: day,
            summary: 'Prywatna karta. Informacje wymagają weryfikacji.',
            sources: [key + '-ref'],
          },
          ...S.myCards.filter((p) => p.id !== key),
        ]
      }
      if (!S.saved.includes(key)) S.saved.push(key)
      syncCustom()
      currentFilter = ''
      viewMode = ''
      break
    }
    case 'new': {
      let taskId = 'own-' + uid
      S.custom.push({ ...d, id: taskId })
      S.daily[day].push(taskId)
      break
    }
    case 'quote':
      S.quotes = [{ ...d, id: id || uid, date: day }, ...S.quotes.filter((q) => q.id !== id)]
      break
    case 'upload':
      return importPhotos(f, d)
    case 'photo':
      Object.assign(by(S.photos, id), d)
      break
    case 'log':
      if (
        (d.offers !== '' && d.calls !== '' && +d.offers > +d.calls) ||
        (d.sales !== '' && d.offers !== '' && +d.sales > +d.offers)
      )
        return flash('Sprawdź liczby. Licz najwyżej jedną ofertę i sprzedaż na rozmowę.')
      S.logs[id] = d
      break
    case 'expense':
      S.expenses.unshift({ ...d, id: uid })
      break
    case 'limit':
      S.limits[month] = d.limit
      break
    case 'fund':
      S.fund = d.fund
      break
    case 'profile':
      if (!d.name.trim()) return flash('Podaj imię.')
      Object.assign(S, d, { auto: !!d.auto, name: d.name.trim() })
      schedule()
      break
  }
  if (await save()) {
    refreshAfterChange()
    flash('Zapisano lokalnie.')
  }
})
window.addEventListener('hashchange', () => {
  document.body.classList.remove('expanded')
  enter()
  if (destArea) {
    currentFilter = destArea
    destArea = ''
    render()
  }
})
window.addEventListener('keydown', (e) => {
  if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'k') {
    e.preventDefault()
    searchUI()
  }
  if (e.key === 'Escape' && !dlg.open) document.body.classList.remove('menu', 'expanded')
})
dlg.addEventListener('click', (e) => {
  if (e.target === dlg) {
    let r = dlg.getBoundingClientRect()
    if (e.clientX < r.x || e.clientX > r.right || e.clientY < r.y || e.clientY > r.bottom) dlg.close()
  }
})
async function init() {
  const [base, user, news] = await Promise.all([
    fetch('/content/base.json').then((r) => r.json()),
    request('state'),
    request('rss'),
  ])
  ;({ topics, weeks, cards, products, sources } = base)
  S = {
    name: 'Danny',
    age: 21,
    height: 184,
    hair: 'Blond',
    goal: '',
    auto: true,
    trials: [],
    myProducts: [],
    myCards: [],
    custom: [],
    daily: {},
    done: {},
    saved: [],
    logs: {},
    limits: {},
    fund: '',
    expenses: [],
    photos: [],
    quotes: [],
    ...user,
  }
  starter = base
  syncCustom()
  rss = news
  schedule()
  enter()
  if (S.auto && (!rss.fetched || new Date(rss.fetched * 1000).toDateString() !== new Date().toDateString()))
    refresh()
  setInterval(() => {
    if (day !== today() && !dlg.open && !document.querySelector('form:focus-within')) {
      schedule()
      render()
      if (S.auto) refresh()
    }
  }, 30000)
}
init().catch((e) => {
  console.error(e)
  $('main').innerHTML = empty('Nie udało się otworzyć projektu. Sprawdź START.command i odśwież stronę.')
})

function collect(type, id = '', article) {
  let p = by(S.myProducts, id) || by(S.myCards, id) || article || {}
  const isProduct = type === 'ownProduct'
  modal(
    heading(
      'Biblioteka prywatna',
      isProduct ? 'Własny produkt' : 'Własna karta',
      isProduct
        ? 'Dodaj swój wariant z ceną za konkretne opakowanie.'
        : 'Zachowaj link i swoją interpretację. Prywatne wpisy oznaczam jako niesprawdzone.',
    ) +
      form(
        type,
        field(
          'title',
          isProduct ? 'Nazwa i wariant' : 'Tytuł',
          p.title || p.name,
          'text',
          'required maxlength="220"',
        ) +
          select('area', 'Obszar', areaOpts(), p.area || currentFilter) +
          (isProduct
            ? field('brand', 'Marka lub autor', p.brand, 'text', 'required maxlength="80"') +
              field('category', 'Kategoria', p.category || 'Własne', 'text', 'required maxlength="50"') +
              number('price', 'Cena w zł', p.price, 'step="0.01"') +
              note('why', 'Po co?', p.why) +
              note('test', 'Kryterium wyboru', p.test)
            : field('publisher', 'Autor lub serwis', p.publisher, 'text', 'maxlength="100"') +
              note('body', 'Co twierdzi autor?', p.body) +
              note('action', 'Co sprawdzę?', p.action) +
              note('caution', 'Co może zmienić wniosek?', p.caution)) +
          field('url', 'Opcjonalny link HTTPS', p.url, 'url', 'pattern="https://.+" maxlength="2048"'),
        'Zapisz w bazie',
        id,
      ),
  )
}
function syncCustom() {
  products = [...S.myProducts, ...starter.products]
  cards = [...S.myCards, ...starter.cards]
  sources = [
    ...S.myCards.map((p) => ({
      id: p.id + '-ref',
      kind: 'Własne',
      publisher: p.publisher || 'Zapis prywatny',
      url: p.url,
      title: p.title,
      note: 'Własna notatka · ' + p.date + ' · niesprawdzone',
    })),
    ...starter.sources,
  ]
}
function editPersonal(id) {
  return id.startsWith('local-')
    ? `<div class="tools">${btn(id.startsWith('local-c') ? 'ownCard' : 'ownProduct', 'Edytuj', id)}${ib('delOwn', 'trash-2', id, 'Usuń z bazy')}</div>`
    : ''
}

const trials = [
  [
    'Portret w aplikacji',
    'sns',
    'field-selfie',
    'Sprawdzam, czy portret przy oknie częściej prowadzi do rozmowy niż selfie.',
    'Aktualne selfie',
    'Portret przy oknie',
    'Rozmowy z obustronną odpowiedzią na 10 dopasowań. Zostaw te same pozostałe zdjęcia i bio.',
  ],
  [
    'Pierwsze 3 sekundy',
    'feed',
    'field-clip',
    'Sprawdzam, czy pokazanie efektu na początku utrzymuje uwagę.',
    'Otwarcie od wprowadzenia',
    'Otwarcie od wyniku',
    'Utrzymanie widza po 3 sekundach w trzech parach filmów o podobnej długości.',
  ],
  [
    'Nonchalant w rozmowie',
    'mic',
    'field-voice',
    'Sprawdzam, czy po krótszej propozycji klient potrafi wskazać korzyść.',
    'Zwykła wersja',
    'Jedno zdanie i pauza',
    'W dwóch seriach po pięć scenek poproś słuchacza o powtórzenie korzyści.',
  ],
  [
    'Kontrast brwi',
    'face',
    'field-brows',
    'Sprawdzam, czy stylizacja brwi jest warta czasu rano.',
    'Sama szczoteczka',
    'Szczoteczka i żel',
    'Zapisz czas i trwałość po pracy. Raz zestaw oba kadry w tym samym świetle.',
  ],
]
function blackpill() {
  const group = (title, ids) =>
    `<article class="box medgroup"><h3>${title}</h3>${ids
      .split(' ')
      .map((id) => {
        let c = by(cards, 'field-' + id)
        return row('card', c.id, c.title, c.summary)
      })
      .join('')}</article>`
  const fieldSources = sources.filter((s) => s.kind === 'Forum')
  return (
    heading(
      'Looksmaxxing / 13 wątków',
      'Blackpill',
      'Co widać w pierwszych sekundach, co dołożył kadr, a co potwierdza dopiero rozmowa? Sprawdź sprzeczne rady i zapisz także próby, które nic nie dały.',
    ) +
    tabs(
      [
        ['', 'Tezy i kontrargumenty'],
        ['forums', 'Wątki źródłowe'],
        ['tests', 'Moje testy · ' + S.trials.length],
      ],
      viewMode,
      'mode',
    ) +
    (viewMode === 'forums'
      ? '<p>Bezpośrednie linki do Looksmax.org i Looksmaxxing Forum. Wątki zawierają też obraźliwy język, reklamy i ryzykowne sugestie.</p>' +
        fieldSources.map(sourceBox).join('')
      : viewMode === 'tests'
        ? `<div class="tools">${btn('trial', I('plus') + ' Nowy test', '', 'primary')}</div>${S.trials.map((t) => row('trial', t.id, t.title, t.result + ' · ' + t.end)).join('') || empty('Wybierz gotową próbę poniżej albo zapisz własną.')}${kicker('Szablony testów')}<div class="catalog">${trials.map((t, i) => row('trial', 'template' + i, t[0], t[3], 'plus')).join('')}</div><p>To obserwacje z Twojego życia. Przy małej próbie, różnej publiczności i zmianach algorytmu trudno oddzielić wpływ jednego czynnika. Testuj odwracalne zmiany. Pytania o zabiegi zapisz w module Hardmaxxing.</p>`
        : `<div class="tools">${btn('mode', I('flask-conical') + ' Zaplanuj test', 'tests', 'primary')}${btn('card', 'Co mówią badania o pierwszym wrażeniu?', 'field-blackpill')}</div><div class="clinicgroups">
 ${group('Pierwsze wrażenie i dating', 'blackpill selfie bio sojo')}
 ${group('Wizerunek i clout', 'marlon clip shorts voice')}
 ${group('Facecard i styl', 'distance brows concealer hair fit scent movement')}
 ${group('Efekty, porażki i koszt', 'uee hexum bimax stunt')}
 </div>`)
  )
}
function trial(id) {
  let v = by(S.trials, id) || {},
    p = id.startsWith('template') ? trials[Number(id.slice(8))] : null
  let end = new Date()
  end.setDate(end.getDate() + 7)
  modal(
    heading(
      'Obserwacja / A i B',
      'Jeden czynnik',
      'Porównuj odwracalne zmiany. Wynik może być niejednoznaczny. Zapisz także koszty, czas i możliwe inne przyczyny.',
    ) +
      form(
        'trial',
        field('title', 'Nazwa', v.title || p?.[0], 'text', 'required maxlength="100"') +
          note('hypothesis', 'Co sprawdzam?', v.hypothesis || p?.[3]) +
          `<div class="two">${field('A', 'Wariant A', v.A || p?.[4])}${field('B', 'Wariant B', v.B || p?.[5])}</div>` +
          note('measure', 'Po czym poznam różnicę?', v.measure || p?.[6]) +
          field(
            'end',
            'Kiedy sprawdzam wynik?',
            v.end || `${end.getFullYear()}-${pad(end.getMonth() + 1)}-${pad(end.getDate())}`,
            'date',
            'required',
          ) +
          note('observed', 'Co wyszło i co mogło zakłócić wynik?', v.observed) +
          select(
            'result',
            'Wniosek',
            ['W toku', 'Zostawiam A', 'Zostawiam B', 'Bez różnicy', 'Za mało danych', 'Odpuszczam'].map(
              (k) => [k, k],
            ),
            v.result,
          ),
        'Zapisz test',
        v.id || '',
      ) +
      (v.id ? ib('delTrial', 'trash-2', v.id, 'Usuń test') : ''),
  )
}
function activeTrials() {
  let list = S.trials.filter((t) => t.result === 'W toku')
  return list.length
    ? `<section class="box testblock">${kicker('Otwarte testy')}${list.map((t) => row('trial', t.id, t.title, (t.end <= day ? 'Czas na wniosek · ' : 'Przegląd · ') + t.end)).join('')}</section>`
    : ''
}
