local mod = get_mod("crosshair_hud")
local mod_utils = mod.utils
local _shadows_enabled = mod_utils.shadows_enabled

local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local UIHudSettings = require("scripts/settings/ui/ui_hud_settings")
local UIWidget = require("scripts/managers/ui/ui_widget")
local UIWorkspaceSettings = require("scripts/settings/ui/ui_workspace_settings")

local slot_configuration = PlayerCharacterConstants.slot_configuration

local global_scale = mod:get("global_scale")
local weapon_special_scale = mod:get("weapon_special_scale") * global_scale

local global_offset = {
  mod:get("global_x_offset"),
  mod:get("global_y_offset")
}
local weapon_special_offset = {
  mod:get("weapon_special_x_offset"),
  mod:get("weapon_special_y_offset")
}

local feature_name = "weapon_special_indicator"
local feature = {
  name = feature_name
}

-- Same arc material and proportions the vanilla crosshair charge/ability bars use
-- (scripts/ui/hud/elements/weapon_counter/templates/weapon_counter_template_cooldown_charges.lua),
-- so the indicator reads as part of the game's own crosshair language.
local BAR_MATERIAL = "content/ui/materials/effects/forcesword_bar"
local FILL_TEXTURE = "content/ui/textures/masks/square"
local BAR_SIZE = 400 * weapon_special_scale
local BAR_RADIUS = 0.6
local BAR_THICKNESS = 0.012
local BAR_THICKNESS_ACTIVE = 0.016
local BAR_OUTLINE = 0.012
local ARC_OUTLINE = 0.0027
-- The material lays its arc out from the bottom of the circle (0) through the right (0.5) to the
-- top (1), and fills it from the bottom end. The indicator is two such arcs, the second mirrored
-- through its uvs, meeting under the crosshair: a short bottom arc that fills from the centre out,
-- clear of the health/toughness gauges on the sides.
local ARC_GAP = 0.03 -- the arc end cap reaches ~0.03 past arc_bottom: the halves just meet
local ARC_HALF_SIZE = 0.1
local ARC_TOP = ARC_GAP + ARC_HALF_SIZE
local ARC_BOTTOM = ARC_GAP
local UVS_RIGHT = { { 0, 0 }, { 1, 1 } }
local UVS_LEFT = { { 1, 0 }, { 0, 1 } }
local ARC_SIDES = { "_left", "_right" }

local TRACK_FILL_OPACITY = 0.15
local TRACK_OUTLINE_OPACITY = 0.35
local FILL_OPACITY = 0.8
local OUTLINE_OPACITY = 1
local READY_PULSE_DECAY = 2.5
local READY_PULSE_INTENSITY = 4
local READY_PULSE_THICKNESS = 0.01
local ACTIVE_BREATH_SPEED = 9
local ACTIVE_BREATH_INTENSITY = 0.6

-- Weapon special classes whose `special_active` window is a timed, charged state worth showing.
-- Toggle-style specials (WeaponSpecialActivateToggle: crowbar, needle pistol, ...) are left out:
-- they are a mode switch, not a charge.
local _supported_special_classes = {
  WeaponSpecialExplodeOnImpactCooldown = true, -- Ogryn Power Maul (Achlys Mk I), 2h Power Maul Mk II: cooldown
  WeaponSpecialExplodeOnImpact = true, -- Ogryn Power Maul Mk II/III, 2h Power Maul Mk I: no cooldown
  WeaponSpecialDeactivateAfterNumActivations = true -- power swords, chain weapons, force sword Mk III
}

local function _color_from_setting(setting_id, fallback)
  local color_name = mod:get(setting_id)
  local color_func = color_name and Color[color_name]

  return color_func and color_func(255, true) or fallback
end

local function _arc_pass(style_id, uvs, z, opacity_fill, opacity_outline)
  return {
    pass_type = "texture_uv",
    value = BAR_MATERIAL,
    style_id = style_id,
    style = {
      horizontal_alignment = "center",
      vertical_alignment = "center",
      offset = { 0, 0, z },
      size = { BAR_SIZE, BAR_SIZE },
      uvs = table.clone(uvs),
      color = UIHudSettings.color_tint_main_1,
      material_values = {
        amount = 1,
        glow_on_off = 0,
        lightning_opacity = 0,
        arc_top_bottom = { ARC_TOP, ARC_BOTTOM },
        arcOutline = ARC_OUTLINE,
        fill_outline_opacity = { opacity_fill, opacity_outline },
        outline_color = { 1, 1, 1, 1 },
        fillcolor = { 1, 1, 1, 1 },
        SizeThicknessOutline = { BAR_RADIUS, BAR_THICKNESS, BAR_OUTLINE },
        fillTex = FILL_TEXTURE
      }
    }
  }
end

feature.scenegraph_definition = {
  screen = UIWorkspaceSettings.screen,
  [feature_name] = {
    parent = "screen",
    vertical_alignment = "center",
    horizontal_alignment = "center",
    size = { BAR_SIZE, BAR_SIZE },
    position = {
      global_offset[1] + weapon_special_offset[1],
      global_offset[2] + weapon_special_offset[2],
      55
    }
  }
}

function feature.create_widget_definitions()
  -- The arc's centre sits ~0.29 * BAR_SIZE under the crosshair; the timer goes just below it.
  local timer_offset_y = BAR_SIZE * 0.29 + 20 * weapon_special_scale

  return {
    [feature_name] = UIWidget.create_definition({
      _arc_pass("track_left", UVS_LEFT, 1, TRACK_FILL_OPACITY, TRACK_OUTLINE_OPACITY),
      _arc_pass("track_right", UVS_RIGHT, 1, TRACK_FILL_OPACITY, TRACK_OUTLINE_OPACITY),
      _arc_pass("fill_left", UVS_LEFT, 2, FILL_OPACITY, OUTLINE_OPACITY),
      _arc_pass("fill_right", UVS_RIGHT, 2, FILL_OPACITY, OUTLINE_OPACITY),
      {
        pass_type = "text",
        value = "",
        value_id = "timer",
        style_id = "timer",
        style = {
          font_size = 16 * weapon_special_scale,
          font_type = "machine_medium",
          text_vertical_alignment = "center",
          text_horizontal_alignment = "center",
          text_color = UIHudSettings.color_tint_main_1,
          offset = { 0, timer_offset_y, 4 }
        }
      },
      {
        pass_type = "text",
        value = "",
        value_id = "timer",
        style_id = "timer_shadow",
        style = {
          text_style_id = "timer",
          font_size = 16 * weapon_special_scale,
          font_type = "machine_medium",
          text_vertical_alignment = "center",
          text_horizontal_alignment = "center",
          text_color = UIHudSettings.color_tint_0,
          offset = { 2 * weapon_special_scale, timer_offset_y + 2 * weapon_special_scale, 3 }
        },
        visibility_function = function(content, style)
          return style.parent[style.text_style_id].visible and _shadows_enabled("weapon_special")
        end
      }
    }, feature_name)
  }
end

-- Returns state, fill fraction (0..1), seconds remaining (or nil), has_cooldown.
--   "active"     -- special is on: next hit triggers it. Fill drains over active_duration.
--   "recharging" -- charge spent, cooldown running. Fill grows to full.
--   "ready"      -- can be activated.
-- Timing is derived from the replicated `special_active_start_t`: the cooldown classes schedule the
-- recharge at activation as `t + cooldown + active_duration`, and the 1-charge weapons this covers
-- never queue a second recharge tick, so no client-side bookkeeping is needed.
local function _weapon_special_state(player_extensions, t)
  local unit_data_extension = player_extensions and player_extensions.unit_data
  local visual_loadout_extension = player_extensions and player_extensions.visual_loadout

  if not (unit_data_extension and visual_loadout_extension) then
    return nil
  end

  local inventory_component = unit_data_extension:read_component("inventory")
  local wielded_slot = inventory_component.wielded_slot
  local slot_config = wielded_slot and slot_configuration[wielded_slot]

  if not slot_config or slot_config.slot_type ~= "weapon" then
    return nil
  end

  local weapon_template = visual_loadout_extension:weapon_template_from_slot(wielded_slot)
  local tweak_data = weapon_template and weapon_template.weapon_special_tweak_data

  if not tweak_data or not _supported_special_classes[weapon_template.weapon_special_class] then
    return nil
  end

  local slot_component = unit_data_extension:read_component(wielded_slot)
  local active_duration = tweak_data.active_duration
  local cooldown = tweak_data.cooldown
  local max_charges = tweak_data.max_num_charges
  local has_cooldown = cooldown ~= nil and max_charges ~= nil
  local start_t = slot_component.special_active_start_t or 0

  if slot_component.special_active then
    if not active_duration then
      return "active", 1, nil, has_cooldown
    end

    local remaining = math.max(start_t + active_duration - t, 0)

    return "active", remaining / active_duration, remaining, has_cooldown
  end

  if has_cooldown and (slot_component.num_special_charges or 0) < max_charges then
    local total = cooldown + (active_duration or 0)
    local remaining = math.clamp(start_t + total - t, 0, total)

    return "recharging", 1 - remaining / total, remaining, has_cooldown
  end

  return "ready", 1, nil, has_cooldown
end

-- The arc material draws nothing at all once a colour channel drops below ~0.2 (e.g. deep_sky_blue,
-- 0/191/255), so every channel is floored there; any palette colour stays usable.
local MIN_CHANNEL = 0.2

local function _channel(value, intensity, max)
  return math.clamp(value / 255 * intensity, MIN_CHANNEL, max)
end

local function _apply_color(material_values, color, intensity)
  local fillcolor = material_values.fillcolor
  local outline_color = material_values.outline_color

  for i = 1, 3 do
    fillcolor[i] = _channel(color[i + 1], intensity, 2)
    outline_color[i] = _channel(color[i + 1], intensity, 1)
  end
end

function feature.update(parent, dt)
  local widget = parent._widgets_by_name[feature_name]
  if not widget then
    return
  end

  local content = widget.content
  local display_indicator = mod:get("display_weapon_special_indicator")

  content.visible = display_indicator
  if not display_indicator then
    return
  end

  local t = Managers.time:time("gameplay")
  local player_extensions = parent._parent:player_extensions()
  local state, fraction, remaining, has_cooldown = _weapon_special_state(player_extensions, t)

  local previous_state = content.previous_state
  content.previous_state = state

  -- Without a cooldown "ready" is the permanent idle state (activate any time), so the arc only
  -- earns its place while the special is actually on.
  local hide_ready = mod:get("weapon_special_hide_when_ready") or not has_cooldown
  if not state or (state == "ready" and hide_ready) then
    content.visible = false
    content.ready_pulse = nil

    return
  end

  if state == "ready" and previous_state == "recharging" then
    content.ready_pulse = 1
  end

  local ready_pulse = math.max((content.ready_pulse or 0) - dt * READY_PULSE_DECAY, 0)
  content.ready_pulse = ready_pulse

  local style = widget.style
  local color, intensity, thickness

  if state == "active" then
    color = _color_from_setting("weapon_special_color_active", Color.light_sky_blue(255, true))
    intensity = 1 + ACTIVE_BREATH_INTENSITY * (0.5 + 0.5 * math.sin(t * ACTIVE_BREATH_SPEED))
    thickness = BAR_THICKNESS_ACTIVE
  elseif state == "recharging" then
    color = _color_from_setting("weapon_special_color_recharging", Color.ui_orange_light(255, true))
    intensity = 1
    thickness = BAR_THICKNESS
  else
    color = _color_from_setting("weapon_special_color_ready", UIHudSettings.color_tint_main_1)
    intensity = 1 + ready_pulse * READY_PULSE_INTENSITY
    thickness = BAR_THICKNESS + ready_pulse * READY_PULSE_THICKNESS
  end

  for i = 1, #ARC_SIDES do
    local side = ARC_SIDES[i]
    local fill_values = style["fill" .. side].material_values
    local track_values = style["track" .. side].material_values

    fill_values.amount = fraction
    fill_values.SizeThicknessOutline[2] = thickness
    _apply_color(fill_values, color, intensity)

    track_values.SizeThicknessOutline[2] = thickness
    _apply_color(track_values, UIHudSettings.color_tint_main_4, 1)
  end

  -- Mark dirty like the vanilla crosshair bars do, so retained-mode draws pick up the new material values.
  widget.dirty = true

  local show_timer = remaining ~= nil and remaining > 0 and mod:get("weapon_special_display_timer")
  content.timer = show_timer and string.format("%.1f", remaining) or ""
  style.timer.visible = show_timer
  style.timer.text_color = color
end

return feature
