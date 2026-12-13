local mod = get_mod("DivisionHUD")

local CombatAbilityBar = mod:io_dofile("DivisionHUD/scripts/mods/DivisionHUD/hud/widgets/combat_ability_bar")

local M = {}

local COMBAT_ABILITY_TYPE = "combat_ability"
local GRENADE_ABILITY_TYPE = "grenade_ability"

-- Two independent icons: the combat ability, and a second combat ability occupying the blitz slot (the Sister),
-- flagged by vanilla's own show_in_ability_hud. A plain grenade never gets an icon.
local SLOTS = {
	{
		key = "primary",
		widget_name = "ability_icon",
		area_id = "div_ability_icon_area",
		ability_type = COMBAT_ABILITY_TYPE,
	},
	{
		key = "secondary",
		widget_name = "ability_icon_2",
		area_id = "div_ability_icon_area_2",
		anchor_id = "div_ability_icon_anchor_2",
		ability_type = GRENADE_ABILITY_TYPE,
		requires_show_in_ability_hud = true,
	},
}

local function round_to_int(value)
	if value >= 0 then
		return math.floor(value + 0.5)
	end

	return math.ceil(value - 0.5)
end

local function reset_widget(widget)
	if not widget or not widget.content then
		return
	end

	widget.content.visible = false
	widget.content.duration_progress = 1
	widget.alpha_multiplier = 0

	local style = widget.style
	local icon_style = style and style.icon
	local material_values = icon_style and icon_style.material_values

	if material_values then
		material_values.talent_icon = nil
		material_values.progress = 1
	end

	widget.dirty = true
end

local function new_anim(hidden_x)
	return {
		state = "hidden",
		timer = 0,
		alpha = 0,
		x_offset = hidden_x or 0,
	}
end

local function reset_slot_state(self, slot_state)
	slot_state.alpha_mult = 0
	slot_state.unit = nil
	slot_state.name = nil
	slot_state.icon_value = nil
	slot_state.state = nil
	slot_state.anim = new_anim(self._ability_icon_hidden_x)
end

local function resolve_equipped_ability(player_unit, slot)
	local ability_extension = ScriptUnit.has_extension(player_unit, "ability_system")

	if not ability_extension or not ability_extension:ability_is_equipped(slot.ability_type) then
		return nil
	end

	local equipped_abilities = ability_extension:equipped_abilities()
	local ability_settings = equipped_abilities and equipped_abilities[slot.ability_type]

	if type(ability_settings) ~= "table" then
		return nil
	end

	if slot.requires_show_in_ability_hud and not ability_settings.show_in_ability_hud then
		return nil
	end

	return ability_settings
end

-- nil for an ability with no HUD icon of its own (e.g. the Sister's empty-slot placeholder), which gets no icon
local function resolve_ability_icon(slot_state, player_unit, slot)
	if not player_unit or not ALIVE[player_unit] then
		return nil
	end

	local ability_settings = resolve_equipped_ability(player_unit, slot)
	local ability_name = ability_settings and ability_settings.name

	if slot_state.unit ~= player_unit or slot_state.name ~= ability_name then
		slot_state.unit = player_unit
		slot_state.name = ability_name
		slot_state.icon_value = nil
	end

	local cached = slot_state.icon_value

	if type(cached) == "string" and cached ~= "" then
		return cached
	end

	local icon = ability_settings and ability_settings.hud_icon

	if type(icon) ~= "string" or icon == "" then
		return nil
	end

	slot_state.icon_value = icon

	return icon
end

local function copy_color_into(dst, src)
	if type(dst) ~= "table" or type(src) ~= "table" then
		return false
	end

	local changed = false

	for i = 1, 4 do
		if dst[i] ~= src[i] then
			dst[i] = src[i]
			changed = true
		end
	end

	return changed
end

local function apply_state_colors(self, widget, state)
	if not widget or not widget.style then
		return
	end

	local palette = state == "cooldown" and self._ability_icon_cooldown_colors or self._ability_icon_active_colors

	if type(palette) ~= "table" then
		return
	end

	local dirty = false
	local style = widget.style

	for pass_id, color in pairs(palette) do
		local pass_style = style[pass_id]

		if pass_style and pass_style.color and copy_color_into(pass_style.color, color) then
			dirty = true
		end
	end

	if dirty then
		widget.dirty = true
	end
end

local function is_effect_active(player_unit, ability_type)
	local unit_data_extension = ScriptUnit.has_extension(player_unit, "unit_data_system")
	local component = unit_data_extension and unit_data_extension:read_component(ability_type)

	return component ~= nil and component.active == true
end

function M.init(self, definitions)
	self._ability_icon_active_colors = definitions and definitions.ABILITY_ICON_ACTIVE_COLORS
	self._ability_icon_cooldown_colors = definitions and definitions.ABILITY_ICON_COOLDOWN_COLORS

	local size = (definitions and definitions.ABILITY_ICON_SIZE) or 28
	local overlap = (definitions and definitions.ABILITY_ICON_OVERLAP) or 8

	self._ability_icon_slide_px = math.max(0, size - overlap)
	self._ability_icon_enter_dur = (definitions and definitions.ABILITY_ICON_ENTER_DUR) or 0.2
	self._ability_icon_exit_dur = (definitions and definitions.ABILITY_ICON_EXIT_DUR) or 0.16
	self._ability_icon_hidden_x = self._ability_icon_slide_px
	self._ability_icon_anchor_x = (definitions and definitions.ABILITY_ICON_ANCHOR_X) or 0
	self._ability_icon_step = (definitions and definitions.ABILITY_ICON_STEP) or size
	self._ability_icon_slots = {}

	for i = 1, #SLOTS do
		local slot = SLOTS[i]
		local slot_state = {}

		reset_slot_state(self, slot_state)
		self._ability_icon_slots[slot.key] = slot_state

		reset_widget(self._widgets_by_name and self._widgets_by_name[slot.widget_name])

		if self.set_scenegraph_position then
			self:set_scenegraph_position(slot.area_id, self._ability_icon_hidden_x or 0, 0)
		end
	end
end

local function update_slot(self, slot, slot_state, player_unit, opacity, dt, cooldown_state, effect_active)
	local widget = self._widgets_by_name and self._widgets_by_name[slot.widget_name]

	if not widget or not widget.content then
		return
	end

	local settings = mod._settings
	local feature_enabled = type(settings) ~= "table" or settings.show_ability_icon ~= false and settings.show_ability_icon ~= 0
	local is_requested = false
	local alive = player_unit and ALIVE[player_unit]
	local icon = feature_enabled and alive and resolve_ability_icon(slot_state, player_unit, slot) or nil

	if icon then
		if cooldown_state then
			is_requested = CombatAbilityBar.is_state_in_use_or_on_cooldown(cooldown_state, effect_active)
		else
			is_requested = CombatAbilityBar.is_ability_in_use_or_on_cooldown(player_unit, slot.ability_type) and true or false
		end
	end

	local alpha = slot_state.alpha_mult or 0
	local alpha_speed = is_requested and 10 or 6
	local anim = slot_state.anim
	local slide_px = self._ability_icon_slide_px or 0
	local hidden_x = self._ability_icon_hidden_x or -slide_px
	local enter_dur = self._ability_icon_enter_dur or 0.2
	local exit_dur = self._ability_icon_exit_dur or 0.16

	if is_requested then
		alpha = math.min(alpha + dt * alpha_speed, 1)
	else
		alpha = math.max(alpha - dt * alpha_speed, 0)
	end

	if is_requested and anim.state == "exit" then
		anim.state = "enter"
		anim.timer = enter_dur * (1 - anim.alpha)
		anim.x_offset = round_to_int(hidden_x * (1 - anim.alpha))
	elseif is_requested and anim.state == "hidden" then
		anim.state = "enter"
		anim.timer = 0
		anim.alpha = 0
		anim.x_offset = hidden_x
	elseif not is_requested and (anim.state == "enter" or anim.state == "hold") then
		anim.state = "exit"
		anim.timer = exit_dur * (1 - anim.alpha)
	end

	slot_state.alpha_mult = alpha

	if alpha <= 0 and not is_requested then
		reset_widget(widget)
		slot_state.anim = new_anim(hidden_x)
		slot_state.state = nil

		if self.set_scenegraph_position then
			self:set_scenegraph_position(slot.area_id, hidden_x, 0)
		end

		return
	end

	if is_requested then
		local style = widget.style
		local icon_style = style and style.icon
		local material_values = icon_style and icon_style.material_values

		if material_values and material_values.talent_icon ~= icon then
			material_values.talent_icon = icon
			widget.dirty = true
		end

		cooldown_state = cooldown_state or CombatAbilityBar.cooldown_state(player_unit, slot.ability_type)

		local progress = cooldown_state.cooldown_progress

		if widget.content.duration_progress ~= progress then
			widget.content.duration_progress = progress
			widget.dirty = true
		end

		local on_cooldown = CombatAbilityBar.is_state_on_cooldown(cooldown_state)
		local target_state = on_cooldown and "cooldown" or "active"

		if slot_state.state ~= target_state then
			slot_state.state = target_state

			apply_state_colors(self, widget, target_state)
		end
	end

	anim.timer = anim.timer + dt

	if anim.state == "enter" then
		local p = math.min(1, anim.timer / enter_dur)
		local ep = math.easeOutCubic(p)

		anim.alpha = ep
		anim.x_offset = round_to_int(hidden_x * (1 - ep))

		if p >= 1 then
			anim.state = "hold"
			anim.alpha = 1
			anim.x_offset = 0
		end
	elseif anim.state == "hold" then
		anim.alpha = 1
		anim.x_offset = 0
	elseif anim.state == "exit" then
		local p = math.min(1, anim.timer / exit_dur)
		local ep = math.easeOutCubic(p)

		anim.alpha = 1 - ep
		anim.x_offset = round_to_int(hidden_x * ep)

		if p >= 1 then
			anim.state = "hidden"
			anim.alpha = 0
			anim.x_offset = hidden_x
		end
	end

	if self.set_scenegraph_position then
		self:set_scenegraph_position(slot.area_id, anim.x_offset or 0, 0)
	end

	if anim.state ~= "hidden" and (anim.alpha or 0) > 0 then
		widget.content.visible = true
		widget.alpha_multiplier = opacity * alpha * anim.alpha
		widget.dirty = true
	else
		reset_widget(widget)
	end
end

-- cooldown_state and effect_active come from this frame's CombatAbilityBar.update for the combat ability; both are
-- nil when the bar is hidden. The second icon always computes its own (after the first is done with the shared
-- cooldown_state table, which CombatAbilityBar reuses between calls).
function M.update(self, player_unit, opacity, dt, cooldown_state, effect_active)
	dt = (type(dt) == "number" and dt == dt and dt > 0) and dt or 0

	local slots_state = self._ability_icon_slots

	if not slots_state then
		return
	end

	local primary = SLOTS[1]
	local primary_state = slots_state[primary.key]

	update_slot(self, primary, primary_state, player_unit, opacity, dt, cooldown_state, effect_active)

	local secondary = SLOTS[2]
	local secondary_state = slots_state[secondary.key]
	local secondary_effect_active = player_unit and ALIVE[player_unit] and is_effect_active(player_unit, secondary.ability_type) or false
	local secondary_cooldown_state = player_unit and ALIVE[player_unit] and CombatAbilityBar.cooldown_state(player_unit, secondary.ability_type) or nil

	update_slot(self, secondary, secondary_state, player_unit, opacity, dt, secondary_cooldown_state, secondary_effect_active)

	-- The second icon sits right of the first, and slides onto the first's spot while the first is hidden.
	if self.set_scenegraph_position then
		local primary_visibility = primary_state.anim and primary_state.anim.alpha or 0

		self:set_scenegraph_position(secondary.anchor_id, (self._ability_icon_anchor_x or 0) + round_to_int((self._ability_icon_step or 0) * primary_visibility), 0)
	end
end

function M.destroy(self)
	local slots_state = self._ability_icon_slots

	for i = 1, #SLOTS do
		local slot = SLOTS[i]

		reset_widget(self._widgets_by_name and self._widgets_by_name[slot.widget_name])

		if slots_state and slots_state[slot.key] then
			reset_slot_state(self, slots_state[slot.key])
		end

		if self.set_scenegraph_position then
			self:set_scenegraph_position(slot.area_id, self._ability_icon_hidden_x or 0, 0)
		end
	end
end

return M
