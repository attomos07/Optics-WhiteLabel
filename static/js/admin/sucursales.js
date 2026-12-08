/* =========================================================
   Admin → Configuración → Sucursales
   Alta, edición, orden, activar/desactivar y baja de sucursales
   (API /api/admin/sucursales). Las cuentas, vacantes y el sitio
   público toman de aquí la lista.
   ========================================================= */
(function () {
  var API = '/api/admin/sucursales';
  var list = document.getElementById('sucList');
  var form = document.getElementById('sucForm');
  if (!list || !form) return;

  var $ = function (id) { return document.getElementById(id); };
  var items = [];
  var editing = null; // id que se edita (null = nueva)

  function esc(s) { return String(s == null ? '' : s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }
  function api(url, method, body) {
    var init = { method: method || 'GET', credentials: 'same-origin', headers: { Accept: 'application/json' } };
    if (body) { init.headers['Content-Type'] = 'application/json'; init.body = JSON.stringify(body); }
    return fetch(url, init).then(function (r) {
      return r.json().catch(function () { return {}; }).then(function (d) {
        if (!r.ok) throw new Error(d.error || 'Algo salió mal. Intenta de nuevo.');
        return d;
      });
    });
  }
  function status(msg, ok) {
    var el = $('sucStatus');
    el.textContent = msg || '';
    el.className = 'settings-status' + (msg ? ' show ' + (ok ? 'ok' : 'error') : '');
  }

  var ICON = {
    edit: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4Z"/></svg>',
    del: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M3 6h18M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2m3 0-1 14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2L4 6"/></svg>',
    up: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M18 15l-6-6-6 6"/></svg>',
    down: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M6 9l6 6 6-6"/></svg>',
    pin: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/></svg>'
  };

  function render() {
    if (!items.length) { list.innerHTML = '<p class="suc-empty">Todavía no hay sucursales.</p>'; return; }
    list.innerHTML = items.map(function (s, i) {
      var contacto = [s.telefono && 'Tel. ' + esc(s.telefono), s.whatsapp && 'WhatsApp ' + esc(s.whatsapp)].filter(Boolean).join(' · ');
      return '<div class="suc-row' + (s.activa ? '' : ' is-off') + '" data-id="' + s.id + '">' +
        '<span class="suc-ico">' + ICON.pin + '</span>' +
        '<div class="suc-info"><b>' + esc(s.label) + (i === 0 ? ' <span class="suc-tag">Principal</span>' : '') + (s.activa ? '' : ' <span class="suc-tag is-off">Inactiva</span>') + '</b>' +
          '<small>' + (esc(s.direccion) || 'Sin dirección') + '</small>' + (contacto ? '<small>' + contacto + '</small>' : '') + '</div>' +
        '<div class="suc-actions">' +
          '<button type="button" class="admin-icon-btn" data-act="up" aria-label="Subir"' + (i === 0 ? ' disabled' : '') + '>' + ICON.up + '</button>' +
          '<button type="button" class="admin-icon-btn" data-act="down" aria-label="Bajar"' + (i === items.length - 1 ? ' disabled' : '') + '>' + ICON.down + '</button>' +
          '<button type="button" class="admin-icon-btn" data-act="edit" aria-label="Editar">' + ICON.edit + '</button>' +
          '<button type="button" class="admin-icon-btn suc-del" data-act="del" aria-label="Eliminar">' + ICON.del + '</button>' +
        '</div></div>';
    }).join('');
  }

  function load() {
    return api(API).then(function (d) { items = (d.items || []).filter(function (s) { return s.id; }); render(); })
      .catch(function (e) { list.innerHTML = '<p class="suc-empty">' + esc(e.message) + '</p>'; });
  }

  function openForm(s) {
    editing = s ? s.id : null;
    $('sucFormTitle').textContent = s ? 'Editar sucursal' : 'Nueva sucursal';
    $('sucLabel').value = s ? s.label : '';
    $('sucDireccion').value = s ? s.direccion : '';
    $('sucTelefono').value = s ? s.telefono : '';
    $('sucWhatsApp').value = s ? s.whatsapp : '';
    $('sucMapa').value = s ? s.mapa : '';
    $('sucActiva').checked = s ? !!s.activa : true;
    status('');
    form.hidden = false;
    $('sucLabel').focus();
  }
  function closeForm() { form.hidden = true; editing = null; }

  $('sucAddBtn').addEventListener('click', function () { openForm(null); });
  $('sucCancel').addEventListener('click', closeForm);

  form.addEventListener('submit', function (e) {
    e.preventDefault();
    var body = {
      label: $('sucLabel').value.trim(), direccion: $('sucDireccion').value.trim(),
      telefono: $('sucTelefono').value.trim(), whatsapp: $('sucWhatsApp').value.trim(),
      mapa: $('sucMapa').value.trim(), activa: $('sucActiva').checked
    };
    if (!body.label) { status('Escribe el nombre de la sucursal.'); $('sucLabel').focus(); return; }
    $('sucSave').disabled = true;
    (editing ? api(API + '/' + editing, 'PUT', body) : api(API, 'POST', body))
      .then(function () { closeForm(); return load(); })
      .catch(function (err) { status(err.message); })
      .then(function () { $('sucSave').disabled = false; });
  });

  list.addEventListener('click', function (e) {
    var b = e.target.closest('button[data-act]');
    if (!b) return;
    var id = +b.closest('.suc-row').dataset.id;
    var i = items.findIndex(function (s) { return s.id === id; });
    var s = items[i];
    var act = b.dataset.act;
    if (act === 'edit') return openForm(s);
    if (act === 'del') {
      if (!window.confirm('¿Eliminar la sucursal «' + s.label + '»?')) return;
      api(API + '/' + id, 'DELETE').then(load).catch(function (err) { window.alert(err.message); });
      return;
    }
    var j = act === 'up' ? i - 1 : i + 1;
    if (j < 0 || j >= items.length) return;
    var t = items[i]; items[i] = items[j]; items[j] = t;
    render();
    api('/api/admin/sucursales-orden', 'PUT', { ids: items.map(function (x) { return x.id; }) }).catch(function (err) { window.alert(err.message); load(); });
  });

  load();
})();
