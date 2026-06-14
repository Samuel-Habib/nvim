---@type LazySpec
--- lua/plugins/astrolsp.lua
return {
  "AstroNvim/astrolsp",
  ---@type AstroLSPOpts
  opts = {
    features = {
      codelens = true,
      inlay_hints = true,
      semantic_tokens = true,
    },
    formatting = {
      format_on_save = {
        enabled = true,
      },
      timeout_ms = 2000,
    },
    servers = {
      "sourcekit",
      "clangd",
    },
    mappings = {
      n = {
        ["gd"] = {
          function()
            vim.lsp.buf.definition {
              on_list = function(options)
                local items = options.items
                if not items or #items == 0 then return end

                local unique_items = {}
                local seen_paths = {}

                for _, item in ipairs(items) do
                  local path = item.filename
                  if path and not seen_paths[path] then
                    seen_paths[path] = true
                    table.insert(unique_items, item)
                  end
                end

                vim.fn.setqflist({}, " ", { title = options.title, items = unique_items })

                if #unique_items == 1 then
                  vim.cmd "cfirst"
                else
                  vim.cmd "copen"
                end
              end,
            }
          end,
          desc = "LSP: Go to definition (Deduplicated)",
        },
      },
    },
    config = {
      sourcekit = {
        cmd = { "xcrun", "sourcekit-lsp" },
        root_dir = function(fname)
          local util = require "lspconfig.util"
          return util.root_pattern("Package.swift", "*.xcodeproj", "*.xcworkspace")(fname)
            or util.find_git_ancestor(fname)
        end,
      },
      clangd = {
        cmd = {
          "clangd",
          "--background-index",
          "--clang-tidy",
          "--header-insertion=iwyu",
          "--completion-style=detailed",
          "--compile-commands-dir=build",
          (function()
            if vim.fn.executable "arm-none-eabi-gcc" == 1 then
              return "--query-driver=" .. vim.fn.exepath "arm-none-eabi-gcc"
            else
              return "--query-driver=/opt/homebrew/bin/arm-none-eabi-gcc"
            end
          end)(),
        },
        capabilities = {
          offsetEncoding = "utf-8",
        },
        root_dir = function(fname)
          return require("lspconfig.util").root_pattern("compile_commands.json", "compile_flags.txt", ".git")(fname)
        end,
      },
    },
  },
}
