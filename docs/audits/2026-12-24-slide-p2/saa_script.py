"""Prepare an offline review copy. Never modify approved assets or publish audio."""
import hashlib
import json
from pathlib import Path
import sys

app = Path(__file__).resolve().parents[3] / 'flutter_app'
sys.path.insert(0, str(app / 'tool'))
import gen_lecture_audio as lecture

summaries = {
    'seg016': ('루트 도메인을 에이엘비에 연결하는 예를 볼게요. 루트에는 씨네임을 만들 수 없습니다. '
               '라우트 피프티스리에서는 에이 또는 쿼드에이 레코드에 앨리어스를 켜고 지원 대상인 에이엘비를 지정합니다. '
               '이렇게 에이엘비를 직접 가리키는 앨리어스 쿼리에는 라우트 피프티스리 쿼리 요금이 없습니다. '
               '같은 호스팅 영역의 같은 유형 레코드를 가리킬 때도 무조건 무료라고 판단하면 안 됩니다. '
               '씨네임은 다른 도메인 이름을 가리키고 일반 쿼리 요금이 적용됩니다. '
               '대상의 아이피가 바뀌면 라우트 피프티스리는 에이엘비의 새 아이피를 응답에 반영합니다. '
               '씨네임도 대상 이름이 같으면 레코드를 수정할 필요가 없습니다.'),
    'seg020': ('라우트 피프티스리의 라우팅 정책 여덟 가지를 나눠 볼까요? '
               '단일 자원에는 단순 정책을 씁니다. 가중치 정책은 0에서 255 사이의 가중치를 레코드별로 정해 점진적으로 배포할 때 씁니다. '
               '지연 시간 정책은 에이더블유에스 리전까지의 네트워크 지연을 봅니다. 디알에 쓰는 페일오버는 기본 대상의 상태를 봅니다. '
               '지오로케이션, 즉 지리 위치 정책은 사용자의 위치로 구분하고 지리 근접성 정책은 리소스 위치와 편향값으로 경계를 조절합니다. '
               '아이에스피별로 알고 있는 클라이언트 사이더 대역에는 아이피 기반 정책을 씁니다. 다중 값 응답은 정상 레코드를 최대 8개까지 돌려줍니다.'),
    'seg050': ('로드 밸런서 세 종류를 비교합니다. 에이엘비는 엘세븐, 즉 7계층에서 에이치티티피 요청의 경로나 호스트를 보고 람다나 컨테이너로 전달합니다. '
               '에이치티티피에스와 웹소켓도 지원하므로 레스트 에이피아이와 실시간 웹 서비스에 활용할 수 있습니다. '
               '엔엘비는 엘포, 즉 4계층에서 티씨피와 유디피를 처리하고 티엘에스 리스너와 고정 아이피를 지원합니다. '
               '아이오티처럼 초당 요청 수, 즉 알피에스가 큰 서비스에서 고려합니다. '
               '게이트웨이 로드 밸런서, 즉 지더블유엘비는 엘쓰리, 즉 3계층에서 아이피 패킷을 방화벽이나 침입 탐지 시스템인 아이디에스에 투명하게 전달합니다.'),
    'seg081': ('클라우드프론트가 오리진 액세스 컨트롤을 사용해 비공개 에스쓰리 버킷의 객체를 읽습니다. '
               '이 예에서는 퍼블릭 액세스를 차단했으므로 권한 없는 사용자가 버킷 주소로 직접 접근하면 403 응답을 받습니다.'),
}
pronounce = {'Global Accelerator': '글로벌 액셀러레이터', 'CloudFront': '클라우드프론트',
             'Origin Access Control': '오리진 액세스 컨트롤', 'Route 53': '라우트 피프티스리', 'Lambda': '람다',
             '라우트 피프티스리은': '라우트 피프티스리는', '라우트 피프티스리을': '라우트 피프티스리를',
             'C03': '씨 공 삼', 'EDNS0': '이 디엔에스 제로', 'OPTIONS': '옵션스', 'POST': '포스트',
             'Latency': '지연 시간', 'Weighted': '가중치', 'RFC': '알에프씨', 'TLV': '티엘브이',
             'Load Balancer': '로드 밸런서', '입니다입니다.': '입니다.'}


def build():
    src = app / 'assets/audio/saa/saa-t3-7/script.json'
    script = json.loads(src.read_text(encoding='utf-8'))
    md = (app / script['sourceAsset']).read_text(encoding='utf-8')
    lex = lecture.load_lexicon(app / 'tool/lexicon.json')
    segments, _ = lecture.resync_segments(script['segments'], md, lex)
    by_id = {s['id']: s for s in segments}
    for key, marker in {'seg016': 'Alias', 'seg020': 'Geoproximity',
                        'seg050': 'GWLB', 'seg081': '403'}.items():
        if marker not in by_id[key]['sourceExcerpt']:
            raise ValueError(f'Review updated section {key}')
        by_id[key]['audioSummary'] = summaries[key]
        by_id[key]['issues'] = [v for v in by_id[key]['issues'] if not v.endswith('needs-summary')]
    by_id['seg013']['enrichedScriptText'] = (
        '라우트 피프티스리는 전 세계에서 동작하는 디엔에스 서비스입니다. '
        '일반적으로 쿼리 수에 따라 요금이 부과됩니다. 잠시 뒤에 에이엘비로 연결하는 무료 쿼리 예도 보겠습니다.')
    if 'CloudFront' not in by_id['seg086']['sourceExcerpt']:
        raise ValueError('Review the origin failover table')
    by_id['seg086']['audioSummary'] = (
        '클라우드프론트는 기본 오리진이 에이치티티피 2xx를 반환하면 정상 응답을 전달하고, 3xx는 그대로 돌려줍니다. '
        '4xx와 5xx 가운데 장애 조치에 지정한 코드라면 지원되는 요청을 보조 오리진으로 보냅니다. 나머지 오류는 사용자에게 전달합니다.')
    if 'weighted_random' not in by_id['seg090']['sourceExcerpt'] or 'QUIC' not in by_id['seg094']['sourceExcerpt']:
        raise ValueError('Review updated load balancer tables')
    by_id['seg090']['audioSummary'] = (
        '기본값인 라운드 로빈은 대상별로 돌아가며 요청을 보냅니다. 처리 시간이 제각각이면 진행 중인 요청이 가장 적은 대상을 고를 수 있습니다. '
        '가중 무작위 방식에서는 자동 대상 가중치, 즉 에이티더블유의 이상 완화를 켤 수 있습니다. 이 방식은 느린 시작 모드와 함께 쓸 수 없습니다.')
    by_id['seg094']['audioSummary'] = (
        '클라이언트 아이피 보존은 인스턴스 대상에서 기본으로 켜져 있습니다. '
        '아이피 대상에서는 유디피와 티씨피 유디피, 퀵과 티씨피 퀵의 경우 끌 수 없습니다. '
        '반면 아이피 대상의 티씨피와 티엘에스는 기본값이 꺼짐입니다. 필요하면 대상 그룹 속성에서 켭니다.')
    for seg in segments:
        for field in ('scriptText', 'enrichedScriptText', 'audioSummary'):
            if seg.get(field):
                for written, spoken in pronounce.items():
                    seg[field] = seg[field].replace(written, spoken)
    script.update(segments=segments, sourceHash=hashlib.sha256(md.encode()).hexdigest(),
                  lexiconVersion=lecture._lexicon_version(lex), reviewStatus='needs_human_review')
    script.pop('generatedAt', None)
    hard, soft = lecture.gate_script(script, lex)
    if hard:
        raise ValueError(hard)
    out = app / 'build/p2-saa'
    out.mkdir(parents=True, exist_ok=True)
    lecture.write_json(out / 'script.json', script)
    (out / 'review.txt').write_text('\n'.join(soft) + '\n', encoding='utf-8')
    print(f'{len(segments)} segments, hard 0, soft {len(soft)}')


if __name__ == '__main__':
    build()
