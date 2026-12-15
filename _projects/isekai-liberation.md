---
title: "이세계 해방"
slug: isekai-liberation
period_start: "2024-10"
period_end: "2025-11"
org: "팀 프로젝트"
team_size: 2
role: [클라이언트 아키텍처, 월드맵·UI 시스템, 3D 모델링, 게임 디자인]
contribution: "커밋 262개 중 197개 · 게임 코드 약 1만 9천 줄 중 56%"
tools: [Unity, C#, UniTask, Addressables, ShaderLab/HLSL, Blender, Clip Studio Paint]
tags: [game, rts, unity]
featured: true
order: 1
visibility: public
summary: "최대 4명의 영웅을 동시에 조작하는 고난도 RTS. 2인 팀에서 클라이언트 구조 설계, 월드맵·UI·데이터 시스템, 모델링·타이틀 아트 담당"
repo: "https://github.com/Nextdoorhydra/IsekaiLiberation"
cover: /assets/images/projects/isekai-liberation/title-illust.jpg
---

최대 네 명의 영웅으로 마왕을 쓰러뜨리는 RTS입니다. 월드맵에서는 턴 단위로 분대를 움직이고, 적과 만나면 전투 맵에서 실시간으로 싸웁니다.
2인 팀에서 클라이언트 구조와 월드맵(전략) 계층, UI·데이터 시스템, 3D 모델링, 타이틀 아트를 맡았습니다. 전투 유닛 AI, 데미지·상태 이상, 전투 맵 생성은 팀원 담당입니다.

## 핵심 기여

- **런타임 구조 설계**: 상태(Entity)와 규칙(Service)을 나눈 두 진입점으로 모든 시스템을 연결
- **제네릭 엔티티 + 구독형 데이터 모델**: 엔티티 4종, 데이터 모델 12개 이상이 같은 틀을 사용
- **비동기 턴 파이프라인**: 페이즈를 단계 목록으로 등록하고 UniTask 취소·일시정지로 제어
- **UI 프레임워크와 에디터 자동화**: 씬·팝업·월드 UI 계층, Addressables enum 자동 생성
- **아트**: 무기·지형 타일 모델링, 키워드 엠블럼, 타이틀 일러스트·로고

## 설계 구조

### 1. 상태와 규칙을 나눈 런타임 구성

`GameManager`가 에셋 DB를 비동기로 모두 읽은 뒤, 상태를 가진 `GameEntityManager`와 규칙을 가진 `GameServiceManager`를 만들어 소유합니다.
다른 코드는 `Entity.X` / `Service.Y` 두 경로로만 게임에 접근합니다. 의존 방향이 한쪽으로 모여서, 시스템을 추가해도 연결 지점이 늘지 않습니다.

<figure class="ndh-figure ndh-figure--diagram">
<div class="ndh-figure__scroll">
<svg class="ndh-diagram" viewBox="0 0 720 300" width="720" height="300" role="img" aria-label="이세계 해방 런타임 구성: GameManager가 상태(Entity)와 규칙(Service)을 나눠 소유" xmlns="http://www.w3.org/2000/svg">
<title>이세계 해방 런타임 구성: GameManager가 상태(Entity)와 규칙(Service)을 나눠 소유</title>
<defs><marker id="dg-il-a-ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#495057"/></marker></defs>
<rect x="10" y="108" width="420" height="180" rx="10" fill="none" stroke="#adb5bd" stroke-dasharray="5 4"/>
<text x="20" y="125" font-size="12" font-weight="700" fill="#868e96">GameEntityManager · 상태</text>
<rect x="450" y="108" width="260" height="130" rx="10" fill="none" stroke="#adb5bd" stroke-dasharray="5 4"/>
<text x="460" y="125" font-size="12" font-weight="700" fill="#868e96">GameServiceManager · 규칙</text>
<path d="M275,42 L190,42" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-a-ah)"/>
<path d="M445,42 L530,42" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-a-ah)"/>
<path d="M360,68 L360,88 L220,88 L220,108" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-a-ah)"/>
<path d="M360,68 L360,88 L580,88 L580,108" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-a-ah)"/>
<rect x="20" y="16" width="170" height="52" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="105" y="39" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">DB</text>
<text x="105" y="56" text-anchor="middle" font-size="11" fill="#495057">Addressables 캐시</text>
<rect x="275" y="16" width="170" height="52" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="360" y="39" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">GameManager</text>
<text x="360" y="56" text-anchor="middle" font-size="11" fill="#495057">진입점 · AutoSingleton</text>
<rect x="530" y="16" width="170" height="52" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="615" y="39" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UIManager</text>
<text x="615" y="56" text-anchor="middle" font-size="11" fill="#495057">Navigation · Popup · Pool</text>
<rect x="22" y="134" width="196" height="40" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="120" y="159" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">WorldMapManager</text>
<rect x="222" y="134" width="196" height="40" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="320" y="159" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">RegionManager</text>
<rect x="22" y="184" width="196" height="40" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="120" y="209" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">BattleUnitManager</text>
<rect x="222" y="184" width="196" height="40" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="320" y="209" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">WorldMapEventManager</text>
<rect x="22" y="234" width="196" height="40" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="120" y="251" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">PhaseManager</text>
<text x="120" y="268" text-anchor="middle" font-size="11" fill="#495057">턴 진행</text>
<rect x="462" y="134" width="236" height="40" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="580" y="151" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">SelectManager</text>
<text x="580" y="168" text-anchor="middle" font-size="11" fill="#495057">선택 상태</text>
<rect x="462" y="184" width="236" height="40" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="580" y="201" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">SquadSVC · InvaderAI</text>
<text x="580" y="218" text-anchor="middle" font-size="11" fill="#495057">분대·적 행동</text>
<rect x="190.29999999999998" y="33" width="84.40000000000002" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="232.5" y="46" text-anchor="middle" font-size="11" fill="#343a40">LoadAllAsync</text>
<rect x="471.5" y="33" width="32" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="487.5" y="46" text-anchor="middle" font-size="11" fill="#343a40">생성</text>
<rect x="259.9" y="79" width="60.2" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="290" y="92" text-anchor="middle" font-size="11" fill="#343a40">생성·소유</text>
</svg>
</div>
<figcaption>런타임 구성. 상태(Entity)와 규칙(Service)을 나눠 소유합니다.</figcaption>
</figure>

### 2. 제네릭 엔티티 매니저 + 구독형 데이터 모델

월드맵·지역·전투 유닛·월드 이벤트를 모두 `EntityManager<T, Factory, Repository>` 하나로 생성·등록·해제합니다. 새 엔티티는 팩토리와 저장소만 구현하면 됩니다.
데이터는 `BaseDataModel<TData, TEvent>`(enum 키 옵저버)로 감쌌습니다. UI는 모델을 구독만 하고, 모델은 뷰를 모릅니다.

<figure class="ndh-figure ndh-figure--diagram">
<div class="ndh-figure__scroll">
<svg class="ndh-diagram" viewBox="0 0 720 380" width="720" height="380" role="img" aria-label="이세계 해방 엔티티·데이터 패턴: 제네릭 EntityManager와 구독형 데이터 모델" xmlns="http://www.w3.org/2000/svg">
<title>이세계 해방 엔티티·데이터 패턴: 제네릭 EntityManager와 구독형 데이터 모델</title>
<defs><marker id="dg-il-b-ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#495057"/></marker></defs>
<path d="M250,42 L115,42 L115,120" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-b-ah)"/>
<path d="M470,42 L605,42 L605,120" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-b-ah)"/>
<path d="M360,120 L360,68" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-b-ah)"/>
<path d="M115,220 L115,170" fill="none" stroke="#495057" stroke-width="1.4" stroke-dasharray="5 4" marker-end="url(#dg-il-b-ah)"/>
<path d="M605,220 L605,170" fill="none" stroke="#495057" stroke-width="1.4" stroke-dasharray="5 4" marker-end="url(#dg-il-b-ah)"/>
<path d="M360,170 L360,220" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-b-ah)"/>
<path d="M360,264 L360,312" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-b-ah)"/>
<path d="M455,338 L510,338" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-b-ah)"/>
<rect x="250" y="16" width="220" height="52" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="360" y="39" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">EntityManager&lt;T, F, R&gt;</text>
<text x="360" y="56" text-anchor="middle" font-size="11" fill="#495057">Spawn · Despawn · 이벤트</text>
<rect x="20" y="120" width="190" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="115" y="142" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">IEntityFactory</text>
<text x="115" y="159" text-anchor="middle" font-size="11" fill="#495057">GetSpec · Create</text>
<rect x="265" y="120" width="190" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="360" y="142" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">RegionManager</text>
<text x="360" y="159" text-anchor="middle" font-size="11" fill="#495057">구체 매니저</text>
<rect x="510" y="120" width="190" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="605" y="142" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">IEntityRepository</text>
<text x="605" y="159" text-anchor="middle" font-size="11" fill="#495057">Add · Remove · Find</text>
<rect x="20" y="220" width="190" height="44" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="115" y="247" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">RegionFactory</text>
<rect x="265" y="220" width="190" height="44" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="360" y="239" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Region</text>
<text x="360" y="256" text-anchor="middle" font-size="11" fill="#495057">엔티티</text>
<rect x="510" y="220" width="190" height="44" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="605" y="247" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">RegionRepository</text>
<rect x="265" y="312" width="190" height="52" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="360" y="335" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">RegionDataModel</text>
<text x="360" y="352" text-anchor="middle" font-size="11" fill="#495057">BaseDataModel&lt;TData, TEvent&gt;</text>
<rect x="510" y="312" width="190" height="52" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="605" y="335" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">RegionUI</text>
<text x="605" y="352" text-anchor="middle" font-size="11" fill="#495057">View</text>
<rect x="115.39999999999998" y="33" width="109.20000000000003" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="170" y="46" text-anchor="middle" font-size="11" fill="#343a40">GetSpec / Create</text>
<rect x="502.8" y="33" width="84.40000000000002" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="545" y="46" text-anchor="middle" font-size="11" fill="#343a40">Add / Remove</text>
<rect x="344" y="85" width="32" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="360" y="98" text-anchor="middle" font-size="11" fill="#343a40">상속</text>
<rect x="99" y="186" width="32" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="115" y="199" text-anchor="middle" font-size="11" fill="#343a40">구현</text>
<rect x="589" y="186" width="32" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="605" y="199" text-anchor="middle" font-size="11" fill="#343a40">구현</text>
<rect x="339.5" y="186" width="41" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="360" y="199" text-anchor="middle" font-size="11" fill="#343a40">Spawn</text>
<rect x="324.4" y="279" width="71.2" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="360" y="292" text-anchor="middle" font-size="11" fill="#343a40">데이터 보유</text>
<rect x="458.9" y="329" width="47.2" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="482.5" y="342" text-anchor="middle" font-size="11" fill="#343a40">Notify</text>
</svg>
</div>
<figcaption>엔티티·데이터 패턴. 지역(Region)을 예로 든 구조이며 다른 엔티티도 같은 틀을 씁니다.</figcaption>
</figure>

### 3. 입력 → 모델 → 뷰로 흐르는 선택·이동

영웅 선택(1~4 키, 클릭)은 `SelectManager`의 상태만 바꾸고, 타일 우클릭도 유닛을 직접 움직이지 않고 데이터 모델의 목표 타일만 바꿉니다.
모델 이벤트를 구독한 `BattleUnitController`가 NavMesh와 애니메이션으로 이동을 처리합니다. 입력 방식이나 연출을 바꿔도 다른 쪽은 고치지 않습니다.

<figure class="ndh-figure ndh-figure--diagram">
<div class="ndh-figure__scroll">
<svg class="ndh-diagram" viewBox="0 0 720 310" width="720" height="310" role="img" aria-label="이세계 해방 선택·이동 흐름: 입력은 모델만 바꾸고, 뷰는 모델 이벤트에 반응" xmlns="http://www.w3.org/2000/svg">
<title>이세계 해방 선택·이동 흐름: 입력은 모델만 바꾸고, 뷰는 모델 이벤트에 반응</title>
<defs><marker id="dg-il-c-ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#495057"/></marker></defs>
<path d="M190,42 L275,42" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-c-ah)"/>
<path d="M445,42 L530,42" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-c-ah)"/>
<path d="M360,68 L360,125" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-c-ah)"/>
<path d="M105,177 L105,238" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-c-ah)"/>
<path d="M190,264 L275,264" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-c-ah)"/>
<path d="M445,264 L530,230" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-c-ah)"/>
<path d="M445,264 L530,282" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-il-c-ah)"/>
<rect x="20" y="16" width="170" height="52" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="105" y="39" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">HeroSelector</text>
<text x="105" y="56" text-anchor="middle" font-size="11" fill="#495057">1~4 키 · 버튼</text>
<rect x="275" y="16" width="170" height="52" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="360" y="39" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">SelectManager</text>
<text x="360" y="56" text-anchor="middle" font-size="11" fill="#495057">SelectState · 선택 목록</text>
<rect x="530" y="16" width="170" height="52" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="615" y="39" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">TileSelectionUIWorld</text>
<text x="615" y="56" text-anchor="middle" font-size="11" fill="#495057">타일 하이라이트</text>
<rect x="20" y="125" width="170" height="52" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="105" y="148" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">SelectableTile</text>
<text x="105" y="165" text-anchor="middle" font-size="11" fill="#495057">우클릭 = 목적지</text>
<rect x="275" y="125" width="170" height="52" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="360" y="148" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">SelectableGameUnit</text>
<text x="360" y="165" text-anchor="middle" font-size="11" fill="#495057">ISelectable · 외곽선</text>
<rect x="20" y="238" width="170" height="52" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="105" y="261" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">BattleUnitDataModel</text>
<text x="105" y="278" text-anchor="middle" font-size="11" fill="#495057">ChangeTile</text>
<rect x="275" y="238" width="170" height="52" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="360" y="261" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">BattleUnitController</text>
<text x="360" y="278" text-anchor="middle" font-size="11" fill="#495057">모델 이벤트 구독</text>
<rect x="530" y="210" width="170" height="40" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="615" y="235" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">NavMeshAgent</text>
<rect x="530" y="262" width="170" height="40" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="615" y="287" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">AnimDriver</text>
<rect x="208.9" y="33" width="47.2" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="232.5" y="46" text-anchor="middle" font-size="11" fill="#343a40">Select</text>
<rect x="451.9" y="33" width="71.2" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="487.5" y="46" text-anchor="middle" font-size="11" fill="#343a40">상태 이벤트</text>
<rect x="324" y="87.5" width="72.00000000000001" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="360" y="100.5" text-anchor="middle" font-size="11" fill="#343a40">OnSelected</text>
<rect x="69" y="198.5" width="72.00000000000001" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="105" y="211.5" text-anchor="middle" font-size="11" fill="#343a40">ChangeTile</text>
<rect x="196.9" y="255" width="71.2" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="232.5" y="268" text-anchor="middle" font-size="11" fill="#343a40">위치 이벤트</text>
</svg>
</div>
<figcaption>선택·이동 흐름. 입력은 모델만 바꾸고, 뷰는 모델 이벤트에 반응합니다.</figcaption>
</figure>

### 4. 비동기 턴 파이프라인

`PhaseManager`가 시작 → 플레이어 → 전투 → 침략자 → 전투 → 종료 순으로 턴을 돌립니다. 각 페이즈는 Enter / Progress / Exit 단계 목록만 등록하고, UniTask 취소 토큰과 일시정지 게이트로 흐름을 멈추거나 건너뜁니다.
침략자 AI는 지역 그래프를 BFS로 탐색해 분대를 추적합니다. 지역 그래프는 근접 연결 후 강연결 요소(Tarjan SCC)를 합쳐 모든 지역이 항상 이어지게 만들었습니다.

## UI 프레임워크와 도구

- **UI 계층**: `UIBase → UIView(표시 상태 머신, ShowAsync/HideAsync) → UIScene / UIPopup / UIWorld`. `UIManager`가 씬 UI 스택, 팝업 개수 제한, 월드 UI(데미지 숫자·HP 바) 풀링을 관리합니다.
- **에디터 자동화**: Addressables 에셋 이름을 타입 안전한 enum으로 자동 생성하고, 에셋 등록과 UI 프리팹 바인딩 데이터 생성을 자동화했습니다.
- **최적화**: 선택 외곽선은 `MaterialPropertyBlock`으로 처리해 머티리얼 인스턴스를 만들지 않습니다. UI는 오브젝트 풀링, 에셋은 라벨 단위로 캐시·해제합니다.
- **애니메이션**: 2본 베지어 리그 제약과 활 조준 IK를 직접 구현했습니다.

## 아트 작업

<div class="ndh-figrow">
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/isekai-liberation/weapon-set.jpg' | relative_url }}" alt="방패, 검, 대검, 창, 지팡이, 활 등 로우폴리 무기 세트" width="828" height="396" loading="lazy"><figcaption>무기 세트 모델링 (Blender 렌더)</figcaption></figure>
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/isekai-liberation/wfc-tiles.jpg' | relative_url }}" alt="WFC 배치용 지형 타일 모듈" width="927" height="447" loading="lazy"><figcaption>WFC 지형 타일 세트 (Blender 렌더)</figcaption></figure>
</div>

<figure class="ndh-figure"><img src="{{ '/assets/images/projects/isekai-liberation/keyword-emblems.jpg' | relative_url }}" alt="흰색 실루엣으로 그린 키워드 엠블럼 다섯 종" width="1400" height="310" loading="lazy"><figcaption>영웅 키워드 엠블럼 (UI 아이콘)</figcaption></figure>

<figure class="ndh-figure"><img src="{{ '/assets/images/projects/isekai-liberation/concept-sketch.jpg' | relative_url }}" alt="영웅과 적 캐릭터 콘셉트를 연필로 그린 스케치" width="1141" height="1400" loading="lazy"><figcaption>캐릭터 콘셉트 스케치</figcaption></figure>

상단 이미지는 직접 그린 타이틀 일러스트입니다.

## 기술

- Unity, C# (코드의 약 94%), UniTask, DOTween, Addressables
- ShaderLab / HLSL 셰이더 (약 6%)
- Blender (모델링), Clip Studio Paint (일러스트·UI 아이콘)
