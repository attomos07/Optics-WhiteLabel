/* =========================================================
   LÍNEA BLANCA · Tienda en línea (catálogo)
   Buscador, filtros (marca, estilo, material, precio), orden y
   favoritos. Los productos vienen del servidor como JSON.
   ========================================================= */
(function () {
  'use strict';
  var $ = function (id) { return document.getElementById(id); };
  function esc(s) { return String(s == null ? '' : s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }
  function norm(s) { return String(s || '').toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, ''); }
  function price(s) { var n = parseFloat(String(s || '').replace(/[^0-9.]/g, '')); return isNaN(n) ? 0 : n; }
  function toast(msg) {
    var t = $('wlToast'); if (!t) return;
    t.textContent = msg; t.classList.add('show');
    clearTimeout(t._t); t._t = setTimeout(function () { t.classList.remove('show'); }, 2600);
  }
  var STYLE_LABEL = { aviador: 'Aviador', redondo: 'Redondo', cuadrado: 'Cuadrado', rectangular: 'Rectangular', 'cat-eye': 'Cat eye', cateye: 'Cat eye', ovalado: 'Ovalado', deportivo: 'Deportivo' };
  function styleLabel(s) { return STYLE_LABEL[norm(s)] || (s ? s.charAt(0).toUpperCase() + s.slice(1) : ''); }

  /* ---------- Datos ---------- */
  var DEMO_IMAGES = [
    'https://images.unsplash.com/photo-1508296695146-257a814070b4?q=80&w=800&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1511499767150-a48a237f0083?q=80&w=800&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1473496169904-658ba7c44d8a?q=80&w=800&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1577803645773-f96470509666?q=80&w=800&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1591076482161-42ce6da69f67?q=80&w=800&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1556306535-0f09a537f0a3?q=80&w=800&auto=format&fit=crop'
  ];
  var DEMO = [
    { name: 'Sydney', brand: 'Ray-Ban', price: '$1,699.00', badge: 'Nuevo', tryonEstilo: 'aviador', materiales: ['Metal'] },
    { name: 'Aurora', brand: 'Vogue', price: '$1,540.00', tryonEstilo: 'cat-eye', materiales: ['Acetato'] },
    { name: 'Nomad', brand: 'Oakley', price: '$2,610.00', oldPrice: '$2,950.00', tryonEstilo: 'deportivo', materiales: ['Inyectado'] },
    { name: 'Retro', brand: 'Carrera', price: '$1,480.00', tryonEstilo: 'redondo', materiales: ['Metal'] },
    { name: 'Onyx', brand: 'Prada', price: '$3,720.00', tryonEstilo: 'cuadrado', materiales: ['Acetato'] },
    { name: 'Dune', brand: 'Guess', price: '$1,395.00', oldPrice: '$1,660.00', tryonEstilo: 'rectangular', materiales: ['Acetato'] }
  ].map(function (p, i) { p.images = [DEMO_IMAGES[i], DEMO_IMAGES[(i + 2) % DEMO_IMAGES.length]]; p.demo = true; return p; });

  var REAL = [];
  try { REAL = JSON.parse(($('avante-products-data') || {}).textContent || '[]') || []; } catch (e) { REAL = []; }
  var PRODUCTS = (REAL.length ? REAL : DEMO).map(function (p, i) {
    return Object.assign({}, p, {
      __i: i, url: p.demo ? '#' : '/eccomerce/detalle?id=' + i, __price: price(p.price),
      __style: p.tryonEstilo ? styleLabel(p.tryonEstilo) : '', __mats: (p.materiales || []).filter(Boolean),
      __text: norm([p.name, p.brand, p.desc, p.tryonEstilo].join(' '))
    });
  });

  /* ---------- Filtros dinámicos ---------- */
  function counts(getter) {
    var m = {};
    PRODUCTS.forEach(function (p) { [].concat(getter(p)).forEach(function (v) { if (v) m[v] = (m[v] || 0) + 1; }); });
    return Object.keys(m).sort(function (a, b) { return a.localeCompare(b, 'es'); }).map(function (k) { return [k, m[k]]; });
  }
  function buildGroup(id, name, list) {
    var box = $(id);
    if (!list.length) { box.hidden = true; return; }
    box.querySelector('.shop-filter-opts').innerHTML = list.map(function (o) {
      return '<label class="shop-check"><input type="checkbox" name="' + name + '" value="' + esc(o[0]) + '"><span>' + esc(o[0]) + '</span><small>' + o[1] + '</small></label>';
    }).join('');
  }
  buildGroup('fBrand', 'brand', counts(function (p) { return p.brand; }));
  buildGroup('fStyle', 'style', counts(function (p) { return p.__style; }));
  buildGroup('fMaterial', 'material', counts(function (p) { return p.__mats; }));

  var state = { q: '', quick: '', sort: 'rel' };
  function checked(name) { return Array.prototype.map.call(document.querySelectorAll('input[name="' + name + '"]:checked'), function (i) { return i.value; }); }

  /* ---------- Favoritos ---------- */
  var FAVS = [];
  function favRequest(path, options) {
    return fetch(path, Object.assign({ headers: { 'Content-Type': 'application/json' }, credentials: 'same-origin' }, options)).then(function (res) {
      if (res.status === 401) throw new Error('AUTH');
      return res.json().catch(function () { return {}; }).then(function (d) { if (!res.ok) throw new Error(d.error || 'No se pudo completar.'); return d; });
    });
  }

  /* ---------- Render ---------- */
  var HEART = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1-1.1a5.5 5.5 0 0 0-7.8 7.8l1 1.1L12 21.2l7.8-7.7 1-1.1a5.5 5.5 0 0 0 0-7.8z"/></svg>';
  var grid = $('shopGrid');
  function card(p) {
    var im = (p.images && p.images.length) ? p.images : [DEMO_IMAGES[p.__i % DEMO_IMAGES.length]];
    var promo = !!p.oldPrice, badge = p.badge || (promo ? 'Promoción' : '');
    var fav = FAVS.indexOf(String(p.id)) !== -1;
    return '<article class="ix-product" data-i="' + p.__i + '">' +
      '<div class="ix-product-img">' +
        (badge ? '<span class="ix-product-badge' + (promo ? ' is-promo' : '') + '">' + esc(badge) + '</span>' : '') +
        (p.demo ? '' : '<button type="button" class="ix-product-fav' + (fav ? ' active' : '') + '" aria-label="Favorito">' + HEART + '</button>') +
        '<img src="' + esc(im[0]) + '" alt="' + esc(p.name) + '" loading="lazy"' + (im[1] ? ' class="has-alt"' : '') + '>' +
        (im[1] ? '<img class="is-alt" src="' + esc(im[1]) + '" alt="" loading="lazy">' : '') +
        '<button type="button" class="ix-product-quick">Ver detalles</button>' +
      '</div>' +
      '<div class="ix-product-info"><div><small>' + (p.tryonColor ? '<i class="ix-product-swatch" style="background:' + esc(p.tryonColor) + '"></i>' : '') + esc(p.brand || '') + '</small><b>' + esc(p.name) + '</b></div>' +
        '<div class="ix-product-price"><b>' + esc(p.price || '') + '</b>' + (promo ? '<s>' + esc(p.oldPrice) + '</s>' : '') + '</div></div>' +
    '</article>';
  }
  function render() {
    var brands = checked('brand'), styles = checked('style'), mats = checked('material');
    var pr = (document.querySelector('input[name="price"]:checked') || {}).value || '';
    var lo = 0, hi = Infinity;
    if (pr) { var parts = pr.split('-'); lo = +parts[0] || 0; hi = parts[1] ? +parts[1] : Infinity; }
    var q = norm(state.q).trim();
    var list = PRODUCTS.filter(function (p) {
      if (q && p.__text.indexOf(q) === -1) return false;
      if (state.quick === 'promo' && !p.oldPrice) return false;
      if (state.quick === 'nuevo' && p.badge !== 'Nuevo') return false;
      if (brands.length && brands.indexOf(p.brand) === -1) return false;
      if (styles.length && styles.indexOf(p.__style) === -1) return false;
      if (mats.length && !p.__mats.some(function (m) { return mats.indexOf(m) !== -1; })) return false;
      if (pr && (p.__price < lo || p.__price > hi)) return false;
      return true;
    });
    if (state.sort === 'asc') list.sort(function (a, b) { return a.__price - b.__price; });
    else if (state.sort === 'desc') list.sort(function (a, b) { return b.__price - a.__price; });
    else if (state.sort === 'new') list.sort(function (a, b) { return (b.badge === 'Nuevo') - (a.badge === 'Nuevo') || b.__i - a.__i; });

    grid.innerHTML = list.map(card).join('');
    $('shopEmpty').hidden = list.length > 0;
    $('shopCount').textContent = list.length === PRODUCTS.length ? PRODUCTS.length + ' modelos' : list.length + ' de ' + PRODUCTS.length + ' modelos';
    var n = brands.length + styles.length + mats.length + (pr ? 1 : 0);
    $('shopFilterCount').hidden = !n;
    $('shopFilterCount').textContent = n;
  }

  /* ---------- Eventos ---------- */
  var t;
  $('dirSearchInput').addEventListener('input', function () { var v = this.value; clearTimeout(t); t = setTimeout(function () { state.q = v; render(); }, 120); });
  $('dirSortSelect').addEventListener('change', function () { state.sort = this.value; render(); });
  $('shopQuick').addEventListener('click', function (e) {
    var b = e.target.closest('button[data-quick]'); if (!b) return;
    this.querySelectorAll('button').forEach(function (x) { x.classList.toggle('is-on', x === b); });
    state.quick = b.dataset.quick; render();
  });
  $('dirFilters').addEventListener('change', render);
  function clearAll() {
    document.querySelectorAll('#dirFilters input[type="checkbox"]').forEach(function (i) { i.checked = false; });
    var any = document.querySelector('#dirFilters input[name="price"][value=""]'); if (any) any.checked = true;
    $('dirSearchInput').value = ''; state.q = '';
    $('shopQuick').querySelector('[data-quick=""]').click();
  }
  $('shopClear').addEventListener('click', clearAll);
  $('shopEmptyClear').addEventListener('click', clearAll);

  var layout = $('dirLayout');
  if (window.matchMedia('(max-width:860px)').matches) layout.classList.add('filters-hidden');
  function syncToggle() { $('dirFilterToggle').classList.toggle('is-on', !layout.classList.contains('filters-hidden')); }
  $('dirFilterToggle').addEventListener('click', function () { layout.classList.toggle('filters-hidden'); syncToggle(); });
  syncToggle();

  grid.addEventListener('click', function (e) {
    var el = e.target.closest('.ix-product'); if (!el) return;
    var p = PRODUCTS[+el.dataset.i];
    var fav = e.target.closest('.ix-product-fav');
    if (!fav) { if (!p.demo) window.location.href = p.url; else toast('Producto de ejemplo: agrega los tuyos desde el panel.'); return; }
    var was = fav.classList.contains('active');
    fav.classList.toggle('active', !was);
    var req = was ? favRequest('/api/favorites/' + encodeURIComponent(p.id), { method: 'DELETE' })
      : favRequest('/api/favorites', { method: 'POST', body: JSON.stringify({ product_id: p.id, name: p.name, brand: p.brand || '', price: p.price,
          old_price: p.oldPrice || '', icon: p.icon || '', image: (p.images || [])[0] || '', badge: p.badge || '', url: p.url }) });
    req.then(function () {
      var id = String(p.id);
      if (was) FAVS = FAVS.filter(function (x) { return x !== id; }); else FAVS.push(id);
      toast(was ? 'Quitado de favoritos' : 'Agregado a favoritos');
    }).catch(function (err) {
      fav.classList.toggle('active', was);
      if (err.message === 'AUTH') window.location.href = '/iniciar-sesion'; else toast(err.message);
    });
  });

  render();
  favRequest('/api/favorites', { method: 'GET' }).then(function (d) {
    FAVS = (d.favorites || []).map(function (f) { return String(f.product_id); });
    render();
  }).catch(function () {});
})();
