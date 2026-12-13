{ lib, ... }:

{
  plugins.gitsigns = {
    enable = true;

    settings = {
      current_line_blame = false;
      numhl = false;
      linehl = false;
      word_diff = false;

      on_attach = lib.nixvim.mkRaw ''
        function(bufnr)
          local gs = require("gitsigns")

          local function bind(mode, key, action, desc)
            vim.keymap.set(mode, key, action, {
              buffer = bufnr,
              desc = desc,
            })
          end

          -- Navigation

          bind("n", "]c", function()
            if vim.wo.diff then
              vim.cmd.normal({ "]c", bang = true })
            else
              gs.nav_hunk("next")
            end
          end, "Next Git change")

          bind("n", "[c", function()
            if vim.wo.diff then
              vim.cmd.normal({ "[c", bang = true })
            else
              gs.nav_hunk("prev")
            end
          end, "Previous Git change")

          -- Hunk actions

          bind("n", "<leader>ghs", gs.stage_hunk, "Stage / unstage hunk")
          bind("n", "<leader>ghr", gs.reset_hunk, "Reset hunk")

          bind("x", "<leader>ghs", function()
            gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
          end, "Stage / unstage selected lines")

          bind("x", "<leader>ghr", function()
            gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
          end, "Reset selected lines")

          bind("n", "<leader>ghp", gs.preview_hunk_inline, "Preview hunk")
          bind("n", "<leader>ghd", gs.diffthis, "Diff file")

          bind("n", "<leader>ghb", function()
            gs.blame_line({ full = true })
          end, "Blame line")

          -- Hunk text object

          bind({ "o", "x" }, "ih", gs.select_hunk, "Git hunk")
        end
      '';
    };
  };
}
