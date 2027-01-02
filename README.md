# M3

An **unofficial** interface for the T3 Code desktop app on Windows. It is essentially [J3 Code](https://github.com/jeremy-prt/j3-code) for Windows.

M3 is not affiliated with, endorsed by, or maintained by T3 Tools, Inc. or the author of J3 Code.

![M3 with the optional translucent window, over a colorful desktop](screenshots/translucent.jpg)

## Install

You need Windows and **T3 Code 0.1.18**. Open PowerShell from the Start menu and paste this. Windows security may block it in the Run box (Win + R):

```powershell
irm https://github.com/GreatAlaskaCo-Dev/m3/releases/latest/download/install.ps1 | iex
```

It checks your T3 Code version, downloads M3, adds the themes, and asks whether you want a translucent window. If T3 Code is open, it waits for you to quit it. The first time, it also shows you how to choose M3 inside T3 Code.

Run the same command again to **update** or **repair** M3.

It runs a script from this repository, and a custom interface can control T3 Code, so only install it if you trust it. You can read [install.ps1](install.ps1) first, or [build M3 yourself](#build-it-yourself).

## What it adds

- **Nested chats.** Chats started by another chat's agent, and forks, sit under their parent. This works across linked machines.
- **Inbox and Projects views.** Inbox sorts chats into Needs you, Done, Already read and Working.
- **Usage meters** in the right panel: provider limits, context window, CPU, memory and disk.
- **M3 Glass**, a dark charcoal glass theme, and **M3 Glass Dark**, a darker one for bright monitors.
- **A translucent window** (optional, Windows 11 22H2 or later), with a blurred view of your desktop behind the M3 Glass themes.

## Screenshots

These use demo chats.

**Inbox, with CPU, memory and disk meters**

![Inbox view with chats sorted into Needs you, Done and Working](screenshots/inbox.jpg)

**Nested chats**

<img src="screenshots/nested-chats.png" width="350" alt="Chats nested under the chat that started them">

**Projects**

![Projects view with chats in project folders](screenshots/projects.jpg)

**M3 Glass Dark**

![The darker M3 Glass Dark theme](screenshots/glass-dark.jpg)

## Good to know

- **T3 Code updates.** Each M3 release is made for one T3 Code version. After T3 Code updates, run the install command again. If there is no M3 for the new version yet, it says so and changes nothing. Until there is one, choose **View → Restore Bundled Frontend** in T3 Code.
- **The translucent window changes one T3 Code file**, `app.asar`. The original is kept next to it. Everything else in M3 leaves T3 Code's own files alone.
- **The blur shows only while the window is active.** Windows draws it solid otherwise, and also when **Settings → Personalization → Colors → Transparency effects** is off. If the Start menu is solid too, the problem is in Windows, and restarting the PC may fix it.

To change your answer about the window, use `-Translucent` or `-Solid`:

```powershell
& ([scriptblock]::Create((irm https://github.com/GreatAlaskaCo-Dev/m3/releases/latest/download/install.ps1))) -Solid
```

## Uninstall

In T3 Code, press **Alt**, choose **View → Restore Bundled Frontend**, and pick another theme in **Settings → Appearance**. Then run:

```powershell
& ([scriptblock]::Create((irm https://github.com/GreatAlaskaCo-Dev/m3/releases/latest/download/install.ps1))) -Uninstall
```

## Install by hand

1. Download `M3-0.1.18-windows.zip` from [Releases](../../releases) and extract it somewhere it can stay.
2. Copy `m3-glass.json` and `m3-glass-dark.json` into `%USERPROFILE%\.t3\userdata\themes` (create the folder if it is missing).
3. In T3 Code, press **Alt**, choose **View → Use Custom Frontend…**, enter the path of the `dist` folder, and choose **Trust and Use**.
4. Choose a theme in **Settings → Appearance**.
5. For the translucent window, quit T3 Code and run `powershell -ExecutionPolicy Bypass -File .\translucent.ps1` in the extracted folder. Add `-Undo` to turn it off.

## Build it yourself

You need Git and Node.js. In PowerShell, from a copy of this repository:

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

It downloads the T3 Code 0.1.18 source, applies `m3.patch`, and builds `source\apps\web\dist`.

## Credits and license

Based on the source code of [T3 Code](https://github.com/pingdotgg/t3code) by T3 Tools Inc. and on [J3 Code](https://github.com/jeremy-prt/j3-code) by jeremy-prt, both under the MIT License. See [LICENSE](LICENSE). T3 Code is a trademark of T3 Tools, Inc.
