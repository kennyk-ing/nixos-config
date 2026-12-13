{ lib, pkgs, ... }:

{
  extraPackages = with pkgs; [
    nixfmt
    shfmt
    taplo
  ];

  plugins = {
    lspconfig.enable = true;

    blink-cmp = {
      enable = true;
      setupLspCapabilities = true;

      settings = {
        keymap.preset = "default";

        completion = {
          accept.resolve_timeout_ms = 500;

          documentation = {
            auto_show = true;
            auto_show_delay_ms = 500;

            window = {
              max_width = 120;
              max_height = 30;
              scrollbar = true;
              border = "rounded";
            };
          };
        };

        sources.default = [
          "lsp"
          "path"
          "snippets"
          "buffer"
        ];
      };
    };

    conform-nvim = {
      enable = true;

      settings = {
        formatters_by_ft = {
          nix = [ "nixfmt" ];
          sh = [ "shfmt" ];
          toml = [ "taplo" ];
        };

        format_on_save = lib.nixvim.mkRaw ''
          function(bufnr)
            if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
              return
            end

            return {
              timeout_ms = 1000,
              lsp_format = "fallback",
            }
          end
        '';

        notify_no_formatters = false;
      };
    };
  };

  lsp = {
    documentColor = {
      enable = true;
      settings.style = "virtual";
    };

    # Configure nixd, but obtain the executable from PATH.
    # The nixos-config dev shell already provides it.
    servers.nixd = {
      enable = true;
      package = null;
    };
  };

  diagnostic.settings = {
    severity_sort = true;
    signs = true;
    underline = true;
    update_in_insert = false;

    virtual_text = {
      current_line = true;
      spacing = 2;
    };

    float = {
      border = "rounded";
      source = "if_many";
    };
  };
}
