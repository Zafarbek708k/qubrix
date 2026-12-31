'use strict';

const nav = document.querySelector('.navline');
const menu = nav.querySelector('.menu');
function setMenu(open) {
  nav.classList.toggle('open', open);
  menu.setAttribute('aria-expanded', String(open));
}
nav.classList.add('enhanced');
menu.hidden = false;
menu.addEventListener('click', () => setMenu(!nav.classList.contains('open')));
document.addEventListener('click', e => {
  if (!menu.contains(e.target)) setMenu(false);
});
document.addEventListener('keydown', e => {
  if (e.key === 'Escape' && nav.classList.contains('open')) {
    setMenu(false);
    menu.focus();
  }
});

// Colors and module shapes follow the eight presets in the mobile editor.
const styles = [
  ['fluid', 'round', '#241561', '#7430dc', '#ffffff', .08],
  ['square', 'square', '#101018', '#101018', '#ffffff', 0],
  ['dots', 'circle', '#07345f', '#007e8b', '#ffffff', .04],
  ['vertical', 'leaf', '#701042', '#d32754', '#fff5f6', .14],
  ['horizontal', 'round', '#12326a', '#2459ea', '#f0f7ff', .12],
  ['fluid', 'leaf', '#00394a', '#008256', '#f1fff5', .16],
  ['diamond', 'round', '#5a102b', '#af4209', '#fff7e9', .02],
  ['vertical', 'round', '#191b29', '#191b29', '#ffffff', .18],
];

function draw(canvas, bits, style, minimum) {
  const [shape, eye, ink, end, paper, gap] = style;
  const n = Math.sqrt(bits.length);
  const unit = Math.ceil(minimum / (n + 8));
  canvas.width = canvas.height = unit * (n + 8);
  const ctx = canvas.getContext('2d', {alpha:false});
  ctx.fillStyle = paper;
  ctx.fillRect(0, 0, canvas.width, canvas.height);
  ctx.setTransform(unit, 0, 0, unit, 4 * unit, 4 * unit);
  const color = ctx.createLinearGradient(0, 0, n, n);
  color.addColorStop(0, ink);
  color.addColorStop(1, end);
  ctx.fillStyle = color;
  const dark = (x,y) => x>=0 && x<n && y>=0 && y<n && bits[y*n+x]==='1';
  const across = shape === 'horizontal' || shape === 'fluid';
  const down = shape === 'vertical' || shape === 'fluid';
  function rect(x, y, w, h, radii) {
    ctx.beginPath();
    if (ctx.roundRect) ctx.roundRect(x,y,w,h,radii);
    else ctx.rect(x,y,w,h);
    ctx.fill();
  }
  const d = gap/2;
  for (let y=0; y<n; y++) {
    for (let x=0; x<n; x++) {
      if (!dark(x,y) || (y<7 && (x<7 || x>=n-7)) || (x<7 && y>=n-7)) continue;
      if (shape === 'square') {
        ctx.fillRect(x,y,1,1);
      } else if (shape === 'diamond') {
        ctx.beginPath();
        ctx.moveTo(x+.5,y);
        ctx.lineTo(x+1,y+.5);
        ctx.lineTo(x+.5,y+1);
        ctx.lineTo(x,y+.5);
        ctx.closePath();
        ctx.lineWidth = .21;
        ctx.lineJoin = 'round';
        ctx.strokeStyle = color;
        ctx.fill();
        ctx.stroke();
      } else {
        const l = across && dark(x-1,y), r = across && dark(x+1,y);
        const t = down && dark(x,y-1), b = down && dark(x,y+1);
        const left = l ? -.09 : d, top = t ? -.09 : d;
        const radius = .5-d;
        rect(x+left,y+top,1-left-(r?-.09:d),1-top-(b?-.09:d),
          [l||t?0:radius,r||t?0:radius,r||b?0:radius,l||b?0:radius]);
      }
    }
  }
  for (const [x,y] of [[0,0],[n-7,0],[0,n-7]]) {
    for (let k=0; k<3; k++) {
      const width = 7-2*k;
      const r = {square:0,round:Math.max(.85,2.25-k),circle:width/2,leaf:2.85-k}[eye];
      ctx.fillStyle = k===1 ? paper : color;
      rect(x+k,y+k,width,width,eye==='leaf' ? [r,0,r,0] : r);
    }
  }
}

function setupEditor() {
  const input = document.querySelector('#value');
  const save = document.querySelector('#save');
  const preview = document.querySelector('#preview');
  const error = document.querySelector('#error');
  const buttons = document.querySelectorAll('[data-style]');
  const sample = window.qubrixMatrix(input.defaultValue);
  const sticker = document.querySelector('#sticker');
  draw(sticker,sample,styles[3],420);
  sticker.parentElement.hidden = false;
  let selected = 0;
  let timer;
  let value = input.defaultValue;
  let bits = sample;

  function render() {
    clearTimeout(timer);
    if (value !== input.value) {
      value = input.value;
      bits = window.qubrixMatrix(value);
    }
    save.disabled = preview.hidden = !bits;
    error.textContent = bits ? '' : value.trim() ? error.dataset.long : error.dataset.empty;
    if (bits) draw(preview,bits,styles[selected],1536);
  }

  buttons.forEach((button,i) => {
    draw(button.querySelector('canvas'),sample,styles[i],144);
    button.addEventListener('click', () => {
      buttons[selected].setAttribute('aria-pressed','false');
      selected = i;
      button.setAttribute('aria-pressed','true');
      render();
    });
  });
  input.addEventListener('input', () => {
    clearTimeout(timer);
    save.disabled = true;
    timer = setTimeout(render,100);
  });
  input.addEventListener('focus', () => {
    if (input.value === input.defaultValue) input.select();
  });
  save.addEventListener('click', () => {
    render();
    if (!bits) return;
    const link = document.createElement('a');
    link.download = 'Qubrix.png';
    link.href = preview.toDataURL('image/png');
    link.click();
  });
  render();
  document.querySelector('#form').hidden = false;
  document.querySelector('.result').hidden = false;
}

if (document.querySelector('#studio')) {
  if (window.qubrixMatrix) setupEditor();
  else document.querySelector('#studio .controls>p').textContent = {
    uz: 'Muharrir yuklanmadi. Sahifani yangilang.',
    en: 'The editor could not load. Refresh the page to try again.',
    ru: 'Редактор не загрузился. Обновите страницу.'
  }[document.documentElement.lang];
}
