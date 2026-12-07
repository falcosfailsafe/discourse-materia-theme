#!/usr/bin/env bash
set -euo pipefail

CONTAINER="${1:-materia-theme}"
THEME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

docker exec "$CONTAINER" rm -rf /tmp/materia-theme
docker cp "$THEME_DIR" "$CONTAINER:/tmp/materia-theme"
dv run --name "$CONTAINER" -- bash -lc 'bin/rails runner '\''
existing = Theme.find_by(name: "Materia UI (FF7)")
theme = RemoteTheme.import_theme_from_directory("/tmp/materia-theme", theme_id: existing&.id)
theme.update!(enabled: true, user_selectable: true)
if theme.color_scheme_id.nil?
  scheme = theme.color_schemes.find_by(name: "Materia Classic") || theme.color_schemes.first
  theme.update!(color_scheme_id: scheme.id) if scheme
end
SiteSetting.default_theme_id = theme.id
errs = theme.theme_fields.where.not(error: [nil, ""]).pluck(:name, :error)
puts "Synced Theme ##{theme.id} (#{theme.name}) — errors: #{errs.inspect}"
exit(1) if errs.any?
'\'''
docker exec "$CONTAINER" rm -rf /tmp/materia-theme
