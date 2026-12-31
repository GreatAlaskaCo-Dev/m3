# M3

An **unofficial** interface for the T3 Code desktop app on Windows. It is essentially [J3 Code](https://github.com/jeremy-prt/j3-code) for Windows.

M3 is not affiliated with, endorsed by, or maintained by T3 Tools, Inc. or the author of J3 Code.

## What it adds

- **Nested chats.** Chats started by another chat's agent, and forks, sit under their parent. This works across linked machines.
- **Inbox and Projects views.** Inbox sorts chats into Needs you, Done, Already read and Working.
- **Usage meters** in the right panel: provider limits, context window, CPU, memory and disk.
- **M3 Glass**, a dark charcoal glass theme, and **M3 Glass Dark**, the same theme with darker backgrounds for bright monitors.

## Install

You need **T3 Code 0.1.18**. M3 is built for that version, and another one may not work with it.

1. Download `M3-0.1.18-windows.zip` from [Releases](../../releases) and extract it somewhere it can stay.
2. Copy `m3-glass.json` and `m3-glass-dark.json` into `%USERPROFILE%\.t3\userdata\themes` (create the folder if it is missing).
3. In T3 Code, press **Alt**, then choose **View → Use Custom Frontend…**, enter the path of the `dist` folder, and choose **Trust and Use**.
4. Choose **M3 Glass** or **M3 Glass Dark** in **Settings → Appearance**.

To go back, choose **View → Restore Bundled Frontend**. These steps do not modify your T3 Code installation.

## Translucent window (optional, Windows 11)

This lets a blurred view of your desktop show through the M3 Glass themes. Unlike the steps above, it changes a file in your T3 Code installation, `app.asar`. The original is kept next to it.

1. Quit T3 Code completely.
2. In PowerShell, from the extracted folder, run:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\translucent.ps1
   ```

3. Start T3 Code and choose an M3 Glass theme.

To turn it off, quit T3 Code and run the same command with `-Undo` at the end. A T3 Code update also turns it off.

Windows only shows the blur while the window is active, and only when **Settings → Personalization → Colors → Transparency effects** is on.

A custom frontend can control T3 Code, so only load one you trust. You can build this one yourself instead.

## Build it yourself

You need Git and Node.js. In PowerShell, from this folder:

```powershell
./build.ps1
```

It downloads the T3 Code 0.1.18 source, applies `m3.patch`, and builds `source\apps\web\dist`.

## Credits and license

Based on the source code of [T3 Code](https://github.com/pingdotgg/t3code) by T3 Tools Inc. and on [J3 Code](https://github.com/jeremy-prt/j3-code) by jeremy-prt, both under the MIT License. See [LICENSE](LICENSE). T3 Code is a trademark of T3 Tools, Inc.
