return {
  "saghen/blink.cmp",
  version = "*",
  opts = {
    keymap = { ["<Tab>"] = { "select_and_accept", "fallback" } },
    signature = {
      enabled = true,
      window = { border = "rounded", show_documentation = true },
     trigger = { show_on_insert = true }
    }
  }
}
