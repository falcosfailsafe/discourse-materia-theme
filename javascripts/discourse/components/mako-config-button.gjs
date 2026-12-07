import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { fn } from "@ember/helper";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import DMenu from "discourse/float-kit/components/d-menu";
import { eq } from "discourse/truth-helpers";
import { i18n } from "discourse-i18n";
import { themePrefix } from "virtual:theme";
import {
  MAKO_THEMES,
  getCrtEnabled,
  getPostFont,
  getSfxEnabled,
  getWindowTheme,
  playMakoSound,
  setCrtEnabled,
  setPostFont,
  setSfxEnabled,
  setWindowTheme,
} from "../lib/mako-sound";

export default class MakoConfigButton extends Component {
  @tracked activeTheme = getWindowTheme();
  @tracked sfxOn = getSfxEnabled();
  @tracked postFont = getPostFont();
  @tracked crtOn = getCrtEnabled();

  get themes() {
    return MAKO_THEMES.map((t) => ({
      id: t.id,
      label: i18n(themePrefix(`materia.config.themes.${t.key}`)),
      swatchClass: `mako-config-panel__swatch mako-config-panel__swatch--${t.id}`,
      active: this.activeTheme === t.id,
    }));
  }

  @action
  selectTheme(themeId) {
    this.activeTheme = setWindowTheme(themeId);
    playMakoSound("confirm");
  }

  @action
  toggleSfx() {
    const next = !this.sfxOn;
    if (!next) {
      playMakoSound("toggleOff");
      this.sfxOn = setSfxEnabled(false);
    } else {
      this.sfxOn = setSfxEnabled(true);
      playMakoSound("toggleOn");
    }
  }

  @action
  togglePostFont() {
    const next = this.postFont === "reactor7" ? "readable" : "reactor7";
    this.postFont = setPostFont(next);
    playMakoSound("confirm");
  }

  @action
  toggleCrt() {
    const next = !this.crtOn;
    this.crtOn = setCrtEnabled(next);
    playMakoSound(next ? "toggleOn" : "toggleOff");
  }

  <template>
    <li class="mako-config-header-item">
      <DMenu
        @identifier="mako-config-menu"
        @triggerClass="icon btn-flat mako-config-trigger"
        @title={{i18n (themePrefix "materia.config.title")}}
        @placement="bottom-end"
        @placementStrategy="fixed"
        @animated={{false}}
      >
        <:trigger>
          <span class="mako-config-trigger__orb" aria-hidden="true"></span>
          <span class="mako-config-trigger__label">
            {{i18n (themePrefix "materia.config.heading")}}
          </span>
        </:trigger>

        <:content>
          <div class="mako-config-panel">
            <div class="mako-config-panel__header">
              <span class="mako-config-panel__title">
                {{i18n (themePrefix "materia.config.heading")}}
              </span>
              <span class="mako-config-panel__tag">FFVII</span>
            </div>

            <div>
              <span class="mako-config-panel__section-label">
                {{i18n (themePrefix "materia.config.window_color")}}
              </span>
              <div class="mako-config-panel__themes" role="radiogroup">
                {{#each this.themes as |theme|}}
                  <button
                    type="button"
                    role="radio"
                    aria-checked={{if theme.active "true" "false"}}
                    data-active={{if theme.active "true" "false"}}
                    class="mako-config-panel__theme-item"
                    {{on "click" (fn this.selectTheme theme.id)}}
                  >
                    <span class={{theme.swatchClass}} aria-hidden="true"></span>
                    <span>{{theme.label}}</span>
                  </button>
                {{/each}}
              </div>
            </div>

            <hr class="mako-divider" />

            <div class="mako-config-panel__row">
              <span class="mako-config-panel__section-label">
                {{i18n (themePrefix "materia.config.sfx")}}
              </span>
              <button
                type="button"
                role="switch"
                aria-checked={{if this.sfxOn "true" "false"}}
                class="mako-config-panel__switch"
                {{on "click" this.toggleSfx}}
              >
                <span class={{if this.sfxOn "is-selected"}}>
                  {{i18n (themePrefix "materia.config.on")}}
                </span>
                <span class={{unless this.sfxOn "is-selected"}}>
                  {{i18n (themePrefix "materia.config.off")}}
                </span>
              </button>
            </div>

            <div class="mako-config-panel__row">
              <span class="mako-config-panel__section-label">
                {{i18n (themePrefix "materia.config.post_font")}}
              </span>
              <button
                type="button"
                class="mako-config-panel__switch"
                {{on "click" this.togglePostFont}}
              >
                <span class={{if (eq this.postFont "reactor7") "is-selected"}}>
                  {{i18n (themePrefix "materia.config.font_pixel")}}
                </span>
                <span class={{if (eq this.postFont "readable") "is-selected"}}>
                  {{i18n (themePrefix "materia.config.font_readable")}}
                </span>
              </button>
            </div>

            <div class="mako-config-panel__row">
              <span class="mako-config-panel__section-label">
                {{i18n (themePrefix "materia.config.scanlines")}}
              </span>
              <button
                type="button"
                role="switch"
                aria-checked={{if this.crtOn "true" "false"}}
                class="mako-config-panel__switch"
                {{on "click" this.toggleCrt}}
              >
                <span class={{if this.crtOn "is-selected"}}>
                  {{i18n (themePrefix "materia.config.on")}}
                </span>
                <span class={{unless this.crtOn "is-selected"}}>
                  {{i18n (themePrefix "materia.config.off")}}
                </span>
              </button>
            </div>
          </div>
        </:content>
      </DMenu>
    </li>
  </template>
}
