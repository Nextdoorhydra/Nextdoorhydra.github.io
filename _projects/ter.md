---
title: "Rebellion of ARK (Ter)"
slug: ter
period_start: "2026-10"
period_end: "present"
org: "내일배움캠프 Unreal 트랙 최종 프로젝트 (개발 중)"
team_size: 9
role: [캐릭터 디자인·모델링, 얼굴 셰이더·페이셜, 다이얼로그 시스템, UI 아키텍처]
tools: [Unreal Engine 5, C++, Blender, ZBrush, Substance 3D Painter, Clip Studio Paint]
tags: [game, 3d, character]
featured: true
order: 5
visibility: public
summary: "SF 3인칭 스토리 액션. 주인공 Ellie 디자인·제작, 얼굴 셰이더·페이셜, 다이얼로그 시스템, UI 아키텍처 담당"
cover: /assets/images/projects/ter/keyart-wide.jpg
images_note: "Ark·MULE·드롭포드 이미지는 Blender 렌더(작업 중 버전)입니다. 재질이 아직 정리되지 않은 모델은 클레이(단색)와 와이어프레임으로 렌더했습니다."
images:
  - src: /assets/images/projects/ter/ellie-keyart.jpg
    alt: "Ellie 키 아트 일러스트"
    caption: "Ellie 키 아트 (일러스트)"
    w: 1175
    h: 1600
  - src: /assets/images/projects/ter/ellie-head.jpg
    alt: "Ellie 3D 모델 헤드 렌더"
    caption: "Ellie 3D 헤드 렌더"
    w: 512
    h: 512
  - src: /assets/images/projects/ter/ark-clay-front.jpg
    alt: "Ark 3D 모델 앞면 클레이 렌더"
    caption: "Ark · 클레이 (앞)"
    w: 510
    h: 1121
  - src: /assets/images/projects/ter/ark-clay-back.jpg
    alt: "Ark 3D 모델 뒷면 클레이 렌더"
    caption: "Ark · 클레이 (뒤)"
    w: 504
    h: 1108
  - src: /assets/images/projects/ter/mule-clay-1.jpg
    alt: "MULE 4족 기계 클레이 렌더"
    caption: "MULE · 클레이"
    w: 929
    h: 717
  - src: /assets/images/projects/ter/mule-clay-2.jpg
    alt: "MULE 4족 기계 측면 클레이 렌더"
    caption: "MULE · 클레이 (측면)"
    w: 970
    h: 639
  - src: /assets/images/projects/ter/mule-wire.jpg
    alt: "MULE 와이어프레임 클로즈업"
    caption: "MULE · 와이어프레임"
    w: 1000
    h: 750
  - src: /assets/images/projects/ter/droppod-textured.jpg
    alt: "AI 생성 베이스를 가공한 드롭포드 렌더"
    caption: "드롭포드 · AI 생성 베이스 가공 (텍스처 렌더)"
    w: 702
    h: 1117
  - src: /assets/images/projects/ter/droppod-wire.jpg
    alt: "AI 생성 베이스를 가공한 드롭포드 와이어프레임 렌더"
    caption: "드롭포드 · AI 생성 베이스 가공 (와이어프레임)"
    w: 702
    h: 1117
---

SF 3인칭 스토리 액션 게임입니다. 내일배움캠프 Unreal 트랙 최종 프로젝트로 9인 팀이 개발하고 있습니다.
저는 주인공 Ellie를 중심으로 **캐릭터 디자인·제작 파이프라인**, **페이셜·얼굴 셰이더**, **다이얼로그 시스템**, **UI 아키텍처**를 맡았습니다.

## 핵심 기여

- **오리지널 캐릭터 Ellie 디자인·제작**: 일러스트부터 3D 모델링·텍스처·리깅·엔진 적용까지
- **얼굴 셰이더**: 조명이 바뀌어도 얼굴이 무너지지 않도록 6가지 보정. 캐릭터 텍스처 VT 메모리 91.94MB → 31.02MB (-66.3%)
- **페이셜 파이프라인**: ARKit 52 블렌드셰이프 + Live Link Face로 표정 키 초안을 만들어 블로킹 시간 단축
- **다이얼로그 시스템**: 그래프 에디터 → JSON → DataAsset 자동 컴파일, 대사 안에서 연출·스폰·UI 제어
- **UI 아키텍처**: Lyra 패턴 레이어 관리 + MVVM 단방향 데이터 흐름

## 주요 구현

### 1. 캐릭터 디자인과 모듈형 제작 (Ellie)

<div class="ndh-figrow">
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ter/ellie-ingame.jpg' | relative_url }}" alt="은발 트윈테일의 안드로이드 소녀 Ellie가 엔진 안에 서 있는 모습" width="408" height="494" loading="lazy"><figcaption>엔진 안의 Ellie</figcaption></figure>
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ter/ellie-modules.jpg' | relative_url }}" alt="Ellie의 머리카락, 몸, 의상, 장비를 파츠별로 나눈 구성도" width="1289" height="500" loading="lazy"><figcaption>바디 파츠 분리와 스켈레탈 메시 구조</figcaption></figure>
</div>

- **디자인 의도**: 움직여도 몸을 가리지 않는 트윈테일, 실루엣이 단순한 무채색 하이테크 의상으로 등의 파츠가 잘 보이게 했습니다. 등에는 무기를 수납하는 파츠, 머리·꼬리뼈·목뒤(C7)에는 케이블 단자를 두고, 허리와 골반의 굴곡 사이로 척추 파츠가 튀어나오게 해 옆모습에 대비를 줬습니다.
- **모듈형 구조**: 에셋 제작이 시스템 개발 속도를 따라가지 못하는 문제가 있어서, 큰 본 구조는 먼저 고정하고 헤어처럼 형태가 정해지지 않은 부위는 나중에 교체할 수 있게 나눴습니다. 외형 장비·날개·꼬리 칼집도 같은 방식으로 붙입니다.
- **출처**: 의상 일부는 구매한 키트배시 에셋을 가공해 사용했습니다.

### 2. 얼굴 셰이더

<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ter/face-shader-compare.jpg' | relative_url }}" alt="보정 전후, 여러 조명 조건에서 Ellie 얼굴을 비교한 이미지" width="467" height="512" loading="lazy"><figcaption>얼굴 셰이더 보정 전후와 조명별 비교</figcaption></figure>

- **휘도 상한 압축**: 노출이 과해도 피부색 비율을 유지한 채 밝기만 눌러 줍니다.
- **자체 발광**: 그늘에서 얼굴이 험악해 보이지 않도록 약한 발광을 더했습니다.
- **산란 마스크**: 귀·코만 빛이 비치게 했습니다.
- **구체 노멀 블렌딩**: 얼굴 음영을 부드럽게 하되, 눈꺼풀·코끝·입술은 마스크로 원래 노멀을 유지합니다.
- **WPO 광각 보정**: 카메라가 가까울 때 코가 커지고 얼굴이 길어 보이는 왜곡을 줄였습니다.
- **CTE 텍스처 패킹**: R 곡률(산란), G 두께(역광), B 발광 마스크를 한 장에 담았습니다.
- **메모리**: 4K UDIM 텍스처를 파츠별 Virtual Texture 스트리밍으로 바꿔 VT 타일 메모리를 91.94MB에서 31.02MB로 줄였습니다(-66.3%).

### 3. 페이셜

<div class="ndh-figrow">
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ter/facial-arkit.jpg' | relative_url }}" alt="ARKit 블렌드셰이프로 표정을 만든 Ellie 얼굴 클로즈업" width="196" height="267" loading="lazy"><figcaption>ARKit 블렌드셰이프로 구동한 표정</figcaption></figure>
</div>

- ARKit 기준 52개 모프 타깃을 만들고, Live Link Face로 실제 표정을 받아 Sequencer에 표정 키 초안을 만든 뒤 다듬습니다.
- 손으로 키를 찍던 블로킹 단계가 크게 줄었고, 같은 모프 구성이면 새 캐릭터에도 그대로 쓸 수 있습니다.

### 4. 다이얼로그 시스템

<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ter/dialogue-editor.jpg' | relative_url }}" alt="대사 노드와 액션 노드가 연결된 다이얼로그 그래프 에디터 화면" width="1310" height="817" loading="lazy"><figcaption>Ter Dialogue Editor: 노드 그래프로 대사와 연출을 작성</figcaption></figure>

- **저작**: 전용 그래프 에디터에서 대사를 짜면 JSON으로 저장되어 Git에서 비교·병합이 쉽고, 스키마 검증 후 DataAsset으로 자동 컴파일됩니다.
- **실행**: 분기·하위 대화·병렬 실행(Join/Merge)을 지원하고, 진행 상태를 스냅샷으로 저장·복원합니다. 비동기로 로드해 `PlaybackSession` 단위로 실행합니다.
- **연출 연동**: GameplayTag 액션에 타입이 검증된 값을 실어 이동·조명·QTE를 대사 흐름 안에서 실행합니다. 대사 → 이벤트 액션 → 목표·스폰·UI(튜토리얼·기능 잠금)·월드 전환 순으로 이어집니다.
- **다국어**: String Table과 자동 동기화하고, `{PlayerName}`·복수형·성별은 Provider로 바인딩합니다. 대사 UI는 레터박스·타이핑·선택지를 지원합니다.

<figure class="ndh-figure ndh-figure--diagram">
<div class="ndh-figure__scroll">
<svg class="ndh-diagram" viewBox="0 0 720 200" width="720" height="200" role="img" aria-label="Ter 다이얼로그 파이프라인: JSON 저작부터 연출 실행까지" xmlns="http://www.w3.org/2000/svg">
<title>Ter 다이얼로그 파이프라인: JSON 저작부터 연출 실행까지</title>
<defs><marker id="dg-ter-dlg-ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#495057"/></marker></defs>
<path d="M170,48 L200,48" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-dlg-ah)"/>
<path d="M280,76 L280,126" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-dlg-ah)"/>
<path d="M360,48 L390,48" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-dlg-ah)"/>
<path d="M540,48 L570,48" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-dlg-ah)"/>
<path d="M465,76 L465,154 L570,154" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-dlg-ah)"/>
<rect x="10" y="20" width="160" height="56" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="90" y="45" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Dialogue Editor</text>
<text x="90" y="62" text-anchor="middle" font-size="11" fill="#495057">그래프 · JSON 저작</text>
<rect x="200" y="20" width="160" height="56" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="280" y="45" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">자동 컴파일</text>
<text x="280" y="62" text-anchor="middle" font-size="11" fill="#495057">스키마 검증 → DataAsset</text>
<rect x="200" y="126" width="160" height="56" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="280" y="151" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">다국어 동기화</text>
<text x="280" y="168" text-anchor="middle" font-size="11" fill="#495057">StringTable · Provider</text>
<rect x="390" y="20" width="150" height="56" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="465" y="45" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">PlaybackSession</text>
<text x="465" y="62" text-anchor="middle" font-size="11" fill="#495057">분기 · 병렬 · 스냅샷</text>
<rect x="570" y="20" width="140" height="56" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="640" y="45" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">레터박스 UI</text>
<text x="640" y="62" text-anchor="middle" font-size="11" fill="#495057">타이핑 · 선택지</text>
<rect x="570" y="126" width="140" height="56" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="640" y="151" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">GameplayTag 연출</text>
<text x="640" y="168" text-anchor="middle" font-size="11" fill="#495057">이동 · 조명 · QTE</text>
</svg>
</div>
<figcaption>다이얼로그 파이프라인. 에디터에서 쓴 그래프가 DataAsset이 되어 세션 단위로 실행됩니다.</figcaption>
</figure>

### 5. UI 아키텍처 (Lyra 패턴 + MVVM)

<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ter/ui-screens.jpg' | relative_url }}" alt="인벤토리 화면과 적 타깃 정보 UI 스크린샷" width="967" height="505" loading="lazy"><figcaption>인벤토리(소켓별 카메라 이동·모듈 장착)와 타깃 정보(락온·파괴 애니메이션)</figcaption></figure>

- **데이터 주도 활성화**: Experience의 GameFeatureAction이 폰트·현지화 준비를 비동기로 기다린 뒤 UI를 켭니다.
- **레이어 관리**: `UTerUIManagerSubsystem` → `UTerUIPolicy` → 플레이어별 `RootLayout`(HUD / Menu / Modal / Guide). 확장 위젯은 UIExtension 태그로 주입하고, 레이어와 입력 라우팅은 자동입니다.
- **MVVM**: 게임플레이·GAS는 GameplayMessage만 보내고, ViewModel(Health · Combat · Target · Inventory)이 받아 FieldNotify로 위젯에 단방향 전달합니다. 위젯과 게임 코드가 서로를 모릅니다.

<figure class="ndh-figure ndh-figure--diagram">
<div class="ndh-figure__scroll">
<svg class="ndh-diagram" viewBox="0 0 720 420" width="720" height="420" role="img" aria-label="Ter UI 아키텍처: Lyra 패턴 레이어 관리와 MVVM 단방향 데이터 흐름" xmlns="http://www.w3.org/2000/svg">
<title>Ter UI 아키텍처: Lyra 패턴 레이어 관리와 MVVM 단방향 데이터 흐름</title>
<defs><marker id="dg-ter-ui-ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#495057"/></marker></defs>
<rect x="10" y="8" width="220" height="180" rx="10" fill="none" stroke="#adb5bd" stroke-dasharray="5 4"/>
<text x="20" y="25" font-size="12" font-weight="700" fill="#868e96">Experience · 비동기 활성화</text>
<rect x="250" y="8" width="460" height="180" rx="10" fill="none" stroke="#adb5bd" stroke-dasharray="5 4"/>
<text x="260" y="25" font-size="12" font-weight="700" fill="#868e96">TerUI 레이어 · 확장 (Lyra 패턴)</text>
<rect x="10" y="206" width="700" height="206" rx="10" fill="none" stroke="#adb5bd" stroke-dasharray="5 4"/>
<text x="20" y="223" font-size="12" font-weight="700" fill="#868e96">MVVM 단방향 데이터 흐름</text>
<path d="M120,88 L120,120" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-ui-ah)"/>
<path d="M220,146 L241,146 L241,62 L262,62" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-ui-ah)"/>
<path d="M367,88 L367,120" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-ui-ah)"/>
<path d="M472,146 L490,146" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-ui-ah)"/>
<path d="M472,62 L490,62" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-ui-ah)"/>
<path d="M595,88 L595,120" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-ui-ah)"/>
<path d="M220,262 L262,262" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-ui-ah)"/>
<path d="M472,262 L490,262" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-ui-ah)"/>
<path d="M595,288 L595,346" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ter-ui-ah)"/>
<rect x="20" y="36" width="200" height="52" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="120" y="59" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">GameFeatureAction</text>
<text x="120" y="76" text-anchor="middle" font-size="11" fill="#495057">ActivateTerUI</text>
<rect x="20" y="120" width="200" height="52" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="120" y="143" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">FontPreloadSet</text>
<text x="120" y="160" text-anchor="middle" font-size="11" fill="#495057">폰트 · 현지화 준비 대기</text>
<rect x="262" y="36" width="210" height="52" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="367" y="59" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UTerUIManagerSubsystem</text>
<text x="367" y="76" text-anchor="middle" font-size="11" fill="#495057">GameInstanceSubsystem</text>
<rect x="262" y="120" width="210" height="52" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="367" y="143" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UTerUIPolicy</text>
<text x="367" y="160" text-anchor="middle" font-size="11" fill="#495057">플레이어별 RootLayout</text>
<rect x="490" y="36" width="210" height="52" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="595" y="59" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UIExtensionSubsystem</text>
<text x="595" y="76" text-anchor="middle" font-size="11" fill="#495057">태그로 위젯 주입</text>
<rect x="490" y="120" width="210" height="52" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="595" y="143" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UTerUIRootLayout</text>
<text x="595" y="160" text-anchor="middle" font-size="11" fill="#495057">HUD · Menu · Modal · Guide</text>
<rect x="20" y="236" width="200" height="52" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="120" y="259" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Gameplay · GAS</text>
<text x="120" y="276" text-anchor="middle" font-size="11" fill="#495057">PlayerState (Model)</text>
<rect x="262" y="236" width="210" height="52" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="367" y="259" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">GameplayMessage</text>
<text x="367" y="276" text-anchor="middle" font-size="11" fill="#495057">GameplayTag 메시지 버스</text>
<rect x="490" y="236" width="210" height="52" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="595" y="259" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">ViewModel</text>
<text x="595" y="276" text-anchor="middle" font-size="11" fill="#495057">Health · Combat · Target · Inventory</text>
<rect x="490" y="346" width="210" height="52" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="595" y="369" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UTerUIActivatableWidget</text>
<text x="595" y="386" text-anchor="middle" font-size="11" fill="#495057">FieldNotify 바인딩 View</text>
<rect x="210.9" y="95" width="60.2" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="241" y="108" text-anchor="middle" font-size="11" fill="#343a40">준비 완료</text>
<rect x="208.1" y="253" width="65.80000000000001" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="241" y="266" text-anchor="middle" font-size="11" fill="#343a40">Broadcast</text>
<rect x="451.2" y="253" width="59.60000000000001" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="481" y="266" text-anchor="middle" font-size="11" fill="#343a40">Listener</text>
<rect x="530.1" y="308" width="129.8" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="595" y="321" text-anchor="middle" font-size="11" fill="#343a40">FieldNotify (단방향)</text>
</svg>
</div>
<figcaption>UI 아키텍처. 레이어는 Lyra 패턴으로 관리하고, 데이터는 메시지 → ViewModel → 위젯으로만 흐릅니다.</figcaption>
</figure>

### 6. MULE: 구매 모델의 게임용 재가공

<div class="ndh-figrow">
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ter/mule-rig.jpg' | relative_url }}" alt="4족 기계 MULE의 부품을 색으로 나누고 리그 관계를 손으로 적은 이미지" width="1054" height="507" loading="lazy"><figcaption>리깅을 위한 부품 분류와 관계 설계</figcaption></figure>
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ter/mule-engine.jpg' | relative_url }}" alt="엔진 안에 배치된 MULE" width="1154" height="380" loading="lazy"><figcaption>엔진 적용 결과</figcaption></figure>
</div>

- **원본**: CGTrader에서 구매한 키트배시 모델로, 약 950만(9,476,042) 트라이앵글에 UV와 리깅이 없었습니다.
- **리토폴로지·UV**: 반복 부품은 하나만 작업해 UV를 공유하고, 부품별로 리토폴로지한 뒤 다시 조립했습니다. 대칭부는 UV를 겹치고, 2K 기준으로 밉맵 패딩을 둬 패킹했습니다.
- **텍스처·리깅**: 하이폴리에서 노멀·AO를 베이크하고 버텍스 컬러로 재질을 나눴습니다. 실린더 관계와 2본 IK로 리깅하고, 엔진에서는 Control Rig로 절차적 보행을 넣었습니다. IK 컨트롤러 생성 스크립트는 AI(Claude)를 활용해 만들었습니다.

### 그 외 캐릭터·에셋

- **Ark**: 직접 그린 아이디어 스케치를 이미지 투 이미지 AI로 구체화하고, 구매한 모델의 팔·주인공 베이스 헤드·의상 에셋을 재활용해 메시를 만들었습니다. 시퀀서 전용 캐릭터라 최적화보다 작업 속도를 우선해 UDIM을 여러 장 썼습니다.
- **드롭포드**: AI로 생성한 베이스 모델을 가공해서 사용했습니다.
- **그 외 게임 에셋**: 구매한 모델을 직접 가공해서 팀에 넘겼습니다. 이 페이지에는 싣지 않았습니다.

이 페이지의 시스템 설명은 제가 작성한 기획 문서와 팀 발표 자료를 바탕으로 했습니다. 아래 이미지 갤러리는 Blender 작업 렌더입니다.
