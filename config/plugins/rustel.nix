# rustel-neovim: plays Strudel scores (*.strudel, *.rustel) through the rustel engine,
# with active-note highlights and inline visuals. The engine is `rustel` from PATH unless
# `rustel.bundleBinary = true`, which packages the upstream release binary.
{
  config,
  pkgs,
  lib,
  ...
}: let
  rustel-neovim = pkgs.vimUtils.buildVimPlugin {
    name = "rustel-neovim";
    src = pkgs.fetchFromGitHub {
      owner = "tzfm";
      repo = "rustel-neovim";
      rev = "99e5910d9bb8583cd1f226237504677a8d195683";
      hash = "sha256-xegnXk4a+c9ZlIV8aKPNCsmMbZNp2Ydc9o6AhhPAcp0=";
    };
  };

  rustel = let
    version = "0.1.13";
    assets = {
      x86_64-linux = {
        arch = "linux_amd64";
        hash = "sha256-CAB1oqqIq8+XPxbL/VprYuDzPdRCp9i/2skXRuOwkk0=";
      };
      aarch64-linux = {
        arch = "linux_arm64";
        hash = "sha256-eusP7MF8kFxbX2sSDT33G2s9GIKccnNOA3/LP/4aaZM=";
      };
      x86_64-darwin = {
        arch = "darwin_amd64";
        hash = "sha256-Nwqnu1vanhuhFves0IylhPlfrKp67rP9P10iw+ncu7o=";
      };
      aarch64-darwin = {
        arch = "darwin_arm64";
        hash = "sha256-pZcZoGZwF4GeYziqKtlDTAAEY9oSy0avLExs80s7osw=";
      };
    };
    asset = assets.${pkgs.stdenv.hostPlatform.system};
  in
    pkgs.stdenv.mkDerivation {
      pname = "rustel";
      inherit version;
      src = pkgs.fetchurl {
        url = "https://github.com/tzfm/rustel/releases/download/v${version}/rustel_v${version}_${asset.arch}.tar.gz";
        inherit (asset) hash;
      };
      sourceRoot = ".";
      nativeBuildInputs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [pkgs.autoPatchelfHook];
      buildInputs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        pkgs.alsa-lib
        pkgs.dbus
        pkgs.udev
        pkgs.stdenv.cc.cc.lib
      ];
      installPhase = ''
        install -Dm755 rustel $out/bin/rustel
      '';
      meta.mainProgram = "rustel";
    };

  command =
    if config.rustel.bundleBinary
    then lib.getExe rustel
    else "rustel";
in {
  options.rustel.bundleBinary = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Run the rustel release binary packaged here instead of `rustel` from PATH.";
  };

  config.extraPlugins = [rustel-neovim];

  config.extraConfigLua = ''
    require("rustel").setup({
      command = "${command}",
      -- Upstream keys include <C-.> (bnext) and <C-g> (sidekick overlay); rebound below.
      keys = false,
    })

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("rustel_keys", { clear = true }),
      pattern = "rustel",
      callback = function(args)
        local rustel = require("rustel")
        for _, lhs in ipairs({ "<C-CR>", "<C-s>" }) do
          vim.keymap.set({ "n", "i" }, lhs, rustel.update, { buffer = args.buf, desc = "Save and update Rustel" })
        end
        vim.keymap.set("n", "<leader>k", function() rustel.stop() end, { buffer = args.buf, desc = "Stop Rustel (let tail ring)" })
        vim.keymap.set("n", "<leader>K", function() rustel.stop(true) end, { buffer = args.buf, desc = "Cut Rustel sound" })
      end,
    })
  '';
}
