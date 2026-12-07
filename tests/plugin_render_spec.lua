local api = vim.api
for _, plugin in ipairs({ "nvim-tree.lua", "which-key.nvim", "indent-blankline.nvim" }) do
  vim.opt.rtp:append("vendor/" .. plugin)
end

local function marks(buf)
  return api.nvim_buf_get_extmarks(buf, -1, 0, -1, { details = true })
end

local function has_highlight(buf, group)
  for _, mark in ipairs(marks(buf)) do
    if mark[4].hl_group == group then
      return true
    end
  end
  return false
end

describe("plugin rendering with Darcula", function()
  before_each(function()
    vim.cmd.colorscheme("darcula-dark")
  end)

  it("highlights a folder icon in the open file tree", function()
    require("nvim-tree").setup({})
    local tree = require("nvim-tree.api").tree
    tree.open({ path = vim.fn.getcwd() })
    assert.equals("NvimTree", vim.bo.filetype)
    assert.is_true(has_highlight(0, "NvimTreeFolderIcon") or has_highlight(0, "NvimTreeClosedFolderIcon"))
    tree.close()
  end)

  it("renders a mapped key description in the which-key popup", function()
    require("which-key").setup({ triggers = {}, icons = { mappings = false } })
    vim.keymap.set("n", ",x", "<Nop>", { desc = "Example action" })
    -- which-key waits for input while the popup is visible.
    local rendered = false
    vim.defer_fn(function()
      for _, win in ipairs(api.nvim_list_wins()) do
        local buf = api.nvim_win_get_buf(win)
        if vim.bo[buf].filetype == "wk" and has_highlight(buf, "WhichKeyDesc") then
          rendered = true
          break
        end
      end
      api.nvim_input("<Esc>")
    end, 150)
    vim.cmd("WhichKey n ,")
    assert.is_true(rendered)
  end)

  it("renders an indent guide with the active indent color", function()
    vim.cmd.enew()
    vim.bo.filetype = "lua"
    vim.bo.shiftwidth = 2
    api.nvim_buf_set_lines(0, 0, -1, false, { "if ready then", "  print(true)", "end" })
    local ibl = require("ibl")
    ibl.setup({ scope = { enabled = false } })
    ibl.refresh(0)
    local indent_color = api.nvim_get_hl(0, { name = "IblIndent", link = false }).fg
    for _, mark in ipairs(marks(0)) do
      for _, chunk in ipairs(mark[4].virt_text or {}) do
        if mark[2] == 1 and chunk[1]:match("%S") then
          local groups = type(chunk[2]) == "table" and chunk[2] or { chunk[2] }
          assert.equals(indent_color, api.nvim_get_hl(0, { name = groups[#groups], link = false }).fg)
          return
        end
      end
    end
    error("Missing indent guide on the indented line")
  end)
end)
