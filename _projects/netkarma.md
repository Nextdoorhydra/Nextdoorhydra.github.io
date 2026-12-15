---
title: "Netkarma (4-Karma)"
slug: netkarma
period_start: "2026-06"
period_end: "2026-07"
org: "내일배움캠프 Unreal 트랙 팀 프로젝트"
team_size: 5
role: [UI 코어 개발, VFX, 캐릭터 모델링]
contribution: "커밋 1,143개 중 185개 · UI 코드 11,264줄 중 9,450줄 (84%)"
tools: [Unreal Engine 5.7, C++, GAS, Common UI, MVVM, Niagara, Blender]
tags: [game, unreal, ui]
featured: true
order: 3
visibility: public
summary: "UE 5.7 TPS 로그라이트. Lyra 패턴 UI 프레임워크·MVVM HUD·정비 화면 등 UI 코어와 VFX·캐릭터 모델링 담당"
repo: "https://github.com/NBcampUnrealTrack/9th-Team4-CH3-Project"
cover: /assets/images/projects/netkarma/play.jpg
---

아이돌 팬미팅에 몰려드는 팬들을 물총과 청소 도구로 씻겨 내며 10개 웨이브를 버티는 3인칭 슈팅 로그라이트입니다. 전투는 GAS, UI는 Common UI + MVVM입니다.
5인 팀에서 **UI 코어 전체**(프레임워크·HUD·정비 화면)를 맡았고, 물 VFX·잔상 효과·캐릭터 모델링도 작업했습니다.

## 핵심 기여

- **Lyra 패턴 UI 프레임워크**: 태그로 찾는 HUD / Menu / Modal 레이어 스택, 화면마다 입력 모드 자동 전환
- **MVVM HUD**: GAS 어트리뷰트·메시지·GameState를 ViewModel로 모아 위젯은 바인딩만 담당
- **정비 화면**: 상점·강화·제작·장착 4페이지, 페이지마다 ViewModel 분리. 무기를 바꿔도 영구 강화가 유지되는 키 구조
- **라디얼 무기 메뉴·데미지 텍스트**: 범용 라디얼 메뉴 컴포넌트, 풀링된 플로팅 데미지
- **VFX·아트**: 물 VFX(Niagara), 잔상 트레일, 적 캐릭터 리메이크 모델링

## 주요 구현

### 1. 전투 HUD와 라디얼 무기 메뉴

<div class="ndh-figrow">
<figure class="ndh-figure"><video src="{{ '/assets/images/projects/netkarma/radial-menu.mp4' | relative_url }}" poster="{{ '/assets/images/projects/netkarma/radial-menu.jpg' | relative_url }}" width="610" height="608" autoplay muted loop playsinline preload="metadata" aria-label="원형 메뉴에서 무기를 골라 바꾸는 장면"></video><img class="ndh-print-only" src="{{ '/assets/images/projects/netkarma/radial-menu.jpg' | relative_url }}" alt="원형 메뉴에서 무기를 골라 바꾸는 장면" width="610" height="608" loading="lazy"><figcaption>라디얼 무기 선택 메뉴</figcaption></figure>
<figure class="ndh-figure"><video src="{{ '/assets/images/projects/netkarma/fire-reload.mp4' | relative_url }}" poster="{{ '/assets/images/projects/netkarma/fire-reload.jpg' | relative_url }}" width="720" height="404" autoplay muted loop playsinline preload="metadata" aria-label="물총을 쏘고 재장전하면 오른쪽 아래 탄약 HUD가 갱신되는 장면"></video><img class="ndh-print-only" src="{{ '/assets/images/projects/netkarma/fire-reload.jpg' | relative_url }}" alt="물총을 쏘고 재장전하면 오른쪽 아래 탄약 HUD가 갱신되는 장면" width="720" height="404" loading="lazy"><figcaption>발사·재장전과 탄약 HUD</figcaption></figure>
</div>

- 탄약·재장전 속도·체력은 GAS 어트리뷰트 델리게이트로, 무기 장착·웨이브 코인은 GameplayMessage로, 웨이브·인벤토리·증강은 GameState·컴포넌트 델리게이트로 받습니다.
- C++ View가 세 소스를 받아 ViewModel에 넣고, UMG 위젯은 FieldNotify로 단방향 바인딩만 합니다. 위젯 디자이너는 C++ 수정 없이 레이아웃을 바꿀 수 있습니다.
- 라디얼 메뉴는 GAS 어빌리티로 열고 닫는 범용 컴포넌트로 만들어, 무기 외 다른 선택 메뉴에도 쓸 수 있게 했습니다.

<figure class="ndh-figure ndh-figure--diagram">
<div class="ndh-figure__scroll">
<svg class="ndh-diagram" viewBox="0 0 720 250" width="720" height="250" role="img" aria-label="Netkarma HUD MVVM 데이터 흐름: 세 종류의 소스를 View가 받아 ViewModel로 넘김" xmlns="http://www.w3.org/2000/svg">
<title>Netkarma HUD MVVM 데이터 흐름: 세 종류의 소스를 View가 받아 ViewModel로 넘김</title>
<defs><marker id="dg-nk-b-ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#495057"/></marker></defs>
<path d="M210,41 L280,123" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-b-ah)"/>
<path d="M210,123 L280,123" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-b-ah)"/>
<path d="M210,205 L280,123" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-b-ah)"/>
<path d="M450,123 L510,58" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-b-ah)"/>
<path d="M610,86 L610,160" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-b-ah)"/>
<rect x="10" y="16" width="200" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="110" y="38" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">GAS 어트리뷰트</text>
<text x="110" y="55" text-anchor="middle" font-size="11" fill="#495057">탄약 · 장전 속도 · HP</text>
<rect x="10" y="98" width="200" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="110" y="120" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">GameplayMessage</text>
<text x="110" y="137" text-anchor="middle" font-size="11" fill="#495057">무기 장착 · 웨이브 코인</text>
<rect x="10" y="180" width="200" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="110" y="202" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">GameState · 컴포넌트</text>
<text x="110" y="219" text-anchor="middle" font-size="11" fill="#495057">웨이브 · 인벤토리 · 증강</text>
<rect x="280" y="92" width="170" height="62" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="365" y="120" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">View (C++)</text>
<text x="365" y="137" text-anchor="middle" font-size="11" fill="#495057">Weapon · Status · Wave · Coin</text>
<rect x="510" y="30" width="200" height="56" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="610" y="55" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">ViewModel</text>
<text x="610" y="72" text-anchor="middle" font-size="11" fill="#495057">UMVVMViewModelBase · FieldNotify</text>
<rect x="510" y="160" width="200" height="56" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="610" y="185" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UMG 위젯</text>
<text x="610" y="202" text-anchor="middle" font-size="11" fill="#495057">Blueprint 바인딩만 담당</text>
<rect x="212.5" y="61" width="65" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="245" y="74" text-anchor="middle" font-size="11" fill="#343a40">델리게이트</text>
<rect x="223.5" y="114" width="43" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="245" y="127" text-anchor="middle" font-size="11" fill="#343a40">리스너</text>
<rect x="212.5" y="167" width="65" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="245" y="180" text-anchor="middle" font-size="11" fill="#343a40">델리게이트</text>
<rect x="465.7" y="81.5" width="28.6" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="480" y="94.5" text-anchor="middle" font-size="11" fill="#343a40">Set</text>
<rect x="545.1" y="114" width="129.8" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="610" y="127" text-anchor="middle" font-size="11" fill="#343a40">FieldNotify (단방향)</text>
</svg>
</div>
<figcaption>HUD 데이터 흐름. 세 종류의 소스를 View가 받아 ViewModel로 넘기고, 위젯은 바인딩만 합니다.</figcaption>
</figure>

### 2. UI 프레임워크 (Lyra 패턴)

- 게임 코드는 `PushWidget(레이어 태그, 위젯)`만 호출합니다. `UIManagerSubsystem`이 `UIPolicy`를 통해 플레이어별 `RootLayout`을 만들고, 태그로 HUD / Menu / Modal 레이어를 찾아 넣습니다.
- 모든 화면은 `ActivatableWidget`을 상속하고, 활성화되면 입력 모드(Game / Menu / GameAndMenu)를 스스로 바꿉니다. 화면을 열고 닫을 때 입력 처리를 따로 짜지 않아도 됩니다.
- HUD 확장 위젯은 `UIExtensionData`로 비동기 로드해 태그 위치에 끼워 넣습니다.

<figure class="ndh-figure ndh-figure--diagram">
<div class="ndh-figure__scroll">
<svg class="ndh-diagram" viewBox="0 0 720 390" width="720" height="390" role="img" aria-label="Netkarma UI 프레임워크: 태그로 찾는 레이어 스택과 화면별 입력 모드" xmlns="http://www.w3.org/2000/svg">
<title>Netkarma UI 프레임워크: 태그로 찾는 레이어 스택과 화면별 입력 모드</title>
<defs><marker id="dg-nk-a-ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#495057"/></marker></defs>
<rect x="240" y="196" width="470" height="92" rx="10" fill="none" stroke="#adb5bd" stroke-dasharray="5 4"/>
<text x="250" y="213" font-size="12" font-weight="700" fill="#868e96">UNKMUIRootLayout</text>
<path d="M210,41 L260,41" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-a-ah)"/>
<path d="M460,41 L510,41" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-a-ah)"/>
<path d="M360,66 L360,110" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-a-ah)"/>
<path d="M510,135 L460,135" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-a-ah)"/>
<path d="M360,160 L360,182 L475,182 L475,196" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-a-ah)"/>
<path d="M475,288 L475,326" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-a-ah)"/>
<path d="M200,245 L240,242" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-a-ah)"/>
<rect x="10" y="16" width="200" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="110" y="38" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">게임 코드</text>
<text x="110" y="55" text-anchor="middle" font-size="11" fill="#495057">PlayerController 등</text>
<rect x="260" y="16" width="200" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="360" y="38" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UNKMUIManagerSubsystem</text>
<text x="360" y="55" text-anchor="middle" font-size="11" fill="#495057">GameInstanceSubsystem</text>
<rect x="510" y="16" width="200" height="50" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="610" y="38" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UNKMUIExtensionData</text>
<text x="610" y="55" text-anchor="middle" font-size="11" fill="#495057">비동기 로드 · 우선순위</text>
<rect x="510" y="110" width="200" height="50" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="610" y="132" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UNKMUIManagerSettings</text>
<text x="610" y="149" text-anchor="middle" font-size="11" fill="#495057">DeveloperSettings</text>
<rect x="260" y="110" width="200" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="360" y="132" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UNKMUIPolicy</text>
<text x="360" y="149" text-anchor="middle" font-size="11" fill="#495057">레이아웃 생성 · 화면 추가</text>
<rect x="10" y="220" width="190" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="105" y="242" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">ANKMGameState</text>
<text x="105" y="259" text-anchor="middle" font-size="11" fill="#495057">HUD 표시 여부</text>
<rect x="255" y="228" width="140" height="40" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="325" y="253" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">HUD</text>
<rect x="405" y="228" width="140" height="40" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="475" y="253" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Menu</text>
<rect x="555" y="228" width="140" height="40" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="625" y="253" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Modal</text>
<rect x="255" y="326" width="440" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="475" y="348" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UNKMUIActivatableWidget</text>
<text x="475" y="365" text-anchor="middle" font-size="11" fill="#495057">활성화되면 입력 모드(Game / Menu / GameAndMenu) 자동 전환</text>
<rect x="181.79999999999998" y="32" width="106.40000000000002" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="235" y="45" text-anchor="middle" font-size="11" fill="#343a40">PushWidget(태그)</text>
<rect x="469" y="32" width="32" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="485" y="45" text-anchor="middle" font-size="11" fill="#343a40">등록</text>
<rect x="344" y="79" width="32" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="360" y="92" text-anchor="middle" font-size="11" fill="#343a40">생성</text>
<rect x="469" y="126" width="32" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="485" y="139" text-anchor="middle" font-size="11" fill="#343a40">설정</text>
<rect x="457.6" y="298" width="34.8" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="475" y="311" text-anchor="middle" font-size="11" fill="#343a40">Push</text>
<rect x="198.5" y="234.5" width="43" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="220" y="247.5" text-anchor="middle" font-size="11" fill="#343a40">페이드</text>
</svg>
</div>
<figcaption>UI 프레임워크. 태그로 레이어를 찾고, 화면은 활성화될 때 입력 모드를 스스로 바꿉니다.</figcaption>
</figure>

### 3. 정비 화면과 영구 강화

- 상점 상호작용이나 단축키는 열기 메시지만 보내고, PlayerController가 받아 Modal 레이어에 정비 화면을 띄웁니다. 게임플레이 코드는 UI를 모릅니다.
- 상점·강화·제작·장착 4페이지가 각자 ViewModel을 가지고, 인벤토리 변경 이벤트로 목록을 갱신합니다.
- 강화 데이터를 무기 키(`FNKMPermanentUpgradeKey`) 기준으로 바꿔서, 무기를 교체해도 영구 강화 GameplayEffect가 다시 적용되게 했습니다. 강화 대상 무기를 늘릴 때 코드 수정이 필요 없습니다.

<figure class="ndh-figure ndh-figure--diagram">
<div class="ndh-figure__scroll">
<svg class="ndh-diagram" viewBox="0 0 720 390" width="720" height="390" role="img" aria-label="Netkarma 정비 화면과 강화 흐름: 게임플레이는 열기 메시지만 보내고 UI가 화면을 구성" xmlns="http://www.w3.org/2000/svg">
<title>Netkarma 정비 화면과 강화 흐름: 게임플레이는 열기 메시지만 보내고 UI가 화면을 구성</title>
<defs><marker id="dg-nk-c-ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#495057"/></marker></defs>
<rect x="10" y="100" width="440" height="74" rx="10" fill="none" stroke="#adb5bd" stroke-dasharray="5 4"/>
<text x="20" y="117" font-size="12" font-weight="700" fill="#868e96">페이지 (각자 ViewModel 보유)</text>
<path d="M180,41 L230,41" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-c-ah)"/>
<path d="M450,41 L500,41" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-c-ah)"/>
<path d="M605,66 L605,112" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-c-ah)"/>
<path d="M500,137 L450,137" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-c-ah)"/>
<path d="M178,164 L190,218" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-c-ah)"/>
<path d="M190,268 L190,294 L110,294 L110,320" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-c-ah)"/>
<path d="M210,345 L260,345" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-c-ah)"/>
<path d="M500,243 L320,243" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-nk-c-ah)"/>
<rect x="10" y="16" width="170" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="95" y="38" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">ANKMShop</text>
<text x="95" y="55" text-anchor="middle" font-size="11" fill="#495057">상호작용 · 단축키</text>
<rect x="230" y="16" width="220" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="340" y="38" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">GameplayMessage</text>
<text x="340" y="55" text-anchor="middle" font-size="11" fill="#495057">OpenMaintenance 채널</text>
<rect x="500" y="16" width="210" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="605" y="38" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">ANKMPlayerController</text>
<text x="605" y="55" text-anchor="middle" font-size="11" fill="#495057">Modal 레이어에 Push</text>
<rect x="500" y="112" width="210" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="605" y="134" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UNKMUIMaintenance</text>
<text x="605" y="151" text-anchor="middle" font-size="11" fill="#495057">SwitchTab · 상점 전달</text>
<rect x="20" y="126" width="100" height="38" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="70" y="150" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Shop</text>
<rect x="128" y="126" width="100" height="38" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="178" y="150" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Upgrade</text>
<rect x="236" y="126" width="100" height="38" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="286" y="150" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Craft</text>
<rect x="344" y="126" width="100" height="38" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="394" y="150" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Equip</text>
<rect x="60" y="218" width="260" height="50" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="190" y="240" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UNKMUIUpgradeViewModel</text>
<text x="190" y="257" text-anchor="middle" font-size="11" fill="#495057">RequestUpgrade</text>
<rect x="500" y="218" width="210" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="605" y="240" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UNKMInventoryComponent</text>
<text x="605" y="257" text-anchor="middle" font-size="11" fill="#495057">변경 이벤트</text>
<rect x="10" y="320" width="200" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="110" y="342" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">ANKMShop</text>
<text x="110" y="359" text-anchor="middle" font-size="11" fill="#495057">UpgradeWeapon</text>
<rect x="260" y="320" width="300" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="410" y="342" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">FNKMPermanentUpgradeKey</text>
<text x="410" y="359" text-anchor="middle" font-size="11" fill="#495057">무기를 바꿔도 영구 강화 GE 유지</text>
<rect x="172.1" y="32" width="65.80000000000001" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="205" y="45" text-anchor="middle" font-size="11" fill="#343a40">Broadcast</text>
<rect x="445.2" y="32" width="59.60000000000001" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="475" y="45" text-anchor="middle" font-size="11" fill="#343a40">Listener</text>
<rect x="461" y="128" width="28" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="475" y="141" text-anchor="middle" font-size="11" fill="#343a40">탭</text>
<rect x="204.2" y="336" width="61.6" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="235" y="349" text-anchor="middle" font-size="11" fill="#343a40">GE 재적용</text>
<rect x="379.9" y="234" width="60.2" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="410" y="247" text-anchor="middle" font-size="11" fill="#343a40">목록 갱신</text>
</svg>
</div>
<figcaption>정비 화면과 강화 흐름. 게임플레이는 열기 메시지만 보내고, 화면 구성은 UI가 맡습니다.</figcaption>
</figure>

### 4. 그 외 구현

<div class="ndh-figrow">
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/netkarma/water-vfx.jpg' | relative_url }}" alt="분홍 의상의 캐릭터 주변으로 물줄기 이펙트가 뻗어 나가는 장면" width="940" height="1032" loading="lazy"><figcaption>물 VFX: 물줄기·물방울·트레일 (Niagara)</figcaption></figure>
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/netkarma/spawn-sim.jpg' | relative_url }}" alt="웨이브 시간에 따른 적 종류별 등장 분포 곡선 그래프" width="1200" height="566" loading="lazy"><figcaption>스폰 기획 시뮬레이터: 적 종류별 등장 시점 분포</figcaption></figure>
</div>

- **물 VFX**: 노멀·물결·왜곡 텍스처를 직접 만들고, 물방울·물결·수면 머티리얼과 Niagara 이미터를 타이밍별로 나눠 발사·피격·트레일 이펙트를 만들었습니다.
- **잔상 트레일**: `PoseableMesh`로 플레이어 포즈를 복사한 잔상을 남기고, 잔상 액터는 메시별 풀에 반납해 생성·파괴 비용을 줄였습니다. 잔상용 메시는 따로 경량화했습니다.
- **스폰 기획 (초기 구현)**: 게이트 8개 중 후보 2개를 뽑아 덜 쓴 쪽을 고르고, 적 종류별 등장 시점을 정규분포로 배치했습니다. 시작·끝에 몰리는 문제는 clamp 대신 기각 샘플링으로 해결했습니다. 이후 웨이브 매니저는 팀원이 확장했습니다.
- **캐릭터**: 톤이 맞지 않던 적 캐릭터를 리깅을 고려한 루프 구조로 다시 리토폴로지했고, 플레이어 캐릭터의 툰 머티리얼(얼굴 SDF 그림자, 눈 깜빡임)을 작업했습니다.

## 트러블슈팅

### 화면을 빠르게 열고 닫으면 위젯이 사라지지 않음

- **문제**: 라디얼 메뉴나 정보 패널을 연타하면 닫힌 위젯이 화면에 남았습니다.
- **원인**: Widget Reflector로 확인하니 Common UI의 애니메이션 스위처가 전환 애니메이션이 끝나기를 기다렸다가 Push/Pop을 처리했습니다. 애니메이션 도중에 들어온 닫기·열기 요청이 엇갈리면서 위젯이 남았습니다.
- **해결**: 입력 잠금 타이머는 반응성을 해쳐서 쓰지 않았습니다. 대신 애니메이션이 재생 중이면 토글 입력을 무시하고, 활성 상태일 때만 비활성화하며, 위젯 포인터는 `OnDeactivated`에서 비운 뒤에만 새로 Push하도록 바꿨습니다.
- **결과**: 입력 잠금 타이머 없이도 연타 시 위젯이 남는 문제를 막았습니다.

### 스폰이 웨이브 시작·끝에 몰림

- **문제**: 정규분포로 뽑은 등장 시점을 웨이브 길이에 맞춰 잘라내자(clamp) 시작과 끝 지점에 적이 몰렸습니다.
- **원인**: 범위를 벗어난 값이 모두 경계값 하나로 모였습니다.
- **해결**: 범위 밖 값은 다시 뽑는 기각 샘플링으로 바꿨습니다. 한 번에 범위 밖일 확률(0.6587)을 기준으로 실패 확률 1% 이하가 되는 재시도 횟수(11회 이상)를 계산하고, 여유 있게 15회로 정했습니다.
- **결과**: 등장 시점이 의도한 분포대로 퍼졌고, 기획용 시뮬레이터 위젯으로 결과를 확인했습니다.

## 기술

- Unreal Engine 5.7, C++, GAS, Common UI, MVVM(FieldNotify), GameplayMessage
- Niagara, 머티리얼 에디터, Blender
