return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`ArcBFG` encountered an error loading the Darktide Mod Framework.")

		new_mod("ArcBFG", {
			mod_script = "ArcBFG/scripts/mods/ArcBFG/ArcBFG",
			mod_data = "ArcBFG/scripts/mods/ArcBFG/ArcBFG_data",
			mod_localization = "ArcBFG/scripts/mods/ArcBFG/ArcBFG_localization",
		})
	end,
	packages = {},
}
