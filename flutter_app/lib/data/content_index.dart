import 'package:flutter/foundation.dart' show visibleForTesting;

import 'audio_asset_url.dart';
import 'exam_allocation.dart';

/// 어떤 (자격증 → Task)에 검증 콘텐츠가 있는지 정적 인덱스.
/// 새 Task를 추가하면 여기에 한 줄 등록한다(스펙 §14 작성 컨벤션).
class ContentEntry {
  const ContentEntry({
    required this.certCode,
    required this.taskId,
    required this.title,
    required this.domain,
    required this.mdAsset,
    required this.questionsAsset,
    required this.questionCount,
    this.audioApproved = false,
    this.audioSha8,
  });

  final String certCode;
  final String taskId;
  final String title;
  final int domain;
  final String mdAsset;
  final String questionsAsset;
  final int questionCount;

  /// 청취 검수 완료(audio_meta.json reviewStatus=approved)된 오디오 강의 보유 여부.
  /// SSOT는 audio_meta.json — content_index_test의 동기화 테스트가 일치를 강제한다.
  /// study_doc_page가 노출 전 게이트로 검사(approved만 미니플레이어 표시).
  final bool audioApproved;

  /// 승인 오디오의 audio_meta.json `audio.sha256` 앞 8자리. R2 불변 키의 버전 세그먼트.
  /// SSOT는 audio_meta.json — content_index_test 동기화 테스트가 일치를 강제한다.
  /// 재합성(sha 변경) 시 이 값을 갱신하고 publish_audio.py로 새 키를 발행한다.
  final String? audioSha8;

  /// 이력 기록용 자격증 ID(현재는 certCode와 동일).
  String get certForHistory => certCode;

  /// 노출 가능한 검증 문항이 있는가(questions.json 존재 여부와 1:1).
  /// 학습문서만 있는(문항 0) Task의 불필요한 에셋 로드/404를 막는 가드.
  bool get hasQuestions => questionCount > 0;

  /// 합친 강의 mp3 위치.
  /// - 승인(audioSha8 있음): R2 불변 키 `{base}/{family}/{taskId}/{sha8}/lecture.mp3`
  ///   (설계: docs/superpowers/specs/2026-09-03-audio-r2-hosting-design.md).
  /// - 미승인: 기존 번들 규약 `assets/audio/{family}/{taskId}/lecture.mp3`(노출 게이트가
  ///   막고 있어 실제 로드되지 않는 placeholder). family = taskId 접두어.
  String get lectureAudioSrc {
    final family = taskId.split('-').first;
    final sha = audioSha8;
    if (sha != null) return '$kAudioBaseUrl/$family/$taskId/$sha/lecture.mp3';
    return 'assets/audio/$family/$taskId/lecture.mp3';
  }

  /// 오디오 메타(reviewStatus·체크섬) 경로. lectureAudioSrc와 같은 폴더.
  String get lectureAudioMetaSrc =>
      'assets/audio/${taskId.split('-').first}/$taskId/audio_meta.json';
}

/// 통합/약점 모의고사를 열기 위한 정적 readiness 정책.
///
/// [practiceQuestionCount]는 실제 AWS 시험 문항 수를 가장하지 않고, 앱의 65문항
/// 연습 세트에 공식 도메인 비중을 적용하는 기준이다.
class ExamReadinessRequirement {
  const ExamReadinessRequirement({
    required this.practiceQuestionCount,
    required this.weightByDomain,
  });

  final int practiceQuestionCount;
  final Map<int, int> weightByDomain;
}

const Map<String, ExamReadinessRequirement> kExamReadinessRequirements = {
  'CLF-C02': ExamReadinessRequirement(
    practiceQuestionCount: 65,
    weightByDomain: {1: 24, 2: 30, 3: 34, 4: 12},
  ),
  'SAA-C03': ExamReadinessRequirement(
    practiceQuestionCount: 65,
    weightByDomain: {1: 30, 2: 26, 3: 24, 4: 20},
  ),
  // MLA-C01 공식 Task 12개(4도메인 × 3)가 전부 들어온 뒤 추가했다(2026-10-26).
  // 정책이 없으면 `examWeightedCapacityStatus`가 `hasPolicy: false`로 fail closed라
  // 사람이 문항을 전부 flip해도 통합/약점 모의고사가 잠긴 채 남는다.
  // 비중은 공식 시험 가이드의 도메인 가중(28·26·22·24)이다.
  'MLA-C01': ExamReadinessRequirement(
    practiceQuestionCount: 65,
    weightByDomain: {1: 28, 2: 26, 3: 22, 4: 24},
  ),
  // SOA-C03·DEA-C01도 같은 fail closed 함정에 걸려 있었다 — 학습문서와 드래프트
  // 문항은 이미 전부 들어와 있는데 정책이 없어, 사람이 검수해 flip해도 모의고사가
  // 영원히 잠긴 채 남았다(2026-10-27 추가). 정책 추가는 공개가 아니다: verified가
  // 0인 동안은 전 도메인이 부족해 게이트가 그대로 잠겨 있다.
  //
  // ⚠️ SOA-C03은 도메인이 **5개**다(공식명 CloudOps Engineer, 가이드 v1.1).
  // 비중 22·22·22·16·18 → 65문항 배분은 14·14·14·11·12.
  'SOA-C03': ExamReadinessRequirement(
    practiceQuestionCount: 65,
    weightByDomain: {1: 22, 2: 22, 3: 22, 4: 16, 5: 18},
  ),
  // AIF-C01은 학습문서 14편이 들어온 뒤 추가했다(2026-11-05, Phase 3 선결).
  // 정책이 없으면 `examWeightedCapacityStatus`가 `hasPolicy: false`로 fail closed라
  // 사람이 문항을 전부 flip해도 통합/약점 모의고사가 잠긴 채 남는다(MLA가 #246에서
  // 같은 함정에 걸렸다). 정책 추가는 공개가 아니다 — 지금은 문항이 0개라 전 도메인이
  // 부족해 게이트가 그대로 잠겨 있다.
  //
  // ⚠️ AIF-C01도 도메인이 **5개**다(SOA-C03과 같다). 4키를 전제하면 안 된다.
  // 공식 비중 20·24·28·14·14 → 65문항 배분은 13·16·18·9·9.
  'AIF-C01': ExamReadinessRequirement(
    practiceQuestionCount: 65,
    weightByDomain: {1: 20, 2: 24, 3: 28, 4: 14, 5: 14},
  ),
  // SCS-C03은 학습문서 16편이 들어온 뒤 추가했다(2026-11-09, Phase 3 선결).
  // AIF와 같은 순서다 — 정책이 없으면 `hasPolicy: false`로 fail closed라 사람이
  // 문항을 전부 flip해도 통합/약점 모의고사가 잠긴 채 남는다(MLA가 #246에서
  // 같은 함정에 걸렸다). 정책 추가는 공개가 아니다 — 지금은 문항이 0개라 전
  // 도메인이 부족해 게이트가 그대로 잠겨 있다.
  //
  // ⚠️⚠️ SCS-C03은 **이 레포의 첫 6도메인 자격증**이다(다른 자격증 4개,
  // SOA·AIF 5개). 5키를 전제하면 안 된다. 공식 비중 16·24가 아니라
  // **16·14·18·20·18·14**(합 100)이고 65문항 배분은 **10·9·12·13·12·9**다 —
  // floor 합이 63이라 잔여 **두 자리**가 소수부 0.7인 D3·D5로 간다.
  // 공식 overview: scored 50 + unscored 15 = 65 · 170분 · 합격 750.
  'SCS-C03': ExamReadinessRequirement(
    practiceQuestionCount: 65,
    weightByDomain: {1: 16, 2: 14, 3: 18, 4: 20, 5: 18, 6: 14},
  ),
  // AIP-C01은 **학습문서·문항 저작 전에** 추가했다(2026-11-13, Phase 2 선결 P-04).
  // AIF·SCS와 같은 순서다 — 정책이 없으면 `examWeightedCapacityStatus`가
  // `hasPolicy: false`로 fail closed라 사람이 문항을 전부 flip해도 통합/약점
  // 모의고사가 잠긴 채 남는다(MLA가 #246에서 같은 함정에 걸렸다). 정책 추가는
  // 공개가 아니다 — 지금은 콘텐츠가 0개라 전 도메인이 부족해 그대로 잠겨 있다.
  //
  // ⚠️⚠️ **AIP-C01은 이 레포에서 유일하게 연습 세트가 65문항이 아니다** —
  // 공식 overview가 `scored 65 + unscored 10`이라 **75**다(나머지 일곱 자격증은
  // 전부 `50 + 15 = 65`다. 2026-11-13 여덟 가이드 전수 실측). 동기화 루프가
  // `practiceQuestionCount == scored + unscored`를 단정하므로 65를 적으면 레드다.
  // ⚠️ 그래서 **도메인 배분도 다르다**: 31·26·20·12·11을 **75**에 적용하면
  // 23.25·19.50·15.00·9.00·8.25 → floor 합 74, 잔여 한 자리가 소수부 .50인 D2로
  // 가서 **23·20·15·9·8**이다(65에 적용한 20·17·13·8·7이 아니다 —
  // `mock_exam_test`가 둘을 함께 고정한다).
  // ⚠️ D3이 **정확히 15**라 Task 하나(15문항)로 간신히 충족된다 — 게이트는
  // 2·2·1·1·1 = **7 Task 105문항**이면 열린다.
  //
  // ⚠️ AIP-C01은 **5도메인**이고 비중과 Task 수가 반대로 간다 — 최대 비중
  // D1(31%)이 Task 6개인데 **D5(11%)는 Task 2개뿐**이다(`작업 5.1` 하나에 기술 9개).
  'AIP-C01': ExamReadinessRequirement(
    practiceQuestionCount: 75,
    weightByDomain: {1: 31, 2: 26, 3: 20, 4: 12, 5: 11},
  ),
  // DEA-C01 공식 비중 34·26·22·18 → 65문항 배분은 22·17·14·12.
  'DEA-C01': ExamReadinessRequirement(
    practiceQuestionCount: 65,
    weightByDomain: {1: 34, 2: 26, 3: 22, 4: 18},
  ),
};

class ExamReadinessStatus {
  const ExamReadinessStatus({
    required this.certCode,
    required this.hasPolicy,
    required this.practiceQuestionCount,
    required this.requiredByDomain,
    required this.availableByDomain,
    required this.deficitByDomain,
  });

  final String certCode;
  final bool hasPolicy;
  final int practiceQuestionCount;
  final Map<int, int> requiredByDomain;
  final Map<int, int> availableByDomain;
  final Map<int, int> deficitByDomain;

  bool get ready => hasPolicy && deficitByDomain.isEmpty;

  String get domainProgressLabel {
    if (requiredByDomain.isEmpty) return '';
    final keys = requiredByDomain.keys.toList()..sort();
    return keys
        .map(
          (d) => 'D$d ${availableByDomain[d] ?? 0}/${requiredByDomain[d] ?? 0}',
        )
        .join(' · ');
  }
}

const Map<String, List<ContentEntry>> kContentIndex = {
  'CLF-C02': [
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t1-1',
      title: 'AWS 클라우드의 이점',
      domain: 1,
      mdAsset: 'assets/content/clf/t1-1.md',
      questionsAsset: 'assets/content/clf/t1-1.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: 'f2433088',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t1-2',
      title: 'Well-Architected Framework (6대 기둥)',
      domain: 1,
      mdAsset: 'assets/content/clf/t1-2.md',
      questionsAsset: 'assets/content/clf/t1-2.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '52b97a4d',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t1-3',
      title: '클라우드 마이그레이션과 AWS CAF',
      domain: 1,
      mdAsset: 'assets/content/clf/t1-3.md',
      questionsAsset: 'assets/content/clf/t1-3.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '6a26ccb0',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t1-4',
      title: '클라우드 경제학 (비용·rightsizing·관리형)',
      domain: 1,
      mdAsset: 'assets/content/clf/t1-4.md',
      questionsAsset: 'assets/content/clf/t1-4.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: 'b8be2740',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t2-1',
      title: '공동 책임 모델',
      domain: 2,
      mdAsset: 'assets/content/clf/t2-1.md',
      questionsAsset: 'assets/content/clf/t2-1.questions.json',
      questionCount: 15,
      // 2026-11-06 P1 정정 재합성분을 사람이 청취·승인하고 R2에 발행했다
      // (audio_meta·script reviewStatus=approved, 공개 URL 206 + Range 실측).
      audioApproved: true,
      audioSha8: '82b3e605',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t2-2',
      title: '보안·거버넌스·컴플라이언스',
      domain: 2,
      mdAsset: 'assets/content/clf/t2-2.md',
      questionsAsset: 'assets/content/clf/t2-2.questions.json',
      questionCount: 18,
      // 2026-11-06 P1 정정 재합성분을 사람이 청취·승인하고 R2에 발행했다
      // (audio_meta·script reviewStatus=approved, 공개 URL 206 + Range 실측).
      audioApproved: true,
      audioSha8: '6dd14e2b',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t2-3',
      title: '접근 관리 (IAM)',
      domain: 2,
      mdAsset: 'assets/content/clf/t2-3.md',
      questionsAsset: 'assets/content/clf/t2-3.questions.json',
      questionCount: 18,
      // 2026-11-06 P1 정정 재합성분을 사람이 청취·승인하고 R2에 발행했다
      // (audio_meta·script reviewStatus=approved, 공개 URL 206 + Range 실측).
      audioApproved: true,
      audioSha8: '537522ae',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t2-4',
      title: '보안 구성요소·리소스',
      domain: 2,
      mdAsset: 'assets/content/clf/t2-4.md',
      questionsAsset: 'assets/content/clf/t2-4.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: 'd36f5aec',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t3-1',
      title: '배포·운영 방법 (콘솔·CLI·SDK·IaC)',
      domain: 3,
      mdAsset: 'assets/content/clf/t3-1.md',
      questionsAsset: 'assets/content/clf/t3-1.questions.json',
      questionCount: 19,
      // 2026-11-18 **사용자 지시로 범위 메모를 발화에 반영해 재합성했다** — 2026-11-06
      // C-Y9 가 md 에만 달아 둔 「AWS CodeDeploy 는 공식 「범위 외」 목록에 있다」를
      // 표 발화(seg035) 끝에 넣었다(mp3 sha8=cb128115 · 30분 45초 · −16.4 LUFS).
      // 2026-11-18 사람이 그 재합성본을 청취·승인해 R2 에 발행했다(`cb128115`).
      // ⚠️ `sourceHash` 는 올리지 않았다 — 이 대본은 현재 md 와 **블록 수가 달라**
      // (71 ↔ 63) 어느 md 판본과도 블록 단위로 대응하지 않는다(clf-t3-8 과 같은 판정).
      audioApproved: true,
      audioSha8: 'cb128115',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t3-2',
      title: '글로벌 인프라 (리전·AZ·엣지)',
      domain: 3,
      mdAsset: 'assets/content/clf/t3-2.md',
      questionsAsset: 'assets/content/clf/t3-2.questions.json',
      questionCount: 15,
      // 2026-11-18 **사용자 지시로 범위 메모를 발화에 반영해 재합성했다** — 2026-11-06
      // C-Y9 가 md 에만 달아 둔 「AWS Wavelength 는 공식 「범위 외」 목록에 있다」를
      // 표 발화(seg033) 끝에 넣었다(mp3 sha8=714840d0 · 26분 12초 · −16.4 LUFS).
      // 2026-11-18 사람이 그 재합성본을 청취·승인해 R2 에 발행했다(`714840d0`).
      // ⚠️ `sourceHash` 는 올리지 않았다 — 현재 md 와 **블록 수가 다르다**(61 ↔ 54).
      audioApproved: true,
      audioSha8: '714840d0',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t3-3',
      title: '컴퓨팅 서비스 (EC2·컨테이너·서버리스)',
      domain: 3,
      mdAsset: 'assets/content/clf/t3-3.md',
      questionsAsset: 'assets/content/clf/t3-3.questions.json',
      questionCount: 16,
      audioApproved: true,
      audioSha8: '5ec02d34',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t3-4',
      title: '데이터베이스 서비스 (관계형·NoSQL·인메모리)',
      domain: 3,
      mdAsset: 'assets/content/clf/t3-4.md',
      questionsAsset: 'assets/content/clf/t3-4.questions.json',
      questionCount: 15,
      audioApproved: true, // 2026-07 AR-2 사실정정 재합성 — 청취 재승인 전 비노출
      audioSha8: '2782b2a7',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t3-5',
      title: '네트워크 서비스 (VPC·Route 53·연결)',
      domain: 3,
      mdAsset: 'assets/content/clf/t3-5.md',
      questionsAsset: 'assets/content/clf/t3-5.questions.json',
      questionCount: 17,
      audioApproved: true,
      audioSha8: '39e8e08b',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t3-6',
      title: '스토리지 서비스 (객체·블록·파일)',
      domain: 3,
      mdAsset: 'assets/content/clf/t3-6.md',
      questionsAsset: 'assets/content/clf/t3-6.questions.json',
      questionCount: 15,
      audioApproved: true, // 2026-07 AR-2 사실정정 재합성 — 청취 재승인 전 비노출
      audioSha8: '3429c791',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t3-7',
      title: 'AI/ML·분석 서비스',
      domain: 3,
      mdAsset: 'assets/content/clf/t3-7.md',
      questionsAsset: 'assets/content/clf/t3-7.questions.json',
      questionCount: 17,
      // 2026-11-18 **사용자 지시로 범위 메모를 발화에 반영해 재합성했다** — 2026-11-06
      // C-Y9 가 md 에만 달아 둔 「Amazon Personalize 는 공식 「범위 외」 목록에 있다」를
      // 표 발화(seg029) 끝에 넣었다(mp3 sha8=382f716e · 26분 42초 · −16.4 LUFS).
      // 2026-11-18 사람이 그 재합성본을 청취·승인해 R2 에 발행했다(`382f716e`).
      // ⚠️ `sourceHash` 는 올리지 않았다 — 현재 md 와 **블록 수가 다르다**(61 ↔ 54).
      audioApproved: true,
      audioSha8: '382f716e',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t3-8',
      title: '기타 범위 내 서비스 (메시징·EUC·IoT)',
      domain: 3,
      mdAsset: 'assets/content/clf/t3-8.md',
      questionsAsset: 'assets/content/clf/t3-8.questions.json',
      questionCount: 16,
      // 2026-11-06 §P2-G 재합성 — 「범위 내」 표가 범위 외 서비스를 가르치고 있었고
      // seg034 가 그 표를 읽어 **승인된 음성이 거짓을 말하고 있었다.** 2026-11-17 에
      // 사람이 그 재합성본을 청취·승인해 R2에 발행했다(`47d376c4`).
      // 2026-11-18 **사용자 지시로 seg042 를 다시 고쳐 재합성했다** — CloudShell 을
      // 「범주만 매칭해서 알아 두면 되는 것들」에서 빼고 **공식 범위 외 목록에 있다**고
      // 말하게 했다(mp3 sha8=65ebad6e · 30분 20초 · −16.4 LUFS). 같은 날 사람이 그
      // 재합성본을 청취·승인해 R2 에 발행했다(`65ebad6e` — 하루 전 `47d376c4` 를 대체).
      // ⚠️ `sourceHash` 는 올리지 않았다 — 이 대본은 현재 md 와 **블록 수가 달라**
      // (60 ↔ 61) 어느 md 판본과도 블록 단위로 대응하지 않는다(가드 주석 참조).
      audioApproved: true,
      audioSha8: '65ebad6e',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t4-1',
      title: '요금 모델 (구매 옵션·데이터 전송·스토리지)',
      domain: 4,
      mdAsset: 'assets/content/clf/t4-1.md',
      questionsAsset: 'assets/content/clf/t4-1.questions.json',
      questionCount: 15,
      audioApproved: true, // 2026-07 AR-2 사실정정 재합성 — 청취 재승인 전 비노출
      audioSha8: '4855ab76',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t4-2',
      title: '결제·예산·비용 관리 도구',
      domain: 4,
      mdAsset: 'assets/content/clf/t4-2.md',
      questionsAsset: 'assets/content/clf/t4-2.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: 'd10423fd',
    ),
    ContentEntry(
      certCode: 'CLF-C02',
      taskId: 'clf-t4-3',
      title: '기술 리소스와 Support 플랜',
      domain: 4,
      mdAsset: 'assets/content/clf/t4-3.md',
      questionsAsset: 'assets/content/clf/t4-3.questions.json',
      questionCount: 15,
      // 2026-11-17 전 콘텐츠 검증 2단계가 발화 5세그먼트(seg006·014·030·031·033)의
      // 거짓·불완전 서술을 고쳐 재합성했고(Polly neural Seoyeon → loudnorm -16 LUFS ·
      // 22분 09초 · -16.4 LUFS 실측) **사람이 청취·승인해 R2에 발행했다**
      // (script·audio_meta reviewStatus=approved 3자리, 공개 URL 실측).
      audioApproved: true,
      audioSha8: 'fe7d6e11',
    ),
  ],
  'SAA-C03': [
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t1-1',
      title: 'IAM — 자격증명·권한·페더레이션',
      domain: 1,
      mdAsset: 'assets/content/saa/saa-t1-1.md',
      questionsAsset: 'assets/content/saa/saa-t1-1.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '1e6f1170',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t1-2',
      title: '다중 계정 보안 — Organizations·Control Tower·SCP',
      domain: 1,
      mdAsset: 'assets/content/saa/saa-t1-2.md',
      questionsAsset: 'assets/content/saa/saa-t1-2.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '39fc6341',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t1-3',
      title: 'VPC 보안 네트워크 — 서브넷·SG·NACL·NAT·엔드포인트',
      domain: 1,
      mdAsset: 'assets/content/saa/saa-t1-3.md',
      questionsAsset: 'assets/content/saa/saa-t1-3.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '299aaa9c',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t1-4',
      title: '애플리케이션 보안 — Shield·WAF·Cognito·Secrets Manager',
      domain: 1,
      mdAsset: 'assets/content/saa/saa-t1-4.md',
      questionsAsset: 'assets/content/saa/saa-t1-4.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '2a87352e',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t1-5',
      title: '데이터 보안 제어 — KMS·CloudHSM·ACM·백업·거버넌스',
      domain: 1,
      mdAsset: 'assets/content/saa/saa-t1-5.md',
      questionsAsset: 'assets/content/saa/saa-t1-5.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: 'fc4cae46',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t2-1',
      title: '느슨한 결합 아키텍처 — SQS·SNS·EventBridge·Step Functions',
      domain: 2,
      mdAsset: 'assets/content/saa/saa-t2-1.md',
      questionsAsset: 'assets/content/saa/saa-t2-1.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: 'e85822df',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t2-2',
      title: '서버리스 패턴 — Lambda·API Gateway·Fargate·ECS/EKS',
      domain: 2,
      mdAsset: 'assets/content/saa/saa-t2-2.md',
      questionsAsset: 'assets/content/saa/saa-t2-2.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '81c561a0',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t2-3',
      title: 'ELB + Auto Scaling — 탄력적 확장 설계',
      domain: 2,
      mdAsset: 'assets/content/saa/saa-t2-3.md',
      questionsAsset: 'assets/content/saa/saa-t2-3.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '4e6410b1',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t2-4',
      title: '고가용성 패턴 — Multi-AZ·단일 실패점 제거',
      domain: 2,
      mdAsset: 'assets/content/saa/saa-t2-4.md',
      questionsAsset: 'assets/content/saa/saa-t2-4.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '5dad5838',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t2-5',
      title: 'DR 전략 — RTO·RPO·Pilot Light·Warm Standby·Active-Active',
      domain: 2,
      mdAsset: 'assets/content/saa/saa-t2-5.md',
      questionsAsset: 'assets/content/saa/saa-t2-5.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '51430c09',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t3-1',
      title: 'S3 스토리지 성능 — 스토리지 클래스·수명주기·접근 제어',
      domain: 3,
      mdAsset: 'assets/content/saa/saa-t3-1.md',
      questionsAsset: 'assets/content/saa/saa-t3-1.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: 'e4735d54',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t3-2',
      title: '블록·파일 스토리지 — EBS 볼륨 타입·EFS·FSx 선택',
      domain: 3,
      mdAsset: 'assets/content/saa/saa-t3-2.md',
      questionsAsset: 'assets/content/saa/saa-t3-2.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: 'd533226c',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t3-3',
      title: 'EC2 컴퓨팅 성능 — 인스턴스 패밀리·구매 옵션·배치 전략',
      domain: 3,
      mdAsset: 'assets/content/saa/saa-t3-3.md',
      questionsAsset: 'assets/content/saa/saa-t3-3.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: 'e8787eae',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t3-4',
      title: '컨테이너·서버리스·배치 컴퓨팅 선택',
      domain: 3,
      mdAsset: 'assets/content/saa/saa-t3-4.md',
      questionsAsset: 'assets/content/saa/saa-t3-4.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: 'fb29bb91',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t3-5',
      title: 'RDS·Aurora 고성능 — Multi-AZ·Read Replica·프록시',
      domain: 3,
      mdAsset: 'assets/content/saa/saa-t3-5.md',
      questionsAsset: 'assets/content/saa/saa-t3-5.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: 'b0a8e6a1',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t3-6',
      title: 'DynamoDB·ElastiCache — NoSQL 성능·캐싱 전략',
      domain: 3,
      mdAsset: 'assets/content/saa/saa-t3-6.md',
      questionsAsset: 'assets/content/saa/saa-t3-6.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '6b66bc50',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t3-7',
      title: '네트워크 성능 — Route 53·CloudFront·Global Accelerator·로드밸런서',
      domain: 3,
      mdAsset: 'assets/content/saa/saa-t3-7.md',
      questionsAsset: 'assets/content/saa/saa-t3-7.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '64aca139',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t3-8',
      title: '하이브리드 네트워크 — VPC 심화·VPN·Direct Connect·PrivateLink',
      domain: 3,
      mdAsset: 'assets/content/saa/saa-t3-8.md',
      questionsAsset: 'assets/content/saa/saa-t3-8.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '19402f50',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t3-9',
      title: '데이터 수집·변환·분석 — Kinesis·Glue·Athena·EMR·Lake Formation',
      domain: 3,
      mdAsset: 'assets/content/saa/saa-t3-9.md',
      questionsAsset: 'assets/content/saa/saa-t3-9.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: '0374ca20',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t4-1',
      title: '비용 최적화 스토리지 — S3 티어링·EBS 선택·수명주기·전송 비용',
      domain: 4,
      mdAsset: 'assets/content/saa/saa-t4-1.md',
      questionsAsset: 'assets/content/saa/saa-t4-1.questions.json',
      questionCount: 15,
      audioApproved: true,
      audioSha8: 'c8e695f0',
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t4-2',
      title: '비용 최적화 컴퓨팅 — Savings Plans·RI·Spot·오토스케일링·rightsizing',
      domain: 4,
      mdAsset: 'assets/content/saa/saa-t4-2.md',
      questionsAsset: 'assets/content/saa/saa-t4-2.questions.json',
      questionCount: 15,
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t4-3',
      title: '비용 최적화 데이터베이스 — DB 서비스 선택·용량 계획·서버리스 옵션',
      domain: 4,
      mdAsset: 'assets/content/saa/saa-t4-3.md',
      questionsAsset: 'assets/content/saa/saa-t4-3.questions.json',
      questionCount: 15,
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t4-4',
      title: '비용 최적화 네트워크 — NAT 전략·전송 비용·CDN·피어링·PrivateLink',
      domain: 4,
      mdAsset: 'assets/content/saa/saa-t4-4.md',
      questionsAsset: 'assets/content/saa/saa-t4-4.questions.json',
      questionCount: 15,
    ),
    ContentEntry(
      certCode: 'SAA-C03',
      taskId: 'saa-t4-5',
      title: '비용 관리 도구 — Cost Explorer·Budgets·CUR·태그·Well-Architected',
      domain: 4,
      mdAsset: 'assets/content/saa/saa-t4-5.md',
      questionsAsset: 'assets/content/saa/saa-t4-5.questions.json',
      questionCount: 15,
    ),
  ],
  'SOA-C03': [
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t1-1', title: 'CloudWatch 지표·경보·대시보드', domain: 1, mdAsset: 'assets/content/soa/soa-t1-1.md', questionsAsset: 'assets/content/soa/soa-t1-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t1-2', title: 'CloudWatch Logs·Logs Insights·구독 필터·에이전트', domain: 1, mdAsset: 'assets/content/soa/soa-t1-2.md', questionsAsset: 'assets/content/soa/soa-t1-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t1-3', title: 'CloudTrail·EventBridge·X-Ray (감사·이벤트·추적)', domain: 1, mdAsset: 'assets/content/soa/soa-t1-3.md', questionsAsset: 'assets/content/soa/soa-t1-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t1-4', title: '가용성 지표 기반 문제 식별·해결 (Health Dashboard)', domain: 1, mdAsset: 'assets/content/soa/soa-t1-4.md', questionsAsset: 'assets/content/soa/soa-t1-4.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t1-5', title: '컴퓨팅·스토리지·DB 성능 최적화 (EC2·EBS·RDS·ElastiCache)', domain: 1, mdAsset: 'assets/content/soa/soa-t1-5.md', questionsAsset: 'assets/content/soa/soa-t1-5.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t2-1', title: 'Auto Scaling·ELB로 확장성·탄력성 구현', domain: 2, mdAsset: 'assets/content/soa/soa-t2-1.md', questionsAsset: 'assets/content/soa/soa-t2-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t2-2', title: 'Multi-AZ·고가용성·복원력 설계', domain: 2, mdAsset: 'assets/content/soa/soa-t2-2.md', questionsAsset: 'assets/content/soa/soa-t2-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t2-3', title: '백업·복원 전략 (AWS Backup·스냅샷·수명주기)', domain: 2, mdAsset: 'assets/content/soa/soa-t2-3.md', questionsAsset: 'assets/content/soa/soa-t2-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t2-4', title: 'DR·데이터 복원력 (RTO/RPO·S3 복제)', domain: 2, mdAsset: 'assets/content/soa/soa-t2-4.md', questionsAsset: 'assets/content/soa/soa-t2-4.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t3-1', title: 'CloudFormation 프로비저닝 (템플릿·스택·StackSets·드리프트)', domain: 3, mdAsset: 'assets/content/soa/soa-t3-1.md', questionsAsset: 'assets/content/soa/soa-t3-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t3-2', title: 'AMI·리소스 배포·유지 관리·패치 전략', domain: 3, mdAsset: 'assets/content/soa/soa-t3-2.md', questionsAsset: 'assets/content/soa/soa-t3-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t3-3', title: 'Systems Manager 운영 자동화 (Run Command·Patch·State Manager·Parameter Store)', domain: 3, mdAsset: 'assets/content/soa/soa-t3-3.md', questionsAsset: 'assets/content/soa/soa-t3-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t3-4', title: '자동화 패턴 (EventBridge·Lambda·자동 복구)', domain: 3, mdAsset: 'assets/content/soa/soa-t3-4.md', questionsAsset: 'assets/content/soa/soa-t3-4.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t4-1', title: 'IAM·계정 보안 운영 (정책·역할·MFA·자격증명 보고서)', domain: 4, mdAsset: 'assets/content/soa/soa-t4-1.md', questionsAsset: 'assets/content/soa/soa-t4-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t4-2', title: '규정 준수·거버넌스 (Config·Security Hub·GuardDuty·Inspector)', domain: 4, mdAsset: 'assets/content/soa/soa-t4-2.md', questionsAsset: 'assets/content/soa/soa-t4-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t4-3', title: '데이터·인프라 보호 (KMS·암호화·Secrets Manager·ACM)', domain: 4, mdAsset: 'assets/content/soa/soa-t4-3.md', questionsAsset: 'assets/content/soa/soa-t4-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t5-1', title: 'VPC 네트워킹 구현 (서브넷·라우팅·SG·NACL·NAT)', domain: 5, mdAsset: 'assets/content/soa/soa-t5-1.md', questionsAsset: 'assets/content/soa/soa-t5-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t5-2', title: '하이브리드·연결 (피어링·TGW·VPN·Direct Connect·엔드포인트)', domain: 5, mdAsset: 'assets/content/soa/soa-t5-2.md', questionsAsset: 'assets/content/soa/soa-t5-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t5-3', title: 'Route 53 DNS·CloudFront 콘텐츠 전송', domain: 5, mdAsset: 'assets/content/soa/soa-t5-3.md', questionsAsset: 'assets/content/soa/soa-t5-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SOA-C03', taskId: 'soa-t5-4', title: '네트워크 문제 해결 (Flow Logs·Reachability Analyzer)', domain: 5, mdAsset: 'assets/content/soa/soa-t5-4.md', questionsAsset: 'assets/content/soa/soa-t5-4.questions.json', questionCount: 15),
  ],
  // DEA-C01: 도메인 1(데이터 수집 및 변환, 34%)·도메인 2(데이터 스토어 관리, 26%)·
  // 도메인 3(데이터 운영 및 지원, 22%)·도메인 4(데이터 보안 및 거버넌스, 18%)를
  // 배치별로 누적 등록한다.
  // 문항은 사람 검수 전 드래프트(verified:false)라 questionCount는 0이다.
  'DEA-C01': [
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t1-1', title: '데이터 수집 수행 (스트리밍·배치·트리거)', domain: 1, mdAsset: 'assets/content/dea/dea-t1-1.md', questionsAsset: 'assets/content/dea/dea-t1-1.questions.json', questionCount: 16),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t1-2', title: '데이터 변환 및 처리 (엔진 선택·비용·형식)', domain: 1, mdAsset: 'assets/content/dea/dea-t1-2.md', questionsAsset: 'assets/content/dea/dea-t1-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t1-3', title: '데이터 파이프라인 오케스트레이션 (워크플로·복원력·알림)', domain: 1, mdAsset: 'assets/content/dea/dea-t1-3.md', questionsAsset: 'assets/content/dea/dea-t1-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t1-4', title: '프로그래밍 개념 (코드 최적화·Lambda·IaC·CI/CD)', domain: 1, mdAsset: 'assets/content/dea/dea-t1-4.md', questionsAsset: 'assets/content/dea/dea-t1-4.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t2-1', title: '데이터 스토어 선택 (분석·NoSQL·스트림·벡터·잠금)', domain: 2, mdAsset: 'assets/content/dea/dea-t2-1.md', questionsAsset: 'assets/content/dea/dea-t2-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t2-2', title: '데이터 카탈로그 시스템 (Glue Data Catalog·크롤러·파티션·SageMaker Catalog)', domain: 2, mdAsset: 'assets/content/dea/dea-t2-2.md', questionsAsset: 'assets/content/dea/dea-t2-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t2-3', title: '데이터 수명 주기 관리 (COPY/UNLOAD·S3 수명 주기·보존·복원성)', domain: 2, mdAsset: 'assets/content/dea/dea-t2-3.md', questionsAsset: 'assets/content/dea/dea-t2-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t2-4', title: '데이터 모델·스키마 진화 설계 (테이블 설계·스키마 변환·계보·벡터화)', domain: 2, mdAsset: 'assets/content/dea/dea-t2-4.md', questionsAsset: 'assets/content/dea/dea-t2-4.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t3-1', title: '데이터 처리 자동화 (MWAA·Step Functions·SDK·Lambda·EventBridge)', domain: 3, mdAsset: 'assets/content/dea/dea-t3-1.md', questionsAsset: 'assets/content/dea/dea-t3-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t3-2', title: '데이터 분석 (시각화·정리·뷰·Spark 노트북·SQL 집계)', domain: 3, mdAsset: 'assets/content/dea/dea-t3-2.md', questionsAsset: 'assets/content/dea/dea-t3-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t3-3', title: '파이프라인 유지 관리·모니터링 (로그·알림·성능·CloudTrail)', domain: 3, mdAsset: 'assets/content/dea/dea-t3-3.md', questionsAsset: 'assets/content/dea/dea-t3-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t3-4', title: '데이터 품질 보장 (Glue DQ·DataBrew 규칙·샘플링·스큐)', domain: 3, mdAsset: 'assets/content/dea/dea-t3-4.md', questionsAsset: 'assets/content/dea/dea-t3-4.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t4-1', title: '인증 메커니즘 적용 (보안 그룹·IAM 역할·VPC 엔드포인트·Secrets Manager)', domain: 4, mdAsset: 'assets/content/dea/dea-t4-1.md', questionsAsset: 'assets/content/dea/dea-t4-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t4-2', title: '권한 부여 메커니즘 적용 (사용자 지정 정책·Lake Formation·RBAC/ABAC·최소 권한)', domain: 4, mdAsset: 'assets/content/dea/dea-t4-2.md', questionsAsset: 'assets/content/dea/dea-t4-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t4-3', title: '데이터 암호화·마스킹 보장 (DDM·KMS·S3 SSE·교차 계정·전송 중/전)', domain: 4, mdAsset: 'assets/content/dea/dea-t4-3.md', questionsAsset: 'assets/content/dea/dea-t4-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t4-4', title: '감사용 로그 준비 (CloudTrail·CloudWatch Logs·Lake·로그 분석)', domain: 4, mdAsset: 'assets/content/dea/dea-t4-4.md', questionsAsset: 'assets/content/dea/dea-t4-4.questions.json', questionCount: 15),
    ContentEntry(certCode: 'DEA-C01', taskId: 'dea-t4-5', title: '데이터 프라이버시·거버넌스 (Redshift 공유·Macie·리전 통제·Config·주권)', domain: 4, mdAsset: 'assets/content/dea/dea-t4-5.md', questionsAsset: 'assets/content/dea/dea-t4-5.questions.json', questionCount: 15),
  ],
  // MLA-C01: 공식 Task 12개(4도메인 × 3)를 도메인 배치별로 누적 등록한다.
  // 도메인 1(ML을 위한 데이터 준비, 28%)·2(ML 모델 개발, 26%)·
  // 3(ML 워크플로의 배포 및 오케스트레이션, 22%)·4(모니터링·유지 관리·보안, 24%).
  // 문항은 사람 검수 전 드래프트(verified:false)라 questionCount는 0이다.
  'MLA-C01': [
    ContentEntry(certCode: 'MLA-C01', taskId: 'mla-t1-1', title: '데이터 수집·저장 (형식·스트리밍·스토리지·학습 입력 모드)', domain: 1, mdAsset: 'assets/content/mla/mla-t1-1.md', questionsAsset: 'assets/content/mla/mla-t1-1.questions.json', questionCount: 22),
    ContentEntry(certCode: 'MLA-C01', taskId: 'mla-t1-2', title: '데이터 변환·특성 추출 (정리·인코딩·도구 선택·Feature Store)', domain: 1, mdAsset: 'assets/content/mla/mla-t1-2.md', questionsAsset: 'assets/content/mla/mla-t1-2.questions.json', questionCount: 23),
    ContentEntry(certCode: 'MLA-C01', taskId: 'mla-t1-3', title: '데이터 무결성·편향 관리 (지표·불균형·암호화·민감정보·품질)', domain: 1, mdAsset: 'assets/content/mla/mla-t1-3.md', questionsAsset: 'assets/content/mla/mla-t1-3.questions.json', questionCount: 24),
    ContentEntry(certCode: 'MLA-C01', taskId: 'mla-t2-1', title: '모델링 접근 방식 선택 (선택 사다리·내장 알고리즘·AI 서비스·해석 가능성·비용)', domain: 2, mdAsset: 'assets/content/mla/mla-t2-1.md', questionsAsset: 'assets/content/mla/mla-t2-1.questions.json', questionCount: 23),
    ContentEntry(certCode: 'MLA-C01', taskId: 'mla-t2-2', title: '모델 훈련·개선 (분산·조기 중지·정규화·AMT·미세 조정·Model Registry)', domain: 2, mdAsset: 'assets/content/mla/mla-t2-2.md', questionsAsset: 'assets/content/mla/mla-t2-2.questions.json', questionCount: 28),
    ContentEntry(certCode: 'MLA-C01', taskId: 'mla-t2-3', title: '모델 성능 분석 (지표·기준선·수렴 진단·Clarify 편향·SHAP·섀도 테스트)', domain: 2, mdAsset: 'assets/content/mla/mla-t2-3.md', questionsAsset: 'assets/content/mla/mla-t2-3.questions.json', questionCount: 27),
    ContentEntry(certCode: 'MLA-C01', taskId: 'mla-t3-1', title: '배포 인프라 선택 (추론 옵션 4종·다중 모델·가드레일·컴퓨팅·컨테이너·엣지)', domain: 3, mdAsset: 'assets/content/mla/mla-t3-1.md', questionsAsset: 'assets/content/mla/mla-t3-1.questions.json', questionCount: 25),
    ContentEntry(certCode: 'MLA-C01', taskId: 'mla-t3-2', title: '인프라 생성·스크립팅 (오토 스케일링·용량 모델·IaC·컨테이너 운영·VPC)', domain: 3, mdAsset: 'assets/content/mla/mla-t3-2.md', questionsAsset: 'assets/content/mla/mla-t3-2.questions.json', questionCount: 23),
    ContentEntry(certCode: 'MLA-C01', taskId: 'mla-t3-3', title: 'CI/CD 파이프라인 설정 (CodePipeline·CodeBuild·CodeDeploy·SageMaker Pipelines·재훈련)', domain: 3, mdAsset: 'assets/content/mla/mla-t3-3.md', questionsAsset: 'assets/content/mla/mla-t3-3.questions.json', questionCount: 26),
    ContentEntry(certCode: 'MLA-C01', taskId: 'mla-t4-1', title: '모델 추론 모니터링 (드리프트·Model Monitor·CloudWatch·EventBridge·A/B)', domain: 4, mdAsset: 'assets/content/mla/mla-t4-1.md', questionsAsset: 'assets/content/mla/mla-t4-1.questions.json', questionCount: 30),
    ContentEntry(certCode: 'MLA-C01', taskId: 'mla-t4-2', title: '인프라·비용 모니터링과 최적화 (지연 분해·CloudTrail·적정 규모·구매 옵션·태깅)', domain: 4, mdAsset: 'assets/content/mla/mla-t4-2.md', questionsAsset: 'assets/content/mla/mla-t4-2.questions.json', questionCount: 35),
    ContentEntry(certCode: 'MLA-C01', taskId: 'mla-t4-3', title: 'AWS 리소스 보호 (실행 역할·조건 키 가드레일·네트워크 격리·CI/CD 보안·감사)', domain: 4, mdAsset: 'assets/content/mla/mla-t4-3.md', questionsAsset: 'assets/content/mla/mla-t4-3.questions.json', questionCount: 35),
  ],
  // AIF-C01: 공식 Task 14개(5도메인)를 도메인 배치별로 누적 등록한다.
  // 도메인 1(AI 및 ML의 기초, 20%)·2(GenAI의 기초, 24%)·3(파운데이션 모델의 적용, 28%)·
  // 4(책임 있는 AI에 대한 가이드라인, 14%)·5(AI 솔루션의 보안·규정 준수·거버넌스, 14%).
  //
  // ⚠️ 이 자격증은 도메인이 **5개**다(SOA-C03과 같다). 4개를 전제하는 코드·가드·
  // 배분을 쓰면 도메인 5가 조용히 빠진다.
  //
  // ⚠️ 문항은 아직 저작 전이라 `questionsAsset`이 가리키는 파일이 **없다**.
  // questionCount 0이면 `hasQuestions`가 false라 로더가 긁지 않고,
  // content_index_test의 동적 불변식도 `existsSync`로 처리해 통과한다
  // (MLA·DEA가 같은 순서로 들어왔다). 문항 배치에서 파일과 수를 함께 채운다.
  //
  // 저작 결정·가이드 실측의 정본은 docs/content-research/AIF-C01/ 이다.
  'AIF-C01': [
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t1-1', title: '기본 AI 개념과 용어 (용어·계층·추론 유형·데이터 유형·학습 유형)', domain: 1, mdAsset: 'assets/content/aif/aif-t1-1.md', questionsAsset: 'assets/content/aif/aif-t1-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t1-2', title: 'AI의 실제 사용 사례 (가치·부적합·기법 선택·응용·관리형 서비스·FM 대 기존 ML)', domain: 1, mdAsset: 'assets/content/aif/aif-t1-2.md', questionsAsset: 'assets/content/aif/aif-t1-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t1-3', title: 'ML 개발 수명 주기 (파이프라인 단계·모델 소스·프로덕션 사용·서비스 매핑·MLOps·지표)', domain: 1, mdAsset: 'assets/content/aif/aif-t1-3.md', questionsAsset: 'assets/content/aif/aif-t1-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t2-1', title: '생성형 AI의 기본 개념 (용어·사용 사례·FM 수명 주기·토큰 요금·컨텍스트 엔지니어링·에이전틱 AI)', domain: 2, mdAsset: 'assets/content/aif/aif-t2-1.md', questionsAsset: 'assets/content/aif/aif-t2-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t2-2', title: 'GenAI의 기능과 한계 (장점·단점·모델 선택 요소·비즈니스 가치와 지표)', domain: 2, mdAsset: 'assets/content/aif/aif-t2-2.md', questionsAsset: 'assets/content/aif/aif-t2-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t2-3', title: 'GenAI 애플리케이션을 위한 AWS 인프라와 기술 (서비스 선택·이점·인프라 보증·비용 절충)', domain: 2, mdAsset: 'assets/content/aif/aif-t2-3.md', questionsAsset: 'assets/content/aif/aif-t2-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t3-1', title: 'FM 애플리케이션의 설계 고려 사항 (모델 선택 기준·추론 파라미터·RAG·벡터 저장소·사용자 지정 비용 절충·AI 에이전트)', domain: 3, mdAsset: 'assets/content/aif/aif-t3-1.md', questionsAsset: 'assets/content/aif/aif-t3-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t3-2', title: '효과적인 프롬프트 엔지니어링 기법 선택 (구성·기법 다섯·위험 넷·프롬프트 관리)', domain: 3, mdAsset: 'assets/content/aif/aif-t3-2.md', questionsAsset: 'assets/content/aif/aif-t3-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t3-3', title: 'FM의 훈련과 미세 조정 (훈련 4요소·미세 조정 방법·데이터 준비와 RLHF)', domain: 3, mdAsset: 'assets/content/aif/aif-t3-3.md', questionsAsset: 'assets/content/aif/aif-t3-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t3-4', title: 'FM 성능 평가 (평가 접근 방식·지표·애플리케이션 평가·비즈니스 목표 조정)', domain: 3, mdAsset: 'assets/content/aif/aif-t3-4.md', questionsAsset: 'assets/content/aif/aif-t3-4.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t4-1', title: '책임감 있는 AI 시스템 개발 (특징·Guardrails·모델 선택·법적 위험·데이터세트·편향과 변동·감지 도구)', domain: 4, mdAsset: 'assets/content/aif/aif-t4-1.md', questionsAsset: 'assets/content/aif/aif-t4-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t4-2', title: '투명성과 설명 가능성 (불투명한 모델과의 차이·식별 도구·안전성 절충·인간 중심 설계)', domain: 4, mdAsset: 'assets/content/aif/aif-t4-2.md', questionsAsset: 'assets/content/aif/aif-t4-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t5-1', title: 'AI 시스템 보안 (보안 서비스·출처 문서화·보안 데이터 엔지니어링·프라이버시·할루시네이션 접지)', domain: 5, mdAsset: 'assets/content/aif/aif-t5-1.md', questionsAsset: 'assets/content/aif/aif-t5-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIF-C01', taskId: 'aif-t5-2', title: 'AI 거버넌스와 규정 준수 (지원 서비스·데이터 거버넌스 전략·거버넌스 프로토콜)', domain: 5, mdAsset: 'assets/content/aif/aif-t5-2.md', questionsAsset: 'assets/content/aif/aif-t5-2.questions.json', questionCount: 15),
  ],

  // SCS-C03 — 2026-11-09 도메인 1~6 배치(공식 Task 16개 **전부**).
  //
  // ⚠️ 이 자격증은 도메인이 **6개**다 — 이 레포에서 처음이다(다른 자격증은 4개,
  // SOA·AIF가 5개). 4개나 5개를 전제하는 코드·가드·배분을 쓰면 뒤 도메인이
  // 조용히 빠진다.
  //
  // ⚠️ 문항은 아직 저작 전이라 `questionsAsset`이 가리키는 파일이 **없다**.
  // questionCount 0이면 `hasQuestions`가 false라 로더가 긁지 않고,
  // content_index_test의 동적 불변식도 `existsSync`로 처리해 통과한다
  // (MLA·DEA·AIF가 같은 순서로 들어왔다). 문항 배치에서 파일과 수를 함께 채운다.
  //
  // 저작 결정·가이드 실측의 정본은 docs/content-research/SCS-C03/ 이고,
  // 도메인 1의 서비스 경계는 같은 폴더 `93-detection-pipeline-boundaries.md`다.
  'SCS-C03': [
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t1-1', title: '모니터링 및 경보 솔루션 설계 (요구 사항·상태 확인·이벤트 집계·탐지 서비스·평가 자동화)', domain: 1, mdAsset: 'assets/content/scs/scs-t1-1.md', questionsAsset: 'assets/content/scs/scs-t1-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t1-2', title: '로깅 솔루션 설계 (소스 파악·조직 추적·데이터 레이크·로그 분석·정규화·네트워크 로그)', domain: 1, mdAsset: 'assets/content/scs/scs-t1-2.md', questionsAsset: 'assets/content/scs/scs-t1-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t1-3', title: '모니터링·로깅·경보 문제 해결 (리소스 기능·권한·구성 분석과 잘못된 구성 교정)', domain: 1, mdAsset: 'assets/content/scs/scs-t1-3.md', questionsAsset: 'assets/content/scs/scs-t1-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t2-1', title: '인시던트 대응 계획 설계와 테스트 (런북·사전 구성·혼돈 실험·자동 해결)', domain: 2, mdAsset: 'assets/content/scs/scs-t2-1.md', questionsAsset: 'assets/content/scs/scs-t2-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t2-2', title: '보안 이벤트에 대응 (아티팩트 캡처·검색과 상관·범위 평가·격리와 복구·근본 원인)', domain: 2, mdAsset: 'assets/content/scs/scs-t2-2.md', questionsAsset: 'assets/content/scs/scs-t2-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t3-1', title: '네트워크 엣지 보안 (전략 선택·엣지 보호 구현·지리와 속도 제한·타사 통합)', domain: 3, mdAsset: 'assets/content/scs/scs-t3-1.md', questionsAsset: 'assets/content/scs/scs-t3-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t3-2', title: '컴퓨팅 워크로드 보안 (이미지 강화·워크로드 승인·취약성 스캔·패치·관리 액세스·파이프라인·생성형 AI 가드레일)', domain: 3, mdAsset: 'assets/content/scs/scs-t3-2.md', questionsAsset: 'assets/content/scs/scs-t3-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t3-3', title: '네트워크 보안 제어 (허용과 차단·하이브리드 보안 연결·Verified Access·세분화·불필요한 액세스 식별)', domain: 3, mdAsset: 'assets/content/scs/scs-t3-3.md', questionsAsset: 'assets/content/scs/scs-t3-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t4-1', title: '인증 전략 (ID 솔루션 설계·임시 자격 증명 발급·인증 문제 해결)', domain: 4, mdAsset: 'assets/content/scs/scs-t4-1.md', questionsAsset: 'assets/content/scs/scs-t4-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t4-2', title: '권한 부여 전략 (제어 설계·ABAC와 RBAC·최소 권한·실패 분석·의도하지 않은 권한)', domain: 4, mdAsset: 'assets/content/scs/scs-t4-2.md', questionsAsset: 'assets/content/scs/scs-t4-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t5-1', title: '전송 중인 데이터 (암호화 강제·비공개 액세스·리소스 간 암호화)', domain: 5, mdAsset: 'assets/content/scs/scs-t5-1.md', questionsAsset: 'assets/content/scs/scs-t5-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t5-2', title: '저장 데이터 (암호화 선택·무결성·수명 주기와 보존·복제와 백업)', domain: 5, mdAsset: 'assets/content/scs/scs-t5-2.md', questionsAsset: 'assets/content/scs/scs-t5-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t5-3', title: '기밀 데이터와 키 자료 (보안 암호·가져온 키·회전·마스킹·다중 리전 키와 인증서)', domain: 5, mdAsset: 'assets/content/scs/scs-t5-3.md', questionsAsset: 'assets/content/scs/scs-t5-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t6-1', title: '계정의 중앙 배포와 관리 (조직·Control Tower·조직 정책·위임 관리자·루트 자격 증명)', domain: 6, mdAsset: 'assets/content/scs/scs-t6-1.md', questionsAsset: 'assets/content/scs/scs-t6-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t6-2', title: '일관된 배포와 공유 (StackSets·Guard·cfn-lint·태그 정책·Firewall Manager·RAM)', domain: 6, mdAsset: 'assets/content/scs/scs-t6-2.md', questionsAsset: 'assets/content/scs/scs-t6-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'SCS-C03', taskId: 'scs-t6-3', title: '규정 준수 평가 (Config 규칙·준수 팩·애그리게이터·Security Hub CSPM·증거 수집)', domain: 6, mdAsset: 'assets/content/scs/scs-t6-3.md', questionsAsset: 'assets/content/scs/scs-t6-3.questions.json', questionCount: 15),
  ],
  // AIP-C01 (Generative AI Developer – Professional) — 2026-11-14 도메인 1 전체(작업 1.1~1.6) +
  // 🏁 도메인 2 전체(작업 2.1~2.5, 세 배치 — 배치 1은 깊이 노트 `94` 축) +
  // 🏁 도메인 3 전체(작업 3.1~3.4, 두 배치 — 배치 1 「막는 통제」·배치 2 「증명하는 통제」) +
  // 🏁 도메인 4 전체(작업 4.1~4.3, 두 배치 — 배치 1은 미측정이라 새로 재고, 배치 2는 깊이 노트 `93` 축) +
  // 🏁 도메인 5 전체(작업 5.1·5.2, 한 배치 — 깊이 노트 `93` 축이고 둘이 평가 기계·테스트 계층을 양쪽에서 인용한다).
  //
  // 🏁 **이로써 AIP-C01 공식 Task 20개 전부 저작**이다(도메인별 6·5·4·3·2).
  // 남은 것은 Phase 4 문항 저작(20 Task × 15 = 300문항)이고 게이트는 7 Task 105문항이면 열린다.
  // ⚠️⚠️ **등재는 세 곳을 함께 늘리는 일이다** — 여기 · `pubspec.yaml`의
  // `assets/content/<cert>/` 선언 · `test/aip_doc_format_test.dart`의 `aipTaskIds`.
  // 2026-11-14 배치 1이 pubspec 선언을 빠뜨려 **라이브에서 문서 3편이 404**였고
  // 그때 전 테스트가 초록이었다(가드는 파일 시스템을 읽고 번들은 pubspec이 정한다).
  // 지금은 `content_index_test`의 「등재 ↔ 선언」 가드가 그 짝을 기계로 묶는다.
  //
  // ⚠️ 문항은 아직 저작 전이라 `questionsAsset`이 가리키는 파일이 **없다**.
  // questionCount 0이면 `hasQuestions`가 false라 로더가 긁지 않고,
  // content_index_test의 동적 불변식도 `existsSync`로 처리해 통과한다
  // (MLA·DEA·AIF·SCS가 같은 순서로 들어왔다). 문항 배치에서 파일과 수를 함께 채운다.
  //
  // ⚠️⚠️ 이 자격증만 연습 세트가 **75문항**(나머지 일곱은 65)이라 readiness 배분이
  // **23·20·15·9·8**이다 — 위 `kExamReadinessRequirements`의 AIP 항목 주석을 보라.
  //
  // 저작 결정·가이드 실측의 정본은 docs/content-research/AIP-C01/ 8편이고,
  // 깊이 노트는 `95`(RAG·벡터)·`94`(에이전틱·MCP·도구)·`93`(평가·관찰성)이다.
  'AIP-C01': [
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t1-1', title: '요구 사항 분석과 GenAI 솔루션 설계 (아키텍처 설계·개념 증명·표준화된 구성 요소)', domain: 1, mdAsset: 'assets/content/aip/aip-t1-1.md', questionsAsset: 'assets/content/aip/aip-t1-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t1-2', title: 'FM 선택 및 구성 (평가와 선택·동적 전환·복원력·사용자 지정 배포와 수명 주기)', domain: 1, mdAsset: 'assets/content/aip/aip-t1-2.md', questionsAsset: 'assets/content/aip/aip-t1-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t1-3', title: '데이터 검증과 처리 파이프라인 (품질 규칙·멀티모달 처리·입력 형식·입력 품질 개선)', domain: 1, mdAsset: 'assets/content/aip/aip-t1-3.md', questionsAsset: 'assets/content/aip/aip-t1-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t1-4', title: '벡터 저장소 솔루션 설계와 구현 (아키텍처·메타데이터·대규모 성능·통합·데이터 유지 관리)', domain: 1, mdAsset: 'assets/content/aip/aip-t1-4.md', questionsAsset: 'assets/content/aip/aip-t1-4.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t1-5', title: 'FM 증강을 위한 검색 메커니즘 설계 (청킹·임베딩·벡터 검색·하이브리드와 리랭킹·쿼리 처리·액세스)', domain: 1, mdAsset: 'assets/content/aip/aip-t1-5.md', questionsAsset: 'assets/content/aip/aip-t1-5.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t1-6', title: '프롬프트 엔지니어링 전략과 거버넌스 (지침 프레임워크·대화 컨텍스트·버전과 감사·품질 보증·반복 개선·프롬프트 체인)', domain: 1, mdAsset: 'assets/content/aip/aip-t1-6.md', questionsAsset: 'assets/content/aip/aip-t1-6.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t2-1', title: '에이전틱 AI 솔루션과 도구 통합 (메모리와 상태·구조화된 추론·제어된 동작·모델 조정·인간 증강·도구 통합·MCP 서버)', domain: 2, mdAsset: 'assets/content/aip/aip-t2-1.md', questionsAsset: 'assets/content/aip/aip-t2-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t2-2', title: '모델 배포 전략 (배포 경로 선택·LLM 고유의 배포 문제·성능과 리소스의 균형)', domain: 2, mdAsset: 'assets/content/aip/aip-t2-2.md', questionsAsset: 'assets/content/aip/aip-t2-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t2-3', title: '엔터프라이즈 통합 아키텍처 (연결 솔루션·기존 앱 개선·보안 액세스·환경 간 배포·CI/CD와 GenAI 게이트웨이)', domain: 2, mdAsset: 'assets/content/aip/aip-t2-3.md', questionsAsset: 'assets/content/aip/aip-t2-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t2-4', title: 'FM API 통합 (동기와 비동기·요청 검증·스트리밍과 WebSocket·복원력·모델 라우팅)', domain: 2, mdAsset: 'assets/content/aip/aip-t2-4.md', questionsAsset: 'assets/content/aip/aip-t2-4.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t2-5', title: '애플리케이션 통합 패턴과 개발 도구 (API 인터페이스·접근 가능한 UI·비즈니스 시스템·개발자 생산성·오케스트레이션·문제 해결)', domain: 2, mdAsset: 'assets/content/aip/aip-t2-5.md', questionsAsset: 'assets/content/aip/aip-t2-5.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t3-1', title: '입력과 출력 안전 제어 (콘텐츠 필터·거부 주제·문맥 근거 확인·구조화된 출력·심층 방어·적대적 입력 탐지)', domain: 3, mdAsset: 'assets/content/aip/aip-t3-1.md', questionsAsset: 'assets/content/aip/aip-t3-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t3-2', title: '데이터 보안과 개인 정보 보호 제어 (네트워크 격리·세분화된 액세스·데이터 보존·PII 탐지·마스킹과 익명화)', domain: 3, mdAsset: 'assets/content/aip/aip-t3-2.md', questionsAsset: 'assets/content/aip/aip-t3-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t3-3', title: 'AI 거버넌스와 규정 준수 메커니즘 (모델 카드·데이터 계보·조직 정책·지속적 모니터링)', domain: 3, mdAsset: 'assets/content/aip/aip-t3-3.md', questionsAsset: 'assets/content/aip/aip-t3-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t3-4', title: '책임 있는 AI 원칙 구현 (투명성·추론 추적·공정성 평가·정책 준수)', domain: 3, mdAsset: 'assets/content/aip/aip-t3-4.md', questionsAsset: 'assets/content/aip/aip-t3-4.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t4-1', title: '비용 최적화와 리소스 효율성 (토큰 효율성·모델 선택·처리량·지능형 캐싱)', domain: 4, mdAsset: 'assets/content/aip/aip-t4-1.md', questionsAsset: 'assets/content/aip/aip-t4-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t4-2', title: '애플리케이션 성능 최적화 (지연 절충·검색 성능·처리량·파라미터·오토 스케일링·프로파일링)', domain: 4, mdAsset: 'assets/content/aip/aip-t4-2.md', questionsAsset: 'assets/content/aip/aip-t4-2.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t4-3', title: 'GenAI 모니터링 시스템 (관찰성 세 계층·이상 탐지·감사·도구·벡터 저장소 운영·실패 모드)', domain: 4, mdAsset: 'assets/content/aip/aip-t4-3.md', questionsAsset: 'assets/content/aip/aip-t4-3.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t5-1', title: 'GenAI 평가 시스템 (품질 지표·모델 평가·사람 평가·품질 게이트·RAG·검색·에이전트·보고·배포 검증)', domain: 5, mdAsset: 'assets/content/aip/aip-t5-1.md', questionsAsset: 'assets/content/aip/aip-t5-1.questions.json', questionCount: 15),
    ContentEntry(certCode: 'AIP-C01', taskId: 'aip-t5-2', title: 'GenAI 애플리케이션 문제 해결 (콘텐츠 처리·API 통합·프롬프트·검색 시스템·프롬프트 운영)', domain: 5, mdAsset: 'assets/content/aip/aip-t5-2.md', questionsAsset: 'assets/content/aip/aip-t5-2.questions.json', questionCount: 15),
  ],
  // DVA-C03: 2026-12-01 전환. 학습문서 12편만 등재했고 문항은 아직 없다.
  // 조사·저작 결정의 정본은 docs/content-research/DVA-C03/ 이다.
  'DVA-C03': [
    ContentEntry(certCode: 'DVA-C03', taskId: 'dva-t1-1', title: 'AWS에서 호스팅하는 애플리케이션 코드 개발 (결합도·통신·복원력·API·SDK·스트리밍·AI)', domain: 1, mdAsset: 'assets/content/dva/dva-t1-1.md', questionsAsset: 'assets/content/dva/dva-t1-1.questions.json', questionCount: 0),
    ContentEntry(certCode: 'DVA-C03', taskId: 'dva-t1-2', title: 'AWS Lambda용 코드 개발 (VPC 접근·구성 파라미터·수명 주기·통합)', domain: 1, mdAsset: 'assets/content/dva/dva-t1-2.md', questionsAsset: 'assets/content/dva/dva-t1-2.questions.json', questionCount: 0),
    ContentEntry(certCode: 'DVA-C03', taskId: 'dva-t1-3', title: '애플리케이션 개발 중 데이터 스토어 사용 (수명 주기·선택·캐싱·DynamoDB)', domain: 1, mdAsset: 'assets/content/dva/dva-t1-3.md', questionsAsset: 'assets/content/dva/dva-t1-3.questions.json', questionCount: 0),
    ContentEntry(certCode: 'DVA-C03', taskId: 'dva-t2-1', title: '인증·권한 부여 메커니즘 구현 (Cognito·토큰·사전 서명 URL·SigV4·IAM 역할)', domain: 2, mdAsset: 'assets/content/dva/dva-t2-1.md', questionsAsset: 'assets/content/dva/dva-t2-1.questions.json', questionCount: 0),
    ContentEntry(certCode: 'DVA-C03', taskId: 'dva-t2-2', title: '암호화 구현과 민감 데이터 관리 (KMS·ACM·클라이언트 측·마스킹·시크릿)', domain: 2, mdAsset: 'assets/content/dva/dva-t2-2.md', questionsAsset: 'assets/content/dva/dva-t2-2.questions.json', questionCount: 0),
    ContentEntry(certCode: 'DVA-C03', taskId: 'dva-t2-3', title: 'AI 서비스 통합의 보안 위험 완화 (모델 접근·사설 연결·Guardrails·에이전트·로그)', domain: 2, mdAsset: 'assets/content/dva/dva-t2-3.md', questionsAsset: 'assets/content/dva/dva-t2-3.questions.json', questionCount: 0),
    ContentEntry(certCode: 'DVA-C03', taskId: 'dva-t3-1', title: '배포 아티팩트 준비 (패키지·Dockerfile·ECR·환경별 구성·API Gateway 스테이지)', domain: 3, mdAsset: 'assets/content/dva/dva-t3-1.md', questionsAsset: 'assets/content/dva/dva-t3-1.questions.json', questionCount: 0),
    ContentEntry(certCode: 'DVA-C03', taskId: 'dva-t3-2', title: '테스트 구현·자동화 (클라우드 테스트·모의·테스트 이벤트·환경·AI 테스트)', domain: 3, mdAsset: 'assets/content/dva/dva-t3-2.md', questionsAsset: 'assets/content/dva/dva-t3-2.questions.json', questionCount: 0),
    ContentEntry(certCode: 'DVA-C03', taskId: 'dva-t3-3', title: 'CI/CD로 코드 배포 (패키징·컨테이너·IaC·CodeDeploy·CodePipeline·전략·롤백)', domain: 3, mdAsset: 'assets/content/dva/dva-t3-3.md', questionsAsset: 'assets/content/dva/dva-t3-3.questions.json', questionCount: 0),
    ContentEntry(certCode: 'DVA-C03', taskId: 'dva-t4-1', title: '근본 원인 분석 지원 (디버깅·지표/로그/추적 해석·로그 쿼리·배포 실패 로그·AI 조사)', domain: 4, mdAsset: 'assets/content/dva/dva-t4-1.md', questionsAsset: 'assets/content/dva/dva-t4-1.questions.json', questionCount: 0),
    ContentEntry(certCode: 'DVA-C03', taskId: 'dva-t4-2', title: '로깅·모니터링·관찰성 모범 사례 (구조화 로깅·사용자 지정 지표·알림·추적·워크로드 상태)', domain: 4, mdAsset: 'assets/content/dva/dva-t4-2.md', questionsAsset: 'assets/content/dva/dva-t4-2.questions.json', questionCount: 0),
    ContentEntry(certCode: 'DVA-C03', taskId: 'dva-t4-3', title: '애플리케이션 최적화 (동시성·메모리/컴퓨팅·메시징·캐싱·병목 탐지·AI 최적화)', domain: 4, mdAsset: 'assets/content/dva/dva-t4-3.md', questionsAsset: 'assets/content/dva/dva-t4-3.questions.json', questionCount: 0),
  ],
};

/// 테스트 전용 콘텐츠 인덱스 덮어쓰기(자격증별). 앱 경로에서는 항상 null이다.
///
/// ## 왜 있는가
///
/// 잠금 화면·"준비 중" 라벨·약점 모의고사 잠금 같은 **게이트 미달 동작**을
/// 검증하는 테스트가 "지금 잠겨 있는 자격증"을 표본으로 써 왔다. 그 표본은
/// 사람이 문항을 flip해 게이트를 열 때마다 깨져서 SAA(2026-10-28) →
/// MLA(2026-10-29) → DEA로 두 번 이사했고, 콘텐츠 있는 5종(CLF·SAA·SOA·DEA·MLA)이
/// 전부 개방되면 **옮길 자격증이 남지 않는다**(HANDOFF.md §0-2026-10-29 교훈 2).
/// 제품 동작은 어느 자격증이 검수를 통과했는지와 무관해야 하므로, 테스트가
/// "콘텐츠 인덱스가 이렇게 말한다면"을 직접 주입한다.
///
/// `contentFor`가 유일한 조회 지점이라 이 한 곳만 덮어쓰면 그 아래의
/// `certHasContent`·`certContentSummary`·`certHasVerifiedQuestions`·
/// `examWeightedCapacityStatus`·`certExamHasWeightedCapacity`와 그것을 읽는
/// 위젯 전부가 **같은 주입 상태**를 본다 — 위젯마다 주입구를 뚫지 않아도 된다.
///
/// ## 쓰는 법
///
/// 덮어쓰지 않은 자격증은 실제 인덱스를 그대로 본다(`{}`가 아니라 **빈 목록**을
/// 넣으면 그 자격증만 "콘텐츠 없음"이 된다). 누출되면 다른 테스트가 조용히
/// 틀린 상태를 보므로 **`tearDown`/`addTearDown`으로 반드시 null로 되돌린다.**
///
/// ```dart
/// debugContentIndexOverride = const {'CLF-C02': [ /* 합성 엔트리 */ ]};
/// addTearDown(() => debugContentIndexOverride = null);
/// ```
@visibleForTesting
Map<String, List<ContentEntry>>? debugContentIndexOverride;

List<ContentEntry> contentFor(String certCode) =>
    debugContentIndexOverride?[certCode] ?? kContentIndex[certCode] ?? const [];

/// 해당 자격증에 검증 콘텐츠(학습문서)가 존재하는가.
bool certHasContent(String certCode) => contentFor(certCode).isNotEmpty;

/// 청취 검수 승인(audioApproved) 오디오 강의가 있는 엔트리만 선언 순서로.
List<ContentEntry> approvedAudioEntries(String certCode) =>
    contentFor(certCode).where((e) => e.audioApproved).toList(growable: false);

/// 승인 오디오 강의를 1개 이상 가진 자격증 코드(kContentIndex 키 순서).
List<String> certsWithApprovedAudio() => kContentIndex.keys
    .where((code) => approvedAudioEntries(code).isNotEmpty)
    .toList(growable: false);

/// 랜딩 요약용: 학습문서 수 + 총 검증 문항 수.
({int docs, int questions}) certContentSummary(String certCode) {
  final entries = contentFor(certCode);
  var questions = 0;
  for (final e in entries) {
    questions += e.questionCount;
  }
  return (docs: entries.length, questions: questions);
}

/// 해당 자격증에 노출 가능한(verified) 문항이 1개 이상 있는가.
/// "학습문서만(문항 0)" 상태를 모의고사·리포트 노출에서 가르는 정적 판정.
bool certHasVerifiedQuestions(String certCode) =>
    certContentSummary(certCode).questions > 0;

ExamReadinessStatus examWeightedCapacityStatus(
  String certCode, {
  List<ContentEntry>? entries,
}) {
  final requirement = kExamReadinessRequirements[certCode];
  if (requirement == null) {
    return ExamReadinessStatus(
      certCode: certCode,
      hasPolicy: false,
      practiceQuestionCount: 0,
      requiredByDomain: const {},
      availableByDomain: const {},
      deficitByDomain: const {},
    );
  }

  final requiredByDomain = allocateByWeight(
    requirement.weightByDomain,
    requirement.practiceQuestionCount,
  );
  final availableByDomain = {
    for (final domain in requiredByDomain.keys) domain: 0,
  };
  for (final entry in entries ?? contentFor(certCode)) {
    if (availableByDomain.containsKey(entry.domain)) {
      availableByDomain[entry.domain] =
          availableByDomain[entry.domain]! + entry.questionCount;
    }
  }

  final deficitByDomain = <int, int>{};
  for (final entry in requiredByDomain.entries) {
    final available = availableByDomain[entry.key] ?? 0;
    if (available < entry.value) {
      deficitByDomain[entry.key] = entry.value - available;
    }
  }

  return ExamReadinessStatus(
    certCode: certCode,
    hasPolicy: true,
    practiceQuestionCount: requirement.practiceQuestionCount,
    requiredByDomain: Map.unmodifiable(requiredByDomain),
    availableByDomain: Map.unmodifiable(availableByDomain),
    deficitByDomain: Map.unmodifiable(deficitByDomain),
  );
}

/// 통합/약점 모의고사 공개 게이트: 공식 도메인 비중을 앱의 연습 세트에
/// 적용할 만큼 도메인별 검증 문항이 있어야 한다. 정책 없는 cert는 fail closed.
bool certExamHasWeightedCapacity(String certCode) =>
    examWeightedCapacityStatus(certCode).ready;

// 옛 공개 게이트 `examIsBalanced`/`certExamIsBalanced`("전 도메인에 검증 문항
// 1개 이상")는 2026-10-20에 제거했다. 2026-08-06 weighted capacity 게이트가
// 그 역할을 대신한 뒤로 lib 호출이 0이었고(테스트만 참조), 검수 루브릭이 그
// 함수를 공개 조건으로 적어 둔 탓에 "도메인 일괄 flip" 같은 틀린 절차가
// 문서에 남아 있었다. 편향 방지는 이제 도메인별 필요 수량이 담당한다 —
// `certExamHasWeightedCapacity`. 경위: HANDOFF.md §0-2026-10-20.

/// 'saa-t3-5' → '3.5'. 학습문서를 쪼갠 단위의 번호라 자격증 접두사는 화면에 내지 않는다.
String taskNumberLabel(String taskId) =>
    taskId.replaceFirst(RegExp(r'^[a-z]+-t'), '').replaceAll('-', '.');
