import { gsap } from 'gsap';
import { ICON } from './icons.js';

const svg = (name) => `<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">${ICON[name]}</svg>`;
const CHECK = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 12.5l4 4 8-9" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></svg>';

// Same tasks as the concept section, so the story carries on.
const TASKS = [
  { t: '完成选课', d: '10月28日', cat: '学习', c: '#007AFF' },
  { t: '带电脑开组会', d: '明早 09:00', cat: '工作', c: '#FF9500' },
  { t: '买猫粮、洗衣液', d: '周日', cat: '生活', c: '#AF52DE' },
  { t: '预订篮球场地', d: '下周二', cat: '运动', c: '#34C759' },
];
const NEW = { t: '交数据库实验报告', d: '周五 18:00', cat: '学习', c: '#007AFF' };

const row = (r, isNew = false) => `
  <div class="srow-w${isNew ? ' is-new' : ''}"><div class="srow" style="--c:${r.c}">
    <i class="scb">${CHECK}</i><div class="st"><b>${r.t}</b><small>${r.d}</small></div><em>${r.cat}</em>
  </div></div>`;
const list = () => `<div class="ui-list">${row(NEW, true)}${TASKS.map((r) => row(r)).join('')}</div>`;

const SCREENS = {
  phone: `<div class="ui ui-phone">
      <div class="ui-status"><b>9:41</b></div>
      <h4>收集箱</h4>${list()}
      <div class="ui-add"><i>${svg('add-circle')}</i><span class="ui-typed"></span><span class="ui-caret"></span><span class="ui-ph">记一件事…</span></div>
    </div>`,
  pad: `<div class="ui ui-pad">
      <nav class="ui-rail"><i class="on">${svg('inbox')}</i><i>${svg('calendar')}</i><i>${svg('users-group-rounded')}</i><i>${svg('settings')}</i></nav>
      <main><h4>收集箱</h4><div class="ui-stats"><span><b>1</b>逾期</span><span><b>3</b>今天</span><span><b>5</b>本周</span></div>${list()}</main>
    </div>`,
  mac: `<div class="ui ui-mac">
      <aside class="ui-side"><div class="ui-lights"><i></i><i></i><i></i></div>
        <a class="on">${svg('inbox')}收集箱</a><a>${svg('calendar')}日历</a><a>${svg('users-group-rounded')}空间</a><a>${svg('settings')}设置</a></aside>
      <main><h4>收集箱 <small>今天 · 5 项</small></h4>${list()}</main>
    </div>`,
};
const BEZEL = {
  mac: '/device/macbook-pro-14-space-black.webp',
  pad: '/device/ipad-pro-11-space-black-landscape.webp',
  phone: '/device/iphone-18-pro-black-portrait.png',
};
const device = (k) => `
  <div class="sdev sdev-${k}">
    <div class="sdev-screen">${SCREENS[k]}</div>
    <img class="sdev-bezel" src="${BEZEL[k]}" alt="" draggable="false" loading="lazy">
    <span class="synced">${CHECK}已同步</span>
  </div>`;

// Wires in the stage's own 1000 x 560 space: phone -> cloud, cloud -> Mac, cloud -> iPad.
const WIRES = ['M900,236 C900,110 700,34 540,34', 'M500,58 L500,128', 'M460,34 C300,34 210,150 210,286'];

export const syncMarkup = () => `
  <svg class="sync-wires" viewBox="0 0 1000 560" aria-hidden="true">
    ${WIRES.map((d) => `<path class="wire-base" d="${d}" pathLength="1"/><path class="wire-dot" d="${d}" pathLength="1" stroke-dashoffset="0.2"/>`).join('')}
  </svg>
  <div class="sync-cloud" aria-hidden="true">${svg('cloud')}</div>
  ${device('mac')}${device('pad')}${device('phone')}`;

// Paused timeline; the page plays it from shot to shot (labels a..d) as the reader scrolls.
export const syncTimeline = (root) => {
  const q = (s) => root.querySelector(s);
  const qa = (s) => [...root.querySelectorAll(s)];
  const dev = (k) => q('.sdev-' + k);
  const newRow = (k) => dev(k).querySelector('.srow-w.is-new');
  const newBox = (k) => dev(k).querySelector('.is-new .srow');
  const [toCloud, toMac, toPad] = qa('.wire-dot');
  const caps = qa('.sync-cap');
  const typed = q('.ui-typed');
  const text = { n: 0 };

  const tl = gsap.timeline({ paused: true, defaults: { ease: 'power3.out' } });
  const cap = (i, at) => {
    if (i > 0) tl.to(caps[i - 1], { opacity: 0, y: -16, duration: 0.4, ease: 'power2.in' }, at);
    tl.fromTo(caps[i], { opacity: 0, y: 16 }, { opacity: 1, y: 0, duration: 0.6 }, at + (i ? 0.3 : 0));
  };
  const pulse = (path, at, back = false) =>
    tl.fromTo(path, { attr: { 'stroke-dashoffset': back ? -1.15 : 0.2 } }, { attr: { 'stroke-dashoffset': back ? 0.2 : -1.15 }, duration: 0.7, ease: 'power1.inOut', immediateRender: false }, at); // each wire pulses twice
  const land = (k, at) =>
    tl.fromTo(newRow(k), { gridTemplateRows: '0fr', opacity: 0 }, { gridTemplateRows: '1fr', opacity: 1, duration: 0.6 }, at)
      .fromTo(newBox(k), { '--hi': 1 }, { '--hi': 0, duration: 1.4, ease: 'power2.out' }, at + 0.2);
  const tick = (k, at) =>
    tl.fromTo(newBox(k), { '--on': 0 }, { '--on': 1, duration: 0.35, ease: 'back.out(2)' }, at)
      .fromTo(newBox(k), { '--done': 0 }, { '--done': 1, duration: 0.5, ease: 'power2.inOut' }, at + 0.15);
  const badge = (k, at) =>
    tl.fromTo(dev(k).querySelector('.synced'), { opacity: 0, y: 10, scale: 0.8 }, { opacity: 1, y: 0, scale: 1, duration: 0.5, ease: 'back.out(2)' }, at)
      .to(dev(k).querySelector('.synced'), { opacity: 0, y: -6, duration: 0.4, ease: 'power2.in' }, at + 1.2);

  // a: the three devices arrive
  tl.fromTo(dev('mac'), { y: 70, opacity: 0, scale: 0.94 }, { y: 0, opacity: 1, scale: 1, duration: 1.2 }, 0)
    .fromTo(dev('pad'), { x: -90, y: 40, opacity: 0 }, { x: 0, y: 0, opacity: 1, duration: 1.1 }, 0.25)
    .fromTo(dev('phone'), { x: 90, y: 40, opacity: 0 }, { x: 0, y: 0, opacity: 1, duration: 1.1 }, 0.4)
    .fromTo('.sync-wires, .sync-cloud', { opacity: 0 }, { opacity: 1, duration: 0.8 }, 0.9);
  cap(0, 0.3);
  tl.addLabel('a', 1.7);

  // b: a task is jotted down on the phone
  cap(1, 1.8);
  tl.fromTo(q('.ui-add'), { '--focus': 0 }, { '--focus': 1, duration: 0.3 }, 1.9)
    .fromTo(q('.ui-ph'), { opacity: 1 }, { opacity: 0, duration: 0.15 }, 1.95)
    .fromTo(text, { n: 0 }, {
      n: NEW.t.length, duration: 1.1, ease: 'none',
      onUpdate: () => { typed.textContent = NEW.t.slice(0, Math.round(text.n)); },
    }, 2)
    .to(q('.ui-add'), { '--focus': 0, duration: 0.3 }, 3.2)
    .to([typed, q('.ui-ph')], { opacity: (i) => (i ? 1 : 0), duration: 0.2 }, 3.2);
  land('phone', 3.2);
  tl.addLabel('b', 4);

  // c: it travels through the cloud and lands on the iPad and the Mac
  cap(2, 4.1);
  pulse(toCloud, 4.2);
  tl.fromTo('.sync-cloud', { scale: 1 }, { scale: 1.18, duration: 0.25, ease: 'power2.out', yoyo: true, repeat: 1 }, 4.8);
  pulse(toMac, 4.95);
  pulse(toPad, 4.95);
  land('mac', 5.45);
  land('pad', 5.55);
  badge('mac', 5.7);
  badge('pad', 5.8);
  tl.addLabel('c', 6.8);

  // d: ticked off on the Mac, done everywhere
  cap(3, 6.9);
  tick('mac', 7.1);
  pulse(toMac, 7.5, true);
  pulse(toCloud, 7.9, true);
  pulse(toPad, 7.9, true);
  tick('pad', 8.5);
  tick('phone', 8.6);
  tl.addLabel('d', 9.4);
  return tl;
};
