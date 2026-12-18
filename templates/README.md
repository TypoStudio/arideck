# 아리앱 템플릿 · Ari app templates

아리덱에서 바로 열어 쓰고, 고쳐서 자기 앱의 바탕으로 삼을 수 있는 아리앱입니다. 폴더 하나가 앱 하나입니다.

| 템플릿 | 내용 |
|---|---|
| [`memo`](memo) — 메모 · Notes | 아리베이스의 메모를 아리앱으로 옮긴 것. 목록·검색·고정, Markdown 편집, Markdown 파일 불러오기, 옆 대화창의 에이전트가 메모를 쓰고 정리 |

## 쓰는 법

1. 템플릿 폴더를 내려받습니다(저장소를 받거나 그 폴더만).
2. 아리덱의 앱 목록에서 **폴더에서 앱 추가**로 그 폴더를 고릅니다. "폴더에서 추가한 앱"으로 목록에 남습니다.
3. 열어서 쓰거나, 만들기 대화로 고쳐 나갑니다.

## 폴더의 파일

| 파일 | 뜻 |
|---|---|
| `app.json` | 앱의 id·이름·설명(한·영)·첫 화면·아이콘 |
| `data.json` | 저장할 것: 컬렉션과 필드 |
| `screens/*.json` | 화면 문서(AriUI — A2UI 바탕의 선언형 JSON). 아리덱이 Astryx 디자인 시스템으로 그립니다 |
| `strings.json` | 화면의 글(`en`·`ko`) |
| `agent.md` | 앱 안의 에이전트가 읽는 안내 |
| `logic.ts` | (있으면) 앱의 기능. 빌드 없이 아리덱 안에서 돕니다 |

---

Ari apps you can open in Ari Deck as they are, or change into an app of your own. One folder is one app.
Download a template's folder, then choose it with **Add an app from a folder** in Ari Deck's app list.

The templates in this folder are licensed under the Apache License 2.0. Ari Deck itself is not open source.
