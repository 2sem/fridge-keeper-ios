# 냉장고 지킴이

냉장고에 넣어 둔 식품의 소비기한을 알려 주는 iOS 앱이에요. 서버 없이 기기 안에서만 동작해요.

## 기능

- **식품 등록**: 이름, 분류, 보관 위치(냉장·냉동·실온), 소비기한, 수량, 메모. 우유·두부처럼 자주 넣는 식품은 추천 기한을 채워 줘요.
- **목록**: 소비기한이 빠른 순으로 지났어요 / 오늘까지예요 / 곧 끝나요 / 여유 있어요로 묶고 D-day로 보여 줘요. 보관 위치 필터와 검색.
- **알림**: 소비기한 7·3·1일 전, 당일 중 골라서 원하는 시각에 로컬 알림. 같은 날 알릴 식품은 알림 하나로 묶어요.
- **정리·기록**: 밀어서 다 먹음/버림 처리, 최근 30일 다 먹은 비율, 되돌리기.

## 구조

Tuist 4로 프로젝트를 만들어요. 모듈은 [소득공제도우미](https://github.com/2sem/sodeuk-gongje-helper-ios)와 같아요.

| 모듈 | 역할 |
| --- | --- |
| `Domain` | 엔티티, 리포지토리 프로토콜, 유스케이스(`FridgeUseCases`, `FridgeSections`, `ExpiryReminderPlanner`). Foundation만 써요. |
| `Data` | SwiftData 저장소, UserDefaults 알림 설정, `UNUserNotificationCenter` 알림 예약 |
| `Presentation` | SwiftUI 화면과 `@Observable` `AppViewModel` |
| `App` | 앱 진입점, `AppContainer`(의존성 연결) |

## 실행

```sh
mise install          # tuist
tuist generate        # FridgeKeeper.xcworkspace
tuist test UnitTests  # DomainTests, DataTests
```

Debug 실행 인자

- `-seedDemo`: 냉장고가 비어 있으면 예시 식품을 채워요.
- `-mockNow 2027-01-20`: 그 날짜를 오늘로 보고 계산해요.
- `-resetForUITests`: 메모리 저장소와 기본 설정으로 시작해요.

앱 아이콘은 `python3 scripts/make_app_icon.py Resources/App/Assets.xcassets/AppIcon.appiconset/AppIcon.png`로 다시 만들 수 있어요.
