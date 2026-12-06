local function get_hl(name)
  return vim.api.nvim_get_hl(0, { name = name })
end

local function hex(n)
  return string.format("#%06x", n)
end

local function reset()
  package.loaded["darcula"] = nil
  vim.g.colors_name = nil
end

describe("darcula-dark colorscheme", function()
  before_each(reset)

  for _, name in ipairs({ "darcula-dark", "darcula-solid", "dracula" }) do
    it("loads `colorscheme " .. name .. "` without errors", function()
      assert.has_no.errors(function()
        vim.cmd.colorscheme(name)
      end)
      assert.equals("darcula-dark", vim.g.colors_name)
      assert.is_true(vim.o.termguicolors)
      assert.is_not_nil(get_hl("Normal").bg)
    end)
  end

  it("applies the active palette to plugin highlights in each colorscheme", function()
    for _, name in ipairs({ "darcula-dark", "darcula-solid", "dracula" }) do
      vim.cmd.colorscheme(name)
      local colors = require("darcula").get_colors()
      for group, expected in pairs({
        NvimTreeFolderIcon = colors.light_blue,
        WhichKeyGroup = colors.golden_yellow,
        IblIndent = colors.dark_grey,
        IblScope = colors.silver_gray,
        IblWhitespace = colors.medium_gray,
      }) do
        local highlight = vim.api.nvim_get_hl(0, { name = group, link = false })
        assert.equals(expected:lower(), hex(highlight.fg), name .. " " .. group)
      end
    end
  end)

  describe("Error highlight (#7)", function()
    it("uses a red foreground with no background", function()
      vim.cmd.colorscheme("darcula-dark")
      local colors = require("darcula").get_colors()
      local error_hl = get_hl("Error")

      assert.equals(colors.red:lower(), hex(error_hl.fg))
      assert.is_nil(error_hl.bg)
      assert.is_true(error_hl.bold)
    end)

    it("Error fg is distinguishable from the tabline background", function()
      vim.cmd.colorscheme("darcula-dark")
      assert.are_not.equal(get_hl("TabLine").bg, get_hl("Error").fg)
    end)
  end)

  describe("get_colors()", function()
    it("returns default colors before setup", function()
      local darcula = require("darcula")
      assert.same(require("darcula.default_colors"), darcula.get_colors())
    end)

    it("returns the active palette after colorscheme loads", function()
      vim.cmd.colorscheme("darcula-dark")
      local colors = require("darcula").get_colors()
      assert.is_string(colors.red)
      assert.matches("^#%x%x%x%x%x%x$", colors.red)
    end)

    it("reflects override values and applies them to highlights", function()
      local darcula = require("darcula")
      darcula.setup({
        override = function()
          return { red = "#ff0000" }
        end,
      })

      assert.equals("#ff0000", darcula.get_colors().red)
      assert.equals("#ff0000", hex(get_hl("Error").fg))
    end)
  end)
  describe("config persists across :colorscheme", function()
    it("keeps override after setup() then colorscheme darcula-dark", function()
      require("darcula").setup({
        override = function()
          return { red = "#ff0000" }
        end,
      })
      vim.cmd.colorscheme("darcula-dark")

      assert.equals("#ff0000", require("darcula").get_colors().red)
      assert.equals("#ff0000", hex(get_hl("Error").fg))
    end)

    it("keeps theme after setup() then colorscheme darcula-dark", function()
      local dracula = require("darcula.theme_loader").load("dracula")
      require("darcula").setup({ theme = "dracula" })
      vim.cmd.colorscheme("darcula-dark")

      assert.equals(dracula.background, require("darcula").get_colors().background)
    end)

    it("keeps integrations disabled after colorscheme reload", function()
      require("darcula").setup({ opt = { integrations = { telescope = false } } })
      vim.cmd("highlight clear")
      vim.cmd.colorscheme("darcula-dark")

      assert.same({}, get_hl("TelescopeBorder"))
    end)

    it("colorscheme dracula forces its theme but still applies override", function()
      local dracula = require("darcula.theme_loader").load("dracula")
      require("darcula").setup({
        theme = "darcula-solid",
        override = function()
          return { red = "#ff0000" }
        end,
      })
      vim.cmd.colorscheme("dracula")

      local colors = require("darcula").get_colors()
      assert.equals(dracula.background, colors.background)
      assert.equals("#ff0000", colors.red)
    end)
  end)
end)
