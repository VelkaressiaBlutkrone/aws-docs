// 비교 시안과 통합 시안에서 같은 검색 및 조건 실험을 사용한다.
document.getElementById('searchPanel').innerHTML = `
    <div class="between"><h2>설명 문장</h2><button id="saved" aria-pressed="false">표시한 문장 0</button></div>
    <label class="search"><svg viewBox="0 0 24 24"><circle cx="10" cy="10" r="6"/><path d="m15 15 6 6"/></svg><input type="search" id="query" aria-label="설명 검색" placeholder="용어나 문장 검색"></label>
    <div id="hits"></div>
    <button id="resetSearch">현재 문장으로</button>`;

document.getElementById('lab').innerHTML = `
    <div class="between"><span class="tag">Route 53　/　설정 실험</span><button id="resetLab">초기화</button></div>
    <h2>이 이름에 CNAME을 추가할 수 있을까요?</h2>
    <p class="muted">호스팅 영역은 example.com으로 고정합니다.</p>
    <fieldset><legend>① 레코드 이름</legend>
      <button data-host="root">example.com</button><button data-host="www">www.example.com</button>
    </fieldset>
    <fieldset><legend>② 같은 이름에 있는 레코드</legend>
      <p id="fixed">영역 루트에는 NS와 SOA가 있습니다.</p>
      <div id="options"><button data-exists="0">없음</button><button data-exists="1">A 레코드</button></div>
    </fieldset>
    <div id="network"></div>
    <fieldset><legend>③ 결과 예측</legend>
      <button data-guess="yes">추가 가능</button><button data-guess="no">추가 불가</button>
    </fieldset>
    <p id="response" aria-live="polite"></p>`;
