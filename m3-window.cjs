"use strict";
// Gives T3 Code's main window the Windows 11 acrylic backdrop, so M3 Glass can let the desktop
// through. mods/window-glass.mjs adds this file to app.asar, where it runs before the app itself.
const { app } = require("electron");

const CLEAR = "#00000000";

function makeGlass(window) {
  const setBackgroundColor = window.setBackgroundColor.bind(window);
  // T3 Code paints an opaque color again whenever the light or dark setting changes.
  window.setBackgroundColor = () => setBackgroundColor(CLEAR);
  window.setBackgroundMaterial("acrylic");
  setBackgroundColor(CLEAR);
  const mark = () => {
    window.webContents
      .executeJavaScript('document.documentElement.setAttribute("data-m3-translucent", "")')
      .catch(() => {});
  };
  window.webContents.on("dom-ready", mark);
}

app.on("browser-window-created", (_event, window) => {
  const onNavigation = (details) => {
    // The splash is a data: page and the screenshot tools are files; both stay as they are.
    if (!details.isMainFrame || /^(data|file|about):/.test(details.url)) return;
    window.webContents.off("did-start-navigation", onNavigation);
    try {
      makeGlass(window);
    } catch (error) {
      console.error("M3 could not make the window translucent", error);
    }
  };
  window.webContents.on("did-start-navigation", onNavigation);
});

require("./apps/desktop/dist-electron/boot.cjs");
