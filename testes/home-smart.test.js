const fs = require('fs');
const assert = require('assert');
const html = fs.readFileSync('index.html', 'utf8');
const checks = [
  ['smart card exists', html.includes('id="home-context-card"')],
  ['smart title and text exist', html.includes('id="home-context-title"') && html.includes('id="home-context-text"')],
  ['home cards individually addressable', ['home-prayer-card','home-verse-card','home-daily-card','home-quick-row'].every(id => html.includes('id="'+id+'"'))],
  ['customization controls exist', html.includes('id="home-customize-card"') && html.includes('id="home-customize-list"')],
  ['choices saved locally', html.includes("sv('riwaa.home.cards'") && html.includes('riwaa.home.cards')],
  ['checkbox handlers wired', html.includes('cb.onchange=function()') && html.includes('pref[d.id]')],
  ['reset restores defaults', html.includes('home-customize-reset') && html.includes('pref={};sv(')],
  ['morning time context', html.includes('hour>=4&&hour<12')],
  ['evening time context', html.includes('hour>=16&&hour<21')],
  ['night time context', html.includes('hour>=21||hour<4')],
  ['Friday context routes to Friday tab', html.includes("dest='friday'") && html.includes('tab(dest)')],
  ['existing home elements remain', ['id="home"','id="np"','id="cd"','id="vt"','id="wd"'].every(id => html.includes(id))]
];
for (const [name, ok] of checks) { assert.ok(ok, name); console.log('  ✔ ' + name); }
console.log(checks.length + '/' + checks.length + ' homepage-smart tests passed');
