-- nixd: completion and docs for nixpkgs and for this flake's NixOS and
-- Home Manager options (~/nixos, host dws); formatting with nixfmt.
local flake = '(builtins.getFlake "' .. vim.env.HOME .. '/nixos")'
local dws = flake .. ".nixosConfigurations.dws"

return {
  settings = {
    nixd = {
      nixpkgs = { expr = "import " .. flake .. ".inputs.nixpkgs { }" },
      formatting = { command = { "nixfmt" } },
      options = {
        nixos = { expr = dws .. ".options" },
        home_manager = { expr = dws .. ".options.home-manager.users.type.getSubOptions [ ]" },
      },
    },
  },
}
