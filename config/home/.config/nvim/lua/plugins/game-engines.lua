return {
  -- Godot 4: GDScript/GDShader LSP, debugging, docs, run commands, and GDScript formatting.
  {
    "Mathijs-Bakker/godotdev.nvim",
    dependencies = {
      "mfussenegger/nvim-dap",
      "rcarriga/nvim-dap-ui",
      "nvim-treesitter/nvim-treesitter",
    },
    ft = { "gdscript", "gdshader", "gdresource" },
    opts = {
      formatter = "gdscript-formatter",
      treesitter = { auto_setup = true, ensure_installed = { "gdscript" } },
    },
    config = function(_, opts)
      require("godotdev").setup(opts)
    end,
  },

  -- Unity editor integration and project-file synchronization.
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = { "NvimTreeToggle", "NvimTreeOpen", "NvimTreeFindFile" },
  },
  {
    "apyra/nvim-unity-sync",
    dependencies = { "nvim-tree/nvim-tree.lua" },
    ft = "cs",
    config = function()
      require("unity.plugin").setup()
    end,
  },
}
