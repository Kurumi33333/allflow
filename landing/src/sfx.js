// Synthesised UI sounds (Web Audio, no asset files). Browsers keep audio locked until a user gesture,
// so nothing is heard until the first click / key / touch; before that every call is a silent no-op.
let ctx = null;
let master = null;
let noiseBuf = null;
let enabled = true;
try { enabled = localStorage.getItem('allflow:sfx') !== 'off'; } catch {}

const unlock = () => {
  if (!ctx) {
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return;
    ctx = new AC();
    const comp = ctx.createDynamicsCompressor();
    master = ctx.createGain();
    master.gain.value = 0.55;
    master.connect(comp).connect(ctx.destination);
    noiseBuf = ctx.createBuffer(1, ctx.sampleRate, ctx.sampleRate);
    const d = noiseBuf.getChannelData(0);
    for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
  }
  if (ctx.state === 'suspended') ctx.resume();
};
['pointerdown', 'keydown', 'touchend'].forEach((ev) => addEventListener(ev, unlock, { passive: true }));

const ready = () => enabled && ctx && ctx.state === 'running';

// One enveloped oscillator. `to` glides the pitch.
function tone({ f, to, type = 'sine', t = 0, dur = 0.15, vol = 0.3, attack = 0.005 }) {
  const t0 = ctx.currentTime + t;
  const o = ctx.createOscillator();
  const g = ctx.createGain();
  o.type = type;
  o.frequency.setValueAtTime(f, t0);
  if (to) o.frequency.exponentialRampToValueAtTime(to, t0 + dur);
  g.gain.setValueAtTime(0.0001, t0);
  g.gain.linearRampToValueAtTime(vol, t0 + attack);
  g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
  o.connect(g).connect(master);
  o.start(t0);
  o.stop(t0 + dur + 0.02);
}

// Filtered noise burst; `to` sweeps the filter (whoosh).
function noise({ f, to, q = 1, t = 0, dur = 0.4, vol = 0.2, type = 'bandpass' }) {
  const t0 = ctx.currentTime + t;
  const s = ctx.createBufferSource();
  const fl = ctx.createBiquadFilter();
  const g = ctx.createGain();
  s.buffer = noiseBuf;
  fl.type = type;
  fl.Q.value = q;
  fl.frequency.setValueAtTime(f, t0);
  if (to) fl.frequency.exponentialRampToValueAtTime(to, t0 + dur);
  g.gain.setValueAtTime(0.0001, t0);
  g.gain.linearRampToValueAtTime(vol, t0 + dur * 0.35);
  g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
  s.connect(fl).connect(g).connect(master);
  s.start(t0);
  s.stop(t0 + dur + 0.02);
}

const guard = (fn) => (...a) => { if (ready()) fn(...a); };
const NOTE = (n) => 440 * 2 ** ((n - 69) / 12);

export const sfx = {
  // page revealed: soft rising whoosh + major chord
  intro: guard(() => {
    noise({ f: 300, to: 3200, q: 0.8, dur: 1.4, vol: 0.14 });
    [60, 67, 72, 76].forEach((n, i) => tone({ f: NOTE(n), t: 0.5 + i * 0.07, dur: 1.6, vol: 0.09, attack: 0.04 }));
  }),
  // a scattered card settles into the inbox
  tick: guard((i = 0) => {
    tone({ f: 900 + i * 60, to: 500, type: 'triangle', dur: 0.07, vol: 0.18 });
    noise({ f: 4000, q: 2, dur: 0.04, vol: 0.05 });
  }),
  // a task gets checked off
  check: guard((i = 0) => {
    tone({ f: NOTE(76 + (i % 3) * 2), dur: 0.22, vol: 0.14 });
    tone({ f: NOTE(83 + (i % 3) * 2), t: 0.07, dur: 0.3, vol: 0.1 });
  }),
  // title swap (scatter -> order)
  swap: guard(() => noise({ f: 500, to: 2500, q: 1.2, dur: 0.5, vol: 0.12 })),
  // feature step changes
  step: guard((i = 0) => {
    tone({ f: NOTE(64 + i * 3), to: NOTE(64 + i * 3) * 1.5, type: 'sine', dur: 0.28, vol: 0.16 });
    noise({ f: 1800, to: 700, dur: 0.25, vol: 0.06 });
  }),
  // a bento card slams in
  impact: guard(() => {
    tone({ f: 140, to: 45, dur: 0.35, vol: 0.5, attack: 0.002 });
    noise({ f: 900, to: 200, q: 0.7, dur: 0.3, vol: 0.18, type: 'lowpass' });
  }),
  ping: guard((n = 84) => {
    tone({ f: NOTE(n), dur: 0.5, vol: 0.14 });
    tone({ f: NOTE(n) * 2.01, dur: 0.3, vol: 0.04 });
  }),
  sweep: guard(() => tone({ f: 300, to: 1400, type: 'triangle', dur: 1.5, vol: 0.07, attack: 0.2 })),
  toggle: guard((on = true) => {
    tone({ f: on ? 500 : 750, to: on ? 750 : 500, type: 'square', dur: 0.09, vol: 0.07 });
  }),
  // buttons
  hover: guard(() => tone({ f: 1400, to: 1800, type: 'sine', dur: 0.04, vol: 0.05 })),
  click: guard(() => {
    tone({ f: 700, to: 380, type: 'triangle', dur: 0.1, vol: 0.2 });
    noise({ f: 3000, q: 1.5, dur: 0.05, vol: 0.06 });
  }),
};

// Entry gate: the click that answers it is the user gesture the browser requires.
export function setEnabled(on) {
  enabled = on;
  try { localStorage.setItem('allflow:sfx', on ? 'on' : 'off'); } catch {}
  if (on) unlock();
}

// Header switch. Turning it on is itself a gesture, so the confirmation can play straight away.
export function bindToggle(btn) {
  const paint = () => {
    btn.setAttribute('aria-pressed', String(enabled));
    btn.setAttribute('aria-label', enabled ? '关闭音效' : '开启音效');
    btn.classList.toggle('off', !enabled);
  };
  paint();
  btn.addEventListener('click', () => {
    setEnabled(!enabled);
    paint();
    if (enabled) setTimeout(() => sfx.toggle(true), 30);
  });
  return paint;
}
