--- Module dedicated to cursor manipualtion
--- @module "core.cursor"

local buf = require("core.buffer")

local cursor_module = {}

--- Gives the position of the cursor at the beginning of the requested line.
--- @param line_number integer? (optional) The index of the line to be retrived: the first line is at index 1; the index can be negative -1 indicating the last line, -2 the second to last and so on; providing 0 or no value at all will retrieve the line on which the cursor is currently on. When providing an index out of bounds it will retrieve the last line of the buffer, or the first one in case of negative indexes.
--- @return { line:number, column:number } Position A table literal that contains the position of the moved cursor.
--- @remarks This function does not actually move the cursor it justs calculates the new position.
function cursor_module.calculate_cursor_first_of_line(line_number)
  local l = buf.line.index(line_number)

  return { line = l, column = 1 }
end

--- Gives the position of the cursor at the beginning of the requested line.
--- @param line_number integer? (optional) The index of the line to be retrived: the first line is at index 1; the index can be negative -1 indicating the last line, -2 the second to last and so on; providing 0 or no value at all will retrieve the line on which the cursor is currently on. When providing an index out of bounds it will retrieve the last line of the buffer, or the first one in case of negative indexes.
--- @return { line:number, column:number } Position A table literal that contains the position of the moved cursor.
--- @remarks This function does not actually move the cursor it justs calculates the new position.
function cursor_module.calculate_cursor_last_of_line(line_number)
    local l = buf.line.index(line_number)

    local current_line = buf.line.content(l)
    return { line = l, column = #current_line > 0 and #current_line or 1 }
end

--- Gives the position of the cursor at the beginning of the buffer.
--- @return { line:number, column:number } Position A table literal that contains the position of the moved cursor
--- @remarks This function does not actually move the cursor it justs calculates the new position.
function cursor_module.calculate_cursor_first()
    return { line = 1, column = 1 }
end

--- Gives the position of the cursor at the very end of the buffer.
--- @return { line:number, column:number } Position A table literal that contains the position of the moved cursor
--- @remarks This function does not actually move the cursor it justs calculates the new position.
function cursor_module.calculate_cursor_last()
  local line_count = vim.api.nvim_buf_line_count(0)
  return cursor_module.calculate_cursor_last_of_line(line_count > 0 and line_count or 1)
end

---Gives the position of the cursor moved up one line from the current position.
---@return { line:number, column:number } Position A table literal that contains the position of the moved cursor
---@remarks This function does not actually move the cursor it justs calculates the new position.
---The cursor is not bound to the line but attempts to follow the shape of the text inside the bounds of the whole buffer
function cursor_module.calculate_cursor_up()
  local _, l, c = unpack(vim.fn.getpos('.')) -- acquire the current cursor position

  -- When the line is already the first there is no space to move up further, move to the beginning of the line instead
  if l <= 1 then return cursor_module.calculate_cursor_first()
  else
    -- adjust the cursor column to fit into the previous line.
    local prev_line = buf.line.previous.content(l)
    return {
      line = l - 1,
      column = #prev_line <= 0 and 1 -- for an empty line the cursor must be set at column 1
               or #prev_line <= c and #prev_line -- if the line is to short to hold the current position the cursor should be place at the end of the line
               or c
    }
  end
end

---Gives the position of the cursor moved down one line from the current position.
---@return { line:number, column:number } Position A table literal that contains the position of the moved cursor
---@remarks This function does not actually move the cursor it justs calculates the new position.
---The cursor is not bound to the line but attempts to follow the shape of the text inside the bounds of the whole buffer
function cursor_module.calculate_cursor_down()
  local _, l, c = unpack(vim.fn.getpos('.')) -- acquire the current cursor position

  -- When the line is already the last in the buffer there is no space to move down further, move to the end of the line instead
  if l >= vim.api.nvim_buf_line_count(0) then return cursor_module.calculate_cursor_last()
  else
    -- adjust the cursor column to fit into the previous line.
    local next_line = buf.line.next.content(l)
    return {
      line = l + 1,
      column = #next_line <= 0 and 1 -- for an empty line the cursor must be set at column 1
               or #next_line <= c and #next_line -- if the line is to short to hold the current position the cursor should be place at the end of the line
               or c
    }
  end
end

---Gives the position of the cursor moved left one column from the current position.
---@return { line:number, column:number } Position A table literal that contains the position of the moved cursor
---@remarks This function does not actually move the cursor it justs calculates the new position.
---The cursor is not bound to the line but attempts to follow the shape of the text inside the bounds of the whole buffer
function cursor_module.calculate_cursor_left()
  local _, l, c = unpack(vim.fn.getpos('.')) -- acquire the current cursor position

  -- When the cursor is already at the beginning of the line it should jump to the line above
  if c <= 1 then
    if l <= 1 then return { line = l, column = c } -- When at the beginning of the fisrt line there is no space to move left further
    else
      local prev_line = buf.line.previous.content(l)
      return {
        line = l - 1,
        column = #prev_line <= 0 and 1 -- when jumping on an empty line the cursor must be set at column 1
                 or #prev_line -- The cursor position gets jumped to the last column of the previous line
      }
      end
  else
    return { line = l, column = c - 1 } -- The cursor goes left one positioni
  end
end

--- Gives the position of the cursor moved right one column from the current position.
--- @return { line:number, column:number } Position A table literal that contains the position of the moved cursor
--- @remarks This function does not actually move the cursor it justs calculates the new position.
--- The cursor is not bound to the line but attempts to follow the shape of the text inside the bounds of the whole buffer
function cursor_module.calculate_cursor_right()
  local _, l, c = unpack(vim.fn.getpos('.')) -- acquire the current cursor position

  -- When the cursor is already at the end of the line it should jump to the line below
  --local current_line = get_line(l)
  if c >= #buf.line.content(l) then
    if l >= vim.api.nvim_buf_line_count(0) then return { line = l, column = c } -- When at the end of the last line there is no space to move right further
    else return { line = l + 1, column = 1 } -- The cursor always jump to the first position of the next line
    end
  else
    return { line = l, column = c + 1 } -- The cursor goes right one position
  end
end

--- Moves the cursor to the specified position
--- @param pos { line:integer, column: integer} The position that the cursor will be moved to.
local function move(pos)
  vim.api.nvim_win_set_cursor(0, { pos.line, pos.column - 1 })
end

return {
  move = {
    buffer = {
      first = function () move(cursor_module.calculate_cursor_first()) end,
      last = function () move(cursor_module.calculate_cursor_last()) end
    }
  },
  calculate = {
    down = cursor_module.calculate_cursor_down,
    left = cursor_module.calculate_cursor_left,
    right = cursor_module.calculate_cursor_right,
    up = cursor_module.calculate_cursor_up,

    buffer = {
      first = cursor_module.calculate_cursor_first,
      last = cursor_module.calculate_cursor_last
    },
    line = {
      first = cursor_module.calculate_cursor_first_of_line,
      last = cursor_module.calculate_cursor_last_of_line
    }
  }
}

