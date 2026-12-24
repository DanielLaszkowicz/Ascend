function graphMarkup() {
  let branches = '',
    edges = '',
    labels = '',
    marks = '',
    roots = '',
    positions = {}
  let c = (Math.PI * 2) / 7
  const polar = (r, a) => [+(r * Math.cos(a)).toFixed(2), +(r * Math.sin(a)).toFixed(2)]
  const edge = ([x, y], [a, b], clr, w = 1, opacity = 0.55) =>
    `<path d="M${x} ${y} C${x * 1.22} ${y * 1.22} ${a * 0.8} ${b * 0.8} ${a} ${b}" fill="none" stroke="${clr}" stroke-width="${w}" opacity="${opacity}"/>`
  const dot = ([x, y], r, clr, act, id, name) =>
    `<g data-act="${act}" data-id="${id}"><title>${esc(name)}</title><circle cx="${x}" cy="${y}" r="${r + 6}" fill="transparent"/><circle cx="${x}" cy="${y}" r="${r}" fill="${clr}"/></g>`
  keys.forEach((key, k) => {
    const a = -Math.PI / 2 + k * c,
      root = polar(200, a),
      col = areas[key].color,
      ts = topics.filter((t) => t.area === key)
    branches += edge([0, 0], root, col, 3, 0.8)
    const leaves = [...cards.filter((t) => t.area === key), ...products.filter((t) => t.area === key)]
    leaves.forEach((leaf, j) => {
      const p = polar(285 + 15 * (j % 3), a + ((j - (leaves.length - 1) / 2) * 0.74) / leaves.length)
      branches += edge(root, p, col, 0.8, 0.42)
      marks += dot(
        p,
        leaf.name ? 3.5 : 4.5,
        leaf.name ? '#b4b1b1' : col,
        leaf.name ? 'product' : 'card',
        leaf.id,
        leaf.name || leaf.title,
      )
    })
    ts.forEach((t, i) => {
      let theta = a + ((i - (ts.length - 1) / 2) * 0.86) / ts.length
      let pt = polar(i % 2 ? 421 : 384, theta)
      positions[t.id] = pt
      branches += edge(root, pt, col, 1.3, 0.8)
      marks += dot(pt, 8, complete(t) ? '#fff' : col, 'topic', t.id, t.title)
      t.steps.forEach((s, j) => {
        let p = polar(485 + (j % 2) * 18, theta + (((j - 1) * 0.86) / ts.length) * 0.29)
        branches += edge(pt, p, col, 1.2, 0.7)
        marks += dot(p, 4.6, S.done[s.id] ? '#fff' : col, 'step', s.id, s.title)
      })
      const flip = Math.cos(theta) < 0
      labels += `<g transform="rotate(${(theta * 180) / Math.PI}) translate(520,0) rotate(${flip ? 180 : 0})" data-act="topic" data-id="${t.id}"><text fill="${col}" dominant-baseline="middle" font-size="14" font-weight="650" text-anchor="${flip ? 'end' : 'start'}">${pad(t.id)} <tspan fill="#efeeee">${esc(t.title)}</tspan></text></g>`
    })
    roots += `<g data-act="area" data-id="${key}" transform="translate(${root.join(' ')})"><rect x="-68" y="-19" width="136" height="38" rx="9" stroke="${col}" fill="#111"/><text text-anchor="middle" y="6" fill="${col}" font-size="17" font-weight="800">${areas[key].name}</text></g>`
  })
  topics.forEach((t) =>
    t.requires.forEach((d) => {
      const [x, y] = positions[d],
        [a, b] = positions[t.id]
      edges += `<path d="M${x} ${y} Q 0 0 ${a} ${b}" fill="none" stroke="#c9c4c0" stroke-dasharray="4 7" opacity=".28" stroke-width="1.15"/>`
    }),
  )
  return `<svg id="tree" style="font-family:Manrope,sans-serif" xmlns="http://www.w3.org/2000/svg" viewBox="-840 -840 1680 1680"><rect x="-2500" y="-2500" width="5000" height="5000" fill="#101012"/>${[200, 310, 490, 810].map((r) => `<circle r="${r}" fill="none" stroke="#2d2b2b" stroke-dasharray="2 7"/>`).join('')}<g id="cross">${edges}</g>${branches}${marks}${labels}${roots}<circle r="67" fill="#fd5323"/><g text-anchor="middle" font-weight="850" fill="#100f0f"><text y="-2" font-size="23">DANNY</text><text y="19" font-size="15">ASCENDING</text></g></svg>`
}
let adjustGraph
function bindGraph() {
  const svg = $('#tree')
  if (!svg) return
  const c = svg.parentNode,
    points = new Map()
  let x = 0,
    y = 0,
    z = 1,
    drag = false
  function draw() {
    const w = c.clientWidth,
      h = c.clientHeight,
      f = 1590 / (Math.min(w, h) * z)
    x = Math.max(-850, Math.min(x, 850))
    y = Math.max(-850, Math.min(y, 850))
    svg.setAttribute('viewBox', [x - (w * f) / 2, y - (h * f) / 2, w * f, h * f].join(' '))
  }
  adjustGraph = (factor, px = 0, py = 0) => {
    let old = z
    if (!factor) {
      z = 1
      x = y = 0
    } else {
      z = Math.min(8, Math.max(0.7, z * factor))
      x += px / old - px / z
      y += py / old - py / z
    }
    draw()
  }
  svg.onwheel = (e) => {
    e.preventDefault()
    const b = svg.getBoundingClientRect(),
      r = 1590 / Math.min(b.width, b.height)
    adjustGraph(
      Math.exp(-e.deltaY * 0.0025),
      (e.clientX - b.x - b.width / 2) * r,
      (e.clientY - b.y - b.height / 2) * r,
    )
  }
  const distance = () => {
    let [a, b] = [...points.values()]
    return Math.hypot(a.x - b.x, a.y - b.y)
  }
  svg.onpointerdown = (e) => {
    drag = false
    points.set(e.pointerId, { x: e.clientX, y: e.clientY })
  }
  svg.onpointermove = (e) => {
    const p = points.get(e.pointerId)
    if (!p) return
    let dx = e.clientX - p.x,
      dy = e.clientY - p.y
    if (!drag && Math.abs(dx) + Math.abs(dy) < 4) return
    drag = true
    svg.setPointerCapture(e.pointerId)
    let d = points.size === 2 ? distance() : 0
    points.set(e.pointerId, { x: e.clientX, y: e.clientY })
    if (d) {
      adjustGraph(distance() / d)
      return
    }
    let f = 1590 / (Math.min(c.clientWidth, c.clientHeight) * z)
    x -= dx * f
    y -= dy * f
    draw()
  }
  svg.onpointerup = svg.onpointercancel = (e) => points.delete(e.pointerId)
  svg.addEventListener(
    'click',
    (e) => {
      if (drag) e.stopPropagation()
    },
    true,
  )
  const observer = new ResizeObserver(() => (svg.isConnected ? draw() : observer.disconnect()))
  observer.observe(c)
  draw()
}
