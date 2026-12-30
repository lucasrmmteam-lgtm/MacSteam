const $ = (s) => document.querySelector(s);
const parado = matchMedia('(prefers-reduced-motion: reduce)');

// Vapor: três colunas, como no ícone, desenhadas com caracteres.
const tela = $('#vapor'), pincel = tela.getContext('2d'), mac = $('.macbook');
const RAMPA = ' .:-=+*#';
let larg, alt, topoMac, meioMac, vao, fimTexto;
function medir() {
  const a = tela.getBoundingClientRect(), m = mac.getBoundingClientRect(), dpr = Math.min(devicePixelRatio || 1, 2);
  larg = a.width; alt = a.height; topoMac = m.top - a.top; meioMac = m.left - a.left + m.width / 2; vao = m.width * 0.2;
  fimTexto = $('.chamada').getBoundingClientRect().bottom - a.top;
  tela.width = larg * dpr; tela.height = alt * dpr;
  pincel.setTransform(dpr, 0, 0, dpr, 0, 0);
  pincel.font = '600 13px ui-monospace, Menlo, monospace';
}
function vapor(t) {
  pincel.clearRect(0, 0, larg, alt);
  const cw = 10, ch = 15;
  for (let y = topoMac - 6; y > 0; y -= ch) {
    const h = (topoMac - y) / topoMac; // 0 no Mac, 1 no alto
    const abre = 15 + h * 95;
    const forca = 0.22 + 0.78 * Math.min(1, Math.max(0, (y - fimTexto) / 50)); // fraco atrás do texto
    for (let c = -1; c <= 1; c++) {
      const cx = meioMac + c * vao * (1 + h * 0.9) + Math.sin(h * 9 - t * 1.1 + c * 1.7) * (12 + h * 46);
      for (let x = Math.ceil((cx - abre * 2) / cw) * cw; x < cx + abre * 2; x += cw) {
        const d = (x - cx) / abre;
        const grao = 0.72 + 0.28 * Math.sin(x * 0.09 + t * 1.3) * Math.sin(y * 0.055 + t * 2.4 + c);
        const f = Math.exp(-d * d * 1.6) * grao * Math.pow(1 - h, 1.3) * forca;
        const i = Math.min(RAMPA.length - 1, Math.floor(f * RAMPA.length * 1.35));
        if (i < 1) continue;
        pincel.fillStyle = `rgba(150, 205, 246, ${Math.min(1, f * 1.25)})`;
        pincel.fillText(RAMPA[i], x, y);
      }
    }
  }
}
let visivel = true, ultimo = 0;
function quadro(ms) {
  if (visivel && !parado.matches && ms - ultimo > 70) { ultimo = ms; vapor(ms / 1000); }
  requestAnimationFrame(quadro);
}
new ResizeObserver(() => { medir(); vapor(ultimo / 1000 + 2); }).observe($('.abertura'));
new IntersectionObserver(([e]) => { visivel = e.isIntersecting; }).observe(tela);
medir(); vapor(2); requestAnimationFrame(quadro);

// Demonstração: as mesmas etapas que o app mostra, aceleradas. Roda uma vez, quando aparece.
const etapas = ['Baixando o Wine e o modelo de app (270 MB)', 'Montando Steam Windows.app', 'Criando o ambiente Windows (cerca de 1 minuto)', 'Instalando a Steam de Windows', 'Abrindo a Steam e atualizando (alguns minutos)'];
if (!parado.matches) {
  const fim = [$('#passo').textContent, $('#detalhe').textContent];
  const mostrar = (i) => {
    const acabou = i === etapas.length;
    $('#passo').textContent = acabou ? fim[0] : etapas[i];
    $('#detalhe').textContent = acabou ? fim[1] : 'Pode continuar usando o Mac.';
    $('#barra').style.width = `${Math.max(3, i / etapas.length * 100)}%`;
    if (!acabou) setTimeout(mostrar, 1700, i + 1);
  };
  $('#passo').textContent = etapas[0]; $('#detalhe').textContent = 'Pode continuar usando o Mac.'; $('#barra').style.width = '3%';
  new IntersectionObserver(([e], o) => { if (e.isIntersecting) { o.disconnect(); mostrar(0); } }, { threshold: 0.8 }).observe($('.janela'));
}

// Abas
const abas = [...document.querySelectorAll('[role=tab]')];
const escolher = (aba) => abas.forEach((a) => {
  const s = a === aba;
  a.setAttribute('aria-selected', s); a.tabIndex = s ? 0 : -1;
  document.getElementById(a.getAttribute('aria-controls')).hidden = !s;
});
abas.forEach((a, i) => {
  a.addEventListener('click', () => escolher(a));
  a.addEventListener('keydown', (e) => {
    if (e.key !== 'ArrowLeft' && e.key !== 'ArrowRight') return;
    const outra = abas[(i + 1) % abas.length]; escolher(outra); outra.focus();
  });
});

$('#copiar').addEventListener('click', async (e) => {
  try { await navigator.clipboard.writeText($('#linha').textContent); e.target.textContent = 'Copiado'; }
  catch { getSelection().selectAllChildren($('#linha')); e.target.textContent = 'Aperte ⌘C'; }
  setTimeout(() => { e.target.textContent = 'Copiar'; }, 2500);
});

// Compatibilidade
const respostas = {
  27: ['sim', 'Sim, roda.', 'Testado em um M5 Max com macOS 27, com o Marvel Rivals online.'],
  26: ['sim', 'Sim, a Steam roda.', 'A instalação é testada no macOS 26 a cada mudança. Ainda falta alguém contar como os jogos rodam.'],
  15: ['sim', 'Sim, a Steam roda.', 'A instalação é testada no macOS 15 a cada mudança. Ainda falta alguém contar como os jogos rodam.'],
  14: ['talvez', 'Deve rodar.', 'O app aceita, mas ninguém testou no macOS 14 ainda. Se puder, atualize para o 15.'],
  13: ['nao', 'Não roda.', 'Atualize o Mac para o macOS 14.6 ou mais novo.'],
  intel: ['nao', 'Não roda.', 'Testamos em Macs com Intel, e a Steam não chega a instalar. É preciso um chip Apple.'],
};
$('.seletor').addEventListener('change', () => {
  const chip = $('[name=chip]:checked').value;
  const [tom, titulo, texto] = respostas[chip === 'intel' ? 'intel' : $('[name=macos]:checked').value];
  const r = $('#resposta'); r.dataset.tom = tom; r.querySelector('h3').textContent = titulo; r.querySelector('p').textContent = texto;
});

// No celular não adianta baixar o .dmg: oferece mandar o link para o Mac.
if (matchMedia('(pointer: coarse)').matches && navigator.share) {
  document.querySelectorAll('.botao[data-baixar]').forEach((b) => {
    b.textContent = 'Enviar para o meu Mac';
    b.addEventListener('click', (e) => { e.preventDefault(); navigator.share({ title: document.title, url: location.href.split('#')[0] }).catch(() => {}); });
  });
}
