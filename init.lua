require("config.lazy") -- initializes plugin manager
local utils = require("utils") -- local helper module

utils.enable_autosave()
utils.enable_system_clipboard()
utils.enable_clean_numbering()
utils.enable_clean_diagnostics()
utils.enable_transparency()
utils.enable_clean_bars()

vim.keymap.set({ "n", "v" }, ";", ":") -- remaps cmd key to ":" for easier access

vim.o.shell = "bash"
vim.o.shellcmdflag = "-c"
vim.env.TIMEFORMAT = "\n%Rs"

local lang_dict = { -- tab_spaces, run_cmd, compile_cmd
  c = utils.lang.new(2, "gcc {name}.c -o {name} && time ./{name}", "time gcc -O3 {name}.c -o {name}"),  
  lua = utils.lang.new(2, nil, nil),
  nim = utils.lang.new(2, "time nim r {name}.nim", "time nim c -d:danger {name}.nim"),
  python = utils.lang.new(4, "time python {name}.py", "time CFLAGS='-O3 -fopenmp' cythonize -i {name}.py; rm -rf build {name}.c {name}.so; mv '{name}'*.so {name}.so"),
  tex = utils.lang.new(2, nil, "latexmk -pdf {name}.tex; latexmk -c {name}.tex")
}
lang_dict.tex.parser = "latex" -- tex is not sufficient for treesitter

lang_dict.python.lsp = utils.lsp.new(
  "pylsp", -- name
  true, -- includes formatter
  "~/.local/bin", -- binary path
  { -- settings
    pylsp = { plugins = { ruff = { formatEnabled = true, format = { "I" } } } }
  }
)
lang_dict.nim.lsp = utils.lsp.new(
  "nimlangserver",
  true,
  "~/.local/share/nimble/bin",
  { nim = { notificationVerbosity = "warning" } }
)
lang_dict.tex.lsp = utils.lsp.new(
  "texlab",
  true,
  "/usr/bin",
  {
    texlab = { 
      build = { onSave = false },
      latexindent = {
        modifyLineBreaks = true,
        ["local"] = vim.fn.expand("~/.config/latexindent/settings.yaml")
      }  
    }
  }
)

utils.init_langs(lang_dict)
