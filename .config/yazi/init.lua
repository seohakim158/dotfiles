-- Make the hovered row's highlight span the whole column, edge to edge.
--
-- The preset draws the left/right padding cells (indicator.padding) with a
-- derived "reverse" style. With blank padding (spaces) that renders as a bare,
-- unhighlighted space, so the highlighted bar has a one-cell gap on each side.
-- When the padding is blank, paint it with the row's own style instead; the
-- cells keep their width, so the text stays exactly where it is.

local function padding_cell(file, glyph)
	if not file.is_hovered then
		return " "
	end

	local entity = Entity:new(file)
	if glyph:match("^%s*$") then
		return ui.Span(glyph):style(entity:style())
	end

	local style = entity:style_rev()
	return style and ui.Span(glyph):style(style) or " "
end

function Entity:padding() return padding_cell(self._file, th.indicator.padding.open) end

function Linemode:padding() return padding_cell(self._file, th.indicator.padding.close) end
