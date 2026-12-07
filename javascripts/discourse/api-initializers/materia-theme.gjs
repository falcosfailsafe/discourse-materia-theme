import { apiInitializer } from "discourse/lib/api";
import { settings } from "virtual:theme";
import MakoConfigButton from "../components/mako-config-button";
import MakoPartyHud from "../components/mako-party-hud";
import { initMakoPreferences } from "../lib/mako-sound";

export default apiInitializer("1.34.0", (api) => {
  initMakoPreferences({
    defaultWindowColor: settings.default_window_color,
    enableSfxByDefault: settings.enable_sfx_by_default,
    postFontStyle: settings.post_font_style,
    enableCrtScanlines: settings.enable_crt_scanlines,
  });

  api.headerIcons.add("mako-config", MakoConfigButton, {
    before: "search",
  });

  if (settings.show_party_hud) {
    api.renderInOutlet("discovery-list-controls-above", MakoPartyHud);
  }
});
