import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { service } from "@ember/service";
import { trustHTML } from "@ember/template";
import { i18n } from "discourse-i18n";
import { themePrefix } from "virtual:theme";

function formatClock(date) {
  const pad = (n) => String(n).padStart(2, "0");
  return `${pad(date.getHours())}:${pad(date.getMinutes())}:${pad(date.getSeconds())}`;
}

export default class MakoPartyHud extends Component {
  @service currentUser;
  @service siteSettings;
  @service router;

  @tracked clock = formatClock(new Date());

  constructor(owner, args) {
    super(owner, args);
    this._timer = window.setInterval(() => {
      this.clock = formatClock(new Date());
    }, 1000);
  }

  willDestroy() {
    super.willDestroy(...arguments);
    if (this._timer) {
      window.clearInterval(this._timer);
    }
  }

  get memberName() {
    if (!this.currentUser) {
      return i18n(themePrefix("materia.hud.guest_name"));
    }
    return this.currentUser.name || this.currentUser.username;
  }

  get avatarUrl() {
    if (!this.currentUser?.avatar_template) {
      return null;
    }
    return this.currentUser.avatar_template.replace("{size}", "96");
  }

  get level() {
    if (!this.currentUser) {
      return 1;
    }
    if (this.currentUser.admin) {
      return 99;
    }
    if (this.currentUser.moderator) {
      return 75;
    }
    const tl = this.currentUser.trust_level ?? 0;
    return [7, 24, 48, 64, 80][tl] ?? 12;
  }

  get rankLabel() {
    if (!this.currentUser) {
      return i18n(themePrefix("materia.hud.guest_rank"));
    }
    if (this.currentUser.admin) {
      return "SOLDIER 1ST CLASS";
    }
    if (this.currentUser.moderator) {
      return "TURKS COMMAND";
    }
    const ranks = [
      "SECTOR 7 ROOKIE",
      "AVALANCHE MEMBER",
      "MIDGAR VETERAN",
      "SOLDIER 2ND CLASS",
      "HIGHWIND CAPTAIN",
    ];
    return ranks[this.currentUser.trust_level ?? 0] || "PARTY MEMBER";
  }

  get hp() {
    const max = 1200 + this.level * 88;
    const current = this.currentUser ? Math.min(max, Math.round(max * 0.94)) : Math.round(max * 0.68);
    const pct = Math.round((current / max) * 100);
    return {
      text: `${current}/${max}`,
      style: trustHTML(`width: ${pct}%`),
    };
  }

  get mp() {
    const max = 180 + this.level * 8;
    const unread = this.currentUser?.unread_notifications ?? 0;
    const ratio = this.currentUser ? Math.max(0.45, 0.92 - unread * 0.04) : 0.72;
    const current = Math.round(max * ratio);
    const pct = Math.round((current / max) * 100);
    return {
      text: `${current}/${max}`,
      style: trustHTML(`width: ${pct}%`),
    };
  }

  get limit() {
    const tl = this.currentUser?.trust_level ?? 0;
    const isFull = Boolean(
      this.currentUser && (this.currentUser.admin || this.currentUser.moderator || tl >= 3)
    );
    const pct = isFull ? 100 : this.currentUser ? 35 + tl * 22 : 28;
    return {
      isFull,
      style: trustHTML(`width: ${pct}%`),
    };
  }

  get sectorLocation() {
    const category = this.args.outletArgs?.category;
    const tag = this.args.outletArgs?.tag;
    if (category?.name) {
      return category.name.toUpperCase();
    }
    if (tag?.name) {
      return `#${tag.name.toUpperCase()}`;
    }
    const routeName = this.router.currentRouteName || "";
    if (routeName.includes("categories")) {
      return `${(this.siteSettings.title || "MIDGAR").toUpperCase()} — SECTORS`;
    }
    if (routeName.includes("top")) {
      return `${(this.siteSettings.title || "MIDGAR").toUpperCase()} — TOP`;
    }
    if (routeName.includes("hot")) {
      return `${(this.siteSettings.title || "MIDGAR").toUpperCase()} — HOT`;
    }
    return `${(this.siteSettings.title || "MIDGAR").toUpperCase()} — LATEST`;
  }

  <template>
    <section class="mako-party-hud" aria-label="Party Status">
      <div class="mako-party-hud__identity">
        <div class="mako-party-hud__portrait">
          {{#if this.avatarUrl}}
            <img src={{this.avatarUrl}} alt={{this.memberName}} />
          {{else}}
            <span class="mako-party-hud__portrait-orb" aria-hidden="true"></span>
          {{/if}}
        </div>

        <div class="mako-party-hud__who">
          <div class="mako-party-hud__name-row">
            <span class="mako-party-hud__name">{{this.memberName}}</span>
            <span class="mako-party-hud__lv">
              <span class="mako-party-hud__lv-label">
                {{i18n (themePrefix "materia.hud.level")}}
              </span>
              <span class="mako-party-hud__lv-val">{{this.level}}</span>
            </span>
          </div>
          <span class="mako-party-hud__rank">{{this.rankLabel}}</span>
        </div>
      </div>

      <div class="mako-party-hud__gauges">
        <div class="mako-party-hud__gauge">
          <div class="mako-party-hud__gauge-head">
            <span class="mako-party-hud__gauge-label">
              {{i18n (themePrefix "materia.hud.hp")}}
            </span>
            <span class="mako-party-hud__gauge-val">{{this.hp.text}}</span>
          </div>
          <div class="mako-party-hud__track-thin">
            <div class="mako-party-hud__fill-hp" style={{this.hp.style}}></div>
          </div>
        </div>

        <div class="mako-party-hud__gauge">
          <div class="mako-party-hud__gauge-head">
            <span class="mako-party-hud__gauge-label">
              {{i18n (themePrefix "materia.hud.mp")}}
            </span>
            <span class="mako-party-hud__gauge-val">{{this.mp.text}}</span>
          </div>
          <div class="mako-party-hud__track-thin">
            <div class="mako-party-hud__fill-mp" style={{this.mp.style}}></div>
          </div>
        </div>

        <div class="mako-party-hud__gauge mako-party-hud__gauge--limit">
          <div class="mako-party-hud__gauge-head">
            {{#if this.limit.isFull}}
              <span class="mako-party-hud__limit-rainbow" aria-label="Limit Ready">
                <span>L</span><span>I</span><span>M</span><span>I</span><span>T</span>
              </span>
            {{else}}
              <span class="mako-party-hud__gauge-label">
                {{i18n (themePrefix "materia.hud.limit")}}
              </span>
            {{/if}}
          </div>
          <div class="mako-party-hud__track-boxed">
            <div
              class="mako-party-hud__fill-limit"
              data-full={{if this.limit.isFull "true" "false"}}
              style={{this.limit.style}}
            ></div>
          </div>
        </div>
      </div>

      <div class="mako-party-hud__meta">
        <div class="mako-party-hud__location">
          <span class="mako-orb mako-orb--magic" aria-hidden="true"></span>
          <span>{{this.sectorLocation}}</span>
        </div>
        <div class="mako-party-hud__clock-row">
          <span class="mako-party-hud__clock-label">
            {{i18n (themePrefix "materia.hud.time")}}
          </span>
          <span class="mako-party-hud__clock-val">{{this.clock}}</span>
        </div>
      </div>
    </section>
  </template>
}
