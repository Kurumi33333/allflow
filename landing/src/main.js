import './style.css';
import gsap from 'gsap';
import { ScrollTrigger } from 'gsap/ScrollTrigger';
import Lenis from 'lenis';
import { SRC_ICON } from './icons.js';
import { MORE, moreCard } from './more.js';
import { syncMarkup, syncTimeline } from './sync.js';
import { sfx, bindToggle, setEnabled } from './sfx.js';

gsap.registerPlugin(ScrollTrigger);

// Where the "在线体验" buttons go. Set VITE_APP_URL at build time to the deployed preview.
const APP_URL = import.meta.env.VITE_APP_URL || '/app/';
document.querySelectorAll('[data-app]').forEach((a) => {
  a.href = APP_URL;
  // Keep the portfolio flow in one tab for the built-in Flutter demo.
  // External destinations can still open in a separate tab.
  const external = new URL(APP_URL, location.href).origin !== location.origin;
  if (external) {
    a.target = '_blank';
    a.rel = 'noopener';
  } else {
    a.removeAttribute('target');
    a.removeAttribute('rel');
  }
});

const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];

/* ---------- smooth scroll (Lenis driven by GSAP's ticker) ---------- */
const nav = $('#nav');
let lenis = null;
if (!reduce) {
  lenis = new Lenis({ lerp: 0.085, wheelMultiplier: 0.95 });
  lenis.on('scroll', ScrollTrigger.update);
  gsap.ticker.add((t) => lenis.raf(t * 1000));
  gsap.ticker.lagSmoothing(0);
  lenis.on('scroll', ({ direction, scroll }) => {
    nav.classList.toggle('hide', direction === 1 && scroll > 240);
  });
}
$$('a[href^="#"]').forEach((a) =>
  a.addEventListener('click', (e) => {
    const id = a.getAttribute('href');
    if (id.length < 2) return;
    e.preventDefault();
    const el = $(id);
    if (!el) return;
    lenis ? lenis.scrollTo(el, { duration: 1.6 }) : el.scrollIntoView();
  })
);

gsap.to('.progress i', {
  scaleX: 1,
  ease: 'none',
  scrollTrigger: { start: 0, end: 'max', scrub: 0.2 },
});

/* ---------- sound ---------- */
const paintSfx = bindToggle($('#sfxBtn'));
$$('.btn, .nav-cta, .nav-links a').forEach((b) => {
  b.addEventListener('pointerenter', (e) => e.pointerType === 'mouse' && sfx.hover());
  b.addEventListener('click', () => sfx.click());
});

/* ---------- helpers ---------- */
// Wrap every character in .ch, keeping inline elements such as <em>.
function splitChars(el) {
  const walk = (node) => {
    [...node.childNodes].forEach((n) => {
      if (n.nodeType === 3) {
        const frag = document.createDocumentFragment();
        [...n.textContent].forEach((c) => {
          const s = document.createElement('span');
          s.className = 'ch';
          s.textContent = c;
          frag.appendChild(s);
        });
        n.replaceWith(frag);
      } else walk(n);
    });
  };
  walk(el);
  return $$('.ch', el);
}

/* ---------- real app in the device frames ---------- */
// The Flutter preview build is served from /app (npm run sync-app). Loaded with ?fullscreen so it
// lays out as on a phone (402 x 874) instead of drawing its own bezel.
// Set VITE_FRAME_URL to host the app on another origin (ideally another site, e.g. its own *.pages.dev):
// the browser then gives it its own process and it can no longer stall the page's main thread.
const APP_SRC = import.meta.env.VITE_FRAME_URL || '/app/index.html?fullscreen';
const APP_ORIGIN = new URL(APP_SRC, location.href).origin;
const appStatus = { pct: 0, ready: false };
addEventListener('message', (e) => {
  const d = e.data;
  if (e.origin !== APP_ORIGIN || !d || d.type !== 'allflow:status') return;
  appStatus.pct = Number(d.pct) || 0;
  if (d.ready) appStatus.ready = true;
});
const appCtl = {
  // The app page (web/index.html) turns this message into a pointer tap on Flutter's glass pane.
  tap(frame, x, y) {
    frame.contentWindow?.postMessage({ type: 'allflow:tap', x, y }, APP_ORIGIN);
    return true;
  },
  // Step -> taps (x, y in the app's own 402 x 874 viewport): tab bar sits at y 791, FAB at (350, 725).
  TAB: { inbox: [68, 791], calendar: [155, 791], spaces: [241, 791] },
  FAB: [350, 725],
  script: [
    ['inbox', 'fab'], // 0 capture
    ['calendar', 'inbox'], // 1 inbox
    ['calendar'], // 2 calendar
    ['spaces'], // 3 spaces
  ],
  home: ['calendar', 'inbox'],
  // Close-up states ('c0'..'c3'): the wide step plus something done to the app so the camera has a subject.
  // Each one is undone by `leave` before the app goes anywhere else.
  CLOSE_TEXT: '明早 9 点带电脑去开组会',
  extra: {
    c0: async (frame, ctl) => { // type into the quick-add bar; Flutter highlights the date it parsed
      const t = ctl.CLOSE_TEXT;
      for (let k = 1; k <= t.length; k++) {
        if (ctl.want.get(frame) !== 'c0') return;
        frame.contentWindow?.postMessage({ type: 'allflow:type', text: t.slice(0, k) }, APP_ORIGIN);
        await new Promise((r) => setTimeout(r, 110));
      }
    },
    c1: async (frame, ctl) => { ctl.tap(frame, 117, 318); }, // 学习 chip filters the list
    c2: async (frame, ctl) => { ctl.tap(frame, 348, 263); }, // unfold the month: busy days tint
    c3: async (frame, ctl) => { // + menu -> 加入空间: the invite-code dialog, code typed in
      const wait = (ms) => new Promise((r) => setTimeout(r, ms));
      ctl.tap(frame, 366, 112); await wait(500);
      if (ctl.want.get(frame) !== 'c3') return;
      ctl.tap(frame, 300, 105); await wait(700);
      if (ctl.want.get(frame) !== 'c3') return;
      ctl.tap(frame, 200, 430); await wait(900); // the field must hold focus before it takes text
      const code = 'ALL-7K3Q';
      for (let k = 1; k <= code.length; k++) {
        if (ctl.want.get(frame) !== 'c3') return;
        frame.contentWindow?.postMessage({ type: 'allflow:type', text: code.slice(0, k) }, APP_ORIGIN);
        await wait(110);
      }
    },
  },
  leave: {
    c0: (frame, ctl) => frame.contentWindow?.postMessage({ type: 'allflow:type', text: '' }, APP_ORIGIN),
    c1: (frame, ctl) => ctl.tap(frame, 50, 318), // 全部
    c2: (frame, ctl) => ctl.tap(frame, 348, 263), // fold it back to the week
    c3: (frame, ctl) => { // close the dialog (tap the scrim); a half-open menu is closed by the same tap
      frame.contentWindow?.postMessage({ type: 'allflow:type', text: '' }, APP_ORIGIN);
      ctl.tap(frame, 200, 40);
    },
  },
  want: new WeakMap(),
  busy: new WeakSet(),
  at: new WeakMap(), // what the app is showing now: 'home', a step number or 'c<step>'
  go(frame, i) {
    this.want.set(frame, i);
    this.pump(frame);
  },
  ready() {
    return appStatus.ready;
  },
  async pump(frame) {
    if (this.busy.has(frame)) return;
    this.busy.add(frame);
    const wait = (ms) => new Promise((r) => setTimeout(r, ms));
    const run = async (acts) => {
      for (const act of acts) {
        const [x, y] = act === 'fab' ? this.FAB : this.TAB[act];
        this.tap(frame, x, y);
        await wait(450);
      }
    };
    while (this.want.get(frame) !== this.at.get(frame)) {
      const want = this.want.get(frame);
      if (!this.ready(frame)) { await wait(400); continue; }
      const cur = this.at.get(frame);
      if (typeof cur === 'string' && cur[0] === 'c') {
        this.leave[cur](frame, this);
        await wait(450);
        this.at.set(frame, +cur.slice(1));
        continue;
      }
      if (want === 'home') await run(this.home);
      else if (typeof want === 'string') {
        const i = +want.slice(1);
        if (cur !== i) await run(this.script[i]);
        this.at.set(frame, want);
        await this.extra[want](frame, this);
        continue;
      } else await run(this.script[want]);
      this.at.set(frame, want);
    }
    this.busy.delete(frame);
  },
};
// One Flutter instance serves the whole page. The fixed #sharedDevice is laid over whichever slot
// (hero / features) is on screen, and the app is paused (display: none) while neither is.
const frame = $('#sharedDevice iframe');
const shared = $('#sharedDevice');
const theDevice = $('#theDevice');
const heroSlot = $('#heroSlot');
const featSlot = $('#featSlot');
// Without a synced Flutter build the dev server answers /app/ with this very page (SPA fallback), and the
// frame would load the landing inside itself. Same-origin only: a cross-origin frame can't be probed.
const appMissing = async () => {
  if (APP_ORIGIN !== location.origin) return false;
  try {
    const r = await fetch(APP_SRC, { cache: 'no-store' });
    return !r.ok || (await r.text()).includes('id="sharedDevice"');
  } catch { return true; }
};
appMissing().then((missing) => {
  if (!missing) {
    frame.src = APP_SRC; // start downloading and compiling right away; the boot overlay waits for it
    return;
  }
  appCtl.missing = true;
  frame.style.display = 'none';
  $('#appMissing').hidden = false;
  appStatus.ready = true; // nothing to wait for
  appCtl.tap = () => false;
});

const scales = { hero: 0.8, feat: 0.8 };
function fitDevices() {
  const narrow = innerWidth <= 960;
  scales.hero = narrow
    ? Math.min(0.9, (innerWidth - 40) / 450, (innerHeight * 0.9) / 920)
    : Math.min(1, (innerHeight * 0.92) / 920);
  scales.feat = narrow ? Math.min(0.5, (innerHeight - 380) / 920) : Math.min(0.95, (innerHeight - 110) / 920);
  heroSlot.style.setProperty('--scale', scales.hero.toFixed(3));
  featSlot.style.setProperty('--scale', scales.feat.toFixed(3));
}
fitDevices();
addEventListener('resize', () => { fitDevices(); ScrollTrigger.refresh(); });

let booted = false;
let shownOn = '';
const conceptEl = $('#concept');
const chipsEl = $('#chips');
const dim = $('#focusDim');
gsap.ticker.add(() => {
  const useFeat = scrollY >= conceptEl.offsetTop - 1;
  const slot = useFeat ? featSlot : heroSlot;
  const r = slot.getBoundingClientRect(); // includes the hero's scroll-driven y / scale
  const visible = booted && r.bottom > 0 && r.top < innerHeight && r.width > 0;
  if (visible) {
    const key = useFeat ? 'feat' : 'hero';
    if (shownOn !== key) {
      shownOn = key;
      if (key === 'hero' && shown !== -1) { shown = -1; appCtl.go(frame, 'home'); } // back at the top: show the inbox again
    }
    const k = r.width / 450;
    const [rx, ry, rw, rh] = CAM[ringI].ring;
    // the dim layer is clipped to the phone's screen (402 x 874 at 24, 23 in the 450 x 920 device)
    dim.style.left = (r.left + 24 * k).toFixed(1) + 'px';
    dim.style.top = (r.top + 23 * k).toFixed(1) + 'px';
    dim.style.width = 402 * k + 'px';
    dim.style.height = 874 * k + 'px';
    dim.style.borderRadius = 62.667 * k + 'px';
    ring.style.width = rw * k + 'px';
    ring.style.height = rh * k + 'px';
    ring.style.left = rx * k + 'px';
    ring.style.top = ry * k + 'px';
    chipsEl.style.transform = `translate3d(${(r.left + r.width / 2).toFixed(1)}px, ${(r.top + r.height / 2).toFixed(1)}px, 0)`;
    shared.style.transform = `translate3d(${r.left.toFixed(1)}px, ${r.top.toFixed(1)}px, 0) scale(${(r.width / 450).toFixed(4)})`;
  }
  chipsEl.style.visibility = visible && useFeat ? 'visible' : 'hidden';
  dim.style.visibility = visible && useFeat ? 'visible' : 'hidden';
  if (visible !== (shared.style.visibility === 'visible')) {
    shared.style.visibility = visible ? 'visible' : 'hidden';
    frame.style.display = visible && !appCtl.missing ? 'block' : 'none'; // a hidden iframe stops requestAnimationFrame, so Flutter idles
    if (!visible) shownOn = '';
  }
});

/* ---------- 1. hero: title, then the phone rises and fills the screen ---------- */
const intro = gsap.timeline({ paused: true, defaults: { ease: 'power4.out' } });
intro
  .from('.hero .eyebrow', { y: 20, opacity: 0, duration: 1 }, 0.1)
  .from('.hero-word', { y: 70, scale: 1.12, opacity: 0, duration: 1.5, ease: 'expo.out' }, 0.15)
  .from('.hero-tag', { y: 30, opacity: 0, duration: 1.1 }, 0.7)
  .from(theDevice, { y: 160, opacity: 0, duration: 1.6, ease: 'expo.out' }, 0.5)
  .from('.hero-glow', { scale: 0.5, opacity: 0, duration: 2 }, 0.2);

gsap.set('.co', { opacity: 0, y: 24 });
if (!reduce) {
  gsap
    .timeline({
      defaults: { ease: 'none' },
      scrollTrigger: { trigger: '.hero', start: 'top top', end: '+=220%', scrub: 0.6, pin: true, invalidateOnRefresh: true },
    })
    .fromTo(heroSlot, { y: () => innerHeight * 0.58, scale: 0.62, transformOrigin: '50% 0' }, { y: 0, scale: 1, duration: 1, ease: 'power2.inOut' }, 0)
    .to('.hero-text', { opacity: 0, yPercent: -22, scale: 0.92, duration: 0.45 }, 0.05)
    .to('.hero-glow', { scale: 1.35, duration: 1 }, 0)
    .to('.scroll-hint', { opacity: 0, duration: 0.2 }, 0)
    .to('.co', { opacity: 1, y: 0, duration: 0.3, stagger: 0.1, ease: 'power3.out' }, 0.72)
    .to({}, { duration: 0.3 });
} else {
  gsap.set('.co', { opacity: 1, y: 0 });
}

/* ---------- 2. statement: words light up with the scroll ---------- */
const lit = splitChars($('.stmt'));
gsap.to(lit, {
  opacity: 1, ease: 'none', stagger: 0.1, duration: 0.1,
  scrollTrigger: { trigger: '.statement', start: 'top 70%', end: 'bottom 55%', scrub: 0.4 },
});

/* ---------- 3. concept: scatter -> order ---------- */
const FRAGS = [
  { icon: 'wechat', src: '微信群', c: '#34C759', raw: '@所有人 周五前交数据库实验报告!!', t: '交数据库实验报告', d: '周五 18:00', sx: -0.34, sy: -0.36, r: -9, cat: '学习', cc: '#0A84FF' },
  { icon: 'shot', src: '截图', c: '#007AFF', raw: '教务处通知：选课 10/28 截止', t: '完成选课', d: '10月28日', sx: 0.36, sy: -0.28, r: 7, cat: '学习', cc: '#0A84FF' },
  { icon: 'voice', src: '语音', c: '#FF9500', raw: '0:07 “明早记得带电脑去开组会”', t: '带电脑开组会', d: '明早 09:00', sx: -0.4, sy: 0.04, r: 6, cat: '工作', cc: '#FF9F0A' },
  { icon: 'note', src: '备忘录', c: '#AF52DE', raw: '买猫粮、洗衣液，周日前', t: '买猫粮、洗衣液', d: '周日', sx: 0.3, sy: 0.12, r: -6, cat: '生活', cc: '#BF5AF2' },
  { icon: 'group', src: '群聊', c: '#34C759', raw: '下周二篮球赛，场地谁订？', t: '预订篮球场地', d: '下周二', sx: -0.22, sy: 0.38, r: -4, cat: '运动', cc: '#30D158' },
  { icon: 'mail', src: '邮件', c: '#FF3B30', raw: '签证材料下周一截止，请尽快', t: '提交签证材料', d: '下周一', sx: 0.38, sy: 0.4, r: 8, cat: '出行', cc: '#FF453A' },
];
const stage = $('#conceptStage');
FRAGS.forEach((f) => {
  const el = document.createElement('div');
  el.className = 'frag';
  el.innerHTML = `<div class="raw" style="--c:${f.c}"><span class="src" role="img" aria-label="${f.src}"><svg viewBox="0 0 24 24" fill="currentColor">${SRC_ICON[f.icon]}</svg></span><p>${f.raw}</p></div>
    <div class="tidy" style="--c:${f.cc};--k:0"><i class="cb"></i><b>${f.t}</b><em class="tag">${f.cat}</em><small>${f.d}</small></div>`;
  stage.appendChild(el);
});
const frags = $$('.frag');
const ROW = 70;
const scatter = (key, scale) => (i) => FRAGS[i][key] * scale();
const cw = () => Math.min(innerWidth, 1240);
const ch = () => stage.clientHeight || innerHeight * 0.7;

gsap.set(frags, {
  xPercent: -50,
  yPercent: -50,
  x: scatter('sx', cw),
  y: scatter('sy', ch),
  rotation: (i) => FRAGS[i].r,
});

const concept = gsap.timeline({
  defaults: { ease: 'power2.inOut' },
  scrollTrigger: { trigger: '.concept-pin', start: 'top top', end: '+=320%', scrub: 0.8, pin: true, invalidateOnRefresh: true },
});
concept
  .to('.inbox-frame', { opacity: 1, duration: 2 }, 0)
  .to(frags, { x: 0, y: (i) => (i - 2.5) * ROW, rotation: 0, duration: 4, stagger: 0.45, ease: 'power3.inOut' }, 0.4)
  .to('.swap-a', { yPercent: -60, opacity: 0, duration: 1.4 }, 4.6)
  .fromTo('.concept-sub', { y: 30, opacity: 0 }, { y: 0, opacity: 1, duration: 1.2 }, 5.4)
  .fromTo('.swap-b', { yPercent: 60, opacity: 0 }, { yPercent: 0, opacity: 1, duration: 1.4 }, 4.9)
  .to('.raw', { opacity: 0, scale: 0.94, duration: 1.2, stagger: 0.2 }, 6.2)
  .to('.tidy', { opacity: 1, duration: 1.2, stagger: 0.2 }, 6.5)
  .to('.tidy', { '--k': 1, duration: 0.5, stagger: 0.2, ease: 'power2.out' }, 7.1)
  .fromTo('.inbox-sum', { opacity: 0, y: 10 }, { opacity: 1, y: 0, duration: 0.8 }, 8.6)
  .to({}, { duration: 1.6 });

// Sounds follow the scrubbed timeline: a tick as each card lands, the swap whoosh, a chime per task checked.
{
  const cues = [
    ...FRAGS.map((_, i) => [2.4 + i * 0.45, () => sfx.tick(i)]),
    [4.6, () => sfx.swap()],
    ...FRAGS.map((_, i) => [7.1 + i * 0.2, () => sfx.check(i)]),
  ];
  let last = 0;
  ScrollTrigger.create({
    animation: concept,
    start: 'top top', end: '+=320%',
    onUpdate: () => {
      const now = concept.time();
      if (Math.abs(now - last) < 1.5) cues.forEach(([t, fn]) => { if (last < t && now >= t) fn(); });
      last = now;
    },
  });
}

/* ---------- 3. features: pinned device, four steps ---------- */
const STEP = 4; // timeline units per feature step: wide shot, push in, hold on the close-up, pull back
const steps = $$('.step');
const N = steps.length;
gsap.set(steps, { opacity: 0, y: 44 });
gsap.set(steps[0], { opacity: 1, y: 0 });

// Floating chips around the phone: what the app is doing in each step. x / y are px from the phone's centre.
const CHIPS = [
  [
    { l: '一句话', v: '“明早 9 点带电脑去开组会”', x: -215, y: -175, c: '#FF9F0A' },
    { l: 'AI 识别标题', v: '带电脑去开组会', x: -185, y: 15, c: '#0A84FF' },
    { l: '识别时间', v: '10-21 09:00', x: 150, y: -70, c: '#30D158' },
    { l: '待确认草稿', v: '你检查，再提交', x: 140, y: 150, c: '#BF5AF2' },
  ],
  [
    { l: '逾期', v: '3 项', x: -185, y: -150, c: '#FF453A' },
    { l: '今天', v: '2 项', x: 150, y: -95, c: '#0A84FF' },
    { l: '待完成', v: '13 项', x: -170, y: 55, c: '#8E8E93' },
    { l: '已完成', v: '1 / 2 子任务', x: 140, y: 170, c: '#30D158' },
  ],
  [
    { l: '10月20日', v: '4 项任务', x: -195, y: -135, c: '#FF9F0A' },
    { l: '有任务的日子', v: '会被着色', x: 150, y: -15, c: '#0A84FF' },
    { l: '时间分布', v: '晚间最集中', x: -170, y: 125, c: '#BF5AF2' },
  ],
  [
    { l: '加入方式', v: '邀请码', x: -205, y: -125, c: '#BF5AF2' },
    { l: '软件工程 2 班', v: '42 位成员', x: 150, y: -45, c: '#30D158' },
    { l: '共享任务', v: '待我处理 5 项', x: -180, y: 105, c: '#0A84FF' },
    { l: '毕设小组', v: '4 位成员', x: 140, y: 160, c: '#FF9F0A' },
  ],
];
$('#chips').innerHTML = CHIPS.map((g, i) => g.map((c, k) =>
  `<div class="chip${c.mono ? ' mono' : ''}" data-step="${i}" style="left:${c.x}px;top:${c.y}px;--c:${c.c};--d:${-k * 1.1}s"><div class="chip-in"><small>${c.l}</small><b>${c.v}</b></div></div>`).join('')).join('');
const chipsOf = (i) => $$(`.chip[data-step="${i}"]`);
gsap.set('.chip', { opacity: 0, y: 36, scale: 0.8 });

// Step -> what the real app should show. Taps are dispatched into the same-origin iframe.
let shown = -1;
let stepSeen = -1;
const showStep = (i, close = false) => {
  const key = close ? 'c' + i : i;
  if (key === shown) return;
  if (i !== stepSeen) {
    if (stepSeen !== -1) { sfx.step(i); chipsOf(i).forEach((_, k) => setTimeout(() => sfx.tick(k), 500 + k * 130)); }
    stepSeen = i;
  }
  if (close) sfx.swap();
  shown = key;
  appCtl.go(frame, key);
};

ScrollTrigger.create({ trigger: '.feat-pin', start: 'top 60%', onEnter: () => showStep(0) });

const ghost = $('#ghostNo');
let ghostI = 0;
const setGhost = (i) => {
  if (i === ghostI) return;
  ghostI = i;
  ghost.textContent = `0${i + 1}`;
  gsap.fromTo(ghost, { y: 40, opacity: 0.2, scale: 1.06 }, { y: 0, opacity: 1, scale: 1, duration: 0.9, ease: 'power3.out' });
};
// Camera: push the phone in on the part of the screen each step is about, then pull back.
// fx / fy: centre of the subject in the app's own 402 x 874 screen; z: zoom; ring: box to highlight (x, y, w, h).
const CAM = [
  { fx: 200, fy: 712, z: 2.0, ring: [12, 660, 378, 106] }, // quick-add capsule (it grows to wrap the recognised-date chip once there is text)
  { fx: 200, fy: 330, z: 1.9, ring: [14, 222, 374, 122] }, // counters + category chips
  { fx: 200, fy: 430, z: 1.5, ring: [14, 282, 374, 296] }, // week strip
  { fx: 200, fy: 440, z: 1.7, ring: [52, 340, 298, 210] }, // claim button of the shared task
];
const cam = !reduce && innerWidth > 960; // narrow screens stack the text under the phone: no room to push in
const ring = $('#focusRing');
let ringI = 0;
const camTo = (c) => ({
  scale: c.z,
  x: () => -40 - c.z * (c.fx + 24 - 225) * scales.feat,
  y: () => -10 - c.z * (c.fy + 23 - 460) * scales.feat,
});
// Not scrubbed: scroll only picks the shot, and the timeline plays to it at its own pace, so the camera moves keep
// their eases instead of speeding up and stalling with the wheel.
const feat = gsap.timeline({
  paused: true,
  defaults: { ease: 'power2.inOut' },
  onUpdate: () => {
    const t = feat.time();
    const i = Math.max(0, Math.min(N - 1, Math.floor((t + 1) / STEP)));
    const local = t - i * STEP; // -1 .. 3 inside step i
    $('#stepNo').textContent = `0${i + 1} / 0${N}`;
    showStep(i, cam && local >= 1.7 && local < 3);
    setGhost(i);
    ringI = i;
  },
});
for (let i = 0; i < N; i++) {
  feat.addLabel('w' + i, i * STEP + 0.7); // the step's chips are in
  if (cam) feat.addLabel('c' + i, i * STEP + 2.2);
}
for (let i = 1; i < N; i++) {
  const t = i * STEP - 1;
  feat
    .to(steps[i - 1], { opacity: 0, y: -40, duration: 0.7 }, t)
    .to(steps[i], { opacity: 1, y: 0, duration: 1, ease: 'power3.out' }, t + 0.3);
}
// Chips pop in with each step, the phone sways and tilts, the ghost numeral changes.
const SWAY = [[0, 0], [-26, -8], [18, 8], [-10, -4], [0, 0]];
const total = (N - 1) * STEP + 4;
for (let i = 0; i < N; i++) {
  const b = i * STEP;
  feat.to(chipsOf(i), { opacity: 1, y: 0, scale: 1, duration: 0.7, stagger: 0.14, ease: 'back.out(1.6)' }, i === 0 ? 0.15 : b - 0.5);
  if (cam) {
    feat
      .to(chipsOf(i), { opacity: 0, y: -24, scale: 0.9, duration: 0.4, stagger: 0.05 }, b + 0.8)
      .to(featSlot, { ...camTo(CAM[i]), duration: 1.2, ease: 'power3.inOut' }, b + 1)
      .to(theDevice, { rotationY: 0, duration: 1.2, ease: 'power3.inOut' }, b + 1)
      .fromTo(ring, { opacity: 0, scale: 1.12 }, { opacity: 1, scale: 1, duration: 0.5, ease: 'power3.out' }, b + 2)
      .to(ring, { opacity: 0, duration: 0.35 }, b + 2.7)
      .to(featSlot, { scale: 1, x: SWAY[i + 1][0], y: 0, duration: 1, ease: 'power3.inOut' }, b + 3)
      .to(theDevice, { rotationY: SWAY[i + 1][1], duration: 1, ease: 'power3.inOut' }, b + 3);
  } else {
    if (i < N - 1) feat.to(chipsOf(i), { opacity: 0, y: -24, scale: 0.9, duration: 0.5, stagger: 0.05 }, b + STEP - 1);
    if (i > 0) {
      feat.to(featSlot, { x: SWAY[i][0], duration: 1.4, ease: 'power2.inOut' }, b - 1.2);
      feat.to(theDevice, { rotationY: SWAY[i][1], duration: 1.4, ease: 'power2.inOut' }, b - 1.2);
    }
  }
}
if (cam) {
  // the chips of the last step are gone by the time it zooms in, so the wide shot ends the timeline
  feat.addLabel('end', total);
} else {
  feat.addLabel('end', (N - 1) * STEP + 1);
}
feat
  .fromTo('.step-bar i', { scaleX: 0 }, { scaleX: 1, duration: total, ease: 'none' }, 0)
  .to('.halo-b', { scale: 1.3, duration: total, ease: 'none' }, 0);
['#30B0C7', '#FF9F0A', '#BF5AF2'].forEach((c, i) => feat.to('.feat-phone', { '--glow': c, duration: 1, ease: 'none' }, (i + 1) * STEP - 1));
feat.to({}, { duration: 0.01 }, total); // pin the timeline's length

// Scroll through a pinned section in equal slices, one per shot (the timeline's labels); entering a slice plays
// the timeline to its shot at its own pace. A fast scroll across several slices plays further, and quicker.
const PLAY_RATE = 1.6; // timeline seconds per second while travelling between neighbouring shots
const stepPlayer = (tl, trigger, end) => {
  const shots = Object.values(tl.labels).sort((a, b) => a - b);
  let at = -1;
  ScrollTrigger.create({
    trigger, start: 'top top', end, pin: true, invalidateOnRefresh: true,
    onUpdate: (self) => {
      const i = Math.min(shots.length - 1, Math.floor(self.progress * shots.length));
      if (i === at) return;
      const hops = Math.abs(i - at); // from outside (at = -1) a deep landing counts every shot it passes
      at = i;
      tl.tweenTo(shots[i], { duration: Math.abs(shots[i] - tl.time()) / (PLAY_RATE * Math.sqrt(hops)), ease: 'none', overwrite: true });
    },
  });
};
stepPlayer(feat, '.feat-pin', () => '+=' + innerHeight * (reduce ? 3 : cam ? 6.7 : 4.2));

/* ---------- 4. sync: one task, three devices ---------- */
$('#syncStage').innerHTML = syncMarkup();
stepPlayer(syncTimeline($('.sync-sec')), '.sync-pin', () => '+=' + innerHeight * 3);

/* ---------- 5. more: bento ---------- */
{
  const ti = $('.more-title');
  ti.setAttribute('aria-label', ti.textContent);
  ti.innerHTML = [...ti.textContent].map((ch) => `<span class="ln">${ch}</span>`).join('');
  gsap.from('.more-title .ln', { yPercent: 110, opacity: 0, rotate: 6, duration: 0.9, stagger: 0.045, ease: 'power4.out', scrollTrigger: { trigger: '.more-head', start: 'top 85%', once: true } });
  gsap.from('.more-head .eyebrow', { x: -20, opacity: 0, duration: 0.8, ease: 'power3.out', scrollTrigger: { trigger: '.more-head', start: 'top 88%', once: true } });
}
$('#bento').innerHTML = MORE.map(moreCard).join('');
const cards = $$('.bcard');
const flash = (c) => gsap.fromTo(c, { '--flare': 1 }, { '--flare': 0, duration: 1.1, ease: 'power3.out' }); // the card's own colour flares as it lands
// Each demo is built paused (its first frame is the hidden state) and replays every time its card is on stage.
const demos = {
  remind: (c) => {
    const t = gsap.timeline({ paused: true })
      .from($$('.notif', c), { y: -60, x: 40, opacity: 0, scale: 0.88, duration: 0.8, stagger: 0.35, ease: 'back.out(1.6)' }, 0.3)
      .fromTo($('.b-ic', c), { rotate: -22 }, { rotate: 0, duration: 1.4, ease: 'elastic.out(1,.25)' }, 0.2);
    return { on: () => t.restart(), off: () => t.pause(0) };
  },
  digest: (c) => {
    const n = $('[data-count]', c), v = { n: 0 };
    const t = gsap.timeline({ paused: true })
      .fromTo($('.ring-fg', c), { strokeDashoffset: 327 }, { strokeDashoffset: 82, duration: 1.8, ease: 'power3.out' }, 0.2)
      .fromTo(v, { n: 0 }, { n: +n.dataset.count, duration: 1.6, ease: 'power2.out', onUpdate: () => (n.textContent = Math.round(v.n)) }, 0.2);
    return { on: () => t.restart(), off: () => t.pause(0) };
  },
  local: (c) => {
    const t = gsap.timeline({ paused: true })
      .from($$('.node', c), { scale: 0.4, opacity: 0, duration: 0.8, stagger: 0.4, ease: 'back.out(2)' }, 0.2)
      .from($('.wire', c), { scaleX: 0, duration: 0.8, ease: 'power3.out' }, 0.4);
    return { on: () => t.restart(), off: () => t.pause(0) };
  },
  dark: (c) => {
    let iv;
    return {
      on: () => { clearInterval(iv); c.classList.remove('night'); setTimeout(() => c.classList.add('night'), 900); iv = setInterval(() => c.classList.toggle('night'), 2800); },
      off: () => { clearInterval(iv); c.classList.remove('night'); },
    };
  },
  export: (c) => {
    const t = gsap.timeline({ paused: true })
      .from($$('.cl', c), { x: -24, opacity: 0, duration: 0.5, stagger: 0.18, ease: 'power3.out' }, 0.3)
      .from($('.dl', c), { y: 20, opacity: 0, scale: 0.85, duration: 0.7, ease: 'back.out(2)' }, 1.6);
    return { on: () => t.restart(), off: () => t.pause(0) };
  },
};
const live = cards.map((c) => demos[c.dataset.id](c));

// Cards sit in a grid. Each one reveals as it scrolls in, and its demo plays while it is on screen.
const MN = cards.length;
const cardSfx = {
  remind: (at) => [0, 350, 700].forEach((d, k) => at(500 + d, () => sfx.ping(79 + k * 3))),
  digest: () => sfx.sweep(),
  local: (at) => [0, 400].forEach((d) => at(400 + d, () => sfx.tick(2))),
  dark: (at) => [900, 3700, 6500].forEach((d) => at(d, () => sfx.toggle(d !== 3700))),
  export: (at) => {
    for (let k = 0; k < 4; k++) at(500 + k * 180, () => sfx.tick(k));
    at(1800, () => sfx.ping(88));
  },
};
gsap.set(cards, { opacity: 0, y: 70, scale: 0.94 });
cards.forEach((c, i) => {
  let on = false;
  let seen = false;
  const play = () => {
    if (on) return;
    on = true;
    gsap.to(c, { opacity: 1, y: 0, scale: 1, duration: 0.9, ease: 'power3.out', overwrite: 'auto' });
    live[i].on();
    if (!seen) { seen = true; flash(c); sfx.impact(); }
    cardSfx[c.dataset.id]?.((ms, fn) => setTimeout(() => on && fn(), ms));
  };
  const stop = () => {
    if (!on) return;
    on = false;
    live[i].off();
  };
  ScrollTrigger.create({ trigger: c, start: 'top 82%', end: 'bottom 12%', onEnter: play, onEnterBack: play, onLeave: stop, onLeaveBack: stop });
});

// cursor spotlight
cards.forEach((c) =>
  c.addEventListener('pointermove', (e) => {
    const r = c.getBoundingClientRect();
    c.style.setProperty('--mx', e.clientX - r.left + 'px');
    c.style.setProperty('--my', e.clientY - r.top + 'px');
  })
);

/* ---------- 6. cta ---------- */
gsap.fromTo('.cta-title', { opacity: 0.1, y: 90, scale: 0.86 }, { opacity: 1, y: 0, scale: 1, ease: 'none', scrollTrigger: { trigger: '.cta-in', start: 'top 95%', end: 'top 40%', scrub: 0.5 } });
gsap.set('.cta-in p, .cta-in .btn', { y: 30, opacity: 0 });
ScrollTrigger.create({
  trigger: '.cta-in', start: 'top 55%', once: true,
  onEnter: () => gsap.to('.cta-in p, .cta-in .btn', { y: 0, opacity: 1, duration: 0.9, stagger: 0.12, ease: 'power3.out' }),
});
gsap.to('.marquee-in', { xPercent: -8, ease: 'none', scrollTrigger: { trigger: '.cta', start: 'top bottom', end: 'bottom bottom', scrub: true } });

// magnetic primary buttons
if (!reduce && matchMedia('(pointer: fine)').matches) {
  $$('.btn:not(.btn-sm)').forEach((b) => {
    const qx = gsap.quickTo(b, 'x', { duration: 0.5, ease: 'power3.out' });
    const qy = gsap.quickTo(b, 'y', { duration: 0.5, ease: 'power3.out' });
    b.addEventListener('pointermove', (e) => {
      const r = b.getBoundingClientRect();
      qx((e.clientX - r.left - r.width / 2) * 0.25);
      qy((e.clientY - r.top - r.height / 2) * 0.35);
    });
    b.addEventListener('pointerleave', () => { qx(0); qy(0); });
  });
}

addEventListener('load', () => ScrollTrigger.refresh());

/* ---------- boot: wait for the real app, then play the intro ---------- */
const boot = $('#boot');
const bootBar = $('.boot-bar i');
const bootPct = $('.boot-pct');
lenis?.stop();
const bootStart = performance.now();
const bootIv = setInterval(() => {
  const ready = appCtl.ready();
  const pct = ready ? 100 : Math.min(96, appStatus.pct);
  bootBar.style.transform = `scaleX(${pct / 100})`;
  bootPct.textContent = Math.round(pct) + '%';
  const waited = performance.now() - bootStart;
  if ((ready && waited > 500) || waited > 12000) {
    clearInterval(bootIv);
    // Ask about sound first: the click is the gesture that lets the browser play audio.
    $('#bootGate').hidden = false;
    $$('[data-sound]').forEach((b) =>
      b.addEventListener('click', () => {
        setEnabled(b.dataset.sound === 'on');
        paintSfx();
        booted = true;
        boot.classList.add('done');
        lenis?.start();
        intro.play();
        setTimeout(() => sfx.intro(), 60);
      }, { once: true })
    );
  }
}, 100);
