<p align="center"><img src="docs/images/icon.png" width="112" alt="Ari Deck icon"></p>

<h1 align="center">Ari Deck</h1>

<p align="center"><b>The app platform that AI runs</b><br>Describe the app you need in a line or two, and the AI agent inside builds it and opens it.</p>

<p align="center"><a href="https://arideck.app">Website</a> · <a href="#linux-host">Linux host</a> · <a href="#templates">Templates</a> · <a href="README.md">한국어</a></p>

<picture>
  <source media="(max-width: 640px) and (prefers-color-scheme: dark)" srcset="docs/images/hero-dark-narrow-en.webp">
  <source media="(max-width: 640px)" srcset="docs/images/hero-narrow-en.webp">
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/hero-dark-en.webp">
  <img src="docs/images/hero-en.webp" alt="An inventory app's window. At the left, item counts and a chart of movements by month; in the chat at the right, the agent lists the four items below their safety stock.">
</picture>

> [!NOTE]
> **The desktop app (macOS) is not released yet.** What you can get today is the [Linux host](#linux-host) and the [templates](#templates).
> The pictures show the app in development, with made-up sample data.

You install Ari Deck once. Every app you use lives inside it, as an **Ari app**. It fits best for in-house business apps: accounting, inventory, ERP-like tools made your company's way. ARI stands for Agent-Rendered Interface.

## What it does

### A line or two becomes an app

Give a title and say what the app should do. The agent builds the first screens and features, and you refine it by talking.

<picture>
  <source media="(max-width: 640px)" srcset="docs/images/make-narrow-en.webp">
  <img src="docs/images/make-en.webp" alt="Left: the Make a new app window with a title and description for an expenses app. Right: a preview of that app while the agent draws its screens.">
</picture>

### Your apps in one place

Open, find and make apps from the app list. App files and folders you were given are added here too.

<picture>
  <source media="(max-width: 640px)" srcset="docs/images/list-narrow-en.webp">
  <img src="docs/images/list-en.webp" alt="Ari Deck's app list, with icons for apps such as Inventory, Expenses, Tasks and Customers.">
</picture>

### Use an app together

Share an app with people on the same network, or from elsewhere through an encrypted relay. The data stays on the app owner's computer.

<picture>
  <source media="(max-width: 640px)" srcset="docs/images/share-narrow-en.webp">
  <img src="docs/images/share-en.webp" alt="Left: before the Team tasks app opens as a server, a window shows who may do what. Right: the same app as an invited person sees it.">
</picture>

### Only the connections you allow

An app asks before it connects to an outside service. The data each app stores is locked separately.

<picture>
  <source media="(max-width: 640px)" srcset="docs/images/connect-narrow-en.webp">
  <img src="docs/images/connect-en.webp" alt="The question shown before the inventory app connects to an outside address: the address, the kinds of request, and Deny and Allow buttons.">
</picture>

## Linux host

`ari-deck-host` serves **web services** and **shared Ari apps** from one Linux server through the Ari Deck relay. It has no window: one config file (`/etc/ari-deck/host.toml`) and a command line.

- **Web services**: a service on the server's `127.0.0.1` is served at `https://<name>.arideck.app`, behind a gate of invite links, enrolled devices and owner approval. The server obtains its public certificate itself.
- **Shared Ari apps**: the server owns an Ari app installed from a signed `.ari` file, and Ari Decks elsewhere join it with an invite link.
- **A relay that cannot read the traffic**: the server opens no inbound port, only one outgoing connection to the relay.

### Install

```bash
curl -fsSL https://arideck.app/install.sh | sh
```

Or the same script from this repository:

```bash
curl -fsSL https://github.com/TypoStudio/arideck/raw/main/install.sh | sh
```

- **What it gets**: for `amd64` and `arm64`, the `.deb`, `.rpm` or static binary that suits the machine, from [Releases](https://github.com/TypoStudio/arideck/releases).
- **Checked**: it installs nothing if the file does not match the SHA-256 list pinned in the script.
- **Update**: run the same line again. The config and `/var/lib/ari-deck` are kept.
- **Options**: `… | sh -s -- --version <x.y.z>`, `… | sh -s -- --method deb|rpm|tar`
- **Relay key**: it prints this server's relay key at the end. Give it to the relay's operator, or get an enrolment code for each name.

### Start

```bash
# 1. Write down your services and apps
sudoedit /etc/ari-deck/host.toml

# 2. Check the config (shows every problem at once)
sudo -u ari-deck ari-deck-host check /etc/ari-deck/host.toml

# 3. Turn it on
sudo systemctl enable --now ari-deck-host
sudo -u ari-deck ari-deck-host status

# 4. Invite people (the link is a secret: send it only to who will use it)
sudo -u ari-deck ari-deck-host invite <service>
sudo -u ari-deck ari-deck-host devices <service> approve <device>
```

`ari-deck-host sample-config` prints a config to start from.

To remove it: `sudo apt remove ari-deck-host` (or `dnf remove`). The config and `/var/lib/ari-deck` stay.

## Templates

[`templates/`](templates) holds Ari apps to open in Ari Deck as they are, or change into your own. The first is [`memo`](templates/memo), the notes app of [Ari Base](https://github.com/TypoStudio/ari-base) as an Ari app.

Choose its folder with **Add an app from a folder** in Ari Deck's app list.

## This repository and licence

This repository holds no Ari Deck source: only the installer, this introduction, templates and release files.

Ari Deck and `ari-deck-host` are not open source. The templates are under the Apache License 2.0.

© 2026 TypoStudio
