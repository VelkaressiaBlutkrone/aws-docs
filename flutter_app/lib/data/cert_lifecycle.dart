import 'package:flutter/foundation.dart';

/// 안내의 상태.
enum CertLifecyclePhase {
  /// 마지막 응시일 전이거나 당일이다.
  upcoming,

  /// 공식이 확정한 마지막 응시일이 지났다.
  ended,
}

/// 시험 하나의 공식 수명 정보. 근거와 판정은
/// `docs/superpowers/specs/2026-11-22-cert-lifecycle-notice-design.md`.
class CertLifecycle {
  const CertLifecycle({
    required this.lastExamDate,
    required this.sourceUrl,
    this.successor,
  });

  final DateTime lastExamDate;
  final String sourceUrl;

  /// 후속 시험 코드. null 이면 은퇴다.
  final String? successor;
}

/// 화면에 보여 줄 안내.
class CertLifecycleNotice {
  const CertLifecycleNotice({
    required this.phase,
    required this.badge,
    required this.message,
    required this.sourceUrl,
  });

  final CertLifecyclePhase phase;
  final String badge;
  final String message;
  final String sourceUrl;
}

const _guides =
    'https://docs.aws.amazon.com/aws-certification/latest/examguides/aws-certification-exam-guides.html';

final Map<String, CertLifecycle> kCertLifecycles = {
  'SAP-C02': CertLifecycle(
    lastExamDate: DateTime(2026, 11, 16),
    successor: 'SAP-C03',
    sourceUrl: _guides,
  ),
  'ANS-C01': CertLifecycle(
    lastExamDate: DateTime(2026, 12, 31),
    sourceUrl:
        'https://aws.amazon.com/certification/certified-advanced-networking-specialty/',
  ),
  // 영문 인증 페이지 FAQ에서 C01의 마지막 응시일을 명시했다.
  // 후속 판 출시일과 기존 판 마지막 응시일을 구분한다.
  'MLA-C01': CertLifecycle(
    lastExamDate: DateTime(2027, 1, 13),
    successor: 'MLA-C02',
    sourceUrl:
        'https://aws.amazon.com/certification/certified-machine-learning-engineer-associate/',
  ),
};

/// 위젯이 읽는 현재 시각. 테스트만 바꾼다.
@visibleForTesting
DateTime Function() certLifecycleClock = DateTime.now;

String _fullDate(DateTime d) => '${d.year}년 ${d.month}월 ${d.day}일';

/// [code] 의 안내. 현행 시험이면 null 이다. 마지막 응시일은 당일까지 유효하다.
CertLifecycleNotice? certLifecycleNotice(String code, [DateTime? today]) {
  final life = kCertLifecycles[code];
  if (life == null) return null;
  final now = today ?? certLifecycleClock();
  final date = DateTime(now.year, now.month, now.day);
  final last = life.lastExamDate;
  final passed = date.isAfter(last);
  final day = _fullDate(last);
  final next = life.successor;

  const retained = '후속 시험은 없고, 은퇴 전에 취득한 자격은 표준 3년 동안 유지됩니다.';
  if (passed) {
    return CertLifecycleNotice(
      phase: CertLifecyclePhase.ended,
      badge: '응시 종료',
      message: next == null
          ? '$code 시험은 $day에 은퇴했습니다. $retained'
          : '$code 응시는 $day에 끝났습니다. 후속 시험은 $next이고, 이 페이지의 내용은 $code 기준입니다.',
      sourceUrl: life.sourceUrl,
    );
  }
  return CertLifecycleNotice(
    phase: CertLifecyclePhase.upcoming,
    badge: '${last.month}월 ${last.day}일까지 응시',
    message: next == null
        ? '$code의 마지막 응시일은 $day입니다. $retained'
        : 'AWS 영문 안내 기준 $code의 마지막 응시일은 $day입니다. 후속 시험은 $next입니다. 이 페이지의 자료는 $code 기준입니다.',
    sourceUrl: life.sourceUrl,
  );
}
