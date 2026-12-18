local mod = {}

local function cap(str) 
  return (str:gsub("^.", string.upper))
end
  
function mod.enable_autosave()
  require("auto-save").setup({
    trigger_events = { "InsertLeave", "TextChanged" }
  })
end

function mod.enable_system_clipboard()
  vim.opt.clipboard = "unnamedplus"
end

function mod.enable_clean_numbering()
  vim.opt.relativenumber = true
  vim.opt.numberwidth = 1
  vim.opt.fillchars:append({ eob = " " })
end

function mod.enable_clean_diagnostics()
  vim.diagnostic.config({
    signs = false,
    underline = false,
    virtual_text = {
      format = function(diagnostic)
        return diagnostic.message
      end
    }
  })
end

function mod.enable_transparency()
  package.loaded["moonfly"] = nil
  vim.g.moonflyTransparent = true
  vim.cmd.colorscheme("moonfly")
end

function mod.enable_clean_bars()
  local groups = {
    "StatusLine",
    "StatusLineNC",
    "StatusLineTerm",
    "StatusLineTermNC",
    "WinBar",
    "WinBarNC",
    "WinSeparator"
  }
  for _, group in ipairs(groups) do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    hl.bg = "NONE"
    hl.ctermbg = "NONE"
    vim.api.nvim_set_hl(0, group, hl)
  end
end

mod.lang = {}
function mod.lang.new(tab_spaces, run_cmd, compile_cmd)
  return {
    name = nil,
    parser = nil,
    tab_spaces = tab_spaces,
    run_cmd = run_cmd,
    compile_cmd = compile_cmd,
    lsp = nil
  }
end

mod.lsp = {}
function mod.lsp.new(name, fmt, path ,settings)
  return {
    name = name,
    fmt = fmt,
    cmd = { vim.fn.expand(path .. "/" .. name) },
    cmd_env = { PATH = vim.fn.expand(path) .. ":" .. vim.env.PATH, },
    settings = settings
  }
end

local function syntax_highlighting(parsers)
  require('nvim-treesitter').install(parsers)
  vim.api.nvim_create_autocmd("FileType", {
    callback = function(event)
      pcall(vim.treesitter.start, event.buf)
    end,
  })
end

local function set_tab_spaces(lang)
    vim.api.nvim_create_autocmd("FileType", {
    pattern = lang.name, 
    callback = function(event)
      vim.bo[event.buf].expandtab = true
      vim.bo[event.buf].shiftwidth = lang.tab_spaces
      vim.bo[event.buf].tabstop = lang.tab_spaces
    end
  })
end

local function init_fmt(lang)
  vim.api.nvim_create_autocmd("FileType", {
    pattern = lang.name,
    callback = function(event)
      vim.api.nvim_buf_create_user_command(event.buf, "Fmt", function()
        vim.lsp.buf.format({
        filter = function(client)
          return client.name == lang.lsp.name
        end, })
      end, {})
    end 
  })
end

local function init_lsp(lang)
  vim.lsp.config[lang.lsp.name] = {
    filetypes = { lang.name },
    cmd = lang.lsp.cmd,
    cmd_env = lang.lsp.cmd_env,
    settings = lang.lsp.settings
  }
  vim.lsp.enable(lang.lsp.name)
  
  if lang.lsp.fmt then
    init_fmt(lang)
  end
  vim.cmd.cabbrev("fmt", "Fmt")
end

local function execute(cmd)
  local file = vim.fn.expand("%")
  local name = vim.fn.fnamemodify(file, ":r")
  local fmt_cmd = cmd:gsub("{name}", name)
  local exit = " ; read -n 1 -r -p 'Press any key to close...'; exit"  
  
  return function()
    vim.opt.laststatus = 3
    vim.opt.showmode = false

    vim.cmd("botright 15split")
    vim.cmd("terminal " .. fmt_cmd .. exit)
    vim.wo.winbar = "  TERMINAL" 
    
    vim.api.nvim_create_autocmd("TermClose", {
      buffer = vim.api.nvim_get_current_buf(),
      once = true,
      callback = function()
        vim.api.nvim_win_close(vim.api.nvim_get_current_win(), true)
      end
    })
    
    vim.cmd("startinsert")
  end
end

local function set_execute_keybind(lang, action)
  local keybind, cmd
  if action == "run" then
    keybind = "<leader>r"
    cmd = lang.run_cmd
  elseif action == "compile" then 
    keybind = "<leader>c"
    cmd = lang.compile_cmd
  end
  local desc = cap(action) .. " " .. cap(lang.name) .. " file"
  
  vim.api.nvim_create_autocmd("FileType", {
    pattern = lang.name,
    callback = function(event)
      vim.keymap.set("n", keybind, execute(cmd), { buffer = event.buf, desc = desc })
    end
  })
end

function mod.init_langs(lang_dict)
  local parsers = {}
  for name, lang in pairs(lang_dict) do
    lang.name = name

    if lang.parser == nil then
      lang.parser = name
    end
    table.insert(parsers, lang.parser)

    if lang.tab_spaces ~= nil then
      set_tab_spaces(lang)
    end

    if lang.lsp ~= nil then
      init_lsp(lang)
    end
    
    if lang.run_cmd ~= nil then
      set_execute_keybind(lang, "run")
    end
    if lang.compile_cmd ~= nil then
      set_execute_keybind(lang, "compile")
    end
  end
  syntax_highlighting(parsers)
end

return mod
