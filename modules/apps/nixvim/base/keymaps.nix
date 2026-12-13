{ lib, ... }:

let
  # Keymap constructors.
  mkKeymap = mode: key: action: desc: {
    inherit mode key action;
    options.desc = desc;
  };

  nmap = mkKeymap "n";
  xmap = mkKeymap "x";

  # Defer Lua execution until a mapping is invoked.
  lua = code: lib.nixvim.mkRaw "function() ${code} end";

  # Scroll Noice documentation, falling back to native scrolling.
  scroll = key: amount: desc: {
    mode = "n";
    inherit key;

    action = lib.nixvim.mkRaw ''
      function()
        if not require("noice.lsp").scroll(${toString amount}) then
          return "${key}"
        end
        return ""
      end
    '';

    options = {
      inherit desc;
      expr = true;
      silent = true;
      replace_keycodes = true;
    };
  };
in
{
  globals = {
    mapleader = " ";
    maplocalleader = "\\";
  };

  keymaps = [
    # ── General ────────────────────────────────────────────

    (nmap "<leader>qq" "<cmd>q<cr>" "Quit window")
    (nmap "<Esc>" "<cmd>nohlsearch<cr><Esc>" "Clear search highlight")
    (mkKeymap "i" "jk" "<Esc>" "Exit insert mode")
    (mkKeymap "t" "<Esc><Esc>" "<C-\\><C-n>" "Exit terminal mode")

    # ── Editing ────────────────────────────────────────────

    # Join lines while preserving cursor position and count.
    (nmap "J" (lua ''
      local cursor = vim.api.nvim_win_get_cursor(0)
      local count = vim.v.count > 0 and tostring(vim.v.count) or ""

      vim.cmd.normal({
        args = { count .. "J" },
        bang = true,
      })

      vim.api.nvim_win_set_cursor(0, cursor)
    '') "Join lines without moving cursor")

    # Retain visual selection after indentation.
    (xmap "<" "<gv" "Unindent selection")
    (xmap ">" ">gv" "Indent selection")

    # Move lines in normal, insert and visual modes.
    (nmap "<A-j>" "<cmd>execute 'move .+' . v:count1<cr>==" "Move line down")
    (nmap "<A-k>" "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==" "Move line up")

    (mkKeymap "i" "<A-j>" "<Esc><cmd>move .+1<cr>==gi" "Move line down")
    (mkKeymap "i" "<A-k>" "<Esc><cmd>move .-2<cr>==gi" "Move line up")

    (xmap "<A-j>" ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv" "Move selection down")
    (xmap "<A-k>" ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv" "Move selection up")

    # ── Navigation and scrolling ───────────────────────────

    (nmap "<C-d>" "<C-d>zz" "Scroll down and center")
    (nmap "<C-u>" "<C-u>zz" "Scroll up and center")

    (nmap "n" "nzzzv" "Repeat search and center")
    (nmap "N" "Nzzzv" "Reverse search and center")

    (scroll "<C-f>" 4 "Scroll documentation down")
    (scroll "<C-b>" (-4) "Scroll documentation up")

    # ── Buffers ────────────────────────────────────────────

    (nmap "<leader>bb" "<cmd>buffer #<cr>" "Last buffer")
    (nmap "<leader>bd" (lua "Snacks.bufdelete()") "Delete buffer")
    (nmap "<leader>bo" (lua "Snacks.bufdelete.other()") "Delete other buffers")

    # ── Code ───────────────────────────────────────────────

    (nmap "<leader>cd" (lua "vim.diagnostic.open_float()") "Line diagnostics")
    (nmap "<leader>cD" (lua "Snacks.picker.diagnostics()") "All diagnostics")
    (nmap "<leader>cb" (lua "Snacks.picker.diagnostics_buffer()") "Buffer diagnostics")

    (nmap "<leader>cq" (lua "Snacks.picker.qflist()") "Quickfix list")
    (nmap "<leader>cl" (lua "Snacks.picker.loclist()") "Location list")

    (mkKeymap [ "n" "x" ] "<leader>cf" (lua ''
      require("conform").format({
        async = true,
        lsp_format = "fallback",
      })
    '') "Format buffer or selection")

    # ── Files and finding ──────────────────────────────────

    (nmap "<leader>fs" "<cmd>write<cr>" "Save file")
    (nmap "<leader>fn" "<cmd>enew<cr>" "New file")
    (nmap "<leader>ff" (lua "Snacks.picker.files()") "Find files")
    (nmap "<leader>fr" (lua "Snacks.picker.recent()") "Recent files")
    (nmap "<leader>fb" (lua "Snacks.picker.buffers()") "Find buffers")

    (nmap "<leader>fe" (lua ''
      local files = require("mini.files")

      if files.close() == nil then
        local path = vim.api.nvim_buf_get_name(0)

        if path == "" or vim.bo.buftype ~= "" then
          path = vim.uv.cwd()
        elseif not vim.uv.fs_stat(path) then
          path = vim.fs.dirname(path)
        end

        if not path or not vim.uv.fs_stat(path) then
          path = vim.uv.cwd()
        end

        files.open(path)
      end
    '') "File explorer")

    (mkKeymap [ "n" "t" ] "<C-/>" (lua "Snacks.terminal.toggle()") "Toggle floating terminal")
    (mkKeymap [ "n" "t" ] "<C-_>" (lua "Snacks.terminal.toggle()") "Toggle floating terminal")

    # ── Git ────────────────────────────────────────────────

    (nmap "<leader>gg" (lua "Snacks.lazygit()") "Lazygit")
    (nmap "<leader>gs" (lua "Snacks.picker.git_status()") "Git status")
    (nmap "<leader>gl" (lua "Snacks.picker.git_log()") "Git history")
    (nmap "<leader>gf" (lua "Snacks.picker.git_log_file()") "File history")

    # Hunk mappings are buffer-local and defined in git.nix.

    # ── Search ─────────────────────────────────────────────

    (nmap "<leader>sg" (lua "Snacks.picker.grep()") "Grep files")
    (nmap "<leader>sb" (lua "Snacks.picker.lines()") "Search buffer")
    (nmap "<leader>sh" (lua "Snacks.picker.help()") "Search help")
    (nmap "<leader>sk" (lua "Snacks.picker.keymaps()") "Search keymaps")
    (nmap "<leader>sC" (lua "Snacks.picker.commands()") "Search commands")
    (nmap "<leader>sR" (lua "Snacks.picker.resume()") "Resume picker")
    (nmap "<leader>su" (lua "Snacks.picker.undo()") "Undo history")

    (mkKeymap [ "n" "x" ] "<leader>sw" (lua "Snacks.picker.grep_word()") "Search word or selection")

    (nmap "<leader>sr" ":%s/\\<<C-r><C-w>\\>/<C-r><C-w>/gI<Left><Left><Left>" "Search and replace word")

    # ── UI ─────────────────────────────────────────────────

    (nmap "<leader>un" "<cmd>Noice history<cr>" "Message history")
    (nmap "<leader>uN" "<cmd>Noice dismiss<cr>" "Dismiss messages")

    # State-aware UI toggles are registered below.

    # ── Windows ────────────────────────────────────────────

    (nmap "<C-h>" "<C-w>h" "Go to left window")
    (nmap "<C-j>" "<C-w>j" "Go to lower window")
    (nmap "<C-k>" "<C-w>k" "Go to upper window")
    (nmap "<C-l>" "<C-w>l" "Go to right window")

    (nmap "<C-Up>" "<cmd>resize +2<cr>" "Increase window height")
    (nmap "<C-Down>" "<cmd>resize -2<cr>" "Decrease window height")
    (nmap "<C-Left>" "<cmd>vertical resize -2<cr>" "Decrease window width")
    (nmap "<C-Right>" "<cmd>vertical resize +2<cr>" "Increase window width")

    # ── Discoverability ────────────────────────────────────

    (nmap "<leader>?" (lua ''
      require("which-key").show({ global = false })
    '') "Buffer-local keymaps")
  ];

  # ── LSP navigation ────────────────────────────────────────
  #
  # Registered when a language server attaches.
  # Retain native K, grr, grn, gri, grt, gra, etc.

  lsp.keymaps = [
    (nmap "gd" (lua "Snacks.picker.lsp_definitions()") "Go to definition")

    (nmap "gD" (lua ''
      local clients = vim.lsp.get_clients({
        bufnr = 0,
        method = "textDocument/declaration",
      })

      if #clients > 0 then
        Snacks.picker.lsp_declarations()
      else
        vim.cmd.normal({ args = { "gD" }, bang = true })
      end
    '') "Go to declaration")

    (nmap "<leader>cs" (lua "Snacks.picker.lsp_symbols()") "Document symbols")
    (nmap "<leader>cS" (lua "Snacks.picker.lsp_workspace_symbols()") "Workspace symbols")
  ];

  # ── State-aware toggles ───────────────────────────────────

  extraConfigLuaPost = ''
    Snacks.toggle.option("wrap", { name = "Line wrapping" }):map("<leader>uw")
    Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
    Snacks.toggle.line_number():map("<leader>ul")
    Snacks.toggle.option("relativenumber", { name = "Relative line numbers" }):map("<leader>uL")
    Snacks.toggle.inlay_hints():map("<leader>uh")
    Snacks.toggle.zen():map("<leader>uz")

    Snacks.toggle({
      name = "Buffer autoformat",
      get = function()
        return not vim.b.disable_autoformat
      end,
      set = function(state)
        vim.b.disable_autoformat = not state
      end,
    }):map("<leader>uf")

    Snacks.toggle({
      name = "Global autoformat",
      get = function()
        return not vim.g.disable_autoformat
      end,
      set = function(state)
        vim.g.disable_autoformat = not state
      end,
    }):map("<leader>uF")
  '';

  # ── Which-key groups ──────────────────────────────────────

  plugins.which-key.settings.spec =
    lib.mapAttrsToList
      (
        key: group:
        lib.nixvim.listToUnkeyedAttrs [ key ]
        // {
          inherit group;
        }
      )
      {
        "<leader>b" = "Buffers";
        "<leader>c" = "Code";
        "<leader>f" = "Files / Find";
        "<leader>g" = "Git";
        "<leader>gh" = "Git hunks";
        "<leader>q" = "Quit / Session";
        "<leader>s" = "Search";
        "<leader>u" = "UI / Toggles";

        "g" = "Go to";
        "gc" = "Comments";
        "gr" = "LSP";
        "gs" = "Surround";
        "z" = "Folds / View";
        "[" = "Previous";
        "]" = "Next";
      };
}
