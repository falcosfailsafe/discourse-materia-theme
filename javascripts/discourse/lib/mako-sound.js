import { SOUND_MP3_BASE64 } from "./mako-sound-data";

export const MAKO_THEMES = [
  { id: "classic", key: "classic" },
  { id: "mako", key: "mako" },
  { id: "crimson", key: "crimson" },
  { id: "amethyst", key: "amethyst" },
  { id: "midnight", key: "midnight" },
  { id: "gold", key: "gold" },
];

const STORAGE_KEYS = {
  theme: "discourse_materia_window_color",
  sfx: "discourse_materia_sfx",
  font: "discourse_materia_post_font",
  crt: "discourse_materia_crt",
};

const CURSOR_SELECTOR = [
  ".sidebar-section-link",
  ".nav-pills > li > a",
  ".nav-pills > li > button",
  ".topic-list-item td.main-link a.title",
  ".select-kit-row",
  ".mako-config-panel__theme-item",
  ".mako-config-panel__switch",
  ".btn-primary",
  ".btn-default",
  "#create-topic",
  ".dropdown-menu__item .btn",
].join(", ");

let sharedCtx = null;
const bufferCache = new Map();
const pendingDecodes = new Map();

let sfxEnabled = true;
let sfxVolume = 0.34;
let listenersAttached = false;
let currentTheme = "classic";
let currentFont = "reactor7";
let currentCrt = false;

function readStorage(key) {
  try {
    return window.localStorage.getItem(key);
  } catch {
    return null;
  }
}

function writeStorage(key, value) {
  try {
    window.localStorage.setItem(key, value);
  } catch {
    // ignore private browsing storage failures
  }
}

function getAudioContext() {
  if (typeof window === "undefined") {
    return null;
  }
  const Ctor = window.AudioContext || window.webkitAudioContext;
  if (!Ctor) {
    return null;
  }
  if (!sharedCtx) {
    try {
      sharedCtx = new Ctor();
    } catch {
      return null;
    }
  }
  return sharedCtx;
}

function base64ToArrayBuffer(b64) {
  const binary = atob(b64);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  return bytes.buffer;
}

function loadBuffer(ctx, name) {
  const cached = bufferCache.get(name);
  if (cached) {
    return Promise.resolve(cached);
  }

  const inflight = pendingDecodes.get(name);
  if (inflight) {
    return inflight;
  }

  const raw = SOUND_MP3_BASE64[name];
  if (!raw) {
    return Promise.resolve(null);
  }

  const promise = new Promise((resolve) => {
    try {
      const ab = base64ToArrayBuffer(raw);
      ctx
        .decodeAudioData(ab)
        .then((decoded) => {
          bufferCache.set(name, decoded);
          pendingDecodes.delete(name);
          resolve(decoded);
        })
        .catch(() => {
          pendingDecodes.delete(name);
          resolve(null);
        });
    } catch {
      pendingDecodes.delete(name);
      resolve(null);
    }
  });

  pendingDecodes.set(name, promise);
  return promise;
}

export function playMakoSound(name) {
  if (!sfxEnabled) {
    return;
  }
  const ctx = getAudioContext();
  if (!ctx) {
    return;
  }

  const playBuffer = (buffer) => {
    if (!sfxEnabled) {
      return;
    }
    try {
      const source = ctx.createBufferSource();
      const gain = ctx.createGain();
      source.buffer = buffer;
      gain.gain.value = sfxVolume;
      source.connect(gain);
      gain.connect(ctx.destination);
      source.start(0);
    } catch {
      // ignore playback race
    }
  };

  const trigger = () => {
    const cached = bufferCache.get(name);
    if (cached) {
      playBuffer(cached);
    } else {
      loadBuffer(ctx, name).then((buf) => {
        if (buf && sfxEnabled) {
          playBuffer(buf);
        }
      });
    }
  };

  if (ctx.state === "suspended") {
    ctx
      .resume()
      .then(() => {
        if (sfxEnabled) {
          trigger();
        }
      })
      .catch(() => {});
  } else {
    trigger();
  }
}

export function getWindowTheme() {
  return currentTheme;
}

export function setWindowTheme(themeId) {
  const valid = MAKO_THEMES.some((t) => t.id === themeId) ? themeId : "classic";
  currentTheme = valid;
  if (valid === "classic") {
    delete document.documentElement.dataset.makoTheme;
  } else {
    document.documentElement.dataset.makoTheme = valid;
  }
  writeStorage(STORAGE_KEYS.theme, valid);
  return valid;
}

export function getSfxEnabled() {
  return sfxEnabled;
}

export function setSfxEnabled(next) {
  sfxEnabled = Boolean(next);
  writeStorage(STORAGE_KEYS.sfx, sfxEnabled ? "1" : "0");
  if (sfxEnabled) {
    prewarmBuffers();
  }
  return sfxEnabled;
}

export function getPostFont() {
  return currentFont;
}

export function setPostFont(fontStyle) {
  currentFont = fontStyle === "readable" ? "readable" : "reactor7";
  if (currentFont === "readable") {
    document.documentElement.dataset.makoFont = "readable";
  } else {
    delete document.documentElement.dataset.makoFont;
  }
  writeStorage(STORAGE_KEYS.font, currentFont);
  return currentFont;
}

export function getCrtEnabled() {
  return currentCrt;
}

export function setCrtEnabled(next) {
  currentCrt = Boolean(next);
  if (currentCrt) {
    document.documentElement.dataset.makoCrt = "on";
  } else {
    delete document.documentElement.dataset.makoCrt;
  }
  writeStorage(STORAGE_KEYS.crt, currentCrt ? "1" : "0");
  return currentCrt;
}

function prewarmBuffers() {
  const ctx = getAudioContext();
  if (!ctx) {
    return;
  }
  Object.keys(SOUND_MP3_BASE64).forEach((name) => {
    loadBuffer(ctx, name);
  });
}

export function initMakoPreferences(defaults) {
  const savedTheme = readStorage(STORAGE_KEYS.theme);
  const savedSfx = readStorage(STORAGE_KEYS.sfx);
  const savedFont = readStorage(STORAGE_KEYS.font);
  const savedCrt = readStorage(STORAGE_KEYS.crt);

  setWindowTheme(savedTheme || defaults.defaultWindowColor || "classic");
  setPostFont(savedFont || defaults.postFontStyle || "reactor7");
  setCrtEnabled(
    savedCrt !== null ? savedCrt === "1" : Boolean(defaults.enableCrtScanlines)
  );
  setSfxEnabled(
    savedSfx !== null ? savedSfx === "1" : Boolean(defaults.enableSfxByDefault)
  );

  if (listenersAttached || typeof document === "undefined") {
    return;
  }
  listenersAttached = true;

  const unlockAudio = () => {
    const ctx = getAudioContext();
    if (!ctx) {
      return;
    }
    ctx
      .resume()
      .then(() => {
        if (ctx.state === "running") {
          prewarmBuffers();
          window.removeEventListener("pointerdown", unlockAudio, true);
          window.removeEventListener("keydown", unlockAudio, true);
        }
      })
      .catch(() => {});
  };

  window.addEventListener("pointerdown", unlockAudio, true);
  window.addEventListener("keydown", unlockAudio, true);

  let lastHoverTarget = null;

  document.addEventListener(
    "pointerover",
    (e) => {
      if (!sfxEnabled || !(e.target instanceof Element)) {
        return;
      }
      const match = e.target.closest(CURSOR_SELECTOR);
      if (!match || match === lastHoverTarget) {
        return;
      }
      lastHoverTarget = match;
      playMakoSound("cursor");
    },
    true
  );

  document.addEventListener(
    "pointerout",
    (e) => {
      if (lastHoverTarget && e.target === lastHoverTarget) {
        lastHoverTarget = null;
      }
    },
    true
  );

  document.addEventListener(
    "focusin",
    (e) => {
      if (!sfxEnabled || !(e.target instanceof Element)) {
        return;
      }
      const match = e.target.closest(CURSOR_SELECTOR);
      if (!match || match === lastHoverTarget) {
        return;
      }
      try {
        if (!match.matches(":focus-visible")) {
          return;
        }
      } catch {
        return;
      }
      lastHoverTarget = match;
      playMakoSound("cursor");
    },
    true
  );

  document.addEventListener(
    "click",
    (e) => {
      if (!sfxEnabled || !(e.target instanceof Element)) {
        return;
      }
      if (e.target.closest(".mako-config-panel")) {
        return;
      }
      if (e.target.closest(".modal-close, .save-or-cancel .cancel")) {
        playMakoSound("cancel");
        return;
      }
      if (e.target.closest(".save-or-cancel .create")) {
        playMakoSound("save");
        return;
      }
      if (
        e.target.closest(
          "#create-topic, .mako-config-trigger, .header-dropdown-toggle"
        )
      ) {
        playMakoSound("modalOpen");
        return;
      }
      if (
        e.target.closest(
          ".btn-primary, .btn-default, .nav-pills > li > a, .sidebar-section-link, .toggle-like"
        )
      ) {
        playMakoSound("confirm");
      }
    },
    true
  );
}
