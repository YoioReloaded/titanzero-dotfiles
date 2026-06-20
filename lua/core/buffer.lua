--- Core module for buffer manipulation
--- @module "core.buffer"

local buffer_module = {}

--- Retrieves the line index for the line requested; if the line number is not indicated the line location retrived is the one where the cursor currently is.
--- @param line_number integer? (optional) The index of the line to be retrived: the first line is at index 1; the index can be negative -1 indicating the last line, -2 the second to last and so on; providing 0 or no value at all will retrieve the line on which the cursor is currently on. When providing an index out of bounds it will retrieve the last line of the buffer, or the first one in case of negative indexes.
--- @param strict_indexing boolean? (optional) When set to true the function will throw an error if the index provided is out of bounds.
--- @return integer Index The absolute index of the line (starting from 1 as the first line)
function buffer_module.get_line_location(line_number, strict_indexing)
  local _strict = strict_indexing or false
  local _line_no = line_number or 0

  if _line_no == 0 then
      local _, l = unpack(vim.fn.getpos('.')) -- acquire current cursor position
      return l
  end

  local line_count = vim.api.nvim_buf_line_count(0)
  if _line_no > 0 then
    if _strict then assert(_line_no <= line_count, "Line index out of bounds: maximum " .. line_count .. " but got " .. _line_no .. ".") end
    return _line_no <= line_count and _line_no or line_count
  else
    if _strict then assert(-1*_line_no <= line_count, "Line index out of bounds: maximum " .. 1* - line_count .. " but got " .. _line_no .. ".") end
    return -1*_line_no <= line_count and line_count - _line_no + 1 or 1
  end
end

---Retrieves the line from the current buffer based on the line number provided
---@param line_number integer The index line to be retrieved (1 is the first line, must be positive) 
---@param strict_indexing (boolean | nil) Whether out-of-bounds should be an error.
---@return (string | nil) Contents The contents of the requested line if available
function buffer_module.get_line_content(line_number, strict_indexing)
  return vim.api.nvim_buf_get_lines(0, line_number-1, line_number, strict_indexing or false)[1]
end

---Retrieves the line after the line number provided from the current buffer.
---@param line_number integer The index of the line that acts as a reference point (1 is the first line, must be positive)
---@param strict_indexing (boolean | nil) Whether out-of-bounds should be an error.
---@return (string | nil) Contents The contents of the line after the line index provided, if available
function buffer_module.get_next_line_content(line_number, strict_indexing)
  return vim.api.nvim_buf_get_lines(0, line_number, line_number+1, strict_indexing or false)[1]
end

---Retrievecc> the line before the line number provided from the current buffer.
---@param line_number integer The index of the line that acts as a reference point (1 is the first line, must be positive)
---@param strict_indexing (boolean | nil) Whether out-of-bounds should be an error.
---@return (string | nil) Contents The contents of the line before the line index provided, if available
function buffer_module.get_previous_line_content(line_number, strict_indexing)
return vim.api.nvim_buf_get_lines(0, line_number-2, line_number-1, strict_indexing or false)[1]
end

---Retrieves the current selected chunck of text.
---@return { selection_start: { line:integer, column:integer }, selection_end: { line: integer, column: integer }, lines:string[] } Position A table literal that contains information about the start and end location of the selection in the buffer and the list of lines of the selection.
function buffer_module.get_selection()
  local _, ssl, ssc = unpack(vim.fn.getpos('v'))
  local _, sel, sec = unpack(vim.fn.getpos('.'))

  -- restore order of the markers from lower to higher
  local ss, se = unpack(
    ssl == sel and
      (sec > ssc and { { line = ssl, column = ssc }, { line = sel, column = sec } }
      or { { line = sel, column = sec }, { line = ssl, column = ssc } })
    or sel > ssl and { { line = ssl, column = ssc }, { line = sel, column = sec } }
    or { { line = sel, column = sec }, { line = ssl, column = ssc } }
  )

  local lines = vim.api.nvim_buf_get_lines(0, ss.line-1, se.line, false)

  -- trim first and last line collected with column values
  lines[1] = string.sub(lines[1], ss.column, #lines[1])
  lines[#lines] = string.sub(lines[#lines], 1, se.column)

  return {
    selection_start = { line = ss.line, column = ss.column },
    selection_end = { line = se.line, column = se.column },
    lines = lines,
  }
end

return {
  line = {
    index = buffer_module.get_line_location,
    previous = { content = buffer_module.get_previous_line_content },
    content = buffer_module.get_line_content,
    current = {
      index = function() return buffer_module.get_line_location() end
    },
    next = { content = buffer_module.get_next_line_content },
  }
}

