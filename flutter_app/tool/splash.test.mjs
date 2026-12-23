import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { runInNewContext } from 'node:vm';

const html = readFileSync(new URL('../web/index.html', import.meta.url), 'utf8');
const bootstrap = html.split('{{flutter_build_config}}')[1].split('</script>')[0];

function luminance(selector, property) {
  const rule = html.split(selector + ' {')[1].split('}')[0];
  const hex = rule.split(property + ': #')[1].slice(0, 6);
  const [r, g, b] = hex.match(/../g).map(pair => {
    const c = parseInt(pair, 16) / 255;
    return c <= .04045 ? c / 12.92 : ((c + .055) / 1.055) ** 2.4;
  });
  return .2126 * r + .7152 * g + .0722 * b;
}

for (const dark of [false, true]) {
  test((dark ? '다크' : '라이트') + ' 안내와 새로고침 링크의 대비가 4.5 이상', () => {
    const prefix = dark ? 'html[data-theme="dark"] ' : '';
    const bg = luminance((prefix || 'html.js ') + '#splash', 'background');
    for (const selector of ['#splash-stall', '#splash-stall a']) {
      const fg = luminance(prefix + selector, 'color');
      const ratio = (Math.max(bg, fg) + .05) / (Math.min(bg, fg) + .05);
      assert.ok(ratio >= 4.5, selector + ' ' + ratio);
    }
  });
}

// 배포하는 인라인 스크립트를 가짜 시계와 최소 DOM에서 실행한다.
function boot() {
  const stall = { hidden: true };
  const msg = {};
  const nodes = { 'splash-stall': stall, 'splash-msg': msg, 'splash-fill': { style: {} } };
  let entry, watchdog;
  runInNewContext(bootstrap, {
    document: { getElementById: id => nodes[id] },
    window: { addEventListener() {} },
    _flutter: { loader: { load: options => { entry = options.onEntrypointLoaded; } } },
    setTimeout(fn, delay) { watchdog = { fn, delay }; return watchdog; },
    clearTimeout(id) { if (id === watchdog) watchdog = null; },
  });
  assert.match(html, /<p id="splash-stall" hidden>.*<a href="">새로고침<\/a>/);
  return { stall, msg, entry, timer: () => watchdog };
}

test('20초 지연 때 새로고침을 표시하고 단계가 바뀌면 다시 숨긴다', () => {
  const { timer, stall, entry } = boot();
  assert.equal(stall.hidden, true);
  assert.equal(timer().delay, 20000);
  timer().fn();
  assert.equal(stall.hidden, false);
  entry({ initializeEngine: () => new Promise(() => {}) });
  assert.equal(stall.hidden, true);
  assert.equal(timer().delay, 20000);
});

test('엔진 초기화 실패는 대기를 취소하고 즉시 새로고침을 제공한다', async () => {
  const { timer, entry, msg, stall } = boot();
  entry({ initializeEngine: async () => { throw Error('offline'); } });
  await new Promise(resolve => setImmediate(resolve));
  assert.match(msg.textContent, /시작하지 못했습니다/);
  assert.equal(timer(), null);
  assert.equal(stall.hidden, false);
});
