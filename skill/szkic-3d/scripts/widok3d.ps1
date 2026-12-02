# Interaktywny podglad 3D (obracanie mysza, klik = wymiary czesci) jako plik HTML
# Uzycie: & widok3d.ps1 modele\nazwa.scad   -> podglady\nazwa.html
# Czesci w modelu owiniete w k("kolor") lub k("kolor", "Nazwa") (patrz modele\kolory.scad)
param([Parameter(Mandatory = $true)][string]$Plik, [int]$fn = 32)

$exe = "C:\Program Files\OpenSCAD\openscad.exe"
$Plik = (Resolve-Path $Plik).Path
$nazwa = [IO.Path]::GetFileNameWithoutExtension($Plik)
$wyj = Join-Path (Get-Location).Path "podglady"   # podglady w biezacym projekcie
$tmp = Join-Path $env:TEMP "widok3d_$nazwa"
New-Item -ItemType Directory -Force $wyj, $tmp | Out-Null

# grupy: id = nazwa (jesli podana) albo kolor
$src = Get-Content $Plik -Raw
$grupy = [ordered]@{}
foreach ($m in [regex]::Matches($src, 'k\(\s*"([^"]+)"\s*(?:,\s*"([^"]*)"\s*(?:,\s*"(druk)"\s*)?)?\)')) {
    $kol = $m.Groups[1].Value; $n = $m.Groups[2].Value
    $id = if ($n) { $n } else { $kol }
    if (-not $grupy.Contains($id)) { $grupy[$id] = @{ kolor = $kol; nazwa = $n; druk = [bool]$m.Groups[3].Value } }
}
if ($grupy.Count -eq 0) { $grupy["*"] = @{ kolor = "steelblue"; nazwa = $nazwa } }   # model bez k()

$czesci = @(); $dane = @()
foreach ($id in $grupy.Keys) {
    $g = $grupy[$id]
    $stl = Join-Path $tmp "$($id -replace '[^\w]', '_').stl"
    if (Test-Path $stl) { Remove-Item $stl }
    $args = "-o `"$stl`" -D `"KOLOR=\`"$id\`"`" -D `$fn=$fn `"$Plik`""
    Start-Process $exe -ArgumentList $args -Wait -NoNewWindow -RedirectStandardError "$tmp\err.txt"
    if ((Test-Path $stl) -and (Get-Item $stl).Length -gt 100) {
        $etyk = [Net.WebUtility]::HtmlEncode($g.nazwa)
        $tekstStl = Get-Content $stl -Raw
        $czesci += "<script type=`"text/plain`" class=`"stl`" data-color=`"$($g.kolor)`" data-name=`"$etyk`" data-druk=`"$(if ($g.druk) { 1 } else { 0 })`">" + $tekstStl + "</script>"
        Write-Host "czesc: $id"
    } else { Write-Host "pominieto (pusta/blad): $id"; Get-Content "$tmp\err.txt" -Tail 3 }
}

$html = @"
<!doctype html><html lang="pl"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>$nazwa - podglad 3D</title>
<style>
:root{--bg:#f4f5f7;--fg:#333;--card:rgba(255,255,255,.92);--line:#d5d7dc;--acc:#2563eb}
@media (prefers-color-scheme:dark){:root{--bg:#1e1f22;--fg:#ddd;--card:rgba(40,42,46,.92);--line:#44474d;--acc:#60a5fa}}
html,body{margin:0;height:100%;background:var(--bg);color:var(--fg);font:13px system-ui,sans-serif;overflow:hidden}
#info{position:fixed;left:12px;top:10px;opacity:.8;pointer-events:none;line-height:1.5}
#sel{position:fixed;left:12px;bottom:12px;background:var(--card);border:1px solid var(--line);border-radius:8px;padding:10px 14px;min-width:190px;display:none;box-shadow:0 2px 10px rgba(0,0,0,.15)}
#sel b{display:block;font-size:14px;margin-bottom:6px;color:var(--acc)}
#sel table{border-collapse:collapse}#sel td{padding:1px 0}#sel td+td{padding-left:12px;text-align:right;font-variant-numeric:tabular-nums}
#sel .dim{opacity:.65;font-size:12px;margin-top:6px}
#czesci{position:fixed;right:12px;bottom:12px;display:flex;flex-direction:column;align-items:flex-end;gap:6px;max-width:60vw}
#czesci button{font:inherit;color:inherit;background:var(--card);border:1px solid var(--line);border-radius:6px;padding:5px 10px;cursor:pointer;text-align:left}
#lb{font-weight:600}
#lista{display:none;flex-direction:column;gap:2px;max-height:55vh;overflow:auto;background:var(--card);border:1px solid var(--line);border-radius:8px;padding:6px}
#lista.otw{display:flex}#lista button{border:0;background:none;padding:4px 8px;display:flex;align-items:center;gap:8px}
#lista button:hover,#lista button.akt{background:rgba(127,127,127,.18)}
#lista i{width:10px;height:10px;border-radius:3px;flex:none;border:1px solid rgba(0,0,0,.25)}
#lista em{font-style:normal;font-size:10px;padding:0 5px;border-radius:4px;background:var(--acc);color:#fff;margin-left:auto}
#lista .tryb{font-weight:600;border-bottom:1px solid var(--line);border-radius:0;margin-bottom:4px}
#info{max-width:46vw;font-size:12px}
#pasek{position:fixed;right:12px;top:10px;display:flex;gap:4px;flex-wrap:wrap;justify-content:flex-end;max-width:52vw}
#pasek button,#suwaki button{font:inherit;color:inherit;background:var(--card);border:1px solid var(--line);border-radius:6px;padding:4px 9px;cursor:pointer}
#pasek button.on{background:var(--acc);border-color:var(--acc);color:#fff}
#pasek .sep{width:8px}
#suwaki{position:fixed;right:12px;top:78px;display:flex;flex-direction:column;gap:6px;align-items:flex-end}
#suwaki label{display:none;align-items:center;gap:6px;background:var(--card);border:1px solid var(--line);border-radius:8px;padding:5px 9px}
#suwaki label.on{display:flex}
#suwaki select{font:inherit;color:inherit;background:transparent;border:1px solid var(--line);border-radius:4px}
#miar{position:fixed;left:50%;bottom:64px;transform:translateX(-50%);display:none;background:var(--card);border:1px solid var(--acc);border-radius:8px;padding:6px 12px;font-variant-numeric:tabular-nums;text-align:center}
#miar b{color:var(--acc);font-size:15px}
</style></head><body>
<div id="info"><b>$nazwa</b> &middot; LPM obr&oacute;t &middot; PPM przesu&#324; &middot; k&oacute;&#322;ko zoom &middot; <b>WASD/strza&#322;ki</b> ruch, <b>Q/E</b> d&oacute;&#322;/g&oacute;ra, Shift szybciej &middot; klik w cz&#281;&#347;&#263;: wymiary &middot; <b>2x klik w cz&#281;&#347;&#263;: przybli&#380;</b>, 2x klik w t&#322;o: ca&#322;y model &middot; Esc: odznacz<br><span id="calosc"></span></div>
<div id="pasek">
<button data-w="izo" title="Widok 3D">3D</button><button data-w="przod">Prz&oacute;d</button><button data-w="bok">Bok</button><button data-w="gora">G&oacute;ra</button><button id="fit" title="Poka&#380; ca&#322;y model">Ca&#322;y</button><span class="sep"></span>
<button id="bPrz" title="Przekr&oacute;j: przetnij model p&#322;aszczyzn&#261;">Przekr&oacute;j</button><button id="bRoz" title="Rozsu&#324; cz&#281;&#347;ci od &#347;rodka">Rozstrzel</button><button id="bMia" title="Kliknij 2 punkty na modelu, poka&#380;e odleg&#322;o&#347;&#263;">Miarka</button>
</div>
<div id="suwaki">
<label id="lPrz">O&#347; <select id="os"><option>X</option><option selected>Y</option><option>Z</option></select><input type="range" id="rPrz" min="0" max="1000" value="500"><button id="odwr" title="Odwr&oacute;&#263; stron&#281;">&#8645;</button></label>
<label id="lRoz">Rozstrzelenie <input type="range" id="rRoz" min="0" max="100" value="0"></label>
</div>
<div id="miar"></div>
<div id="sel"></div>
<div id="czesci"><div id="lista"></div><div style="display:flex;gap:6px"><button id="eks" title="Pobierz plik STL do drukarki 3D (zaznaczona cz&#281;&#347;&#263; albo ca&#322;o&#347;&#263;)">&#11015; STL do druku: ca&#322;o&#347;&#263;</button><button id="lb">&#9776; Cz&#281;&#347;ci</button></div></div>
$($czesci -join "`n")
<script src="https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/three@0.128.0/examples/js/controls/OrbitControls.js"></script>
<script src="https://cdn.jsdelivr.net/npm/three@0.128.0/examples/js/loaders/STLLoader.js"></script>
<script src="https://cdn.jsdelivr.net/npm/three@0.128.0/examples/js/exporters/STLExporter.js"></script>
<script>
const dark = matchMedia('(prefers-color-scheme: dark)').matches;
const scene = new THREE.Scene();
scene.background = new THREE.Color(dark ? 0x1e1f22 : 0xf4f5f7);
const cam = new THREE.PerspectiveCamera(40, innerWidth/innerHeight, 0.1, 10000);
cam.up.set(0,0,1);
const r = new THREE.WebGLRenderer({antialias:true});
r.setPixelRatio(devicePixelRatio); r.setSize(innerWidth, innerHeight);
document.body.appendChild(r.domElement);
scene.add(new THREE.HemisphereLight(0xffffff, 0x666677, 0.9));
const sun = new THREE.DirectionalLight(0xffffff, 0.7); sun.position.set(1,-2,3); scene.add(sun);
const grp = new THREE.Group(); scene.add(grp);

// rozdziela geometrie na osobne (niepolaczone) bryly -> kazda klikalna osobno
function rozdziel(geo) {
  const p = geo.attributes.position.array, n = p.length / 3, mapa = new Map(), vid = new Int32Array(n);
  let c = 0;
  for (let i = 0; i < n; i++) {
    const k = Math.round(p[3*i]*100) + ',' + Math.round(p[3*i+1]*100) + ',' + Math.round(p[3*i+2]*100);
    let v = mapa.get(k); if (v === undefined) { v = c++; mapa.set(k, v); } vid[i] = v;
  }
  const par = new Int32Array(c); for (let i = 0; i < c; i++) par[i] = i;
  const f = x => { while (par[x] !== x) { par[x] = par[par[x]]; x = par[x]; } return x; };
  const u = (a, b) => { a = f(a); b = f(b); if (a !== b) par[a] = b; };
  for (let t = 0; t < n; t += 3) { u(vid[t], vid[t+1]); u(vid[t], vid[t+2]); }
  const grupy = new Map();
  for (let t = 0; t < n; t += 3) { const k = f(vid[t]); if (!grupy.has(k)) grupy.set(k, []); grupy.get(k).push(t); }
  return [...grupy.values()].map(tr => {
    const a = new Float32Array(tr.length * 9);
    tr.forEach((t, j) => a.set(p.subarray(3*t, 3*t + 9), 9*j));
    const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(a, 3));
    g.computeVertexNormals(); g.computeBoundingBox(); return g;
  });
}

const loader = new THREE.STLLoader(), meshe = [];
document.querySelectorAll('script.stl').forEach(s => {
  const kaw = rozdziel(loader.parse(s.textContent));
  kaw.forEach((g, i) => {
    const m = new THREE.Mesh(g, new THREE.MeshStandardMaterial({color:s.dataset.color, roughness:.55, metalness:.15}));
    const nz = s.dataset.name || s.dataset.color;
    m.userData.nazwa = kaw.length > 1 ? nz + ' (' + (i+1) + '/' + kaw.length + ')' : nz;
    m.userData.grupa = nz; m.userData.kolor = s.dataset.color; m.userData.druk = s.dataset.druk === '1';
    grp.add(m); meshe.push(m);
  });
});
const box = new THREE.Box3().setFromObject(grp), c = box.getCenter(new THREE.Vector3()), S = box.getSize(new THREE.Vector3()), sz = S.length();
const mm = v => v.toFixed(1).replace('.', ',');
document.getElementById('calosc').textContent = 'Ca\u0142o\u015b\u0107: ' + mm(S.x) + ' \u00d7 ' + mm(S.y) + ' \u00d7 ' + mm(S.z) + ' mm (X \u00d7 Y \u00d7 Z)';
const grid = new THREE.GridHelper(Math.ceil(sz*1.5/10)*10, Math.ceil(sz*1.5/10), 0x888888, dark?0x333333:0xdddddd);
grid.rotation.x = Math.PI/2; grid.position.set(c.x, c.y, box.min.z); scene.add(grid);
const ctl = new THREE.OrbitControls(cam, r.domElement);
ctl.enableDamping = true; ctl.dampingFactor = 0.12; ctl.screenSpacePanning = true;
r.localClippingEnabled = true;
meshe.forEach(m => m.material.side = THREE.DoubleSide);
// widoki i plynne przeloty kamery (dopasowane takze do waskiego / pionowego okna)
let lot = null;
const dystans = rozm => rozm * 0.55 / Math.tan(cam.fov * Math.PI / 360) / Math.min(1, cam.aspect);
const KIER = {izo: [0.9, -1.2, 0.6], przod: [0, -1, 0.02], bok: [1, 0, 0.02], gora: [0, -0.02, 1]};
function lec(poz, cel) { lot = {p0: cam.position.clone(), t0: ctl.target.clone(), p1: poz, t1: cel, t: 0}; }
function widok(kier, bb) {
  bb = bb || box;
  const ce = bb.getCenter(new THREE.Vector3()), d = dystans(Math.max(bb.getSize(new THREE.Vector3()).length(), 5));
  const k = kier ? new THREE.Vector3(...KIER[kier]) : cam.position.clone().sub(ctl.target);
  lec(k.normalize().multiplyScalar(d).add(ce), ce);
}
const bbMesh = m => m.geometry.boundingBox.clone().translate(m.position);
const reset = () => widok('izo');
cam.position.copy(new THREE.Vector3(...KIER.izo).normalize().multiplyScalar(dystans(sz)).add(c)); ctl.target.copy(c); ctl.update();
document.querySelectorAll('#pasek [data-w]').forEach(b => b.onclick = () => widok(b.dataset.w));
document.getElementById('fit').onclick = () => widok(null);
// 2x klik w czesc = przybliz do niej, 2x klik w tlo = caly model
r.domElement.addEventListener('dblclick', e => {
  ray.setFromCamera({x: e.clientX/innerWidth*2 - 1, y: -e.clientY/innerHeight*2 + 1}, cam);
  const hit = ray.intersectObjects(meshe.filter(m => m.visible))[0];
  hit ? widok(null, bbMesh(hit.object)) : widok(null);
});

// klik = zaznaczenie czesci i jej wymiary
const ray = new THREE.Raycaster(), panel = document.getElementById('sel');
let wybrane = [], start = null, ramka = null;
const lista = document.getElementById('lista');
// zaznacza czesci (lista meshy); reszta robi sie polprzezroczysta, zeby bylo widac schowane elementy
let ostNazwa = '';
function wybierz(ms, nazwa) {
  if (ramka) { scene.remove(ramka); ramka = null; }
  wybrane = ms; ostNazwa = nazwa;
  meshe.forEach(m => {
    const on = !ms.length || ms.includes(m), mat = m.material;
    mat.emissive.setHex(ms.length && on ? (dark ? 0x334466 : 0x223355) : 0);
    mat.transparent = !on; mat.opacity = on ? 1 : 0.13; mat.depthWrite = on; mat.needsUpdate = true;
  });
  lista.querySelectorAll('button').forEach(b => b.classList.toggle('akt', !!ms.length && b.dataset.g === ms[0].userData.grupa));
  eks.textContent = '\u2B07 STL do druku: ' + (ms.length ? nazwa : domyslnyEksport());
  if (!ms.length) { panel.style.display = 'none'; return; }
  const b = new THREE.Box3(); ms.forEach(m => b.union(bbMesh(m)));
  const w = b.getSize(new THREE.Vector3()), s = b.getCenter(new THREE.Vector3());
  ramka = new THREE.Box3Helper(b, dark ? 0x60a5fa : 0x2563eb); scene.add(ramka);
  panel.innerHTML = '<b></b><table>' +
    '<tr><td>Szeroko\u015b\u0107 (X)</td><td>' + mm(w.x) + ' mm</td></tr>' +
    '<tr><td>G\u0142\u0119boko\u015b\u0107 (Y)</td><td>' + mm(w.y) + ' mm</td></tr>' +
    '<tr><td>Wysoko\u015b\u0107 (Z)</td><td>' + mm(w.z) + ' mm</td></tr>' +
    '<tr><td>Od ziemi</td><td>' + mm(b.min.z - box.min.z) + ' mm</td></tr></table>' +
    '<div class="dim">\u015brodek: ' + mm(s.x) + '; ' + mm(s.y) + '; ' + mm(s.z) + '</div>';
  panel.querySelector('b').textContent = nazwa;
  panel.style.display = 'block';
}
// klik w modelu: pierwsza trafiona nieprzezroczysta czesc (przez przezroczyste da sie klikac)
r.domElement.addEventListener('pointerdown', e => start = [e.clientX, e.clientY]);
r.domElement.addEventListener('pointerup', e => {
  if (!start || Math.hypot(e.clientX - start[0], e.clientY - start[1]) > 4) return;
  ray.setFromCamera({x: e.clientX/innerWidth*2 - 1, y: -e.clientY/innerHeight*2 + 1}, cam);
  const hity = ray.intersectObjects(meshe.filter(m => m.visible)), hit = hity.find(h => !h.object.material.transparent) || hity[0];
  if (miarkaOn) return hit && dodajPunkt(hit.point);
  if (!hit || wybrane.includes(hit.object) && wybrane.length === 1) return wybierz([]);
  wybierz([hit.object], hit.object.userData.nazwa);
});
// klawiatura: WASD / strzalki = ruch, Q/E = dol/gora, Shift = szybciej, +/- = zoom, Esc = odznacz
const klaw = new Set();
addEventListener('keydown', e => {
  if (/INPUT|SELECT/.test(e.target.tagName)) return;
  const k = e.key.toLowerCase(); klaw.add(k);
  if (k.startsWith('arrow')) e.preventDefault();
  if (k === 'escape') { wybierz([]); miarkaReset(); }
  if (k === '+' || k === '=' || k === '-') { const v = cam.position.clone().sub(ctl.target).multiplyScalar(k === '-' ? 1.2 : 1 / 1.2); cam.position.copy(ctl.target).add(v); }
});
addEventListener('keyup', e => klaw.delete(e.key.toLowerCase()));
addEventListener('blur', () => klaw.clear());
function ruch(dt) {
  if (!klaw.size) return;
  const f = ctl.target.clone().sub(cam.position); f.z = 0;
  if (f.lengthSq() < 1e-9) f.set(0, 1, 0); f.normalize();
  const prawo = new THREE.Vector3(f.y, -f.x, 0), d = new THREE.Vector3(), m = (...ks) => ks.some(x => klaw.has(x));
  if (m('w', 'arrowup')) d.add(f); if (m('s', 'arrowdown')) d.sub(f);
  if (m('d', 'arrowright')) d.add(prawo); if (m('a', 'arrowleft')) d.sub(prawo);
  if (m('e')) d.z += 1; if (m('q')) d.z -= 1;
  if (!d.lengthSq()) return;
  d.normalize().multiplyScalar(sz * 0.5 * dt * (klaw.has('shift') ? 3 : 1));
  cam.position.add(d); ctl.target.add(d); lot = null;
}
// lista czesci (klik = cala grupa, np. obie felgi)
const grupy = [...new Set(meshe.map(m => m.userData.grupa))];
grupy.forEach(g => {
  const btn = document.createElement('button'), ms = meshe.filter(m => m.userData.grupa === g);
  btn.dataset.g = g;
  btn.innerHTML = '<i></i><span></span>';
  btn.querySelector('i').style.background = ms[0].userData.kolor;
  btn.querySelector('span').textContent = g + (ms.length > 1 ? ' x' + ms.length : '');
  if (ms[0].userData.druk) btn.insertAdjacentHTML('beforeend', '<em>druk</em>');
  btn.onclick = () => wybrane.length && wybrane[0].userData.grupa === g && wybrane.length === ms.length ? wybierz([]) : wybierz(ms, g + (ms.length > 1 ? ' (' + ms.length + ' szt.)' : ''));
  lista.appendChild(btn);
});
document.getElementById('lb').onclick = () => lista.classList.toggle('otw');
// czesci do druku (oznaczone "druk" w modelu); bez oznaczen = caly model
const drukowane = meshe.filter(m => m.userData.druk);
const doDruku = () => drukowane.length ? drukowane : meshe;
function domyslnyEksport() { return drukowane.length ? 'cz\u0119\u015Bci drukowane (' + new Set(drukowane.map(m => m.userData.grupa)).size + ')' : 'ca\u0142o\u015B\u0107'; }
// przelacznik: pokaz tylko czesci do druku (ukrywa elektronike i kable)
let tylkoDruk = false;
if (drukowane.length) {
  const t = document.createElement('button'); t.className = 'tryb';
  const opis = () => t.textContent = tylkoDruk ? '\u25C9 Tylko do druku (kliknij: wszystko)' : '\u25CB Poka\u017C tylko cz\u0119\u015Bci do druku';
  t.onclick = () => { tylkoDruk = !tylkoDruk; meshe.forEach(m => m.visible = !tylkoDruk || m.userData.druk); wybierz([]); opis(); };
  opis(); lista.prepend(t);
}
// eksport STL (binarny) zaznaczonych czesci albo wszystkich czesci do druku, w mm
const eks = document.getElementById('eks');
eks.textContent = '\u2B07 STL do druku: ' + domyslnyEksport();
eks.onclick = () => {
  const ms = wybrane.length ? wybrane : doDruku(), g = new THREE.Group();
  ms.forEach(m => g.add(new THREE.Mesh(m.geometry)));
  const dane = new THREE.STLExporter().parse(g, {binary: true});
  const plik = ((window.NAZWA_MODELU || '$nazwa') + (wybrane.length ? '_' + wybrane[0].userData.grupa : drukowane.length ? '_do_druku' : '')).replace(/[^\w-]+/g, '_') + '.stl';
  const a = document.createElement('a');
  a.href = URL.createObjectURL(new Blob([dane], {type: 'model/stl'})); a.download = plik;
  document.body.appendChild(a); a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(a.href), 5000);
};
// przyciski-przelaczniki z paska
const przelacz = (id, lab, fn) => { const b = document.getElementById(id); b.onclick = () => { const on = b.classList.toggle('on'); if (lab) document.getElementById(lab).classList.toggle('on', on); fn(on); }; };
// PRZEKROJ: plaszczyzna tnaca (os X/Y/Z, suwak, odwrocenie)
const plaszcz = new THREE.Plane(new THREE.Vector3(0, 1, 0), 0), osSel = document.getElementById('os'), rPrz = document.getElementById('rPrz');
let przOn = false, odwrot = false;
function przekroj() {
  const os = osSel.value.toLowerCase(), v = box.min[os] + (box.max[os] - box.min[os]) * rPrz.value / 1000;
  plaszcz.normal.set(os === 'x' ? 1 : 0, os === 'y' ? 1 : 0, os === 'z' ? 1 : 0).multiplyScalar(odwrot ? -1 : 1);
  plaszcz.constant = odwrot ? v : -v;
  meshe.forEach(m => { m.material.clippingPlanes = przOn ? [plaszcz] : []; m.material.needsUpdate = true; });
}
przelacz('bPrz', 'lPrz', on => { przOn = on; przekroj(); });
rPrz.oninput = przekroj; osSel.onchange = przekroj;
document.getElementById('odwr').onclick = () => { odwrot = !odwrot; przekroj(); };
// ROZSTRZELENIE: czesci odsuwaja sie od srodka modelu
const srodki = meshe.map(m => m.geometry.boundingBox.getCenter(new THREE.Vector3())), rRoz = document.getElementById('rRoz');
function rozstrzel() {
  const f = rRoz.value / 100 * 1.2;
  meshe.forEach((m, i) => m.position.copy(srodki[i].clone().sub(c).multiplyScalar(f)));
  if (wybrane.length) wybierz(wybrane, ostNazwa);
}
rRoz.oninput = rozstrzel;
przelacz('bRoz', 'lRoz', on => { if (!on) { rRoz.value = 0; rozstrzel(); } });
// MIARKA: 2 klikniete punkty -> odleglosc i skladowe X/Y/Z
let miarkaOn = false, pkt = [], znaczniki = [];
const miarEl = document.getElementById('miar'), kolMiar = dark ? 0xfbbf24 : 0xdc2626;
function miarkaReset() { znaczniki.forEach(o => scene.remove(o)); znaczniki = []; pkt = []; miarEl.style.display = 'none'; }
function dodajPunkt(p) {
  if (pkt.length === 2) miarkaReset();
  pkt.push(p.clone());
  const kul = new THREE.Mesh(new THREE.SphereGeometry(sz * 0.006, 12, 8), new THREE.MeshBasicMaterial({color: kolMiar, depthTest: false}));
  kul.position.copy(p); kul.renderOrder = 10; scene.add(kul); znaczniki.push(kul);
  if (pkt.length < 2) { miarEl.innerHTML = 'Kliknij drugi punkt'; miarEl.style.display = 'block'; return; }
  const lin = new THREE.Line(new THREE.BufferGeometry().setFromPoints(pkt), new THREE.LineBasicMaterial({color: kolMiar, depthTest: false}));
  lin.renderOrder = 10; scene.add(lin); znaczniki.push(lin);
  const d = pkt[1].clone().sub(pkt[0]);
  miarEl.innerHTML = '<b>' + mm(d.length()) + ' mm</b><br>X ' + mm(Math.abs(d.x)) + ' &middot; Y ' + mm(Math.abs(d.y)) + ' &middot; Z ' + mm(Math.abs(d.z));
}
przelacz('bMia', null, on => { miarkaOn = on; if (on) { wybierz([]); miarEl.innerHTML = 'Miarka: kliknij pierwszy punkt na modelu'; miarEl.style.display = 'block'; } else miarkaReset(); });
addEventListener('resize', () => { cam.aspect = innerWidth/innerHeight; cam.updateProjectionMatrix(); r.setSize(innerWidth, innerHeight); });
let tPoprz = performance.now();
(function loop(teraz) {
  requestAnimationFrame(loop);
  const dt = Math.min(0.05, Math.max(0, (teraz - tPoprz) / 1000)); tPoprz = teraz;
  if (lot) {
    lot.t = Math.min(1, lot.t + dt * 2.5); const e = 1 - Math.pow(1 - lot.t, 3);
    cam.position.lerpVectors(lot.p0, lot.p1, e); ctl.target.lerpVectors(lot.t0, lot.t1, e);
    if (lot.t >= 1) lot = null;
  }
  ruch(dt); ctl.update(); r.render(scene, cam);
})(performance.now());
</script></body></html>
"@
$out = Join-Path $wyj "$nazwa.html"
$utf8 = New-Object Text.UTF8Encoding $false
[IO.File]::WriteAllText($out, $html, $utf8)
Write-Host "HTML: $out ($([math]::Round((Get-Item $out).Length/1KB)) KB)"
