---
examGuideTaskId: dop-t1-1
certCode: DOP-C02
domain: 1
domainName: SDLC 자동화
domainWeightPct: 22
title: CI/CD 파이프라인에서 검증한 파일을 그대로 배포하기
coversTasks:
  - "1.1"
sources:
  - title: DOP-C02 Domain 1
    url: https://docs.aws.amazon.com/aws-certification/latest/devops-engineer-professional-02/devops-engineer-professional-02-domain1.html
  - title: CodePipeline input and output artifacts
    url: https://docs.aws.amazon.com/codepipeline/latest/userguide/welcome-introducing-artifacts.html
  - title: CodeBuild action
    url: https://docs.aws.amazon.com/codepipeline/latest/userguide/action-reference-CodeBuild.html
  - title: CodeDeploy deploy action
    url: https://docs.aws.amazon.com/codepipeline/latest/userguide/action-reference-CodeDeploy.html
  - title: Pipeline execution modes
    url: https://docs.aws.amazon.com/codepipeline/latest/userguide/concepts-how-it-works.html
  - title: AppSpec file
    url: https://docs.aws.amazon.com/codedeploy/latest/userguide/reference-appspec-file.html
  - title: Manual approvals
    url: https://docs.aws.amazon.com/codepipeline/latest/userguide/approvals.html
  - title: Cross-account deployment
    url: https://docs.aws.amazon.com/codepipeline/latest/userguide/pipelines-create-cross-account.html
  - title: CodeBuild environment variables
    url: https://docs.aws.amazon.com/codebuild/latest/userguide/build-env-ref-env-vars.html
---

# CI/CD 파이프라인에서 검증한 파일을 그대로 배포하기

검토용 원고 · [DOP-C02 작업 1.1](../../../flutter_app/assets/exam_guides/DOP-C02.json) 중 EC2 애플리케이션 배포 예시 · [검토 범위](README.md)

## 승인 대기 중에 새 커밋이 들어온다면 {#artifact-flow}

월요일 오전에 주문 서비스의 변경 A가 테스트를 통과했습니다. 담당자가 운영 배포를 승인하기 전에 변경 B도 같은 브랜치에 합쳐졌습니다. 승인 직후 배포 서버가 브랜치의 최신 코드를 새로 받으면 어떤 변경이 반영될까요?

이때 최신 코드는 B까지 포함할 수 있습니다. 담당자가 확인한 결과는 A의 테스트 결과뿐입니다. 검증한 실행과 실제로 배포할 파일을 연결해 두면 이 차이를 막을 수 있습니다.

1. **소스 버전을 고릅니다.** CodePipeline의 소스 작업이 변경 A의 파일을 `SourceA`라는 출력으로 넘깁니다. 예시의 이름은 한 실행 안에서 파일 묶음을 구별하기 위한 것입니다.
2. **빌드 결과를 한 번 만듭니다.** CodeBuild가 `SourceA`를 받아 빌드 명령을 실행합니다. 실행 파일과 설치 스크립트를 `ReleaseA`에 묶고, EC2 배포용 `appspec.yml`을 묶음의 최상위에 둡니다. 작업 사이에서 전달하는 파일 묶음을 아티팩트라고 합니다. CodePipeline은 이를 S3 아티팩트 버킷에 보관합니다.
3. **검증 대상을 고정합니다.** 별도 테스트 작업이 `ReleaseA`를 입력으로 받아 검사합니다. 성공해야 승인 단계에 도달하도록 순서를 정합니다. 담당자가 확인할 수 있도록 소스 버전과 해당 실행의 테스트 결과를 남깁니다.
4. **승인한 결과를 전달합니다.** 운영 배포 앞에 수동 승인 작업을 둡니다. 승인이 나면 CodeDeploy 작업이 앞서 검증한 `ReleaseA` 하나를 입력으로 받아 지정된 배포 그룹에 전달합니다. 변경 B는 자신의 실행에서 검사를 거칩니다.

실행 순서와 중단 여부는 파이프라인 실행 모드와 후속 실행 상태에 따라 달라집니다. 여기서는 A가 취소되거나 대체되지 않고 승인까지 도달한 경우만 가정합니다.

## 배포 조건에 따라 확인할 지점 {#deployment-boundaries}

| 상황 | 먼저 확인할 곳 | 판단 근거 |
|---|---|---|
| 테스트가 통과했는데 다른 코드가 설치됨 | 배포 작업의 입력 이름과 설치 스크립트 | 테스트한 파일을 받아도 설치 중 최신 브랜치를 다시 받으면 검증한 버전과 달라집니다. |
| 운영 배포 전에 담당자 확인이 필요함 | 운영 배포 직전의 수동 승인 작업 | 승인 권한이 있는 사람이 진행 여부를 결정할 때까지 실행을 멈춥니다. |
| 개발 계정에서 운영 계정의 EC2로 배포하다가 파일을 읽지 못함 | 운영 계정 역할의 신뢰 관계와 권한, S3 접근, 암호화 키 사용 권한 | AWS의 교차 계정 예제에서는 파이프라인 계정의 역할이 운영 계정 역할을 맡고, 대상 측에서도 아티팩트를 읽고 복호화할 권한이 필요합니다. |

빌드에 필요한 비밀값은 저장소나 배포 묶음에 넣지 않습니다. 예를 들어 CodeBuild가 Parameter Store에서 필요한 값만 가져오게 하고, 로그에 비밀값이 출력되는 명령을 피합니다.

## 문서 복습 {#review}

검증한 파일과 승인 뒤 전달한 파일의 이름을 나란히 적어 보세요. 이 예에서는 두 칸 모두 `ReleaseA`입니다. 파일이 같아도 운영 계정이 읽지 못했다면, 소스 변경부터 다시 만드는 대신 파일 접근 단계에서 실패한 이유를 찾습니다.

**범위** · 첫 사례는 소스와 빌드 결과, 승인, 단일·교차 계정 전달을 다룹니다. 컨테이너 이미지 저장소와 여러 배포 전략의 선택은 추가 원고가 필요합니다. 채점 문항과 점수는 없습니다.
