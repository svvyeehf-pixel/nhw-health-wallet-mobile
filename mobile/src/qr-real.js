/* Real, scannable QR (ECC H) with a soft rounded style, quiet zone and a small branded center. */
function renderInternalQrSvg(text, size) {
  size = size || 132;
  var qr = qrcode(0, 'H'); qr.addData(String(text)); qr.make();
  var n = qr.getModuleCount(), quiet = 4, T = n + quiet * 2;
  var INK = '#0f3d2e', ACC = '#1f8a5b';
  var cx = T / 2, rad = Math.max(2.4, n * 0.115);
  function inFinder(r, c) { return (r < 7 && c < 7) || (r < 7 && c >= n - 7) || (r >= n - 7 && c < 7); }
  function inBadge(r, c) { var dx = c + 0.5 + quiet - cx, dy = r + 0.5 + quiet - cx; return Math.sqrt(dx * dx + dy * dy) <= rad + 0.6; }
  var d = '';
  for (var r = 0; r < n; r++) for (var c = 0; c < n; c++) {
    if (!qr.isDark(r, c) || inFinder(r, c) || inBadge(r, c)) continue;
    var x = c + quiet + 0.03, y = r + quiet + 0.03, s = 0.94, k = 0.34;
    d += 'M' + (x + k) + ' ' + y + 'h' + (s - 2 * k) + 'a' + k + ' ' + k + ' 0 0 1 ' + k + ' ' + k + 'v' + (s - 2 * k) + 'a' + k + ' ' + k + ' 0 0 1 -' + k + ' ' + k + 'h-' + (s - 2 * k) + 'a' + k + ' ' + k + ' 0 0 1 -' + k + ' -' + k + 'v-' + (s - 2 * k) + 'a' + k + ' ' + k + ' 0 0 1 ' + k + ' -' + k + 'z';
  }
  function eye(r, c) {
    var x = c + quiet, y = r + quiet;
    return '<rect x="' + (x + 0.5) + '" y="' + (y + 0.5) + '" width="6" height="6" rx="1.9" fill="none" stroke="' + INK + '" stroke-width="1"/>' +
           '<rect x="' + (x + 2) + '" y="' + (y + 2) + '" width="3" height="3" rx="1" fill="' + ACC + '"/>';
  }
  var badge = '<circle cx="' + cx + '" cy="' + cx + '" r="' + rad + '" fill="#fff"/>' +
    '<circle cx="' + cx + '" cy="' + cx + '" r="' + (rad - 0.35) + '" fill="' + INK + '"/>' +
    '<path d="M' + (cx - 0.28) + ' ' + (cx - rad * 0.55) + 'h0.56v' + (rad * 1.1) + 'h-0.56z M' + (cx - rad * 0.55) + ' ' + (cx - 0.28) + 'h' + (rad * 1.1) + 'v0.56h-' + (rad * 1.1) + 'z" fill="#fff"/>';
  return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ' + T + ' ' + T + '" width="' + size + '" height="' + size + '" role="img" aria-label="QR" shape-rendering="geometricPrecision" style="display:block;border-radius:14px;box-shadow:0 2px 10px rgba(15,61,46,.18)">' +
    '<rect width="' + T + '" height="' + T + '" rx="2.2" fill="#ffffff"/>' +
    '<path d="' + d + '" fill="' + INK + '"/>' + eye(0, 0) + eye(0, n - 7) + eye(n - 7, 0) + badge + '</svg>';
}
