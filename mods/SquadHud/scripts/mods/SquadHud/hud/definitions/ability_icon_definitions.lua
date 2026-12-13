local M = {}

function M.append_passes(passes, settings, templates)
	passes[#passes + 1] = templates.ability_texture_pass(settings, "ability_icon", settings.ability_icon_material, { settings.ability_icon_x, settings.ability_icon_y, 4 }, { settings.ability_icon_size, settings.ability_icon_size }, settings.color_ability_icon, {
		progress = 1,
		talent_icon = nil,
	})
	passes[#passes + 1] = templates.ability_texture_pass(settings, "ability_frame", settings.ability_icon_frame_material, { settings.ability_icon_frame_x, settings.ability_icon_frame_y, 5 }, { settings.ability_icon_frame_size, settings.ability_icon_frame_size }, settings.color_ability_frame)
	passes[#passes + 1] = templates.ability_texture_pass(settings, "ability_glow", settings.ability_icon_glow_material, { settings.ability_icon_frame_x, settings.ability_icon_frame_y, 6 }, { settings.ability_icon_frame_size, settings.ability_icon_frame_size }, settings.color_ability_glow)

	-- Second ability (a second combat ability occupying the blitz slot, e.g. the Sister archetype, instead of a
	-- grenade): the badge widens and splits in two -- left part the first ability, right part this one.
	-- Own content keys (ability_icon_visible_2 / ability_progress_2) so the parts toggle and fill independently.
	passes[#passes + 1] = templates.ability_texture_pass(settings, "ability_icon_2", settings.ability_icon_material, { settings.ability_split_right_icon_x, settings.ability_icon_y, 4 }, { settings.ability_split_icon_part_width, settings.ability_icon_size }, settings.color_ability_icon, {
		progress = 1,
		talent_icon = nil,
	}, "_2")
	passes[#passes + 1] = templates.ability_texture_pass(settings, "ability_frame_2", settings.ability_icon_frame_material, { settings.ability_split_right_frame_x, settings.ability_icon_frame_y, 5 }, { settings.ability_split_frame_part_width, settings.ability_icon_frame_size }, settings.color_ability_frame, nil, "_2")
	passes[#passes + 1] = templates.ability_texture_pass(settings, "ability_glow_2", settings.ability_icon_glow_material, { settings.ability_split_right_frame_x, settings.ability_icon_frame_y, 6 }, { settings.ability_split_frame_part_width, settings.ability_icon_frame_size }, settings.color_ability_glow, nil, "_2")
end

return M
