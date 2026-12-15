---
title: "Chimera (인간지네)"
slug: ch4-proto
period_start: "2026-08"
period_end: "2026-09"
org: "내일배움캠프 Unreal 트랙 팀 프로젝트"
team_size: 5
role: [고어·혈흔 시스템, 키메라 애니메이션, HUD, 데이터 파이프라인]
contribution: "커밋 689개 중 139개 (팀 내 2위) · 게임 모듈 코드 103,272줄 중 30,724줄 (30%)"
tools: [Unreal Engine 5.7, C++, Niagara, Control Rig, Steam 리슨 서버]
tags: [game, unreal]
featured: true
order: 2
visibility: public
summary: "여러 명이 몸 하나(키메라)를 나눠 조종하는 협동 물리 퍼즐 게임. 고어 모듈·키메라 애니메이션·HUD·데이터 파이프라인 담당"
repo: "https://github.com/Nextdoorhydra/ch4-proto"
cover: /assets/images/projects/ch4-proto/hud-ingame.jpg
---

플레이어들이 키메라 한 마리의 머리·팔·다리를 나눠 맡아, 협동 주행과 협동 퍼즐로 도착 지점까지 가는 멀티플레이 물리 퍼즐 게임입니다. 서버는 Steam 리슨 서버입니다.
5인 팀에서 **혈흔·절단 연출(Gore 모듈)**, **키메라 다리·촉수 애니메이션**, **HUD**, **다리 홀드 조작**, 그리고 구글 시트 기반 **데이터 파이프라인(DataForge)**을 맡았습니다.

[플레이 영상 (YouTube)](https://www.youtube.com/watch?v=yUxbpW2WE58)

## 핵심 기여

- **Gore 모듈 단독 설계**: 게임 코드는 메시지만 보내고, 혈흔 4종(피격·파괴·벽 혈흔·웅덩이)은 모듈이 처리
- **물리와 비주얼 분리**: 물리 프록시는 그대로 두고, 보이는 몸·다리·촉수는 로컬 비주얼 레이어가 따라 그림
- **절차적 다리 애니메이션**: 다리 FSM + 지형 레이캐스트 + Sine IK로 발 미끄러짐 없이 걷기
- **DataForge 데이터 파이프라인**: 시트·CSV → 규칙 → 미리보기 → DataTable·DataAsset. 에디터 플러그인(DataForge·GoogleSheetLoader) 약 2만 5천 줄을 게임 모듈과 별도로 단독 작성

## 주요 구현

### 1. 혈흔·절단 연출 (Gore 모듈)

- **구조**: 서버가 피격·파괴를 판정해 Multicast로 알리면, 클라이언트에서 GameplayMessage → `UCMBloodSubsystem`이 이벤트를 하나의 형식(`FCMBloodEvent`)으로 정리하고 `BloodDefinition`을 찾아 Niagara·데칼·피 웅덩이로 나눠 실행합니다.
- **네트워크**: 잦은 피격 연출은 Unreliable, 한 번뿐인 파괴는 Reliable로 보냈습니다.
- **데칼 풀**: 벽·바닥 혈흔은 풀링하고 오래된 것부터 회수해서 개수가 계속 늘지 않습니다.
- **부위 절단**: 피벗·본 계층·웨이트를 유지한 채 스켈레탈 메시를 나누고, 단면 캡에 전용 머티리얼 슬롯을 두고, 노멀을 옮겨 이음새를 없앤 뒤 Leader Pose로 동기화했습니다. 머리·양팔·양다리 5부위가 떨어집니다.

<figure class="ndh-figure ndh-figure--diagram">
<div class="ndh-figure__scroll">
<svg class="ndh-diagram" viewBox="0 0 720 460" width="720" height="460" role="img" aria-label="Chimera 고어 파이프라인: 게임플레이는 메시지만 보내고, 연출은 CMGore 모듈이 처리" xmlns="http://www.w3.org/2000/svg">
<title>Chimera 고어 파이프라인: 게임플레이는 메시지만 보내고, 연출은 CMGore 모듈이 처리</title>
<defs><marker id="dg-ch-a-ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#495057"/></marker></defs>
<path d="M190,66 L190,88 L360,88 L360,110" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-a-ah)"/>
<path d="M530,66 L530,88 L360,88 L360,110" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-a-ah)"/>
<path d="M360,160 L360,204" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-a-ah)"/>
<path d="M490,229 L540,229" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-a-ah)"/>
<path d="M360,254 L360,282 L120,282 L120,310" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-a-ah)"/>
<path d="M360,254 L360,310" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-a-ah)"/>
<path d="M360,254 L360,282 L600,282 L600,310" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-a-ah)"/>
<path d="M600,360 L600,400" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-a-ah)"/>
<path d="M500,423 L360,423 L360,360" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-a-ah)"/>
<rect x="60" y="16" width="260" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="190" y="38" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UCMGoreResponseComponent</text>
<text x="190" y="55" text-anchor="middle" font-size="11" fill="#495057">피격 반응 · 서버 판정 → Multicast</text>
<rect x="400" y="16" width="260" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="530" y="38" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UCMDismembermentComponent</text>
<text x="530" y="55" text-anchor="middle" font-size="11" fill="#495057">절단 · 래그돌 전환 (서버)</text>
<rect x="230" y="110" width="260" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="360" y="132" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UGameplayMessageSubsystem</text>
<text x="360" y="149" text-anchor="middle" font-size="11" fill="#495057">GameplayTag 채널별 메시지</text>
<rect x="230" y="204" width="260" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="360" y="226" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UCMBloodSubsystem</text>
<text x="360" y="243" text-anchor="middle" font-size="11" fill="#495057">FCMBloodEvent 하나로 정규화</text>
<rect x="540" y="204" width="170" height="50" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="625" y="226" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">BloodDefinition</text>
<text x="625" y="243" text-anchor="middle" font-size="11" fill="#495057">Registry DataAsset</text>
<rect x="20" y="310" width="200" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="120" y="332" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">FCMBloodVFXExecutor</text>
<text x="120" y="349" text-anchor="middle" font-size="11" fill="#495057">Niagara 생성</text>
<rect x="260" y="310" width="200" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="360" y="332" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UCMBloodSurfaceSubsystem</text>
<text x="360" y="349" text-anchor="middle" font-size="11" fill="#495057">데칼 풀 · 오래된 것부터 회수</text>
<rect x="500" y="310" width="200" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="600" y="332" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UCMBloodPoolSource</text>
<text x="600" y="349" text-anchor="middle" font-size="11" fill="#495057">피 웅덩이</text>
<rect x="500" y="400" width="200" height="46" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="600" y="420" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UCMBloodTransfer</text>
<text x="600" y="437" text-anchor="middle" font-size="11" fill="#495057">웅덩이 통과 → 자국</text>
<rect x="220.39999999999998" y="79" width="109.20000000000003" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="275" y="92" text-anchor="middle" font-size="11" fill="#343a40">BroadcastMessage</text>
<rect x="330.2" y="173" width="59.60000000000001" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="360" y="186" text-anchor="middle" font-size="11" fill="#343a40">Listener</text>
<rect x="484.9" y="220" width="60.2" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="515" y="233" text-anchor="middle" font-size="11" fill="#343a40">정의 조회</text>
<rect x="394.4" y="414" width="71.2" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="430" y="427" text-anchor="middle" font-size="11" fill="#343a40">자국 스탬프</text>
</svg>
</div>
<figcaption>Gore 파이프라인. 게임플레이 코드는 메시지만 보내고, 연출은 Gore 모듈이 처리합니다.</figcaption>
</figure>

### 2. 키메라 애니메이션 (다리·촉수)

<div class="ndh-figrow">
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ch4-proto/leg-ik.jpg' | relative_url }}" alt="여러 다리가 지면을 디디며 이동하는 키메라를 위에서 본 장면" width="514" height="402" loading="lazy"><figcaption>다리 FSM + IK가 적용된 키메라 (위에서 본 모습)</figcaption></figure>
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ch4-proto/wrap-tentacle.jpg' | relative_url }}" alt="붉은 촉수가 물체 표면을 감싸며 자라는 장면" width="549" height="545" loading="lazy"><figcaption>Wrap Tentacle: 오브젝트를 감싸며 자라는 촉수</figcaption></figure>
</div>

- **다리 FSM**: Grounded 상태에서는 발을 월드에 고정해 미끄러짐을 없애고, 몸과의 거리가 임계값을 넘으면 Stepping으로 다시 디딥니다. 인접한 다리끼리 스텝 타이밍을 맞췄습니다.
- **지형 대응**: 아래로 레이캐스트해 지면을 찾고 바닥 노멀에 맞춰 발목을 정렬합니다. 발 궤적은 `h·sin(πt)`이고, 폴 벡터로 관절 뒤틀림을 막았습니다.
- **촉수**: Wrap Tentacle은 면적 가중 샘플링으로 감쌀 위치를 고르고, ProceduralMesh로 8각 튜브를 실시간 생성합니다. Idle Tentacle은 SplineMesh로 성장·대기·수축을 반복합니다.

<figure class="ndh-figure ndh-figure--diagram">
<div class="ndh-figure__scroll">
<svg class="ndh-diagram" viewBox="0 0 720 380" width="720" height="380" role="img" aria-label="Chimera 물리·비주얼 분리: 물리 프록시는 그대로 두고, 보이는 몸은 로컬 비주얼 레이어가 따라 그림" xmlns="http://www.w3.org/2000/svg">
<title>Chimera 물리·비주얼 분리: 물리 프록시는 그대로 두고, 보이는 몸은 로컬 비주얼 레이어가 따라 그림</title>
<defs><marker id="dg-ch-b-ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#495057"/></marker></defs>
<rect x="10" y="8" width="250" height="364" rx="10" fill="none" stroke="#adb5bd" stroke-dasharray="5 4"/>
<text x="20" y="25" font-size="12" font-weight="700" fill="#868e96">물리 · 게임플레이 (서버 권한)</text>
<rect x="290" y="8" width="420" height="364" rx="10" fill="none" stroke="#adb5bd" stroke-dasharray="5 4"/>
<text x="300" y="25" font-size="12" font-weight="700" fill="#868e96">비주얼 레이어 (로컬 연출 · 서버에서는 생략)</text>
<path d="M240,76 L310,76" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-b-ah)"/>
<path d="M500,76 L520,76" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-b-ah)"/>
<path d="M240,186 L310,186" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-b-ah)"/>
<path d="M500,186 L520,186" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-b-ah)"/>
<path d="M405,102 L405,160" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-b-ah)"/>
<path d="M405,212 L405,280" fill="none" stroke="#495057" stroke-width="1.4" stroke-dasharray="5 4" marker-end="url(#dg-ch-b-ah)"/>
<path d="M500,306 L520,306" fill="none" stroke="#495057" stroke-width="1.4" stroke-dasharray="5 4" marker-end="url(#dg-ch-b-ah)" marker-start="url(#dg-ch-b-ah)"/>
<rect x="30" y="50" width="210" height="52" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="135" y="73" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">ACMChimera</text>
<text x="135" y="90" text-anchor="middle" font-size="11" fill="#495057">세그먼트 물리 · 이동 프록시</text>
<rect x="30" y="160" width="210" height="52" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="135" y="183" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">다리 파츠 (물리)</text>
<text x="135" y="200" text-anchor="middle" font-size="11" fill="#495057">홀드 시간 → 힘 곡선</text>
<rect x="30" y="280" width="210" height="52" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="135" y="303" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">피격 · 파괴 판정</text>
<text x="135" y="320" text-anchor="middle" font-size="11" fill="#495057">Multicast → Gore 모듈</text>
<rect x="310" y="50" width="190" height="52" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="405" y="73" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">BodySegmentActor</text>
<text x="405" y="90" text-anchor="middle" font-size="11" fill="#495057">세그먼트별 스켈레탈 비주얼</text>
<rect x="520" y="50" width="170" height="52" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="605" y="73" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">VisualDefinition</text>
<text x="605" y="90" text-anchor="middle" font-size="11" fill="#495057">머리 · 몸 · 꼬리 프리셋</text>
<rect x="310" y="160" width="190" height="52" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="405" y="183" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">다리 FSM + IK</text>
<text x="405" y="200" text-anchor="middle" font-size="11" fill="#495057">Grounded ↔ Stepping</text>
<rect x="520" y="160" width="170" height="52" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="605" y="183" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">지형 레이캐스트</text>
<text x="605" y="200" text-anchor="middle" font-size="11" fill="#495057">발목 정렬 · Sine 궤적</text>
<rect x="310" y="280" width="190" height="52" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="405" y="303" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Wrap Tentacle</text>
<text x="405" y="320" text-anchor="middle" font-size="11" fill="#495057">ProceduralMesh 튜브</text>
<rect x="520" y="280" width="170" height="52" rx="8" fill="#fdf0e3" stroke="#d9480f" stroke-width="1.5"/>
<text x="605" y="303" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Idle Tentacle</text>
<text x="605" y="320" text-anchor="middle" font-size="11" fill="#495057">SplineMesh · 생애주기</text>
<rect x="228" y="67" width="94.00000000000001" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="275" y="80" text-anchor="middle" font-size="11" fill="#343a40">Transform 추종</text>
<rect x="250.4" y="177" width="49.2" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="275" y="190" text-anchor="middle" font-size="11" fill="#343a40">발 위치</text>
</svg>
</div>
<figcaption>물리·비주얼 분리. 비주얼 레이어는 로컬 연출 전용이라 서버에서는 만들지 않습니다.</figcaption>
</figure>

### 3. 다리 홀드 조작과 HUD

<div class="ndh-figrow">
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ch4-proto/hold-force-curve.jpg' | relative_url }}" alt="홀드 시간에 따라 힘이 35%에서 1000%까지 오르는 곡선 그래프" width="598" height="511" loading="lazy"><figcaption>다리 홀드 시간별 힘 곡선 (35% ~ 1000%)</figcaption></figure>
<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ch4-proto/hud-ingame.jpg' | relative_url }}" alt="녹색 와이어프레임으로 키메라 파츠와 담당 키를 보여주는 HUD" width="778" height="438" loading="lazy"><figcaption>파츠별 키가 표시된 와이어프레임 HUD (왼쪽 아래)</figcaption></figure>
</div>

- **홀드 힘 곡선**: 짧게 누르면 일정한 힘(0.25초까지 35%), 0.25~1초는 빠르게 올라가고(200%), 1~3초는 과충전 구간으로 최대 1000%까지 올라갑니다.
- **HUD**: 키메라의 각 파츠를 녹색 와이어프레임으로 그리고, 누가 어느 키로 어느 파츠를 잡았는지 보여줍니다.

### 4. DataForge: 데이터 파이프라인

- 구글 시트·CSV·JSON을 어댑터로 읽어 정규화한 뒤, 규칙 세트로 컴파일해 DataTable·DataAsset을 만듭니다.
- 적용 전에 변경 내용을 반드시 미리 보게 했고, 에셋 이름이 바뀌어도 연결이 끊기지 않도록 자동 동기화(Reconciler)를 넣었습니다.
- 기획 수치는 시트에서 고친 뒤 미리보기·적용만 하면 되어, 밸런싱에 코드 수정이 필요 없습니다.

<figure class="ndh-figure ndh-figure--diagram">
<div class="ndh-figure__scroll">
<svg class="ndh-diagram" viewBox="0 0 720 320" width="720" height="320" role="img" aria-label="Chimera DataForge: 시트·CSV를 규칙으로 컴파일해 에셋을 만드는 에디터 파이프라인" xmlns="http://www.w3.org/2000/svg">
<title>Chimera DataForge: 시트·CSV를 규칙으로 컴파일해 에셋을 만드는 에디터 파이프라인</title>
<defs><marker id="dg-ch-c-ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#495057"/></marker></defs>
<path d="M160,43 L195,77" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-c-ah)"/>
<path d="M160,113 L195,77" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-c-ah)"/>
<path d="M355,77 L385,77" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-c-ah)"/>
<path d="M535,77 L565,77" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-c-ah)"/>
<path d="M637.5,102 L637.5,170" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-c-ah)"/>
<path d="M565,195 L535,195" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-c-ah)"/>
<path d="M385,195 L355,195" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-c-ah)"/>
<path d="M460,262 L460,220" fill="none" stroke="#495057" stroke-width="1.4" marker-end="url(#dg-ch-c-ah)"/>
<rect x="10" y="20" width="150" height="46" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="85" y="40" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Google Sheet</text>
<text x="85" y="57" text-anchor="middle" font-size="11" fill="#495057">GoogleSheetLoader 캐시</text>
<rect x="10" y="90" width="150" height="46" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="85" y="118" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">CSV / JSON</text>
<rect x="195" y="52" width="160" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="275" y="74" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">SourceAdapter</text>
<text x="275" y="91" text-anchor="middle" font-size="11" fill="#495057">IDataForgeSourceAdapter</text>
<rect x="385" y="52" width="150" height="50" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="460" y="74" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">FDataForgeDataSet</text>
<text x="460" y="91" text-anchor="middle" font-size="11" fill="#495057">정규화된 행</text>
<rect x="565" y="52" width="145" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="637.5" y="74" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">UDataForgeRuleSet</text>
<text x="637.5" y="91" text-anchor="middle" font-size="11" fill="#495057">규칙 컴파일</text>
<rect x="565" y="170" width="145" height="50" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="637.5" y="192" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Preview</text>
<text x="637.5" y="209" text-anchor="middle" font-size="11" fill="#495057">변경 미리보기 (필수)</text>
<rect x="385" y="170" width="150" height="50" rx="8" fill="#eaf6ee" stroke="#2b8a3e" stroke-width="1.5"/>
<text x="460" y="192" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">Apply</text>
<text x="460" y="209" text-anchor="middle" font-size="11" fill="#495057">DataTable · DA/PDA</text>
<rect x="195" y="170" width="160" height="50" rx="8" fill="#f2f2f4" stroke="#868e96" stroke-width="1.5"/>
<text x="275" y="192" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">게임 런타임</text>
<text x="275" y="209" text-anchor="middle" font-size="11" fill="#495057">생성된 에셋 사용</text>
<rect x="385" y="262" width="150" height="46" rx="8" fill="#e8eefc" stroke="#3b5bdb" stroke-width="1.5"/>
<text x="460" y="282" text-anchor="middle" font-size="13" font-weight="700" fill="#212529">AutoReconciler</text>
<text x="460" y="299" text-anchor="middle" font-size="11" fill="#495057">동기화 · 이름 변경 복구</text>
<rect x="349.5" y="68" width="41" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="370" y="81" text-anchor="middle" font-size="11" fill="#343a40">Fetch</text>
<rect x="525.4" y="186" width="49.2" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="550" y="199" text-anchor="middle" font-size="11" fill="#343a40">확인 후</text>
<rect x="444" y="232" width="32" height="17" rx="4" fill="#ffffff" opacity="0.92"/>
<text x="460" y="245" text-anchor="middle" font-size="11" fill="#343a40">유지</text>
</svg>
</div>
<figcaption>DataForge. 시트를 규칙으로 컴파일해 에셋을 만들고, 미리보기 후 적용합니다.</figcaption>
</figure>

<figure class="ndh-figure"><img src="{{ '/assets/images/projects/ch4-proto/coop-puzzle.jpg' | relative_url }}" alt="키메라가 협동 퍼즐 구간을 지나가는 인게임 장면" width="628" height="412" loading="lazy"><figcaption>게임 화면: 협동 퍼즐 구간 (팀 공동 작업)</figcaption></figure>

## 기술

- Unreal Engine 5.7, C++ (코드의 약 98%), Niagara, Control Rig, ProceduralMesh / SplineMesh
- GameplayMessage 기반 모듈 분리, Steam 리슨 서버 멀티플레이
