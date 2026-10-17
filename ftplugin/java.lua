local root_dir = vim.fs.root(0, { ".git", "gradlew", "mvnw" })

-- The workspace directory for the JLS (specified by the command line argument
-- -data) can't be nested under the project's own directory.
-- https://stackoverflow.com/a/53404328/10700862
local project_name = vim.fn.fnamemodify(root_dir, ":p:h:t")
local data_dir = vim.fn.stdpath("data") .. "/site/jdtls/" .. project_name

local config = {
  name = "jdtls",
  cmd = { "jdtls", "-data", data_dir },
  root_dir = root_dir,
  settings = {
    java = {
    },
  },
  init_options = {
    bundles = {},
  },
}

require"jdtls".start_or_attach(config)
