import { ICON } from './icons.js';

const svg = (name, cls = '') => `<svg class="${cls}" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">${ICON[name]}</svg>`;

const notif = (when, text) =>
  `<div class="notif"><i class="notif-app">${svg('check-circle')}</i><div><b>ALLFLOW <small>${when}</small></b><p>${text}</p></div></div>`;

const code = (k, v) => `<div class="cl"><span class="ck">"${k}"</span>: <span class="cv">${v}</span>,</div>`;

// One entry per card. `cls` sets the grid span / skin; `visual` is the live demo inside it.
export const MORE = [
  {
    id: 'remind', cls: 'b-remind', icon: 'bell', color: '#FF9F0A',
    title: '再也不会，<br>“知道有这事，但忘了”。',
    desc: '系统保留一条兜底提醒，还能叠加任意提前提醒。',
    visual: `<div class="notifs">${notif('提前 1 天', '交数据库实验报告 · 周五 18:00')}${notif('提前 1 小时', '交数据库实验报告 · 今天 17:00')}${notif('现在', '该交数据库实验报告了')}</div>`,
  },
  {
    id: 'digest', cls: 'b-digest', icon: 'clock-circle', color: '#0A84FF',
    title: '每日摘要',
    desc: '每天固定时间，告诉你今天要做什么。',
    visual: `<div class="ring"><svg viewBox="0 0 120 120"><circle cx="60" cy="60" r="52" class="ring-bg"/><circle cx="60" cy="60" r="52" class="ring-fg"/></svg><div class="ring-t"><b data-count="8">0</b><span>:00</span></div></div>`,
  },
  {
    id: 'local', cls: 'b-local', icon: 'database', color: '#30D158',
    title: '本地优先，联网即同步',
    desc: 'Drift / SQLite 先写本地，没网也能用；联网后经 Supabase 同步。',
    visual: `<div class="sync"><div class="node">${svg('smartphone')}<small>SQLite</small></div><div class="wire"><i></i><i></i><i></i></div><div class="node">${svg('cloud')}<small>Supabase</small></div></div>`,
  },
  {
    id: 'dark', cls: 'b-dark', icon: 'moon', color: '#5E5CE6',
    title: '深色，浅色，随你的系统',
    desc: '同一套设计 token，两种外观无缝切换。',
    visual: `<div class="toggle"><span class="knob">${svg('sun', 'k-sun')}${svg('moon', 'k-moon')}</span></div>`,
  },
  {
    id: 'export', cls: 'b-export', icon: 'export', color: '#fff',
    title: '你的数据，<br>随时带走。',
    desc: '账号数据 JSON 导出，问题反馈与账号删除也都有对应实现。',
    visual: `<div class="codewin"><div class="dots"><i></i><i></i><i></i><span>allflow-export.json</span></div><div class="cbody"><div class="cl">{</div>${code('tasks', '128')}${code('spaces', '3')}${code('reminders', '412')}${code('exportedAt', '"2026-10-20"')}<div class="cl">}</div></div><div class="dl">${svg('file-text')}下载 JSON</div></div>`,
  },
];

export const moreCard = (m) => `
  <article class="bcard ${m.cls}" data-id="${m.id}" style="--c:${m.color}">
    <div class="b-text">
      <i class="b-ic">${svg(m.icon)}</i>
      <h3>${m.title}</h3>
      <p>${m.desc}</p>
    </div>
    <div class="b-vis">${m.visual}</div>
  </article>`;
