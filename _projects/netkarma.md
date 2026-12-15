---
title: "Netkarma (4-Karma)"
slug: netkarma
period_start: "2026-06"
period_end: "2026-07"
org: "내일배움캠프 Unreal 트랙 팀 프로젝트"
team_size: 5
role: [UI 코어 개발, 모델링]
tools: [Unreal Engine 5.7, C++, GAS, Common UI]
tags: [game, unreal, ui]
featured: true
order: 3
visibility: public
summary: "UE 5.7 TPS 로그라이트 서바이벌. 정비 화면·HUD 등 UI 코어 개발과 모델링 담당"
repo: "https://github.com/NBcampUnrealTrack/9th-Team4-CH3-Project"
---

## 개요

아이돌 사인회를 지키기 위해 몰려드는 인파를 정화하며 10개 웨이브를 버티는 TPS 로그라이트 서바이벌 게임입니다.
무기·증강·시련 조합으로 판마다 다른 빌드를 만들고, 웨이브 사이 정비 시간에 상점·강화·제작으로 성장합니다.
전투는 Gameplay Ability System(GAS), UI는 Common UI 기반입니다.

## 내 역할

- **정비 화면 UI**: 웨이브 사이에 쓰는 상점·강화·제작·장착 페이지 구성과 탭 흐름
- **전투 HUD**: 무기·탄약 표시, 합성탄 구성을 보여주는 재장전 라디얼 메뉴, 웨이브 디스크, 웨이브 코인(스타일 포인트), 데미지 텍스트
- **증강·시련 표시**: View / ViewModel 구조로 증강·시련 정보를 HUD에 연결
- **흐름 UI**: 엔딩(승리 분기) 화면, 컷신·QTE 중 HUD 숨김
- **데이터 구조**: 영구 강화 대상 무기를 늘릴 수 있도록 강화 데이터의 키 구조와 최대 레벨 처리를 정리
- **캐릭터 연출**: 플레이어 얼굴 SDF 그림자, 자동 눈 깜빡임
- **모델링·UI 아이콘**: 3D 모델링, 증강·강화·웨이브 디스크 등 UI 아이콘 제작
