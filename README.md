<p align="center"><img src="docs/images/icon.png" width="112" alt="아리덱 아이콘"></p>

<h1 align="center">아리덱 · Ari Deck</h1>

<p align="center"><b>AI 가 실행하는 앱 플랫폼</b><br>필요한 앱을 한두 줄로 설명하면, 안에 있는 AI 에이전트가 만들어 바로 보여 줍니다.</p>

<p align="center"><a href="https://arideck.app">홈페이지</a> · <a href="#리눅스-호스트">리눅스 호스트</a> · <a href="#템플릿">템플릿</a> · <a href="README.en.md">English</a></p>

<picture>
  <source media="(max-width: 640px) and (prefers-color-scheme: dark)" srcset="docs/images/hero-dark-narrow-ko.webp">
  <source media="(max-width: 640px)" srcset="docs/images/hero-narrow-ko.webp">
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/hero-dark-ko.webp">
  <img src="docs/images/hero-ko.webp" alt="재고 관리 앱의 창. 왼쪽에는 품목 수와 월별 입출고 차트가 있고, 오른쪽 대화창에서 에이전트가 적정 재고보다 적은 품목 네 개를 알려 줍니다.">
</picture>

> [!NOTE]
> **데스크톱 앱(macOS)은 아직 공개 전입니다.** 지금 받을 수 있는 것은 [리눅스 호스트](#리눅스-호스트)와 [템플릿](#템플릿)입니다.
> 사진은 개발 중인 앱의 화면이고, 안의 자료는 꾸민 예시입니다.

아리덱은 한 번만 설치합니다. 앞으로 쓰는 앱은 모두 그 안에 들어가고, 이 앱을 **아리앱**이라고 부릅니다. 회계, 재고, 우리 회사 방식의 ERP 처럼 회사가 직접 만들어 쓰는 업무 앱에 가장 잘 맞습니다. ARI 는 Agent-Rendered Interface 의 줄임말입니다.

## 이런 앱입니다

### 설명 한 줄이면 앱이 됩니다

제목과, 무엇을 하는 앱인지 한두 줄만 적습니다. 에이전트가 첫 화면과 기능을 만들고, 고치고 싶은 곳은 대화로 말하면 됩니다.

<picture>
  <source media="(max-width: 640px)" srcset="docs/images/make-narrow-ko.webp">
  <img src="docs/images/make-ko.webp" alt="왼쪽은 새 앱 만들기 창에 경비 관리 앱의 제목과 설명을 적은 모습, 오른쪽은 에이전트가 그 앱의 화면을 그리고 있는 미리보기입니다.">
</picture>

### 만든 앱이 한곳에 모입니다

앱 목록에서 열고, 찾고, 새 앱을 만듭니다. 받은 앱 파일이나 폴더도 여기에서 더합니다.

<picture>
  <source media="(max-width: 640px)" srcset="docs/images/list-narrow-ko.webp">
  <img src="docs/images/list-ko.webp" alt="아리덱의 앱 목록. 재고 관리, 경비 관리, 할 일, 고객 관리 같은 앱의 아이콘이 모여 있습니다.">
</picture>

### 초대한 사람과 함께 씁니다

같은 네트워크의 사람들과 앱을 함께 쓰고, 밖에서는 암호화된 중계로 연결합니다. 데이터는 앱 주인의 컴퓨터에만 저장됩니다.

<picture>
  <source media="(max-width: 640px)" srcset="docs/images/share-narrow-ko.webp">
  <img src="docs/images/share-ko.webp" alt="왼쪽은 팀 할 일 앱을 서버로 열기 전에 누가 무엇을 할 수 있는지 보여 주는 확인 창, 오른쪽은 초대받은 사람이 그 앱에 접속한 화면입니다.">
</picture>

### 바깥 연결은 허락한 곳만

앱이 바깥 서비스에 접속하려면 먼저 물어봅니다. 저장하는 데이터는 앱마다 따로 잠가서 보관합니다.

<picture>
  <source media="(max-width: 640px)" srcset="docs/images/connect-narrow-ko.webp">
  <img src="docs/images/connect-ko.webp" alt="재고 관리 앱이 바깥 주소에 연결하기 전에 뜨는 확인 창. 주소와 요청의 종류를 보여 주고 거부와 허용 단추가 있습니다.">
</picture>

## 리눅스 호스트

`ari-deck-host` 는 리눅스 서버 한 대에서 **웹 서비스**와 **공유하는 아리앱**을 아리덱 중계 서버를 거쳐 밖으로 내놓는 프로그램입니다. 창이 없고, 설정 파일 하나(`/etc/ari-deck/host.toml`)와 명령줄로 씁니다.

- **웹 서비스**: 서버의 `127.0.0.1` 에서 도는 서비스를 `https://<이름>.arideck.app` 으로 내놓습니다. 앞에 초대 링크·기기 등록·주인 승인의 앞문이 섭니다. 공인 인증서는 서버가 직접 받습니다.
- **아리앱 공유**: 서명된 `.ari` 로 설치한 아리앱의 주인이 되어, 다른 곳의 아리덱이 초대 링크로 들어와 함께 씁니다.
- **내용을 볼 수 없는 중계**: 중계는 내용을 볼 수 없습니다. 서버의 포트를 열 필요도 없습니다(서버가 중계로 나가는 연결 하나를 겁니다).

### 설치

```bash
curl -fsSL https://arideck.app/install.sh | sh
```

이 저장소에서 바로 받아도 같습니다.

```bash
curl -fsSL https://github.com/TypoStudio/arideck/raw/main/install.sh | sh
```

- **받는 것**: `amd64`·`arm64`. 서버에 맞춰 `.deb`·`.rpm`·정적 실행 파일 가운데 하나를 [릴리스](https://github.com/TypoStudio/arideck/releases)에서 받습니다.
- **확인**: 스크립트에 박힌 SHA-256 과 맞지 않으면 아무것도 설치하지 않습니다.
- **업데이트**: 같은 줄을 다시 돌립니다. 설정과 `/var/lib/ari-deck` 는 그대로입니다.
- **옵션**: `… | sh -s -- --version <x.y.z>`, `… | sh -s -- --method deb|rpm|tar`
- **중계 키**: 설치가 끝나면 이 서버의 중계 키가 찍힙니다. 중계 운영자에게 주거나, 이름마다 등록 코드를 받습니다.

### 시작

```bash
# 1. 서비스와 앱을 적습니다
sudoedit /etc/ari-deck/host.toml

# 2. 설정을 확인합니다 (문제를 한 번에 모두 보입니다)
sudo -u ari-deck ari-deck-host check /etc/ari-deck/host.toml

# 3. 켭니다
sudo systemctl enable --now ari-deck-host
sudo -u ari-deck ari-deck-host status

# 4. 초대합니다 (링크는 비밀입니다. 쓸 사람에게만 보냅니다)
sudo -u ari-deck ari-deck-host invite <서비스>
sudo -u ari-deck ari-deck-host devices <서비스> approve <기기>
```

설정 틀은 `ari-deck-host sample-config` 로 볼 수 있습니다.

지우기: `sudo apt remove ari-deck-host`(또는 `dnf remove`). 설정과 `/var/lib/ari-deck` 는 남습니다.

## 템플릿

[`templates/`](templates) 에 아리덱에서 바로 열어 쓰고 고쳐 쓸 수 있는 아리앱이 있습니다. 첫 템플릿은 [아리베이스](https://github.com/TypoStudio/ari-base)의 메모를 옮긴 [`memo`](templates/memo) 입니다.

아리덱 앱 목록의 **폴더에서 앱 추가**로 그 폴더를 고르면 됩니다.

## 이 저장소와 라이선스

이 저장소에는 아리덱의 소스가 없습니다. 설치 스크립트, 소개, 템플릿, 릴리스 파일만 있습니다.

아리덱과 `ari-deck-host` 는 오픈 소스가 아닙니다. 템플릿은 Apache License 2.0 입니다.

© 2026 TypoStudio
