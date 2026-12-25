return {
	tooltips = {
		type = "combo",
		name = "Tooltips",
		tooltips = { short = "Tooltip length when hovering" },
		values = { "long", "short", "none" },
		valueTooltips = {
			{ long = "When hovering over menu options, display a detailed tooltip", short = "Display detailed tooltip" },
			{ short = "Shorten tooltip" }
		},
		default = "long"
	},

	ctrlSelect = {
		type = "bool",
		name = "Ctrl Select",
		tooltips = { long = "Replaces the ctrl click with a ctrl select feature, taking overlapping events into account\n\"c\" click to copy single events", short = "Toggles the ctrl select feature" },
		default = true,
		off = false
	},
	ctrlSelectKey = {
		type = "key",
		name = "Ctrl Select Hotkey",
		tooltips = { short = "Ctrl select events" },
		default = { { { ["bind:ctrl"] = true }, "bind:mouse1" } },
		off = {}
	},

	convertSingle = {
		type = "bool",
		name = "Convert Selection",
		tooltips = { short = "Converts single multiselected event to selected event" },
		default = true,
		off = false
	}
}
