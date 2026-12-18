# Ari Deck · 아리덱

**AI 가 실행하는 앱 플랫폼** — ARI = Agent-Rendered Interface.
아리덱을 한 번 설치하고, 필요한 앱을 한두 줄로 설명하면 안에 있는 AI 에이전트가 앱(아리앱)을 만들어 바로 보여 줍니다. 회사가 직접 만들어 쓰는 업무 앱(회계, 재고, 우리 회사 방식의 ERP 같은 도구)에 가장 잘 맞습니다.

- 홈페이지: <https://arideck.app>
- 아리덱 데스크톱 앱(macOS)은 아직 공개 전입니다.
- 이 저장소에는 아리덱의 소스가 없습니다. 설치 스크립트, 소개, 릴리스 파일만 있습니다.

[English](#english)

## 리눅스 호스트

`ari-deck-host` 는 리눅스 서버 한 대에서 **웹 서비스**와 **공유하는 아리앱**을 아리덱 중계 서버를 거쳐 밖으로 내놓는 프로그램입니다. 창이 없고, 설정 파일 하나(`/etc/ari-deck/host.toml`)와 명령줄로 씁니다.

- 웹 서비스: 서버의 `127.0.0.1` 에서 도는 서비스를 `https://<이름>.arideck.app` 으로 내놓습니다. 앞에 초대 링크·기기 등록·주인 승인의 앞문이 섭니다. 공인 인증서는 서버가 직접 받습니다.
- 아리앱 공유: 서명된 `.ari` 로 설치한 아리앱의 주인이 되어, 다른 곳의 아리덱이 초대 링크로 들어와 함께 씁니다.
- 중계는 내용을 볼 수 없습니다. 서버의 포트를 열 필요도 없습니다(서버가 중계로 나가는 연결 하나를 겁니다).

### 설치

```bash
curl -fsSL https://arideck.app/install.sh | sh
# 또는
curl -fsSL https://github.com/TypoStudio/arideck/raw/main/install.sh | sh
```

- `amd64`·`arm64`. 서버에 맞춰 `.deb`·`.rpm`·정적 실행 파일 가운데 하나를 [릴리스](https://github.com/TypoStudio/arideck/releases)에서 받고, 스크립트에 박힌 SHA-256 과 맞지 않으면 아무것도 설치하지 않습니다.
- 같은 줄을 다시 돌리면 업데이트입니다. 설정과 `/var/lib/ari-deck` 는 그대로입니다.
- 옵션: `… | sh -s -- --version <x.y.z>`, `… | sh -s -- --method deb|rpm|tar`.
- 설치가 끝나면 이 서버의 **중계 키**가 찍힙니다. 중계 운영자에게 주거나, 이름마다 등록 코드를 받습니다.

### 시작

```bash
sudoedit /etc/ari-deck/host.toml                               # 서비스·앱 적기
sudo -u ari-deck ari-deck-host check /etc/ari-deck/host.toml   # 문제를 한 번에 모두 보입니다
sudo systemctl enable --now ari-deck-host
sudo -u ari-deck ari-deck-host status
sudo -u ari-deck ari-deck-host invite <서비스>                  # 초대 링크(비밀 — 쓸 사람에게만)
sudo -u ari-deck ari-deck-host devices <서비스> approve <기기>
```

설정 틀은 `ari-deck-host sample-config` 로 볼 수 있습니다. 지우기: `sudo apt remove ari-deck-host`(또는 `dnf remove`). 설정과 `/var/lib/ari-deck` 는 남습니다.

## 템플릿

[`templates/`](templates) 에 아리덱에서 바로 열어 쓰고 고쳐 쓸 수 있는 아리앱이 있습니다. 첫 템플릿은 아리베이스의 메모를 옮긴 [`memo`](templates/memo) 입니다. 아리덱 앱 목록의 **폴더에서 앱 추가**로 그 폴더를 고르면 됩니다. 템플릿은 Apache License 2.0 입니다.

---

## English

**An app platform that AI runs.** Install Ari Deck once, describe the app you need in a line or two, and the AI agent inside builds it and opens it. It fits best for in-house business apps — accounting, inventory, ERP-like tools made your company's way.

This repository holds no Ari Deck source: only the installer, this introduction and release files. The Ari Deck desktop app (macOS) is not released yet. Website: <https://arideck.app>.

### Linux host

`ari-deck-host` serves **web services** and **shared ari-apps** from one Linux server through the Ari Deck relay — no window, one config file (`/etc/ari-deck/host.toml`), a command line. Web services get a gate of invite links, enrolled devices and owner approval, and a public certificate the server obtains itself. The relay cannot read the traffic, and the server opens no inbound port.

```bash
curl -fsSL https://arideck.app/install.sh | sh
```

`amd64` and `arm64`; it picks the `.deb`, `.rpm` or static binary for the machine from [Releases](https://github.com/TypoStudio/arideck/releases), checks it against the SHA-256 list pinned in the script, and installs nothing on a mismatch. Run it again to update (config and `/var/lib/ari-deck` are kept). Options: `sh -s -- --version <x.y.z>`, `--method deb|rpm|tar`. It prints this server's relay key at the end.

```bash
sudoedit /etc/ari-deck/host.toml
sudo -u ari-deck ari-deck-host check /etc/ari-deck/host.toml
sudo systemctl enable --now ari-deck-host
sudo -u ari-deck ari-deck-host invite <service>
```

### Templates

[`templates/`](templates) holds Ari apps to open in Ari Deck and change into your own — first, [`memo`](templates/memo), the Ari Base notes app as an Ari app. Choose its folder with **Add an app from a folder** in Ari Deck's app list. The templates are under the Apache License 2.0.

© 2026 TypoStudio. Ari Deck and `ari-deck-host` are not open source; the templates are Apache-2.0.
