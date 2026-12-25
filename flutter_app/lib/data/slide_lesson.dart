import 'package:flutter/foundation.dart' show kDebugMode;

import '../content/study_deep_link.dart';
import '../models/question.dart';
import 'content_index.dart';
import 'question_banks.dart';

part 'slide_topics/soa.dart';
part 'slide_topics/dea.dart';
part 'slide_topics/aif.dart';
part 'slide_topics/scs.dart';
part 'slide_topics/aip.dart';
part 'slide_topics/saa.dart';
part 'slide_topics/clf.dart';
part 'slide_topics/dva.dart';
part 'slide_topics/mla.dart';

/// 검토 중인 강의는 개발 빌드에서 먼저 제공한다. 배포 빌드에서는 명시적으로 켠다.
const slideLectureEnabled = bool.fromEnvironment(
  'slide_lecture',
  defaultValue: kDebugMode,
);

typedef SlideCase = ({String situation, String result, String reason});
typedef SlideScene = ({String label, String title, List<String> notes});

class SlideLesson {
  const SlideLesson({
    required this.code,
    required this.task,
    required this.anchor,
    required this.title,
    required this.path,
    required this.concepts,
    required this.scenes,
    required this.comparison,
    required this.cases,
    required this.summary,
    this.questionId,
    this.revision = '1',
  });

  final String code, task, anchor, title, revision, summary;
  final String? questionId;
  final List<String> path;
  final List<String> concepts;
  final List<SlideScene> scenes;
  final List<List<String>> comparison;
  final List<SlideCase> cases;

  bool get isAliasExample => task == 'saa-t3-7' && anchor == 'alias-vs-cname';

  String get document => studyDeepLink(code, task, anchor);
  String get location =>
      '/cert/$code/study/$task/slides/$anchor?v=$revision&at=$anchor';

  /// 단계 번호는 문장 탐색과 장면 목차가 공유한다. 마지막은 문항 또는 복습이다.
  int start(int scene) =>
      scenes.take(scene).fold(0, (n, s) => n + s.notes.length);
  int get review => start(scenes.length);
  int sceneAt(int step) {
    for (var i = 0; i < scenes.length; i++) {
      if (step < start(i + 1)) return i;
    }
    return scenes.length;
  }

  String note(int step) {
    final i = sceneAt(step);
    return scenes[i].notes[step - start(i)];
  }

  bool matches(ContentEntry e) => e.certCode == code && e.taskId == task;

  Future<Question?> question(
    ContentEntry entry, {
    AssetStringLoader? loadString,
  }) async {
    if (!matches(entry) || questionId == null || !entry.hasQuestions) {
      return null;
    }
    final result = await loadQuestionBanks([entry], loadString: loadString);
    for (final bank in result.banks) {
      for (final q in bank.bank.questions) {
        if (q.id == questionId &&
            q.examGuideTaskId == task &&
            q.section == anchor &&
            q.verified &&
            q.stem.trim().isNotEmpty &&
            q.explanation.trim().isNotEmpty &&
            q.options.length >= 2 &&
            q.correct >= 0 &&
            q.correct < q.options.length &&
            q.options.every((s) => s.trim().isNotEmpty)) {
          return q;
        }
      }
    }
    return null;
  }
}

SlideLesson? slideFor(String code, String task) {
  for (final item in slideLessons) {
    if (item.code == code && item.task == task) return item;
  }
  return null;
}

final slideLessons = List<SlideLesson>.unmodifiable([
  ..._pilotLessons,
  ..._soaLessons,
  ..._deaLessons,
  ..._aifLessons,
  ..._scsLessons,
  ..._aipLessons,
  ..._saaLessons,
  ..._clfLessons,
  ..._dvaLessons,
  ..._mlaLessons,
]);

/// 표의 한 행과 같은 순번의 실험이 서로 다른 결론을 가리키지 않도록 묶는다.
typedef _Decision = ({
  String clue,
  String criterion,
  String result,
  String observation,
  String situation,
  String reason,
});

SlideLesson _topic({
  required String code,
  required String task,
  required String anchor,
  required int? question,
  required String title,
  required String prompt,
  required List<String> path,
  required String setting,
  required String focus,
  required List<(String, String, String)> terms,
  required List<_Decision> decisions,
  required String check,
  required String summary,
}) {
  return SlideLesson(
    code: code,
    task: task,
    anchor: anchor,
    questionId: question == null ? null : '$task-q$question',
    title: title,
    path: path,
    concepts: [
      for (final (term, description, _) in terms) '$term　→　$description',
    ],
    scenes: [
      (label: '시작 상황', title: prompt, notes: [setting, focus]),
      (
        label: '개념 구분',
        title: '두 개념은 어떻게 다를까요?',
        notes: [for (final (term, _, example) in terms) '$term · $example'],
      ),
      (
        label: '조건별 비교',
        title: '어떤 단서가 결정을 바꿀까요?',
        notes: [for (final row in decisions) row.observation],
      ),
      (
        label: '조건 실험',
        title: '조건을 바꾸면 어떻게 될까요?',
        notes: [for (final row in decisions) row.reason],
      ),
      (label: '판단 순서', title: '무엇부터 확인할까요?', notes: [check, summary]),
    ],
    comparison: [
      ['단서', '판단 기준', '결과'],
      for (final row in decisions) [row.clue, row.criterion, row.result],
    ],
    cases: [
      for (final row in decisions)
        (situation: row.situation, result: row.result, reason: row.reason),
    ],
    summary: summary,
  );
}

const _pilotLessons = <SlideLesson>[
  SlideLesson(
    code: 'SAA-C03',
    task: 'saa-t3-7',
    anchor: 'alias-vs-cname',
    title: 'Alias와 CNAME',
    questionId: 'saa-t3-7-q2',
    path: ['example.com', 'Route 53', 'ALB'],
    concepts: ['CNAME　→　다른 도메인 이름', 'A (Alias)　→　ALB의 IP 주소'],
    scenes: [
      (
        label: '연결할 주소',
        title: '루트 도메인을 ALB에 연결하려면?',
        notes: [
          '사용자가 example.com을 입력하면 애플리케이션 로드 밸런서(ALB)에 도달해야 합니다.',
          '호스팅 영역의 루트는 example.com입니다. www.example.com은 그 아래에 있습니다.',
          '루트에 만들 수 있는지, ALB를 대상으로 지정할 수 있는지 확인합니다.',
        ],
      ),
      (
        label: '두 레코드',
        title: '무엇을 가리키나요?',
        notes: [
          'CNAME은 다른 도메인 이름을 가리킵니다.',
          'Alias는 Route 53의 확장 기능입니다. ALB 같은 지원 대상을 지정합니다.',
        ],
      ),
      (
        label: '조건별 비교',
        title: '어떤 조건이 결정적일까요?',
        notes: [
          'ALB는 Route 53이 지원하는 Alias 대상입니다.',
          '이 문제의 결정 조건은 루트 도메인입니다. 이 위치에는 CNAME을 만들 수 없습니다.',
          'ALB를 직접 가리키는 Alias 쿼리는 무료입니다. 대상에 따라 과금 조건이 다릅니다.',
          'CNAME이 가리키는 이름이 그대로라면 대상의 IP가 바뀌어도 CNAME을 수정할 필요가 없습니다.',
        ],
      ),
      (
        label: '루트의 제약',
        title: '루트에서 CNAME을 쓸 수 없는 이유',
        notes: [
          '호스팅 영역 루트에는 NS와 SOA 레코드가 있습니다.',
          'CNAME은 같은 이름의 NS 또는 SOA 레코드와 함께 둘 수 없습니다.',
          '루트 밖에서도 기존 레코드가 있으면 결과가 달라집니다. 조건 실험에서 확인합니다.',
        ],
      ),
      (
        label: 'Alias 연결',
        title: 'Route 53은 어떤 값을 돌려줄까요?',
        notes: [
          'IPv4 예시입니다. example.com에 A 레코드를 만들고 Alias를 켭니다.',
          '대상에 ALB를 지정하면 Route 53이 로드 밸런서의 IP 주소로 응답합니다.',
          'ALB의 IP가 바뀌면 Route 53이 변경을 반영합니다.',
        ],
      ),
    ],
    comparison: [
      ['기준', 'Alias', 'CNAME'],
      ['대상', 'ALB 등 지원 대상', '다른 도메인 이름'],
      ['영역 루트', '가능', '불가'],
      ['쿼리 비용', 'ALB 대상 무료', '일반 과금'],
      ['DNS 응답', 'ALB의 IP 주소', '대상 이름'],
    ],
    cases: [
      (
        situation: 'example.com · NS와 SOA',
        result: '추가 불가',
        reason: '영역 루트의 필수 레코드와 CNAME은 같은 이름으로 공존할 수 없습니다.',
      ),
      (
        situation: 'www.example.com · 비어 있음',
        result: '추가 가능',
        reason: '루트 밖이고 같은 이름의 레코드가 없어 다른 도메인을 가리키는 CNAME을 만들 수 있습니다.',
      ),
      (
        situation: 'www.example.com · 기존 A',
        result: '추가 불가',
        reason: '같은 이름에 A와 CNAME을 함께 둘 수 없습니다.',
      ),
    ],
    summary:
        '루트인지 먼저 확인하고 Alias가 지원하는 대상인지 살펴봅니다. 여기서 무료 쿼리는 ALB를 직접 가리키는 경우입니다.',
  ),
  SlideLesson(
    code: 'CLF-C02',
    task: 'clf-t1-1',
    anchor: 'ha-elasticity',
    title: '탄력성·고가용성·민첩성',
    questionId: 'clf-t1-1-q3',
    path: ['수요 증가', '용량 확장', '다시 축소'],
    concepts: ['탄력성　→　수요에 맞춰 서버 증감', '고가용성　→　장애에도 주문 처리 지속'],
    scenes: [
      (
        label: '수요 변화',
        title: '세일이 끝나면 서버는 어떻게 할까요?',
        notes: ['주말에만 방문자가 몰리는 쇼핑몰을 생각해 봅니다.', '수요가 늘 때 용량을 키우고 평일에는 다시 줄입니다.'],
      ),
      (
        label: '개념 구분',
        title: '용량이 부족한가요, 장애가 났나요?',
        notes: [
          '탄력성은 수요에 맞춰 자원 용량을 조절하는 능력입니다.',
          '고가용성은 일부 자원에 장애가 생겨도 서비스를 유지하는 능력입니다.',
        ],
      ),
      (
        label: '조건별 비교',
        title: '어떤 단서가 결정을 바꿀까요?',
        notes: [
          '세일 기간에 늘린 용량을 다시 줄이는 것은 탄력성입니다.',
          '여러 가용 영역에 분산해 한 곳의 장애를 견디는 것은 고가용성입니다.',
          '새로운 기술을 빠르게 시험해 출시하는 것은 민첩성입니다.',
        ],
      ),
      (
        label: '조건 실험',
        title: '같은 쇼핑몰에서 요구가 달라진다면?',
        notes: [
          '수요가 변하면 필요한 용량도 달라집니다.',
          '가용 영역에 장애가 생기면 서비스 지속 여부가 중요합니다.',
          '아이디어 검증이 목적이라면 실험을 시작하는 속도를 봅니다.',
        ],
      ),
      (
        label: '판단 순서',
        title: '무엇이 달라져야 하나요?',
        notes: [
          '요구 사항에서 용량, 장애, 출시 속도 중 핵심 단서를 고릅니다.',
          '자원 수를 빠르게 바꿔도 한 곳의 장애를 견딜 수 있는지는 별도로 확인합니다.',
        ],
      ),
    ],
    comparison: [
      ['상황', '단서', '개념'],
      ['세일 전후', '수요 변화', '탄력성'],
      ['한 곳의 장애', '서비스 유지', '고가용성'],
      ['기능 실험', '출시 속도', '민첩성'],
    ],
    cases: [
      (
        situation: '행사 전후로 서버 수 조절',
        result: '탄력성',
        reason: '수요에 따라 필요한 용량이 바뀝니다.',
      ),
      (
        situation: '가용 영역 한 곳의 장애',
        result: '고가용성',
        reason: '여러 가용 영역에 분산해 서비스를 유지합니다.',
      ),
      (
        situation: '아이디어를 빠르게 시험',
        result: '민첩성',
        reason: '새 기술에 즉시 접근해 실험 시간을 줄입니다.',
      ),
    ],
    summary: '용량 조절은 탄력성, 장애에도 서비스 유지는 고가용성, 빠른 실험과 출시는 민첩성입니다.',
  ),
  SlideLesson(
    code: 'DVA-C03',
    task: 'dva-t1-1',
    anchor: 'sync-async',
    title: '동기와 비동기',
    path: ['주문 요청', '접수 또는 처리', '응답'],
    concepts: ['동기　→　결제 금액을 받고 다음 단계로', '비동기　→　주문 접수 후 처리 결과 조회'],
    scenes: [
      (
        label: '주문 요청',
        title: '주문 요청은 언제 끝나야 할까요?',
        notes: [
          '주문 처리를 요청한 뒤 호출자가 언제 다음 작업을 할 수 있는지 봅니다.',
          '요청 접수와 처리 완료는 서로 다른 사건입니다.',
        ],
      ),
      (
        label: '개념 구분',
        title: '호출자는 무엇을 받나요?',
        notes: [
          '동기 호출은 작업이 끝나고 결과를 받을 때까지 기다립니다.',
          '비동기 호출은 먼저 접수하고 결과를 나중에 전달할 수 있습니다.',
        ],
      ),
      (
        label: '조건별 비교',
        title: '응답과 결과를 구분해 봅니다',
        notes: [
          '다음 단계에서 계산값을 바로 사용한다면 결과를 기다립니다.',
          '접수만 먼저 알리면 처리 결과를 조회할 수단이 필요합니다.',
          '요청이 몰릴 때는 큐를 두어 도착 속도와 처리 속도를 분리합니다.',
        ],
      ),
      (
        label: '조건 실험',
        title: '같은 주문의 처리 조건을 바꿉니다',
        notes: [
          '결제 금액을 계산한 후에만 다음 단계를 진행할 수 있습니다.',
          '주문을 접수하고 배송 준비 결과를 나중에 확인할 수 있습니다.',
          '큐에 쌓인 요청은 처리 용량에 맞춰 소비할 수 있습니다.',
        ],
      ),
      (
        label: '판단 순서',
        title: '응답을 받은 뒤에는 무엇이 남나요?',
        notes: ['호출자가 결과를 기다리는지 먼저 확인합니다.', '비동기라면 결과와 실패를 어디에서 확인할지 정합니다.'],
      ),
    ],
    comparison: [
      ['상황', '응답', '방식'],
      ['즉시 계산', '결과 대기', '동기'],
      ['나중에 조회', '접수 확인', '비동기'],
      ['요청 폭주', '큐로 완충', '비동기'],
    ],
    cases: [
      (
        situation: '다음 단계에 계산 결과가 즉시 필요',
        result: '동기',
        reason: '결과를 받아야 다음 작업을 진행할 수 있습니다.',
      ),
      (
        situation: '주문 접수 뒤 결과를 별도로 확인',
        result: '비동기',
        reason: '접수 응답과 처리 결과 전달 경로를 분리합니다.',
      ),
      (
        situation: '요청이 몰리면 큐에 쌓아 처리',
        result: '비동기',
        reason: '작업자가 감당할 수 있는 속도로 처리합니다.',
      ),
    ],
    summary:
        '동기는 결과를 기다리고, 비동기는 접수와 처리를 나눌 수 있습니다. 주문 처리 결과를 어떻게 확인할지 떠올려 봅니다.',
  ),
];
