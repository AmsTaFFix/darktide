-- Author: ImperialSkoom

local mod = get_mod("ArcBFG")
local Breed = require("scripts/utilities/breed")

local ARC_TEMPLATE_NAME = "arc_rifle_p1_m1"
local ARC_TEMPLATE_NAMES = {
	[ARC_TEMPLATE_NAME] = true,
}
local ARC_TEMPLATE_PATH = "scripts/settings/equipment/weapon_templates/arc_rifle/arc_rifle_p1_m1"
local ARC_CHAIN_HIP_TEMPLATE = "arc_rifle_p1_arc"
local ARC_CHAIN_BRACED_TEMPLATE = "arc_rifle_p1_arc_braced"
local ARC_DAMAGE_HIP_TEMPLATE = "arc_rifle_p1_m1_damage"
local ARC_DAMAGE_BRACED_TEMPLATE = "arc_rifle_p1_m1_damage_braced"
local ARC_CHAIN_DAMAGE_TEMPLATE = "arc_rifle_arc_chain_lightning_link_damage"
local ARC_CHAIN_DAMAGE_BRACED_TEMPLATE = "arc_rifle_arc_chain_lightning_link_damage_brace"
local ARC_HITSCAN_BRACED_TEMPLATE = "arc_rifle_p1_m1_hitscan_braced"
local ARC_RECOIL_HIP_TEMPLATE = "arc_rifle_p1_m1_recoil_hip"
local ARC_RECOIL_BRACED_TEMPLATE = "arc_rifle_p1_m1_recoil_ads"
local ARC_SPREAD_HIP_TEMPLATE = "arc_rifle_p1_m1_spread_hip"
local ARC_SPREAD_BRACED_TEMPLATE = "arc_rifle_p1_m1_spread_ads"
local ARC_HANDLING_HIP_TEMPLATE = "arc_rifle_p1_m1_full_auto"
local ARC_HANDLING_BRACED_TEMPLATE = "arc_rifle_p1_m1_braced"
local ARC_PRIORITY_OUTLINE_NAME = "arc_bfg_priority_target"
local ARC_PRIORITY_OUTLINE_COLOR = { 0.48, 0.8, 0.96 }
local ARC_PRIORITY_OUTLINE_DISTANCE = 50
local ARC_PRIORITY_OUTLINE_DISTANCE_SQUARED = ARC_PRIORITY_OUTLINE_DISTANCE * ARC_PRIORITY_OUTLINE_DISTANCE
local PRECISION_STANCE_KEYWORD = "cryptic_precision_stance"
local PRECISION_STANCE_ACTIVE_BUFFS = {
	cryptic_precision_stance_one_charge = true,
	cryptic_precision_stance_two_charges = true,
	cryptic_precision_stance_three_charges = true,
}
local ARC_FIRE_INPUTS = {
	action_one_hold = true,
	action_one_pressed = true,
	action_one_release = true,
}
local CROSSHAIR_TARGET_GREEN = { 255, 64, 255, 96 }
local CROSSHAIR_TARGETING_TEMPLATE = {
	precision_target = {
		max_range = 100,
		min_range = 1,
		smart_tagging = false,
		within_distance_to_box_x = 0.03,
		within_distance_to_box_y = 0.015,
	},
}

local HIP_AUTO_FIRE_TIME_SETTING = "hip_auto_fire_time"
local BRACED_AUTO_FIRE_TIME_SETTING = "braced_auto_fire_time"
local HIP_RECHAIN_TIME_SETTING = "hip_rechain_time"
local BRACED_RECHAIN_TIME_SETTING = "braced_rechain_time"
local BRACE_ENTER_TIME_SETTING = "brace_enter_time"
local BRACE_TO_FIRE_TIME_SETTING = "brace_to_fire_time"
local SPRINT_READY_UP_TIME_SETTING = "sprint_ready_up_time"
local NO_AMMO_DELAY_SETTING = "no_ammo_delay"
local HIP_ARC_JUMPS_SETTING = "hip_arc_jumps"
local BRACED_ARC_JUMPS_SETTING = "braced_arc_jumps"
local ARC_BRANCH_TARGETS_SETTING = "arc_branch_targets"
local ARC_RADIUS_BASIC_SETTING = "arc_radius_basic"
local ARC_RADIUS_PERFECT_SETTING = "arc_radius_perfect"
local ARC_ANGLE_BASIC_SETTING = "arc_angle_basic"
local ARC_ANGLE_PERFECT_SETTING = "arc_angle_perfect"
local ARC_Z_DIFF_SETTING = "arc_z_diff"
local BRACED_PROFILES_ENABLED_SETTING = "braced_profiles_enabled"
local DIRECT_DAMAGE_MULTIPLIER_SETTING = "direct_damage_multiplier"
local CHAIN_DAMAGE_MULTIPLIER_SETTING = "chain_damage_multiplier"
local CHAIN_IMPACT_MULTIPLIER_SETTING = "chain_impact_multiplier"
local MAGAZINE_MULTIPLIER_SETTING = "magazine_multiplier"
local AMMO_POOL_MULTIPLIER_SETTING = "ammo_pool_multiplier"
local RECOIL_MULTIPLIER_SETTING = "recoil_multiplier"
local SPREAD_MULTIPLIER_SETTING = "spread_multiplier"
local CROSSHAIR_TINT_ENABLED_SETTING = "crosshair_tint_enabled"
local PRIORITY_OUTLINES_ENABLED_SETTING = "priority_outlines_enabled"

local SETTING_DEFINITIONS = {
	[HIP_AUTO_FIRE_TIME_SETTING] = {
		default = 0.32,
		max = 0.50,
		min = 0.16,
		value_type = "number",
	},
	[BRACED_AUTO_FIRE_TIME_SETTING] = {
		default = 0.24,
		max = 0.50,
		min = 0.12,
		value_type = "number",
	},
	[HIP_RECHAIN_TIME_SETTING] = {
		default = 0.28,
		max = 0.50,
		min = 0.05,
		value_type = "number",
	},
	[BRACED_RECHAIN_TIME_SETTING] = {
		default = 0.10,
		max = 0.30,
		min = 0.00,
		value_type = "number",
	},
	[BRACE_ENTER_TIME_SETTING] = {
		default = 0.40,
		max = 0.75,
		min = 0.10,
		value_type = "number",
	},
	[BRACE_TO_FIRE_TIME_SETTING] = {
		default = 0.12,
		max = 0.35,
		min = 0.00,
		value_type = "number",
	},
	[SPRINT_READY_UP_TIME_SETTING] = {
		default = 0.22,
		max = 0.50,
		min = 0.00,
		value_type = "number",
	},
	[NO_AMMO_DELAY_SETTING] = {
		default = 0.12,
		max = 0.45,
		min = 0.00,
		value_type = "number",
	},
	[HIP_ARC_JUMPS_SETTING] = {
		default = 2,
		max = 6,
		min = 1,
		value_type = "number",
	},
	[BRACED_ARC_JUMPS_SETTING] = {
		default = 4,
		max = 8,
		min = 2,
		value_type = "number",
	},
	[ARC_BRANCH_TARGETS_SETTING] = {
		default = 2,
		max = 3,
		min = 1,
		value_type = "number",
	},
	[ARC_RADIUS_BASIC_SETTING] = {
		default = 4.00,
		max = 10.00,
		min = 2.00,
		value_type = "number",
	},
	[ARC_RADIUS_PERFECT_SETTING] = {
		default = 8.50,
		max = 14.00,
		min = 5.50,
		value_type = "number",
	},
	[ARC_ANGLE_BASIC_SETTING] = {
		default = 45,
		max = 120,
		min = 25,
		value_type = "number",
	},
	[ARC_ANGLE_PERFECT_SETTING] = {
		default = 115,
		max = 180,
		min = 70,
		value_type = "number",
	},
	[ARC_Z_DIFF_SETTING] = {
		default = 7.00,
		max = 12.00,
		min = 5.00,
		value_type = "number",
	},
	[BRACED_PROFILES_ENABLED_SETTING] = {
		default = false,
		value_type = "boolean",
	},
	[DIRECT_DAMAGE_MULTIPLIER_SETTING] = {
		default = 1.15,
		max = 2.50,
		min = 1.00,
		value_type = "number",
	},
	[CHAIN_DAMAGE_MULTIPLIER_SETTING] = {
		default = 1.70,
		max = 4.00,
		min = 1.00,
		value_type = "number",
	},
	[CHAIN_IMPACT_MULTIPLIER_SETTING] = {
		default = 1.80,
		max = 5.00,
		min = 1.00,
		value_type = "number",
	},
	[MAGAZINE_MULTIPLIER_SETTING] = {
		default = 1.00,
		max = 3.00,
		min = 1.00,
		value_type = "number",
	},
	[AMMO_POOL_MULTIPLIER_SETTING] = {
		default = 1.00,
		max = 4.00,
		min = 1.00,
		value_type = "number",
	},
	[RECOIL_MULTIPLIER_SETTING] = {
		default = 0.65,
		max = 1.00,
		min = 0.05,
		value_type = "number",
	},
	[SPREAD_MULTIPLIER_SETTING] = {
		default = 0.65,
		max = 1.00,
		min = 0.05,
		value_type = "number",
	},
	[CROSSHAIR_TINT_ENABLED_SETTING] = {
		default = true,
		value_type = "boolean",
	},
	[PRIORITY_OUTLINES_ENABLED_SETTING] = {
		default = true,
		value_type = "boolean",
	},
}

local mod_enabled = true

local state = {
	inventory_slot_component = nil,
	player_unit = nil,
	smart_targeting_extension = nil,
	crosshair_widget = nil,
	weapon_extension = nil,
	weapon_template = nil,
	wielded_slot = nil,
}

local outlined_units = {}
local outline_system_with_restored_visibility = nil
local crosshair_targeting_data = {}
local refresh_arc_state
local fullauto_guarded_mod = nil
local skitarius_omnissiah_hooked = false
local settings_reapply_frames = 0

local loaded_templates = {
	ammo_templates = nil,
	chain_templates = nil,
	damage_templates = nil,
	handling_templates = nil,
	hitscan_templates = nil,
	recoil_templates = nil,
	spread_templates = nil,
	weapon_templates = {},
}

local original_template_values = {
	ammo_templates = nil,
	chain_templates = nil,
	damage_templates = nil,
	handling_templates = nil,
	hitscan_templates = nil,
	recoil_templates = nil,
	spread_templates = nil,
	weapon_templates = {},
}

local function deep_copy(value)
	if type(value) ~= "table" then
		return value
	end

	local copy = {}

	for key, nested_value in pairs(value) do
		copy[key] = deep_copy(nested_value)
	end

	return copy
end

local function restore_table(target, original)
	if not target or not original then
		return
	end

	for key in pairs(target) do
		target[key] = nil
	end

	for key, value in pairs(original) do
		target[key] = deep_copy(value)
	end
end

local function clamp(value, min, max)
	if value < min then
		return min
	end

	if value > max then
		return max
	end

	return value
end

local function get_setting_value(setting_id)
	local definition = SETTING_DEFINITIONS[setting_id]

	if not definition then
		return mod:get(setting_id)
	end

	local configured_value = mod:get(setting_id)

	if definition.value_type == "boolean" then
		if configured_value == nil then
			return definition.default
		end

		return configured_value and true or false
	end

	if type(configured_value) ~= "number" then
		return definition.default
	end

	return clamp(configured_value, definition.min, definition.max)
end

local function configured_or_original(setting_id, original_value)
	if mod_enabled then
		return get_setting_value(setting_id)
	end

	return original_value
end

local function braced_profiles_enabled()
	return get_setting_value(BRACED_PROFILES_ENABLED_SETTING)
end

local function crosshair_tint_enabled()
	return get_setting_value(CROSSHAIR_TINT_ENABLED_SETTING)
end

local function priority_outlines_enabled()
	return get_setting_value(PRIORITY_OUTLINES_ENABLED_SETTING)
end

local function degrees_to_radians(degrees)
	return degrees * math.pi / 180
end

local function to_whole_number(value)
	return math.max(0, math.floor((value or 0) + 0.5))
end

local function scale_numbers(value, multiplier)
	if type(value) == "number" then
		return value * multiplier
	end

	if type(value) ~= "table" then
		return value
	end

	local copy = {}

	for key, nested_value in pairs(value) do
		copy[key] = scale_numbers(nested_value, multiplier)
	end

	return copy
end

local function scale_ammo_numbers(value, multiplier)
	if type(value) == "number" then
		return to_whole_number(value * multiplier)
	end

	if type(value) ~= "table" then
		return value
	end

	local copy = {}

	for key, nested_value in pairs(value) do
		copy[key] = scale_ammo_numbers(nested_value, multiplier)
	end

	return copy
end

local function scaled_value(value, multiplier)
	return value and value * multiplier or value
end

local function set_scaled_field(target, original, field_name, multiplier)
	if type(target) ~= "table" or type(original) ~= "table" then
		return
	end

	if original[field_name] ~= nil then
		target[field_name] = scale_numbers(original[field_name], multiplier)
	end
end

local function set_scaled_xy(target, original, multiplier)
	if type(target) ~= "table" or type(original) ~= "table" then
		return
	end

	set_scaled_field(target, original, "pitch", multiplier)
	set_scaled_field(target, original, "yaw", multiplier)
	set_scaled_field(target, original, "min_pitch", multiplier)
	set_scaled_field(target, original, "min_yaw", multiplier)
	set_scaled_field(target, original, "max_pitch_delta", multiplier)
	set_scaled_field(target, original, "max_yaw_delta", multiplier)
	set_scaled_field(target, original, "min_ratio", multiplier)
	set_scaled_field(target, original, "random_ratio", multiplier)
	set_scaled_field(target, original, "first_shot_min_ratio", multiplier)
	set_scaled_field(target, original, "first_shot_random_ratio", multiplier)
end

local function apply_power_distribution(target_distribution, original_distribution, attack_multiplier, impact_multiplier)
	if type(target_distribution) ~= "table" or type(original_distribution) ~= "table" then
		return
	end

	if original_distribution.attack ~= nil then
		target_distribution.attack = scale_numbers(original_distribution.attack, attack_multiplier)
	end

	if original_distribution.impact ~= nil then
		target_distribution.impact = scale_numbers(original_distribution.impact, impact_multiplier)
	end
end

local function apply_damage_target_scaling(target_profile, original_profile, attack_multiplier, impact_multiplier)
	if not target_profile or not original_profile then
		return
	end

	apply_power_distribution(target_profile.power_distribution, original_profile.power_distribution, attack_multiplier, impact_multiplier)

	local target_targets = target_profile.targets
	local original_targets = original_profile.targets

	if target_targets and original_targets then
		for target_key, original_target in pairs(original_targets) do
			local target_target = target_targets[target_key]

			if target_target and original_target and target_target.power_distribution then
				apply_power_distribution(target_target.power_distribution, original_target.power_distribution, attack_multiplier, impact_multiplier)
			end
		end
	end
end

local function apply_chain_template_values(target_template, jumps)
	if not target_template then
		return
	end

	local angle_basic = get_setting_value(ARC_ANGLE_BASIC_SETTING)
	local angle_perfect = get_setting_value(ARC_ANGLE_PERFECT_SETTING)
	local close_angle_basic = math.min(180, angle_basic + 20)
	local close_angle_perfect = math.min(180, angle_perfect + 20)

	target_template.max_jumps = to_whole_number(jumps)
	target_template.max_targets = {
		num_targets = to_whole_number(get_setting_value(ARC_BRANCH_TARGETS_SETTING)),
	}
	target_template.radius = {
		lerp_basic = get_setting_value(ARC_RADIUS_BASIC_SETTING),
		lerp_perfect = get_setting_value(ARC_RADIUS_PERFECT_SETTING),
	}
	target_template.max_angle = {
		lerp_basic = degrees_to_radians(angle_basic),
		lerp_perfect = degrees_to_radians(angle_perfect),
	}
	target_template.close_max_angle = {
		lerp_basic = degrees_to_radians(close_angle_basic),
		lerp_perfect = degrees_to_radians(close_angle_perfect),
	}
	target_template.max_z_diff = get_setting_value(ARC_Z_DIFF_SETTING)
end

local function apply_husk_chain_template_values(target_template, jumps)
	if not target_template then
		return
	end

	target_template.max_jumps = to_whole_number(jumps)
	target_template.max_targets = {
		num_targets = to_whole_number(get_setting_value(ARC_BRANCH_TARGETS_SETTING)),
	}
	target_template.radius = get_setting_value(ARC_RADIUS_PERFECT_SETTING)
	target_template.max_angle = degrees_to_radians(get_setting_value(ARC_ANGLE_PERFECT_SETTING))
	target_template.close_max_angle = degrees_to_radians(math.min(180, get_setting_value(ARC_ANGLE_PERFECT_SETTING) + 20))
	target_template.max_z_diff = get_setting_value(ARC_Z_DIFF_SETTING)
end

local function capture_ammo_template_defaults(ammo_templates)
	if original_template_values.ammo_templates then
		return
	end

	original_template_values.ammo_templates = {
		[ARC_TEMPLATE_NAME] = ammo_templates and ammo_templates[ARC_TEMPLATE_NAME] and deep_copy(ammo_templates[ARC_TEMPLATE_NAME]) or nil,
	}
end

local function capture_handling_template_defaults(handling_templates)
	if original_template_values.handling_templates then
		return
	end

	original_template_values.handling_templates = {
		[ARC_HANDLING_HIP_TEMPLATE] = handling_templates and handling_templates[ARC_HANDLING_HIP_TEMPLATE] and deep_copy(handling_templates[ARC_HANDLING_HIP_TEMPLATE]) or nil,
		[ARC_HANDLING_BRACED_TEMPLATE] = handling_templates and handling_templates[ARC_HANDLING_BRACED_TEMPLATE] and deep_copy(handling_templates[ARC_HANDLING_BRACED_TEMPLATE]) or nil,
	}
end

local function capture_chain_template_defaults(chain_templates)
	if original_template_values.chain_templates then
		return
	end

	original_template_values.chain_templates = {
		[ARC_CHAIN_HIP_TEMPLATE] = chain_templates and chain_templates[ARC_CHAIN_HIP_TEMPLATE] and deep_copy(chain_templates[ARC_CHAIN_HIP_TEMPLATE]) or nil,
		[ARC_CHAIN_BRACED_TEMPLATE] = chain_templates and chain_templates[ARC_CHAIN_BRACED_TEMPLATE] and deep_copy(chain_templates[ARC_CHAIN_BRACED_TEMPLATE]) or nil,
	}
end

local function capture_damage_template_defaults(templates)
	if original_template_values.damage_templates then
		return
	end

	local base_templates = templates and templates.base_templates

	original_template_values.damage_templates = {
		[ARC_DAMAGE_HIP_TEMPLATE] = base_templates and base_templates[ARC_DAMAGE_HIP_TEMPLATE] and deep_copy(base_templates[ARC_DAMAGE_HIP_TEMPLATE]) or nil,
		[ARC_DAMAGE_BRACED_TEMPLATE] = base_templates and base_templates[ARC_DAMAGE_BRACED_TEMPLATE] and deep_copy(base_templates[ARC_DAMAGE_BRACED_TEMPLATE]) or nil,
		[ARC_CHAIN_DAMAGE_TEMPLATE] = base_templates and base_templates[ARC_CHAIN_DAMAGE_TEMPLATE] and deep_copy(base_templates[ARC_CHAIN_DAMAGE_TEMPLATE]) or nil,
		[ARC_CHAIN_DAMAGE_BRACED_TEMPLATE] = base_templates and base_templates[ARC_CHAIN_DAMAGE_BRACED_TEMPLATE] and deep_copy(base_templates[ARC_CHAIN_DAMAGE_BRACED_TEMPLATE]) or nil,
	}
end

local function capture_hitscan_template_defaults(templates)
	if original_template_values.hitscan_templates then
		return
	end

	local base_templates = templates and templates.base_templates

	original_template_values.hitscan_templates = {
		[ARC_HITSCAN_BRACED_TEMPLATE] = base_templates and base_templates[ARC_HITSCAN_BRACED_TEMPLATE] and deep_copy(base_templates[ARC_HITSCAN_BRACED_TEMPLATE]) or nil,
	}
end

local function capture_recoil_template_defaults(templates)
	if original_template_values.recoil_templates then
		return
	end

	local base_templates = templates and templates.base_templates

	original_template_values.recoil_templates = {
		[ARC_RECOIL_HIP_TEMPLATE] = base_templates and base_templates[ARC_RECOIL_HIP_TEMPLATE] and deep_copy(base_templates[ARC_RECOIL_HIP_TEMPLATE]) or nil,
		[ARC_RECOIL_BRACED_TEMPLATE] = base_templates and base_templates[ARC_RECOIL_BRACED_TEMPLATE] and deep_copy(base_templates[ARC_RECOIL_BRACED_TEMPLATE]) or nil,
	}
end

local function capture_spread_template_defaults(templates)
	if original_template_values.spread_templates then
		return
	end

	local base_templates = templates and templates.base_templates

	original_template_values.spread_templates = {
		[ARC_SPREAD_HIP_TEMPLATE] = base_templates and base_templates[ARC_SPREAD_HIP_TEMPLATE] and deep_copy(base_templates[ARC_SPREAD_HIP_TEMPLATE]) or nil,
		[ARC_SPREAD_BRACED_TEMPLATE] = base_templates and base_templates[ARC_SPREAD_BRACED_TEMPLATE] and deep_copy(base_templates[ARC_SPREAD_BRACED_TEMPLATE]) or nil,
	}
end

local function capture_weapon_template_defaults(weapon_template)
	local template_name = weapon_template and weapon_template.name

	if not template_name or original_template_values.weapon_templates[template_name] then
		return
	end

	local actions = weapon_template.actions
	local action_shoot_hip = actions and actions.action_shoot_hip
	local action_shoot_braced = actions and actions.action_shoot_braced
	local action_brace = actions and actions.action_brace
	local action_unbrace = actions and actions.action_unbrace
	local hip_chain_actions = action_shoot_hip and action_shoot_hip.allowed_chain_actions
	local braced_chain_actions = action_shoot_braced and action_shoot_braced.allowed_chain_actions
	local brace_chain_actions = action_brace and action_brace.allowed_chain_actions
	local braced_fire_configuration = action_shoot_braced and action_shoot_braced.fire_configuration
	local braced_chain_damage_settings = action_shoot_braced and action_shoot_braced.chain_damage_settings

	original_template_values.weapon_templates[template_name] = {
		action_shoot_hip_sprint_ready_up_time = action_shoot_hip and action_shoot_hip.sprint_ready_up_time,
		action_shoot_braced_sprint_ready_up_time = action_shoot_braced and action_shoot_braced.sprint_ready_up_time,
		action_shoot_hip_rechain_time = hip_chain_actions and hip_chain_actions.shoot and hip_chain_actions.shoot.chain_time,
		action_shoot_braced_rechain_time = braced_chain_actions and braced_chain_actions.brace_shoot and braced_chain_actions.brace_shoot.chain_time,
		action_brace_total_time = action_brace and action_brace.total_time,
		action_brace_to_fire_time = brace_chain_actions and brace_chain_actions.brace_shoot and brace_chain_actions.brace_shoot.chain_time,
		action_unbrace_total_time = action_unbrace and action_unbrace.total_time,
		action_shoot_hip_husk_chain_lightning_template = action_shoot_hip and action_shoot_hip.husk_chain_lightning_template and deep_copy(action_shoot_hip.husk_chain_lightning_template) or nil,
		action_shoot_braced_husk_chain_lightning_template = action_shoot_braced and action_shoot_braced.husk_chain_lightning_template and deep_copy(action_shoot_braced.husk_chain_lightning_template) or nil,
		braced_hit_scan_template = braced_fire_configuration and braced_fire_configuration.hit_scan_template,
		braced_chain_damage_profile = braced_chain_damage_settings and braced_chain_damage_settings.damage_profile,
		no_ammo_delay = weapon_template.no_ammo_delay,
	}
end

local function apply_ammo_template_settings()
	local ammo_templates = loaded_templates.ammo_templates
	local original_values = original_template_values.ammo_templates
	local target_template = ammo_templates and ammo_templates[ARC_TEMPLATE_NAME]
	local original_template = original_values and original_values[ARC_TEMPLATE_NAME]

	if not target_template or not original_template then
		return
	end

	restore_table(target_template, original_template)

	if not mod_enabled then
		return
	end

	local clip_multiplier = get_setting_value(MAGAZINE_MULTIPLIER_SETTING)
	local reserve_multiplier = get_setting_value(AMMO_POOL_MULTIPLIER_SETTING)

	if target_template.ammunition_clips and original_template.ammunition_clips then
		target_template.ammunition_clips[1] = scale_ammo_numbers(original_template.ammunition_clips[1], clip_multiplier)
	end

	target_template.ammunition_reserve = scale_ammo_numbers(original_template.ammunition_reserve, reserve_multiplier)
end

local function apply_handling_fire_rate(target_template, original_template, setting_id)
	if not target_template or not original_template then
		return
	end

	local target_fire_rate = target_template.fire_rate
	local original_fire_rate = original_template.fire_rate

	if not target_fire_rate or not original_fire_rate then
		return
	end

	local auto_fire_time = configured_or_original(setting_id, original_fire_rate.auto_fire_time)

	target_fire_rate.auto_fire_time = auto_fire_time

	if original_fire_rate.auto_fire_time_haptics then
		local original_auto_fire_time = original_fire_rate.auto_fire_time or auto_fire_time
		local haptics_ratio = original_auto_fire_time > 0 and auto_fire_time / original_auto_fire_time or 1

		target_fire_rate.auto_fire_time_haptics = math.max(0.01, original_fire_rate.auto_fire_time_haptics * haptics_ratio)
	end
end

local function apply_handling_template_settings()
	local handling_templates = loaded_templates.handling_templates
	local original_values = original_template_values.handling_templates

	if not handling_templates or not original_values then
		return
	end

	local hip_template = handling_templates[ARC_HANDLING_HIP_TEMPLATE]
	local braced_template = handling_templates[ARC_HANDLING_BRACED_TEMPLATE]
	local original_hip_template = original_values[ARC_HANDLING_HIP_TEMPLATE]
	local original_braced_template = original_values[ARC_HANDLING_BRACED_TEMPLATE]

	restore_table(hip_template, original_hip_template)
	restore_table(braced_template, original_braced_template)
	apply_handling_fire_rate(hip_template, original_hip_template, HIP_AUTO_FIRE_TIME_SETTING)
	apply_handling_fire_rate(braced_template, original_braced_template, BRACED_AUTO_FIRE_TIME_SETTING)
end

local function apply_chain_template_settings()
	local chain_templates = loaded_templates.chain_templates
	local original_values = original_template_values.chain_templates

	if not chain_templates or not original_values then
		return
	end

	local hip_template = chain_templates[ARC_CHAIN_HIP_TEMPLATE]
	local braced_template = chain_templates[ARC_CHAIN_BRACED_TEMPLATE]
	local original_hip_template = original_values[ARC_CHAIN_HIP_TEMPLATE]
	local original_braced_template = original_values[ARC_CHAIN_BRACED_TEMPLATE]

	restore_table(hip_template, original_hip_template)
	restore_table(braced_template, original_braced_template)

	if not mod_enabled then
		return
	end

	apply_chain_template_values(hip_template, get_setting_value(HIP_ARC_JUMPS_SETTING))
	apply_chain_template_values(braced_template, get_setting_value(BRACED_ARC_JUMPS_SETTING))
end

local function apply_direct_damage_profile(target_profile, original_profile)
	if not target_profile or not original_profile then
		return
	end

	restore_table(target_profile, original_profile)

	if not mod_enabled then
		return
	end

	local multiplier = get_setting_value(DIRECT_DAMAGE_MULTIPLIER_SETTING)

	apply_damage_target_scaling(target_profile, original_profile, multiplier, multiplier)

	if original_profile.suppression_value then
		target_profile.suppression_value = scaled_value(original_profile.suppression_value, math.min(multiplier, 2))
	end
end

local function apply_chain_damage_profile(target_profile, original_profile)
	if not target_profile or not original_profile then
		return
	end

	restore_table(target_profile, original_profile)

	if not mod_enabled then
		return
	end

	local damage_multiplier = get_setting_value(CHAIN_DAMAGE_MULTIPLIER_SETTING)
	local impact_multiplier = get_setting_value(CHAIN_IMPACT_MULTIPLIER_SETTING)

	apply_damage_target_scaling(target_profile, original_profile, damage_multiplier, impact_multiplier)

	if target_profile.cleave_distribution and original_profile.cleave_distribution then
		target_profile.cleave_distribution = scale_numbers(original_profile.cleave_distribution, impact_multiplier)
	end
end

local function apply_damage_template_settings()
	local templates = loaded_templates.damage_templates
	local original_values = original_template_values.damage_templates
	local base_templates = templates and templates.base_templates

	if not base_templates or not original_values then
		return
	end

	apply_direct_damage_profile(base_templates[ARC_DAMAGE_HIP_TEMPLATE], original_values[ARC_DAMAGE_HIP_TEMPLATE])
	apply_direct_damage_profile(base_templates[ARC_DAMAGE_BRACED_TEMPLATE], original_values[ARC_DAMAGE_BRACED_TEMPLATE])
	apply_chain_damage_profile(base_templates[ARC_CHAIN_DAMAGE_TEMPLATE], original_values[ARC_CHAIN_DAMAGE_TEMPLATE])
	apply_chain_damage_profile(base_templates[ARC_CHAIN_DAMAGE_BRACED_TEMPLATE], original_values[ARC_CHAIN_DAMAGE_BRACED_TEMPLATE])
end

local function scale_recoil_state(target_state, original_state, multiplier)
	if type(target_state) ~= "table" or type(original_state) ~= "table" then
		return
	end

	set_scaled_field(target_state, original_state, "camera_recoil_percentage", multiplier)
	set_scaled_field(target_state, original_state, "new_influence_percent", multiplier)
	set_scaled_field(target_state, original_state, "rise_duration", multiplier)

	if original_state.rise then
		target_state.rise = scale_numbers(original_state.rise, multiplier)
	end

	set_scaled_xy(target_state.offset_limit, original_state.offset_limit, multiplier)

	local target_visual_recoil = target_state.visual_recoil_settings
	local original_visual_recoil = original_state.visual_recoil_settings

	if target_visual_recoil and original_visual_recoil then
		set_scaled_field(target_visual_recoil, original_visual_recoil, "intensity", multiplier)
		set_scaled_field(target_visual_recoil, original_visual_recoil, "lerp_scalar", multiplier)
	end
end

local function scale_recoil_template(target_template, original_template, multiplier)
	if not target_template or not original_template then
		return
	end

	restore_table(target_template, original_template)

	for state_name, original_state in pairs(original_template) do
		if type(original_state) == "table" then
			scale_recoil_state(target_template[state_name], original_state, multiplier)
		end
	end
end

local function apply_recoil_template_settings()
	local templates = loaded_templates.recoil_templates
	local original_values = original_template_values.recoil_templates
	local base_templates = templates and templates.base_templates

	if not base_templates or not original_values then
		return
	end

	local multiplier = mod_enabled and get_setting_value(RECOIL_MULTIPLIER_SETTING) or 1

	scale_recoil_template(base_templates[ARC_RECOIL_HIP_TEMPLATE], original_values[ARC_RECOIL_HIP_TEMPLATE], multiplier)
	scale_recoil_template(base_templates[ARC_RECOIL_BRACED_TEMPLATE], original_values[ARC_RECOIL_BRACED_TEMPLATE], multiplier)
end

local function scale_immediate_spread(target_immediate, original_immediate, multiplier)
	if type(target_immediate) ~= "table" or type(original_immediate) ~= "table" then
		return
	end

	if target_immediate.damage_hit and original_immediate.damage_hit then
		for index, original_entry in pairs(original_immediate.damage_hit) do
			if target_immediate.damage_hit[index] then
				set_scaled_xy(target_immediate.damage_hit[index], original_entry, multiplier)
			end
		end
	end

	if target_immediate.shooting and original_immediate.shooting then
		for index, original_entry in pairs(original_immediate.shooting) do
			if target_immediate.shooting[index] then
				set_scaled_xy(target_immediate.shooting[index], original_entry, multiplier)
			end
		end
	end
end

local function scale_spread_state(target_state, original_state, multiplier)
	if type(target_state) ~= "table" or type(original_state) ~= "table" then
		return
	end

	set_scaled_xy(target_state.max_spread, original_state.max_spread, multiplier)
	set_scaled_xy(target_state.randomized_spread, original_state.randomized_spread, multiplier)
	set_scaled_xy(target_state.continuous_spread, original_state.continuous_spread, multiplier)
	scale_immediate_spread(target_state.immediate_spread, original_state.immediate_spread, multiplier)
end

local function scale_spread_template(target_template, original_template, multiplier)
	if not target_template or not original_template then
		return
	end

	restore_table(target_template, original_template)

	for state_name, original_state in pairs(original_template) do
		if type(original_state) == "table" then
			scale_spread_state(target_template[state_name], original_state, multiplier)
		end
	end
end

local function apply_spread_template_settings()
	local templates = loaded_templates.spread_templates
	local original_values = original_template_values.spread_templates
	local base_templates = templates and templates.base_templates

	if not base_templates or not original_values then
		return
	end

	local multiplier = mod_enabled and get_setting_value(SPREAD_MULTIPLIER_SETTING) or 1

	scale_spread_template(base_templates[ARC_SPREAD_HIP_TEMPLATE], original_values[ARC_SPREAD_HIP_TEMPLATE], multiplier)
	scale_spread_template(base_templates[ARC_SPREAD_BRACED_TEMPLATE], original_values[ARC_SPREAD_BRACED_TEMPLATE], multiplier)
end

local function apply_weapon_template_settings(weapon_template, original_values)
	if not weapon_template or not original_values then
		return
	end

	local actions = weapon_template.actions
	local action_shoot_hip = actions and actions.action_shoot_hip
	local action_shoot_braced = actions and actions.action_shoot_braced
	local action_brace = actions and actions.action_brace
	local action_unbrace = actions and actions.action_unbrace
	local sprint_ready_up_time = configured_or_original(SPRINT_READY_UP_TIME_SETTING, original_values.action_shoot_hip_sprint_ready_up_time)

	if action_shoot_hip then
		action_shoot_hip.sprint_ready_up_time = sprint_ready_up_time

		local chain_actions = action_shoot_hip.allowed_chain_actions

		if chain_actions and chain_actions.shoot then
			chain_actions.shoot.chain_time = configured_or_original(HIP_RECHAIN_TIME_SETTING, original_values.action_shoot_hip_rechain_time)
		end

		if action_shoot_hip.husk_chain_lightning_template and original_values.action_shoot_hip_husk_chain_lightning_template then
			restore_table(action_shoot_hip.husk_chain_lightning_template, original_values.action_shoot_hip_husk_chain_lightning_template)

			if mod_enabled then
				apply_husk_chain_template_values(action_shoot_hip.husk_chain_lightning_template, get_setting_value(HIP_ARC_JUMPS_SETTING))
			end
		end
	end

	if action_shoot_braced then
		action_shoot_braced.sprint_ready_up_time = configured_or_original(SPRINT_READY_UP_TIME_SETTING, original_values.action_shoot_braced_sprint_ready_up_time)

		local chain_actions = action_shoot_braced.allowed_chain_actions

		if chain_actions and chain_actions.brace_shoot then
			chain_actions.brace_shoot.chain_time = configured_or_original(BRACED_RECHAIN_TIME_SETTING, original_values.action_shoot_braced_rechain_time)
		end

		if action_shoot_braced.husk_chain_lightning_template and original_values.action_shoot_braced_husk_chain_lightning_template then
			restore_table(action_shoot_braced.husk_chain_lightning_template, original_values.action_shoot_braced_husk_chain_lightning_template)

			if mod_enabled then
				apply_husk_chain_template_values(action_shoot_braced.husk_chain_lightning_template, get_setting_value(BRACED_ARC_JUMPS_SETTING))
			end
		end

		local fire_configuration = action_shoot_braced.fire_configuration
		local chain_damage_settings = action_shoot_braced.chain_damage_settings
		local base_hitscan_templates = loaded_templates.hitscan_templates and loaded_templates.hitscan_templates.base_templates
		local base_damage_templates = loaded_templates.damage_templates and loaded_templates.damage_templates.base_templates

		if fire_configuration then
			if mod_enabled and braced_profiles_enabled() and base_hitscan_templates and base_hitscan_templates[ARC_HITSCAN_BRACED_TEMPLATE] then
				fire_configuration.hit_scan_template = base_hitscan_templates[ARC_HITSCAN_BRACED_TEMPLATE]
			else
				fire_configuration.hit_scan_template = original_values.braced_hit_scan_template
			end
		end

		if chain_damage_settings then
			if mod_enabled and braced_profiles_enabled() and base_damage_templates and base_damage_templates[ARC_CHAIN_DAMAGE_BRACED_TEMPLATE] then
				chain_damage_settings.damage_profile = base_damage_templates[ARC_CHAIN_DAMAGE_BRACED_TEMPLATE]
			else
				chain_damage_settings.damage_profile = original_values.braced_chain_damage_profile
			end
		end
	end

	if action_brace then
		action_brace.total_time = configured_or_original(BRACE_ENTER_TIME_SETTING, original_values.action_brace_total_time)

		local chain_actions = action_brace.allowed_chain_actions

		if chain_actions and chain_actions.brace_shoot then
			chain_actions.brace_shoot.chain_time = configured_or_original(BRACE_TO_FIRE_TIME_SETTING, original_values.action_brace_to_fire_time)
		end
	end

	if action_unbrace then
		action_unbrace.total_time = original_values.action_unbrace_total_time
	end

	weapon_template.no_ammo_delay = configured_or_original(NO_AMMO_DELAY_SETTING, original_values.no_ammo_delay)
end

local function apply_loaded_arc_settings()
	apply_ammo_template_settings()
	apply_handling_template_settings()
	apply_chain_template_settings()
	apply_damage_template_settings()
	apply_recoil_template_settings()
	apply_spread_template_settings()

	for template_name, weapon_template in pairs(loaded_templates.weapon_templates) do
		apply_weapon_template_settings(weapon_template, original_template_values.weapon_templates[template_name])
	end
end

local function schedule_settings_reapply()
	settings_reapply_frames = 6
end

local function local_player()
	local player_manager = Managers and Managers.player

	return player_manager and player_manager:local_player_safe(1)
end

local function local_player_unit()
	local player = local_player()

	return player and player.player_unit
end

local function is_local_unit(unit)
	local unit_to_compare = local_player_unit()

	return unit and unit_to_compare and unit == unit_to_compare
end

local function ui_using_input()
	return Managers and Managers.ui and Managers.ui.using_input and Managers.ui:using_input() or false
end

local function is_unit_alive(unit)
	return ALIVE[unit] or false
end

local function is_outline_target_alive(unit)
	return HEALTH_ALIVE[unit] or false
end

local function get_outline_system()
	local extension_manager = Managers.state and Managers.state.extension

	if not extension_manager or not extension_manager:has_system("outline_system") then
		return nil
	end

	return extension_manager:system("outline_system")
end

local function get_side_system()
	local extension_manager = Managers.state and Managers.state.extension

	if not extension_manager or not extension_manager:has_system("side_system") then
		return nil
	end

	return extension_manager:system("side_system")
end

local function restore_outline_visibility_if_needed(outline_system)
	if not outline_system or outline_system_with_restored_visibility == outline_system then
		return
	end

	if Application and Application.user_setting and Application.user_setting("outline_enabled") == false then
		outline_system:set_global_visibility(true)
		outline_system_with_restored_visibility = outline_system
	end
end

local function remove_outline_safe(outline_system, unit)
	if not outline_system or not is_unit_alive(unit) then
		return
	end

	outline_system:remove_outline(unit, ARC_PRIORITY_OUTLINE_NAME)
end

local function clear_all_outlines()
	local outline_system = get_outline_system()

	if not outline_system then
		outlined_units = {}
		return
	end

	for unit in pairs(outlined_units) do
		remove_outline_safe(outline_system, unit)
	end

	outlined_units = {}
end

local function combat_ability_component_active(player_unit)
	local unit_data_extension = player_unit and ScriptUnit.has_extension(player_unit, "unit_data_system")

	if not unit_data_extension or type(unit_data_extension.read_component) ~= "function" then
		return nil
	end

	local ok, combat_ability_component = pcall(unit_data_extension.read_component, unit_data_extension, "combat_ability")

	if not ok or not combat_ability_component or combat_ability_component.active == nil then
		return nil
	end

	return combat_ability_component.active == true
end

local function has_precision_stance_active()
	local player_unit = state.player_unit or local_player_unit()
	local combat_ability_active = combat_ability_component_active(player_unit)

	if combat_ability_active == false then
		return false
	end

	local buff_extension = player_unit and ScriptUnit.has_extension(player_unit, "buff_system")

	if not buff_extension then
		return false
	end

	if buff_extension.has_keyword then
		local ok, has_keyword = pcall(buff_extension.has_keyword, buff_extension, PRECISION_STANCE_KEYWORD)

		if ok and has_keyword then
			return true
		end
	end

	local buffs_by_index = buff_extension._buffs_by_index

	if buffs_by_index then
		for _, buff_instance in pairs(buffs_by_index) do
			local template = buff_instance and buff_instance._template

			if not template and buff_instance and buff_instance.template then
				local ok, resolved_template = pcall(buff_instance.template, buff_instance)

				template = ok and resolved_template or nil
			end

			local template_name = template and template.name

			if template_name and PRECISION_STANCE_ACTIVE_BUFFS[template_name] then
				return true
			end
		end
	end

	return false
end

local function is_priority_outline_breed(breed)
	local breed_tags = breed and breed.tags

	if not breed_tags then
		return false
	end

	return breed_tags.special
		or breed_tags.elite
		or breed.is_boss
		or breed_tags.monster
		or breed_tags.captain
		or breed_tags.cultist_captain
		or false
end

local function can_show_priority_outline(enemy_unit)
	if not is_unit_alive(enemy_unit) or not is_outline_target_alive(enemy_unit) then
		return false
	end

	local breed = Breed.unit_breed_or_nil(enemy_unit)

	return is_priority_outline_breed(breed)
end

local function enemy_units_for_player(player_unit)
	local side_system = get_side_system()

	if not side_system then
		return nil, nil
	end

	local player_side = side_system.side_by_unit[player_unit]

	if not player_side then
		local default_side_name = side_system:get_default_player_side_name()

		player_side = default_side_name and side_system:get_side_from_name(default_side_name)
	end

	if not player_side then
		return nil, nil
	end

	return player_side.enemy_units_lookup, player_side:relation_units("enemy")
end

local function collect_desired_outlines(player_unit, player_position)
	local desired_outlines = {}
	local enemy_units_lookup, enemy_units_list = enemy_units_for_player(player_unit)

	local function try_add_outline(enemy_unit)
		if not can_show_priority_outline(enemy_unit) then
			return
		end

		local enemy_position = Unit.world_position(enemy_unit, 1)

		if enemy_position and Vector3.distance_squared(player_position, enemy_position) <= ARC_PRIORITY_OUTLINE_DISTANCE_SQUARED then
			desired_outlines[enemy_unit] = true
		end
	end

	if enemy_units_lookup then
		for enemy_unit in pairs(enemy_units_lookup) do
			try_add_outline(enemy_unit)
		end
	elseif enemy_units_list then
		for i = 1, #enemy_units_list do
			try_add_outline(enemy_units_list[i])
		end
	end

	return desired_outlines
end

local function update_priority_outlines()
	if not mod_enabled or not priority_outlines_enabled() or not refresh_arc_state() or not has_precision_stance_active() then
		clear_all_outlines()
		return
	end

	local player_unit = state.player_unit

	if not player_unit or not is_unit_alive(player_unit) then
		clear_all_outlines()
		return
	end

	local player_position = Unit.world_position(player_unit, 1)
	local outline_system = get_outline_system()

	if not player_position or not outline_system then
		return
	end

	restore_outline_visibility_if_needed(outline_system)

	local desired_outlines = collect_desired_outlines(player_unit, player_position)

	for unit in pairs(outlined_units) do
		if not desired_outlines[unit] or not is_unit_alive(unit) then
			remove_outline_safe(outline_system, unit)
			outlined_units[unit] = nil
		end
	end

	for unit in pairs(desired_outlines) do
		if not outlined_units[unit] then
			outline_system:add_outline(unit, ARC_PRIORITY_OUTLINE_NAME)
			outlined_units[unit] = true
		end
	end
end

local function update_runtime()
	if settings_reapply_frames > 0 then
		settings_reapply_frames = settings_reapply_frames - 1
		refresh_arc_state()
		apply_loaded_arc_settings()
	end

	update_priority_outlines()
end

local function is_crosshair_hit_indicator_style(style_name)
	return type(style_name) == "string" and string.find(style_name, "^hit_") ~= nil
end

local function clone_color(color)
	return { color[1], color[2], color[3], color[4] }
end

local function current_targeting_parameters()
	local smart_targeting_extension = state.smart_targeting_extension

	if not smart_targeting_extension or type(smart_targeting_extension._targeting_parameters) ~= "function" then
		return nil, nil, nil, nil
	end

	local ok, ray_origin, forward, right, up = pcall(smart_targeting_extension._targeting_parameters, smart_targeting_extension)

	if not ok then
		return nil, nil, nil, nil
	end

	return ray_origin, forward, right, up
end

local function update_crosshair_precision_target()
	local smart_targeting_extension = state.smart_targeting_extension

	if not smart_targeting_extension or not smart_targeting_extension._precision_target_aim_assist then
		return nil
	end

	local ray_origin, forward, right, up = current_targeting_parameters()

	if not ray_origin or not forward or not right or not up then
		return nil
	end

	local ok = pcall(function()
		smart_targeting_extension._precision_target_aim_assist:update_precision_target(
			smart_targeting_extension._unit,
			CROSSHAIR_TARGETING_TEMPLATE,
			ray_origin,
			forward,
			right,
			up,
			crosshair_targeting_data,
			smart_targeting_extension._latest_fixed_frame,
			smart_targeting_extension._visibility_cache,
			smart_targeting_extension._visibility_check_frame
		)
	end)

	return ok and crosshair_targeting_data or nil
end

local function target_breed_data(target_unit)
	local unit_data_extension = target_unit and ScriptUnit.has_extension(target_unit, "unit_data_system")

	if not unit_data_extension or type(unit_data_extension.breed) ~= "function" then
		return nil
	end

	local ok, breed = pcall(unit_data_extension.breed, unit_data_extension)

	return ok and breed or nil
end

local function is_crosshair_enemy_target(target_unit)
	if not target_unit or not HEALTH_ALIVE[target_unit] then
		return false
	end

	local breed = target_breed_data(target_unit)

	return breed and (breed.is_boss or Breed.is_minion(breed)) or false
end

local function should_tint_crosshair()
	if not mod_enabled or not crosshair_tint_enabled() or not refresh_arc_state() then
		return false
	end

	local target_data = update_crosshair_precision_target()
	local target_unit = target_data and target_data.unit

	return is_crosshair_enemy_target(target_unit)
end

local function apply_crosshair_tint(widget, tint_color)
	if not widget or not widget.style then
		return
	end

	state.crosshair_widget = widget
	widget.content = widget.content or {}
	local tint_cache = widget.content.arc_bfg_tint_cache

	if not tint_cache then
		tint_cache = {}
		widget.content.arc_bfg_tint_cache = tint_cache
	end

	for style_name, style_data in pairs(widget.style) do
		local color = style_data and style_data.color

		if color and not is_crosshair_hit_indicator_style(style_name) then
			if tint_color then
				if not tint_cache[style_name] then
					tint_cache[style_name] = clone_color(color)
				end

				color[1] = tint_color[1]
				color[2] = tint_color[2]
				color[3] = tint_color[3]
				color[4] = tint_color[4]
			else
				local original_color = tint_cache[style_name]

				if original_color then
					color[1] = original_color[1]
					color[2] = original_color[2]
					color[3] = original_color[3]
					color[4] = original_color[4]
					tint_cache[style_name] = nil
				end
			end
		end
	end
end

local function clear_weapon_state()
	clear_all_outlines()

	state.inventory_slot_component = nil
	state.player_unit = nil
	state.weapon_extension = nil
	state.weapon_template = nil
	state.wielded_slot = nil
end

local function is_arc_weapon_template(weapon_template)
	return weapon_template and ARC_TEMPLATE_NAMES[weapon_template.name] == true
end

function refresh_arc_state(optional_weapon_extension)
	local weapon_extension = optional_weapon_extension or state.weapon_extension

	if not weapon_extension or not is_local_unit(weapon_extension._unit) then
		local player_unit = local_player_unit()

		weapon_extension = player_unit and ScriptUnit.has_extension(player_unit, "weapon_system")
	end

	if not weapon_extension then
		clear_weapon_state()

		return false
	end

	local inventory_component = weapon_extension._inventory_component
	local wielded_slot = inventory_component and inventory_component.wielded_slot

	if wielded_slot ~= "slot_primary" and wielded_slot ~= "slot_secondary" then
		clear_weapon_state()

		return false
	end

	local weapons = weapon_extension._weapons
	local weapon = weapons and weapons[wielded_slot]
	local weapon_template = weapon and weapon.weapon_template

	if not is_arc_weapon_template(weapon_template) then
		clear_weapon_state()

		return false
	end

	state.inventory_slot_component = weapon.inventory_slot_component
	state.player_unit = weapon_extension._unit
	state.weapon_extension = weapon_extension
	state.weapon_template = weapon_template
	state.wielded_slot = wielded_slot

	return true
end

local function arc_fire_input_control_active(action_name)
	if not ARC_FIRE_INPUTS[action_name] or not mod_enabled or ui_using_input() then
		return false
	end

	local ok, is_arc = pcall(refresh_arc_state)

	return ok and is_arc or false
end

local function raw_input_value(input_service, action_name)
	local action_rule = input_service and input_service._actions and input_service._actions[action_name]

	if not action_rule then
		return nil
	end

	if action_rule.filter then
		return action_rule.eval_func(action_rule.eval_obj, action_rule.eval_param)
	end

	local out = action_rule.default_func()
	local action_type = action_rule.type
	local action_type_settings = InputService and InputService.ACTION_TYPES and InputService.ACTION_TYPES[action_type]
	local combiner = action_type_settings and action_type_settings.combine_func

	if not combiner then
		return out
	end

	for _, callback in ipairs(action_rule.callbacks or {}) do
		out = combiner(out, callback())
	end

	return out
end

local function arc_fire_input_hook(func, self, action_name)
	if arc_fire_input_control_active(action_name) then
		local ok, value = pcall(raw_input_value, self, action_name)

		if ok and value ~= nil then
			return value
		end
	end

	return func(self, action_name)
end

local function loaded_mod(mod_name)
	local get_mod_func = rawget(_G, "get_mod")

	if type(get_mod_func) ~= "function" then
		return nil
	end

	local ok, other_mod = pcall(get_mod_func, mod_name)

	return ok and other_mod or nil
end

local function install_fullauto_guard()
	local fullauto_mod = loaded_mod("FullAuto")

	if not fullauto_mod or type(fullauto_mod.get_weapon_data) ~= "function" then
		return
	end

	if fullauto_mod.arc_bfg_original_get_weapon_data then
		fullauto_mod.get_weapon_data = fullauto_mod.arc_bfg_original_get_weapon_data
		fullauto_mod.arc_bfg_original_get_weapon_data = nil
	end

	fullauto_mod.arc_bfg_original_get_weapon_data = fullauto_mod.get_weapon_data

	fullauto_mod.get_weapon_data = function(weapon_template, ...)
		if mod_enabled and is_arc_weapon_template(weapon_template) then
			return nil, nil, nil, nil
		end

		return fullauto_mod.arc_bfg_original_get_weapon_data(weapon_template, ...)
	end

	fullauto_guarded_mod = fullauto_mod
end

local function remove_fullauto_guard()
	local fullauto_mod = fullauto_guarded_mod or loaded_mod("FullAuto")

	if fullauto_mod and fullauto_mod.arc_bfg_original_get_weapon_data then
		fullauto_mod.get_weapon_data = fullauto_mod.arc_bfg_original_get_weapon_data
		fullauto_mod.arc_bfg_original_get_weapon_data = nil
	end

	fullauto_guarded_mod = nil
end

local function install_skitarius_omnissiah_hook()
	if skitarius_omnissiah_hooked then
		return
	end

	local hook_ok = pcall(function()
		mod:hook("SkitariusOmnissiah", "omnissiah", function(func, self, queried_input, user_value)
			if arc_fire_input_control_active(queried_input) then
				return user_value
			end

			return func(self, queried_input, user_value)
		end)
	end)

	if hook_ok then
		skitarius_omnissiah_hooked = true
	end
end

mod.on_setting_changed = function()
	apply_loaded_arc_settings()
	schedule_settings_reapply()
end

mod.on_enabled = function()
	mod_enabled = true
	install_fullauto_guard()
	install_skitarius_omnissiah_hook()
	apply_loaded_arc_settings()
end

mod.on_disabled = function()
	mod_enabled = false
	apply_loaded_arc_settings()
	remove_fullauto_guard()
	clear_all_outlines()
	apply_crosshair_tint(state.crosshair_widget, nil)
	clear_weapon_state()
end

mod.on_game_state_changed = function()
	clear_all_outlines()
	apply_crosshair_tint(state.crosshair_widget, nil)
	clear_weapon_state()
	state.smart_targeting_extension = nil
	state.crosshair_widget = nil
	table.clear(crosshair_targeting_data)
end

mod.on_unload = function()
	clear_all_outlines()
	apply_crosshair_tint(state.crosshair_widget, nil)
	remove_fullauto_guard()
	clear_weapon_state()
	state.smart_targeting_extension = nil
	state.crosshair_widget = nil
end

mod.on_all_mods_loaded = function()
	install_fullauto_guard()
	install_skitarius_omnissiah_hook()
	apply_loaded_arc_settings()
end

mod:hook_safe(CLASS.PlayerUnitWeaponExtension, "on_slot_wielded", function(self)
	if is_local_unit(self._unit) then
		refresh_arc_state(self)
		apply_loaded_arc_settings()
	end
end)

mod:hook_safe("GameModeManager", "update", update_runtime)

mod:hook(CLASS.InputService, "_get", arc_fire_input_hook)
mod:hook(CLASS.InputService, "_get_simulate", arc_fire_input_hook)

mod:hook_safe(CLASS.PlayerUnitSmartTargetingExtension, "init", function(self)
	if self._is_local_unit or is_local_unit(self._unit) then
		state.smart_targeting_extension = self
	end
end)

mod:hook_safe(CLASS.PlayerUnitSmartTargetingExtension, "delete", function(self)
	if state.smart_targeting_extension == self then
		state.smart_targeting_extension = nil
		table.clear(crosshair_targeting_data)
	end
end)

mod:hook_safe(CLASS.PlayerUnitSmartTargetingExtension, "fixed_update", function(self)
	if self._is_local_unit or is_local_unit(self._unit) then
		state.smart_targeting_extension = self
	end
end)

mod:hook_safe(CLASS.HudElementCrosshair, "update", function(self)
	local ok, should_tint = pcall(should_tint_crosshair)

	if not ok then
		should_tint = false
	end

	apply_crosshair_tint(self._widget, should_tint and CROSSHAIR_TARGET_GREEN or nil)
end)

mod:hook_require("scripts/settings/outline/outline_settings", function(outline_settings)
	local minion_outlines = outline_settings and outline_settings.MinionOutlineExtension

	if not minion_outlines then
		return
	end

	minion_outlines[ARC_PRIORITY_OUTLINE_NAME] = {
		priority = 2,
		material_layers = {
			"minion_outline",
			"minion_outline_reversed_depth",
		},
		color = {
			ARC_PRIORITY_OUTLINE_COLOR[1],
			ARC_PRIORITY_OUTLINE_COLOR[2],
			ARC_PRIORITY_OUTLINE_COLOR[3],
		},
		visibility_check = function(unit)
			return HEALTH_ALIVE[unit] or false
		end,
	}

end)

mod:hook_require("scripts/settings/equipment/weapon_handling_templates/weapon_ammo_templates", function(ammo_templates)
	loaded_templates.ammo_templates = ammo_templates
	capture_ammo_template_defaults(ammo_templates)
	apply_ammo_template_settings()
end)

mod:hook_require("scripts/settings/equipment/weapon_handling_templates/weapon_handling_templates", function(handling_templates)
	loaded_templates.handling_templates = handling_templates
	capture_handling_template_defaults(handling_templates)
	apply_handling_template_settings()
end)

mod:hook_require("scripts/settings/equipment/weapon_handling_templates/weapon_chain_lightning_templates", function(chain_templates)
	loaded_templates.chain_templates = chain_templates
	capture_chain_template_defaults(chain_templates)
	apply_chain_template_settings()
end)

mod:hook_require("scripts/settings/equipment/weapon_templates/arc_rifle/settings_templates/arc_rifle_damage_profile_templates", function(templates)
	loaded_templates.damage_templates = templates
	capture_damage_template_defaults(templates)
	apply_damage_template_settings()
end)

mod:hook_require("scripts/settings/equipment/weapon_templates/arc_rifle/settings_templates/arc_rifle_hitscan_templates", function(templates)
	loaded_templates.hitscan_templates = templates
	capture_hitscan_template_defaults(templates)
	apply_loaded_arc_settings()
end)

mod:hook_require("scripts/settings/equipment/weapon_templates/arc_rifle/settings_templates/arc_rifle_recoil_templates", function(templates)
	loaded_templates.recoil_templates = templates
	capture_recoil_template_defaults(templates)
	apply_recoil_template_settings()
end)

mod:hook_require("scripts/settings/equipment/weapon_templates/arc_rifle/settings_templates/arc_rifle_spread_templates", function(templates)
	loaded_templates.spread_templates = templates
	capture_spread_template_defaults(templates)
	apply_spread_template_settings()
end)

mod:hook_require(ARC_TEMPLATE_PATH, function(weapon_template)
	if weapon_template and weapon_template.name then
		loaded_templates.weapon_templates[weapon_template.name] = weapon_template
		capture_weapon_template_defaults(weapon_template)
		apply_weapon_template_settings(weapon_template, original_template_values.weapon_templates[weapon_template.name])
	end
end)
