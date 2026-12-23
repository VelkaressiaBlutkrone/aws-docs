# 구름사다리 Flutter 앱

웹과 Android가 학습 콘텐츠와 화면을 공유합니다. 프로젝트 소개와 테스트·빌드 명령은 [루트 README](../README.md)에 있습니다. 이 폴더에서 실행할 때는 첫 줄의 `cd flutter_app`을 생략하세요.

- 화면 작업 전 [디자인 시스템](../DESIGN.md)을 읽습니다.
- [라우트](lib/app_router.dart), [콘텐츠 인덱스](lib/data/content_index.dart), [동기화·삭제 대상](lib/data/cloud/synced_collections.dart)에서 기능별 구현을 확인합니다.
- 오디오를 확인할 때는 `--dart-define=audio_lecture=true`를 사용합니다. [재생 점검](../docs/audio-page-dogfood-guide.md)과 [콘텐츠 검수](../docs/audio-content-review-guide.md)는 별도로 진행합니다.
- [삭제 중 동기화](test/cloud/sync_transition_test.dart), [문항 누락과 시험 복원](test/cert_exam_restore_test.dart), [강의 전환](test/lecture_playlist_test.dart), [학습 자료와 README 수량](test/public_content_test.dart)은 전체 테스트에 포함됩니다. 웹 초기 화면은 `node tool/splash.test.mjs`로 확인합니다.
