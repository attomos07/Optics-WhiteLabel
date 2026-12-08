/* =========================================================
   NEWSLETTER
   ========================================================= */
const footerEmail = document.getElementById('footerEmail');
const footerSubscribe = document.getElementById('footerSubscribe');
const footerMsg = document.getElementById('footerMsg');
function subscribeNewsletter(){
  const val = footerEmail.value.trim();
  const valid = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(val);
  footerMsg.textContent = valid ? '¡Gracias por suscribirte!' : 'Ingresa un correo válido.';
  footerMsg.classList.add('show');
  if(valid) footerEmail.value = '';
  clearTimeout(footerMsg._timer);
  footerMsg._timer = setTimeout(() => footerMsg.classList.remove('show'), 3500);
}
footerSubscribe.addEventListener('click', subscribeNewsletter);
footerEmail.addEventListener('keydown', (e) => { if(e.key === 'Enter') subscribeNewsletter(); });
/* reveal compartido: cubre el footer y cualquier página sin observer propio */
(function () {
  var els = document.querySelectorAll('.reveal-blur:not(.is-visible), .reveal-rise:not(.is-visible)');
  if (!els.length) return;
  if (!('IntersectionObserver' in window)) { els.forEach(function (el) { el.classList.add('is-visible'); }); return; }
  var io = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('is-visible'); io.unobserve(e.target); } });
  }, { threshold: 0.12 });
  els.forEach(function (el) { io.observe(el); });
})();
