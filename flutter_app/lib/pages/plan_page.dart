import 'package:flutter/material.dart';

import '../data/history_store.dart';
import '../content/reset_dialog.dart';
import '../data/plan_progress_store.dart';
import '../data/study_plan_store.dart';
import '../models/certification.dart';
import '../models/study_plan.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import 'plan/plan_agenda.dart';
import 'plan/plan_create_form.dart';
import 'plan/plan_list_view.dart';

// 기존 import 경로 보존: planSummary/PlanSummary는 plan_page에서 계속 보인다.
export 'plan/plan_summary.dart' show PlanSummary, planSummary;

/// 학습 일정 화면(멀티 일정). 일정 목록 → 선택(어젠다) / 생성(자동·수동) / 삭제.
class PlanPage extends StatefulWidget {
  const PlanPage({super.key, required this.cert, this.backend});
  final Certification cert;
  final KvBackend? backend;

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  late final _store = StudyPlanStore(backend: widget.backend);
  late final _progress = PlanProgressStore(backend: widget.backend);
  late final _history = HistoryStore(backend: widget.backend);
  late List<StudyPlan> _plans;
  StudyPlan? _selected;
  bool _creating = false;
  late final String _today;

  @override
  void initState() {
    super.initState();
    _today = DateTime.now().toIso8601String().substring(0, 10);
    _plans = _store.plansFor(widget.cert.code);
  }

  @override
  void didUpdateWidget(covariant PlanPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cert.code != widget.cert.code) {
      setState(() {
        _plans = _store.plansFor(widget.cert.code);
        _selected = null;
        _creating = false;
      });
    }
  }

  void _reload() => _plans = _store.plansFor(widget.cert.code);

  void _onSaved(StudyPlan p) {
    final old = _selected;
    if (old != null) {
      _rebuildPlan(old, p);
      return;
    }
    _store.add(p);
    setState(() {
      _reload();
      _creating = false;
    });
  }

  /// 「다시 만들기」 — 일정을 늘리지 않고 교체한다. 같은 문서·연습 항목의 완료 체크는
  /// 새 항목으로 옮긴다(모의고사류는 대상이 없어 이어 붙일 수 없다).
  void _rebuildPlan(StudyPlan old, StudyPlan p) {
    final done = _progress.donePlan(old.id);
    final doneRefs = {
      for (final it in old.items)
        if (it.refId != null && done.contains(it.id)) (it.type, it.refId),
    };
    final next = _store.replace(old, p);
    _progress.setPlan(old.id, {
      for (final it in next.items)
        if (doneRefs.contains((it.type, it.refId))) it.id,
    });
    setState(() {
      _reload();
      _selected = next;
      _creating = false;
    });
  }

  /// 뒤로 — 폼이면 들어오기 전 화면, 어젠다면 목록으로.
  void _backInside() => setState(() {
        if (_creating) {
          _creating = false;
        } else {
          _selected = null;
        }
      });

  Future<void> _delete(StudyPlan p) async {
    final label = p.label.isNotEmpty ? p.label : '학습 일정';
    final ok = await confirmReset(
      context,
      title: '학습 일정 삭제',
      message: '‘$label’ 일정과 이 일정의 완료 체크가 모두 삭제됩니다. '
          '응시 기록과 문서 열람 기록은 그대로입니다.',
      confirmLabel: '삭제',
    );
    if (!ok || !mounted) return;
    _store.removePlan(widget.cert.code, p.id);
    _progress.clearPlan(p.id);
    setState(() {
      _reload();
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final Widget body;
    if (_creating) {
      body =
          PlanCreateForm(
              cert: widget.cert,
              today: _today,
              rebuilding: _selected != null,
              onSaved: _onSaved);
    } else if (_selected != null) {
      body = PlanAgenda(
        cert: widget.cert,
        plan: _selected!,
        today: _today,
        onEdit: () => setState(() => _creating = true),
        onChanged: (p) {
          _store.update(p);
          setState(() {
            _reload();
            _selected =
                _plans.where((x) => x.id == p.id).cast<StudyPlan?>().firstWhere(
                      (x) => true,
                      orElse: () => p,
                    );
          });
        },
        onDelete: () => _delete(_selected!),
        backend: widget.backend,
      );
    } else {
      body = PlanListView(
        plans: _plans,
        progress: _progress,
        history: _history.all(),
        today: _today,
        onOpen: (p) => setState(() => _selected = p),
        onCreate: () => setState(() => _creating = true),
      );
    }
    // 목록·어젠다·폼이 한 라우트 안의 상태라, 막지 않으면 뒤로가기가 곧바로
    // 자격증 화면으로 나간다(헤더 ‹ 와 Android 시스템 뒤로 모두 여기를 지난다).
    return PopScope(
      canPop: !_creating && _selected == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backInside();
      },
      child: Scaffold(
        backgroundColor: c.bg,
        appBar: AppHeader.document(
          sectionLabel: widget.cert.code,
          title: '학습 일정',
        ),
        body: body,
      ),
    );
  }
}
