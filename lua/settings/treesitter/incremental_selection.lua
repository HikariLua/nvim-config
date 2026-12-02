local selection_states = {}
local is_updating_selection = false

local scope_node_patterns = {
  "function",
  "method",
  "class",
  "impl",
  "module",
  "namespace",
  "compound_statement",
  "block",
}

local function get_current_tree_sitter_node(buffer_number)
  local success, node = pcall(vim.treesitter.get_node, {
    bufnr = buffer_number,
  })

  if success then
    return node
  end

  return nil
end

local function is_scope_node(node)
  local node_type = node:type()

  for _, scope_pattern in ipairs(scope_node_patterns) do
    if node_type:find(scope_pattern, 1, true) then
      return true
    end
  end

  return false
end

local function find_scope_ancestor(node)
  local ancestor = node:parent()

  while ancestor do
    if is_scope_node(ancestor) then
      return ancestor
    end

    ancestor = ancestor:parent()
  end

  return node:parent()
end

local function apply_node_selection(buffer_number, node)
  if not node or not vim.api.nvim_buf_is_valid(buffer_number) then
    return
  end

  local start_row, start_column, end_row, end_column = node:range()
  local selection_end_row = end_row + 1
  local selection_end_column = math.max(end_column - 1, 0)

  -- Tree-sitter ranges use an exclusive end position. Convert it to the
  -- inclusive end mark expected by Vim's visual-selection marks.
  if end_column == 0 and end_row > start_row then
    local previous_line = vim.api.nvim_buf_get_lines(
      buffer_number,
      end_row - 1,
      end_row,
      false
    )[1] or ""

    selection_end_row = end_row
    selection_end_column = math.max(#previous_line - 1, 0)
  end

  is_updating_selection = true

  local escape_key = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
  vim.api.nvim_feedkeys(escape_key, "nx", false)

  vim.api.nvim_buf_set_mark(buffer_number, "<", start_row + 1, start_column, {})
  vim.api.nvim_buf_set_mark(
    buffer_number,
    ">",
    selection_end_row,
    selection_end_column,
    {}
  )

  vim.cmd("normal! gv")
  is_updating_selection = false
end

local function start_incremental_selection()
  local buffer_number = vim.api.nvim_get_current_buf()
  local current_node = get_current_tree_sitter_node(buffer_number)

  if not current_node then
    vim.notify("No Tree-sitter node found at the cursor.", vim.log.levels.WARN)
    return
  end

  selection_states[buffer_number] = {
    current_node = current_node,
    previous_nodes = {},
  }

  apply_node_selection(buffer_number, current_node)
end

local function expand_incremental_selection(select_scope)
  local buffer_number = vim.api.nvim_get_current_buf()
  local selection_state = selection_states[buffer_number]

  if not selection_state then
    start_incremental_selection()
    return
  end

  local current_node = selection_state.current_node
  local next_node

  if select_scope then
    next_node = find_scope_ancestor(current_node)
  else
    next_node = current_node:parent()
  end

  if not next_node then
    return
  end

  -- Preserve every intermediate node so shrinking reverses one expansion.
  local ancestor = current_node
  while ancestor and ancestor ~= next_node do
    table.insert(selection_state.previous_nodes, ancestor)
    ancestor = ancestor:parent()
  end

  selection_state.current_node = next_node
  apply_node_selection(buffer_number, next_node)
end

local function shrink_incremental_selection()
  local buffer_number = vim.api.nvim_get_current_buf()
  local selection_state = selection_states[buffer_number]

  if not selection_state then
    return
  end

  local previous_node = table.remove(selection_state.previous_nodes)

  if not previous_node then
    return
  end

  selection_state.current_node = previous_node
  apply_node_selection(buffer_number, previous_node)
end

vim.keymap.set("n", "<C-Space>", start_incremental_selection, {
  desc = "Start Tree-sitter incremental selection",
})

vim.keymap.set("x", "<C-Space>", function()
  expand_incremental_selection(false)
end, {
  desc = "Expand Tree-sitter selection",
})

vim.keymap.set("x", "<C-s>", function()
  expand_incremental_selection(true)
end, {
  desc = "Expand selection to Tree-sitter scope",
})

vim.keymap.set("x", "<M-Space>", shrink_incremental_selection, {
  desc = "Shrink Tree-sitter selection",
})

vim.api.nvim_create_autocmd("ModeChanged", {
  group = vim.api.nvim_create_augroup("UserTreeSitterSelection", { clear = true }),
  callback = function()
    if is_updating_selection then
      return
    end

    local current_mode = vim.api.nvim_get_mode().mode:sub(1, 1)

    if current_mode ~= "v" and current_mode ~= "V" and current_mode ~= "\22" then
      selection_states[vim.api.nvim_get_current_buf()] = nil
    end
  end,
})
