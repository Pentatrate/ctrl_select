local ctrlSelect = {
	normalSelecting = false
}

function ctrlSelect.doTheFunny()
	rawset(mods.ctrl_select, "icon", love.graphics.newImage(mods.ctrl_select.path .. "/the_funny/" .. math.random(1, 8) .. ".png"))
end

function ctrlSelect.noSelection()
	cs.selectedEvent = nil
	cs:clearMultiselectVars()

	cs.holdEndSelected = nil
	cs.deletePending = nil

	cs.ctrlSelectPending = false

	if mods.dragging_rights and mods.dragging_rights.enabled then
		cs.bounceSelected = false
		cs.bounceSelectTime = 0
		cs.bounceSelectAccumulation = 0
	end
end
function ctrlSelect.newEmptyMultiselection(startTime, endTime, startAngle, endAngle)
	ctrlSelect.noSelection()

	cs.multiselect = {}
	cs.multiselect.events = {}
	cs.multiselect.eventTypes = {}

	if startTime or endTime then
		cs.multiselectStartBeat = startTime or endTime
		cs.multiselectEndBeat = endTime or startTime
	end
	if startAngle or endAngle then
		cs.multiselectStartAngle = startAngle or endAngle
		cs.multiselectEndAngle = endAngle or startAngle
	else
		cs.multiselectStartAngle = 0
		cs.multiselectEndAngle = 360
	end
end

function ctrlSelect.ctrlSelect(event)
	cs.ctrlSelectPending = false
	cs.deletePending = false
	local singleSelected
	if ctrlSelect.normalSelecting then
		singleSelected = ctrlSelect.lastSelected
	else
		singleSelected = cs.selectedEvent
	end

	local indexInMultiselect = {}
	local selectedAmount, selectedTypeAmount = 0, 0
	local selectedMin, selectedMax
	local function addToPrevSelected(event2, index)
		indexInMultiselect[event2] = index or -1
		selectedAmount = selectedAmount + 1
		if event.type == event2.type then selectedTypeAmount = selectedTypeAmount + 1 end
		if event ~= event2 then
			selectedMin = selectedMin and math.min(selectedMin, event2.time) or event2.time
			selectedMax = selectedMax and math.max(selectedMax, event2.time) or event2.time
		end
	end
	if cs.multiselect then
		for i, event2 in ipairs(cs.multiselect.events) do addToPrevSelected(event2, i) end
	elseif singleSelected then
		addToPrevSelected(singleSelected)
	end

	if indexInMultiselect[event] then -- event already selected
		if indexInMultiselect[event] == -1 then -- deselecting selected event
			ctrlSelect.noSelection()
			selectedAmount, selectedTypeAmount = 0, 0
			return
		end

		-- deselecting event from multiselect
		table.remove(cs.multiselect.events, indexInMultiselect[event])
		cs.multiselectStartBeat = event.time == cs.multiselectStartBeat and selectedMin or cs.multiselectStartBeat
		cs.multiselectEndBeat = event.time == cs.multiselectEndBeat and selectedMax or cs.multiselectEndBeat

		selectedAmount, selectedTypeAmount = selectedAmount - 1, selectedTypeAmount - 1
		if selectedTypeAmount <= 0 then
			cs.multiselect.eventTypes[event.type] = nil
			selectedTypeAmount = 0
		end
		if selectedAmount <= 0 then
			ctrlSelect.noSelection()
			selectedAmount, selectedTypeAmount = 0, 0
			return
		end
	else -- event not already selected
		local function addToMultiselect(event2)
			table.insert(cs.multiselect.events, event2)
			cs.multiselect.eventTypes[event2.type] = true
			cs.multiselectStartBeat = cs.multiselectStartBeat and math.min(cs.multiselectStartBeat, event2.time) or event2.time
			cs.multiselectEndBeat = cs.multiselectEndBeat and math.max(cs.multiselectEndBeat, event2.time) or event2.time
			indexInMultiselect[event2] = #cs.multiselect.events
			selectedAmount = selectedAmount + 1
			if event.type == event2.type then selectedTypeAmount = selectedTypeAmount + 1 end
		end
		if not cs.multiselect then
			ctrlSelect.newEmptyMultiselection()
			selectedAmount = 0
			selectedTypeAmount = 0
			for event2, index in pairs(indexInMultiselect) do if index == -1 then addToMultiselect(event2) end end
		end
		addToMultiselect(event)
	end

	if mod.config.convertSingle and selectedAmount == 1 and #cs.markers == 0 then
		local event2 = cs.multiselect.events[1]
		ctrlSelect.noSelection()
		cs.selectedEvent = event2
	end
end

return ctrlSelect