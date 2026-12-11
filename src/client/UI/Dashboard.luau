local Theme = require(script.Parent.Theme)
local C = require(script.Parent.Components)
local Icons = require(script.Parent.Icons)
local Colors = Theme.Colors

local Dashboard = {}

function Dashboard.new(gui, ctx)
	local nav = C.panel({ Name = "MayorNavigation", Color = Colors.dashboard,
		Size = UDim2.fromOffset(156, 358), Position = UDim2.fromOffset(12, 112), Parent = gui })
	C.padding(6).Parent = nav
	C.list(Enum.FillDirection.Vertical, 5).Parent = nav

	local names = {
		{ "Overview", "grid" }, { "Build", "grid" }, { "Economy", "coin" },
		{ "Services", "heart" }, { "Land", "map" }, { "Statistics", "podium" },
	}
	local buttons = {}
	for order, spec in ipairs(names) do
		local name = spec[1]
		local button = C.button({ Name = "Mayor" .. name, Text = "", TextColor = Colors.dashboardInk,
			Size = UDim2.new(1, 0, 0, 52), LayoutOrder = order, Color = Colors.dashboardCard,
			Parent = nav }, function()
			ctx.onSelect(name)
		end)
		local icon = Icons.draw(spec[2], { Size = 17, Position = UDim2.new(0, 10, 0.5, -2),
			AnchorPoint = Vector2.new(0, 0.5), Color = Colors.dashboardGold, Parent = button })
		local label = C.label({ Name = "MenuLabel", Text = name, Font = Theme.FontBold, TextSize = 15,
			Color = Colors.dashboardInk, Position = UDim2.fromOffset(39, 0),
			Size = UDim2.new(1, -46, 1, 0), Parent = button })
		buttons[name] = { button = button, icon = icon, label = label }
	end

	local dashboard = C.panel({ Name = "MayorDashboard", Color = Colors.dashboard, Size = UDim2.fromOffset(250, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.new(1, -12, 0, 106),
		AnchorPoint = Vector2.new(1, 0), Parent = gui })
	C.padding(12).Parent = dashboard
	C.list(Enum.FillDirection.Vertical, 6).Parent = dashboard
	local title = C.label({ Text = "Mayor Dashboard", Font = Theme.FontDisplay, TextSize = 18,
		Color = Colors.dashboardInk, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 1, Parent = dashboard })
	local heading = C.label({ Text = "City Health", Font = Theme.FontDisplay, Color = Colors.dashboardGold,
		Size = UDim2.new(1, 0, 0, 22), LayoutOrder = 2, Parent = dashboard })
	local rows, meters = {}, {}
	for i = 1, 5 do
		local cell = C.panel({ Color = Colors.dashboardCard, Radius = 8, Stroke = false,
			Size = UDim2.new(1, 0, 0, i < 4 and 36 or 45), LayoutOrder = i + 2, Parent = dashboard })
		local label = C.label({ Name = "Metric" .. i, Text = "", TextSize = 13, Wrapped = true,
			Color = Colors.dashboardInk, Size = UDim2.new(1, -16, 1, i < 4 and -7 or 0),
			Position = UDim2.fromOffset(8, 0), Parent = cell })
		rows[i] = { frame = cell, label = label }
		if i < 4 then
			local track = C.new("Frame", { BackgroundColor3 = Colors.dashboard, BorderSizePixel = 0,
				Size = UDim2.new(1, -16, 0, 4), Position = UDim2.new(0, 8, 1, -7), Parent = cell })
			C.round().Parent = track
			local fill = C.new("Frame", { BackgroundColor3 = i == 2 and Colors.good or Colors.jobs,
				BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), Parent = track })
			C.round().Parent = fill
			meters[i] = { track = track, fill = fill }
		end
	end

	local ranking = C.panel({ Name = "RankingsPreview", Color = Colors.dashboardCard, Radius = 10, Stroke = false,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 8, Parent = dashboard })
	C.padding(8).Parent = ranking
	C.list(Enum.FillDirection.Vertical, 4).Parent = ranking
	C.label({ Text = "Rankings Preview", Font = Theme.FontDisplay, Color = Colors.dashboardInk,
		Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1, Parent = ranking })
	local previewLines = {}
	for i = 1, 4 do
		previewLines[i] = C.label({ Text = "", Truncate = true, Color = Colors.dashboardMuted,
			Size = UDim2.new(1, 0, 0, 20), LayoutOrder = i + 1, Parent = ranking })
	end
	C.button({ Name = "DashboardAction", Text = "View Ranking", Color = Colors.dashboardGold,
		TextColor = Colors.dashboard, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 6,
		Parent = ranking }, function() ctx.onRanking() end)

	local landCard = C.panel({ Name = "ExpansionCard", Color = Colors.dashboard, Size = UDim2.fromOffset(250, 156),
		Position = UDim2.new(1, -12, 1, -12), AnchorPoint = Vector2.new(1, 1), Parent = gui })
	C.padding(10).Parent = landCard
	C.list(Enum.FillDirection.Vertical, 7).Parent = landCard
	C.label({ Text = "City Expansion", Font = Theme.FontDisplay, TextSize = 17, Color = Colors.dashboardInk,
		Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 1, Parent = landCard })
	C.label({ Text = ("Active land  %d × %d"):format(ctx.startingSize, ctx.startingSize), Color = Colors.dashboardMuted,
		Size = UDim2.new(1, 0, 0, 19), LayoutOrder = 2, Parent = landCard })
	C.label({ Text = ("Expansion reserve  %d × %d"):format(ctx.expansionSize, ctx.expansionSize),
		Color = Colors.dashboardGold, Size = UDim2.new(1, 0, 0, 19), LayoutOrder = 3, Parent = landCard })
	C.button({ Text = "View Land", Name = "ViewLand", Color = Colors.dashboardGold, TextColor = Colors.dashboard,
		Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 4, Parent = landCard }, function() ctx.onSelect("Land") end)

	local obj = {}
	local mode, compact, session, metrics = "Overview", false, nil, nil
	local function render()
		nav.Visible = not compact
		landCard.Visible = not compact and mode ~= "Economy"
		dashboard.Visible = not compact and mode ~= "Economy"
		for name, entry in pairs(buttons) do
			local selected = name == mode
			C.setButtonColor(entry.button, selected and Colors.dashboardGold or Colors.dashboardCard)
			entry.label.TextColor3 = selected and Colors.dashboard or Colors.dashboardInk
			Icons.setColor(entry.icon, selected and Colors.dashboard or Colors.dashboardGold)
		end
		title.Text = mode == "Land" and "City Expansion" or "Mayor Dashboard"
		ranking.Visible = mode ~= "Land"
		heading.Visible = mode ~= "Land"
		local values
		if mode == "Land" then
			values = {
				"Active city   " .. ctx.startingSize .. " × " .. ctx.startingSize,
				"Reserved land   " .. ctx.expansionSize .. " × " .. ctx.expansionSize,
				"Land purchases are not available yet.",
			}
		elseif session and metrics then
			values = {
				"Population   " .. ctx.formatInt(session.population or 0),
				"Happiness   " .. ctx.formatInt(session.happiness or 0) .. "%",
				"Employment   " .. ((session.population or 0) > 0 and (ctx.formatInt(session.employment or 0) .. "%") or "—"),
				"Balance   " .. ctx.formatMoney(session.budget or 0),
			}
			local warning = session.crises and session.crises[1]
			values[5] = warning and ctx.warnings[warning] or "No city alerts"
		else
			values = { "Loading city…" }
		end
		for i, row in ipairs(rows) do
			row.label.Text = values[i] or ""
			row.frame.Visible = values[i] ~= nil
		end
		local ratios = session and metrics and {
			metrics.C > 0 and (session.population or 0) / metrics.C or 0,
			(session.happiness or 0) / 100, (session.population or 0) > 0 and (session.employment or 0) / 100 or 0,
		} or { 0, 0, 0 }
		for i, meter in ipairs(meters) do
			meter.track.Visible = mode ~= "Land"
			meter.fill.Size = UDim2.fromScale(math.clamp(ratios[i], 0, 1), 1)
		end
	end

	function obj.updateRanking(result)
		local ownRank, entries = nil, result.rows or {}
		for _, row in ipairs(entries) do
			if row.isMe then ownRank = row.rank end
		end
		for i = 1, 3 do
			local row = entries[i]
			previewLines[i].Visible = row ~= nil or i == 1
			previewLines[i].Text = row and string.format("%d. %s  ·  %s", row.rank, row.name, ctx.formatInt(row.score))
				or "No rankings yet"
		end
		previewLines[4].Text = ownRank and ("Your rank  #" .. ownRank) or "Your rank  —"
	end

	obj.updateRanking({})

	function obj.setView(nextMode, narrow)
		mode, compact = nextMode, narrow
		render()
	end
	function obj.update(s, d)
		session, metrics = s, d
		render()
	end
	render()
	return obj
end

return Dashboard
