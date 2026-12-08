/* =========================================================
   LÍNEA BLANCA · Inicio
   Productos y reseñas vienen inyectados por el servidor como JSON
   (<script type="application/json">). Si no hay datos, se muestran
   ejemplos para que la página no se vea vacía.
   ========================================================= */
(function () {
  'use strict';

  var $ = function (id) { return document.getElementById(id); };
  function esc(s) {
    return String(s == null ? '' : s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  }
  function readJSON(id) {
    var el = $(id);
    if (!el) return null;
    try { return JSON.parse(el.textContent); } catch (e) { return null; }
  }
  function toast(msg) {
    var t = $('wlToast');
    if (!t) return;
    t.textContent = msg;
    t.classList.add('show');
    clearTimeout(t._t);
    t._t = setTimeout(function () { t.classList.remove('show'); }, 2600);
  }

  /* ---------- Datos ---------- */
  var DEMO_IMAGES = [
    'https://images.unsplash.com/photo-1508296695146-257a814070b4?q=80&w=800&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1511499767150-a48a237f0083?q=80&w=800&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1473496169904-658ba7c44d8a?q=80&w=800&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1577803645773-f96470509666?q=80&w=800&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1591076482161-42ce6da69f67?q=80&w=800&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1556306535-0f09a537f0a3?q=80&w=800&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1509695507497-903c140c43b0?q=80&w=800&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1614715838608-42b8c1e8e1f5?q=80&w=800&auto=format&fit=crop'
  ];
  var DEMO_PRODUCTS = [
    { name: 'Sydney', brand: 'Ray-Ban', price: '$1,699.00', badge: 'Nuevo' },
    { name: 'Aurora', brand: 'Vogue', price: '$1,540.00' },
    { name: 'Nomad', brand: 'Oakley', price: '$2,610.00', oldPrice: '$2,950.00' },
    { name: 'Retro', brand: 'Carrera', price: '$1,480.00' },
    { name: 'Onyx', brand: 'Prada', price: '$3,720.00', badge: 'Más vendido' },
    { name: 'Dune', brand: 'Guess', price: '$1,395.00', oldPrice: '$1,660.00' },
    { name: 'Milano', brand: 'Versace', price: '$3,650.00' },
    { name: 'Sol', brand: 'Polaroid', price: '$930.00', badge: 'Nuevo' }
  ].map(function (p, i) {
    p.images = [DEMO_IMAGES[i % DEMO_IMAGES.length], DEMO_IMAGES[(i + 3) % DEMO_IMAGES.length]];
    p.demo = true;
    return p;
  });

  var REAL = readJSON('avante-products-data');
  REAL = Array.isArray(REAL) ? REAL : [];
  var PRODUCTS = (REAL.length ? REAL : DEMO_PRODUCTS).map(function (p, i) {
    return Object.assign({}, p, { __i: i, url: p.demo ? '/eccomerce' : '/eccomerce/detalle?id=' + i });
  });

  function imgsOf(p) { return (p.images && p.images.length) ? p.images : [DEMO_IMAGES[p.__i % DEMO_IMAGES.length]]; }

  /* ---------- Hero: producto destacado ---------- */
  (function hero() {
    var feat = PRODUCTS.filter(function (p) { return p.badge === 'Nuevo'; })[0] || PRODUCTS[0];
    if (!feat) return;
    var img = $('heroFeatureImg');
    img.src = imgsOf(feat)[0];
    img.alt = feat.name || '';
    $('heroFeature').href = feat.url;
    $('heroFeatureName').textContent = feat.name || 'Descubre la tienda';
    $('heroFeatureBrand').textContent = feat.brand || 'Colección';
    $('heroFeaturePrice').textContent = feat.price || '';
    $('heroFeatureTag').textContent = feat.badge || 'Destacado';
  })();

  /* ---------- Favoritos (/api/favorites) ---------- */
  function favRequest(path, options) {
    return fetch(path, Object.assign({ headers: { 'Content-Type': 'application/json' }, credentials: 'same-origin' }, options))
      .then(function (res) {
        if (res.status === 401) throw new Error('AUTH');
        return res.json().catch(function () { return {}; }).then(function (d) {
          if (!res.ok) throw new Error(d.error || 'No se pudo completar.');
          return d;
        });
      });
  }
  function toggleFavorite(p, wasActive) {
    if (wasActive) return favRequest('/api/favorites/' + encodeURIComponent(p.id), { method: 'DELETE' }).then(function () { return false; });
    return favRequest('/api/favorites', {
      method: 'POST',
      body: JSON.stringify({ product_id: p.id, name: p.name, brand: p.brand || '', price: p.price, old_price: p.oldPrice || '',
        icon: p.icon || '', image: imgsOf(p)[0], badge: p.badge || '', url: p.url })
    }).then(function () { return true; });
  }

  /* ---------- Tienda ---------- */
  var HEART = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1-1.1a5.5 5.5 0 0 0-7.8 7.8l1 1.1L12 21.2l7.8-7.7 1-1.1a5.5 5.5 0 0 0 0-7.8z"/></svg>';
  var shopGrid = $('shopGrid');
  if (shopGrid) {
    shopGrid.innerHTML = PRODUCTS.slice(0, 8).map(function (p) {
      var im = imgsOf(p);
      var promo = !!p.oldPrice;
      var badge = p.badge || (promo ? 'Promoción' : '');
      return '<article class="ix-product reveal-rise" data-i="' + p.__i + '">' +
        '<div class="ix-product-img">' +
          (badge ? '<span class="ix-product-badge' + (promo ? ' is-promo' : '') + '">' + esc(badge) + '</span>' : '') +
          (p.demo ? '' : '<button type="button" class="ix-product-fav" aria-label="Agregar a favoritos">' + HEART + '</button>') +
          '<img src="' + esc(im[0]) + '" alt="' + esc(p.name) + '" loading="lazy"' + (im[1] ? ' class="has-alt"' : '') + '>' +
          (im[1] ? '<img class="is-alt" src="' + esc(im[1]) + '" alt="" loading="lazy">' : '') +
        '</div>' +
        '<div class="ix-product-info"><div><small>' + esc(p.brand || '') + '</small><b>' + esc(p.name) + '</b></div>' +
          '<div class="ix-product-price"><b>' + esc(p.price || '') + '</b>' + (promo ? '<s>' + esc(p.oldPrice) + '</s>' : '') + '</div></div>' +
      '</article>';
    }).join('');

    shopGrid.addEventListener('click', function (e) {
      var card = e.target.closest('.ix-product');
      if (!card) return;
      var p = PRODUCTS[+card.dataset.i];
      var fav = e.target.closest('.ix-product-fav');
      if (!fav) { window.location.href = p.url; return; }
      var was = fav.classList.contains('active');
      fav.classList.toggle('active', !was);
      toggleFavorite(p, was).then(function (on) { toast(on ? 'Agregado a favoritos' : 'Quitado de favoritos'); })
        .catch(function (err) {
          fav.classList.toggle('active', was);
          if (err.message === 'AUTH') window.location.href = '/iniciar-sesion';
          else toast(err.message);
        });
    });

    // Marca los que ya son favoritos (sin sesión no pasa nada).
    favRequest('/api/favorites', { method: 'GET' }).then(function (d) {
      var ids = (d.favorites || []).map(function (f) { return String(f.product_id); });
      shopGrid.querySelectorAll('.ix-product').forEach(function (card) {
        var p = PRODUCTS[+card.dataset.i];
        var b = card.querySelector('.ix-product-fav');
        if (b && ids.indexOf(String(p.id)) !== -1) b.classList.add('active');
      });
    }).catch(function () {});
  }

  /* ---------- Promociones ---------- */
  var promoRail = $('coverflowStage');
  if (promoRail) {
    var promos = PRODUCTS.filter(function (p) { return p.oldPrice; });
    if (!promos.length) promos = PRODUCTS.slice(0, 4).map(function (p, k) {
      var d = new Date(); d.setDate(d.getDate() + 6 + k * 3);
      return Object.assign({}, p, { badge: ['-20%', '2x1 en micas', 'Envío gratis', 'Nuevo'][k] || 'Promoción', expires: d.toISOString() });
    });
    promoRail.innerHTML = promos.map(function (p) {
      return '<article class="ix-promo">' +
        '<div class="ix-promo-img"><img src="' + esc(imgsOf(p)[0]) + '" alt="' + esc(p.name) + '" loading="lazy"></div>' +
        '<div class="ix-promo-body">' +
          '<span class="ix-promo-badge">' + esc(p.badge || 'Promoción') + '</span>' +
          '<h3>' + esc(p.name) + '</h3>' +
          '<div class="ix-promo-price"><b>' + esc(p.price || '') + '</b>' + (p.oldPrice ? '<s>' + esc(p.oldPrice) + '</s>' : '') + '</div>' +
          (p.expires ? '<div class="ix-promo-timer" data-exp="' + esc(p.expires) + '"></div>' : '') +
          '<a class="btn solid small" href="' + esc(p.url) + '">Ver producto</a>' +
        '</div></article>';
    }).join('');

    function tick() {
      promoRail.querySelectorAll('.ix-promo-timer').forEach(function (el) {
        var ms = new Date(el.dataset.exp) - Date.now();
        if (!(ms > 0)) { el.innerHTML = '<span><b>Última</b><small>oportunidad</small></span>'; return; }
        var d = Math.floor(ms / 864e5), h = Math.floor(ms / 36e5) % 24, m = Math.floor(ms / 6e4) % 60, s = Math.floor(ms / 1e3) % 60;
        var pad = function (n) { return (n < 10 ? '0' : '') + n; };
        el.innerHTML = '<span><b>' + d + '</b><small>días</small></span><span><b>' + pad(h) + '</b><small>hrs</small></span>' +
          '<span><b>' + pad(m) + '</b><small>min</small></span><span><b>' + pad(s) + '</b><small>seg</small></span>';
      });
    }
    tick(); setInterval(tick, 1000);

    var step = function () { var c = promoRail.querySelector('.ix-promo'); return c ? c.offsetWidth + 16 : 400; };
    if ($('cfPrev')) $('cfPrev').addEventListener('click', function () { promoRail.scrollBy({ left: -step(), behavior: 'smooth' }); });
    if ($('cfNext')) $('cfNext').addEventListener('click', function () { promoRail.scrollBy({ left: step(), behavior: 'smooth' }); });
  }

  /* ---------- Opiniones de Google ---------- */
  function star(type) {
    var path = 'M12 2.5l2.9 6 6.6.9-4.8 4.6 1.2 6.5L12 17.4l-5.9 3.1 1.2-6.5L2.5 9.4l6.6-.9z';
    if (type === 'half') return '<svg viewBox="0 0 24 24"><defs><linearGradient id="hs"><stop offset="50%" stop-color="currentColor"/><stop offset="50%" stop-color="#ddd"/></linearGradient></defs><path fill="url(#hs)" d="' + path + '"/></svg>';
    return '<svg viewBox="0 0 24 24"><path fill="' + (type === 'full' ? 'currentColor' : '#ddd') + '" d="' + path + '"/></svg>';
  }
  function stars(r) {
    var out = '';
    for (var i = 1; i <= 5; i++) out += star(r >= i ? 'full' : (r >= i - .5 ? 'half' : 'empty'));
    return out;
  }
  var G = readJSON('avante-reviews-data');
  if (!G || !Array.isArray(G.reviews) || !G.reviews.length) {
    G = { rating: 4.9, count: 128, profileUrl: '', reviews: [
      { name: 'Karla R.', date: 'hace 2 semanas', rating: 5, text: 'Excelente atención. Me ayudaron a elegir el armazón ideal y el examen fue muy completo. Mis lentes estuvieron antes de lo prometido.' },
      { name: 'Jesús A.', date: 'hace 1 mes', rating: 5, text: 'Buenos precios, marcas de calidad y siempre resuelven mis dudas sobre la receta.' },
      { name: 'Paola D.', date: 'hace 1 mes', rating: 4, text: 'Mucha variedad de armazones. Pude seguir mi pedido en línea y llegó en perfecto estado.' },
      { name: 'Ricardo M.', date: 'hace 2 meses', rating: 5, text: 'Compré mis lentes de sol en la tienda en línea y todo fue muy fácil.' },
      { name: 'Ana B.', date: 'hace 3 meses', rating: 5, text: 'La optometrista fue muy profesional y paciente explicando cada resultado.' },
      { name: 'Luis G.', date: 'hace 3 meses', rating: 4, text: 'Precios justos y buena atención. Regresaré para mis próximos lentes.' }
    ] };
  }
  var rating = Number(G.rating) || 0;
  var count = G.count || G.reviews.length;
  [['reviewsScoreNum', 'heroRatingNum']].forEach(function (ids) { ids.forEach(function (id) { if ($(id)) $(id).textContent = rating.toFixed(1); }); });
  if ($('reviewsSummaryStars')) $('reviewsSummaryStars').innerHTML = stars(rating);
  if ($('heroRatingStars')) $('heroRatingStars').innerHTML = stars(rating);
  if ($('reviewsSummaryCount')) $('reviewsSummaryCount').textContent = count + ' reseñas en Google';
  if ($('heroRatingCount')) $('heroRatingCount').textContent = count;
  var link = $('reviewsSummaryLink');
  if (link) { if (G.profileUrl) link.href = G.profileUrl; else link.hidden = true; }

  var track = $('reviewsTrack');
  if (track) {
    track.innerHTML = G.reviews.map(function (r) {
      var initial = esc(String(r.name || '?').trim().charAt(0).toUpperCase());
      var av = r.avatar ? '<img src="' + esc(r.avatar) + '" alt="" onerror="this.parentElement.textContent=\'' + initial + '\'">' : initial;
      return '<div class="review-card"><div class="review-head"><div class="review-avatar">' + av + '</div>' +
        '<div><div class="review-name">' + esc(r.name) + '</div><div class="review-date">' + esc(r.date || '') + '</div></div>' +
        '<span class="ix-stars">' + stars(Number(r.rating) || 5) + '</span></div>' +
        '<p class="review-text">' + esc(r.text) + '</p></div>';
    }).join('');
    var rstep = function () { var c = track.querySelector('.review-card'); return c ? c.offsetWidth + 16 : 320; };
    if ($('reviewsPrev')) $('reviewsPrev').addEventListener('click', function () { track.scrollBy({ left: -rstep(), behavior: 'smooth' }); });
    if ($('reviewsNext')) $('reviewsNext').addEventListener('click', function () { track.scrollBy({ left: rstep(), behavior: 'smooth' }); });
  }

  /* ---------- Marcas: se duplica la tira para el carrusel infinito ---------- */
  var brands = $('catTrack');
  if (brands && brands.children.length) {
    var html = brands.innerHTML;
    while (brands.scrollWidth < window.innerWidth * 2 && brands.children.length < 200) brands.innerHTML += html;
    brands.innerHTML += brands.innerHTML;
  }

  /* ---------- Ubicación ---------- */
  var tabs = $('locationTabs');
  if (tabs) {
    tabs.addEventListener('click', function (e) {
      var tab = e.target.closest('.location-tab');
      if (!tab || tab.classList.contains('active')) return;
      tabs.querySelectorAll('.location-tab').forEach(function (t) { t.classList.toggle('active', t === tab); });
      var q = tab.dataset.query || tab.dataset.name;
      $('locationMap').src = 'https://www.google.com/maps?q=' + encodeURIComponent(q) + '&output=embed';
      $('locationChipLink').href = 'https://www.google.com/maps/dir/?api=1&destination=' + encodeURIComponent(q);
      if ($('locationChipName')) $('locationChipName').textContent = tab.dataset.name;
      if ($('locationChipAddress')) $('locationChipAddress').textContent = tab.dataset.address;
    });
  }

  /* ---------- FAQ ---------- */
  var faqItems = Array.prototype.slice.call(document.querySelectorAll('#faqList .faq-item'));
  faqItems.forEach(function (item) {
    item.querySelector('.faq-question').addEventListener('click', function () {
      var open = item.classList.contains('open');
      faqItems.forEach(function (o) {
        o.classList.remove('open');
        o.querySelector('.faq-question').setAttribute('aria-expanded', 'false');
        o.querySelector('.faq-answer').style.maxHeight = null;
      });
      if (!open) {
        item.classList.add('open');
        item.querySelector('.faq-question').setAttribute('aria-expanded', 'true');
        var a = item.querySelector('.faq-answer');
        a.style.maxHeight = a.scrollHeight + 'px';
      }
    });
  });

  /* ---------- Contacto ---------- */
  var form = $('contactForm');
  var overlay = $('contactModalOverlay');
  function closeModal() { overlay.classList.remove('open'); document.body.style.overflow = ''; }
  if (overlay) {
    $('contactModalClose').addEventListener('click', closeModal);
    $('contactModalOk').addEventListener('click', closeModal);
    overlay.addEventListener('click', function (e) { if (e.target === overlay) closeModal(); });
  }
  if (form) form.addEventListener('submit', function (e) {
    e.preventDefault();
    var ok = true;
    ['cfName', 'cfEmail', 'cfMessage'].forEach(function (id) {
      var input = $(id), field = input.closest('.cf-field');
      var valid = input.checkValidity() && input.value.trim() !== '';
      field.classList.toggle('invalid', !valid);
      if (!valid) ok = false;
    });
    if (!ok) return;
    $('contactModalText').textContent = 'Gracias, ' + $('cfName').value.trim() + '. Recibimos tu mensaje y te responderemos muy pronto.';
    overlay.classList.add('open');
    document.body.style.overflow = 'hidden';
    form.reset();
  });

  /* ---------- Entrada al hacer scroll ---------- */
  var reveal = document.querySelectorAll('.reveal-blur, .reveal-rise');
  if ('IntersectionObserver' in window) {
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (en) { if (en.isIntersecting) { en.target.classList.add('is-visible'); io.unobserve(en.target); } });
    }, { threshold: .12 });
    reveal.forEach(function (el) { io.observe(el); });
  } else {
    reveal.forEach(function (el) { el.classList.add('is-visible'); });
  }
})();
