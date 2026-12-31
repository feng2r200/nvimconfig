-- Java JDTLS attachment & keymaps (native Neovim 0.12 APIs, no DAP/test)

local ok_jdtls, jdtls = pcall(require, "jdtls")
if not ok_jdtls then
  return
end

local jdtls_bin = vim.fn.exepath("jdtls")
if jdtls_bin == "" then
  vim.notify("jdtls is not installed (run :MasonInstall jdtls)", vim.log.levels.WARN, { title = "nvim-jdtls" })
  return
end

local ok_mason, mason_registry = pcall(require, "mason-registry")
local jdtls_dir = nil
if ok_mason and mason_registry.is_installed("jdtls") then
  jdtls_dir = mason_registry.get_package("jdtls"):get_install_path()
end

local root_dir = vim.fs.root(0, {
  "mvnw",
  "gradlew",
  "pom.xml",
  "build.gradle",
  "build.gradle.kts",
  "settings.gradle",
  "settings.gradle.kts",
  ".git",
})
if not root_dir then
  return
end

local project_name = vim.fs.basename(root_dir)
local cache_root = vim.fn.stdpath("cache") .. "/jdtls/" .. project_name
local config_dir = cache_root .. "/config"
local workspace_dir = cache_root .. "/workspace"

local cmd = { jdtls_bin }
if jdtls_dir then
  local lombok_jar = jdtls_dir .. "/lombok.jar"
  if vim.uv.fs_stat(lombok_jar) then
    table.insert(cmd, string.format("--jvm-arg=-javaagent:%s", lombok_jar))
  end

  local launcher = vim.fn.glob(jdtls_dir .. "/plugins/org.eclipse.equinox.launcher_*.jar")
  if launcher ~= "" then
    vim.list_extend(cmd, {
      "-Declipse.application=org.eclipse.jdt.ls.core.id1",
      "-Dosgi.bundles.defaultStartLevel=4",
      "-Declipse.product=org.eclipse.jdt.ls.core.product",
      "-Dlog.protocol=true",
      "-Dsun.zip.disableMemoryMapping=true",
      "-XX:+UseG1GC",
      "-XX:MaxGCPauseMillis=200",
      "-XX:InitiatingHeapOccupancyPercent=45",
      "-Xms1g",
      "-Xmx2G",
      "-XX:ReservedCodeCacheSize=1024m",
      "-XX:NewRatio=4",
      "-XX:MaxTenuringThreshold=15",
      "-XX:G1ReservePercent=10",
      "-Xss16m",
      "-XX:ConcGCThreads=4",
      "-XX:+AlwaysPreTouch",
      "-XX:+TieredCompilation",
      "-XX:MaxJavaStackTraceDepth=10000",
      "-XX:SoftRefLRUPolicyMSPerMB=100",
      "--add-modules=ALL-SYSTEM",
      "--add-opens",
      "java.base/java.util=ALL-UNNAMED",
      "--add-opens",
      "java.base/java.lang=ALL-UNNAMED",
      "-jar",
      launcher,
      "-configuration",
      config_dir,
      "-data",
      workspace_dir,
    })
  end
end

local maven_cfg = nil
local maven_path = (vim.env.HOME or "") .. "/.m2/settings.xml"
if vim.env.HOME and vim.uv.fs_stat(maven_path) then
  maven_cfg = {
    userSettings = maven_path,
    globalSettings = maven_path,
  }
end

local capabilities = vim.lsp.protocol.make_client_capabilities()
local ok_blink, blink = pcall(require, "blink.cmp")
if ok_blink and type(blink.get_lsp_capabilities) == "function" then
  capabilities = vim.tbl_deep_extend("force", capabilities, blink.get_lsp_capabilities())
end

local buf = vim.api.nvim_get_current_buf()
jdtls.start_or_attach({
  cmd = cmd,
  root_dir = root_dir,
  capabilities = capabilities,
  flags = {
    allow_incremental_sync = true,
    debounce_text_changes = 150,
    server_side_fuzzy_completion = true,
  },
  settings = {
    java = {
      maxConcurrentBuilds = 8,
      server = {
        launchMode = "Hybrid",
      },
      completion = { enabled = false },
      configuration = {
        maven = maven_cfg,
        updateBuildConfiguration = "interactive",
      },
      contentProvider = { preferred = "fernflower" },
      foldingRange = { enabled = true },
      implementationsCodeLens = { enabled = false },
      import = {
        maven = { enabled = true },
        exclusions = {
          "**/node_modules/**",
          "**/.metadata/**",
          "**/archetype-resources/**",
          "**/META-INF/maven/**",
          "**/.git/**",
          "**/.idea/**",
        },
      },
      maven = {
        downloadSources = true,
        updateSnapshots = true,
      },
      referencesCodeLens = { enabled = false },
      references = {
        includeAccessors = true,
        includeDecompiledSources = true,
      },
      inlayHints = {
        parameterNames = {
          enabled = "all",
        },
      },
      rename = { enabled = true },
      selectionRange = { enabled = true },
      signatureHelp = {
        enabled = true,
        description = {
          enabled = true,
        },
      },
      sources = {
        organizeImports = {
          starThreshold = 9999,
          staticStarThreshold = 9999,
        },
      },
      symbols = { includeSourceMethodDeclarations = true },
      trace = { server = "messages" },
    },
  },
})

-- Buffer-local Java keymaps (avoid gs/gS so mini.surround gs* never collides)
local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc, silent = true })
end

map("n", "<leader>cxv", jdtls.extract_variable_all, "Extract Variable")
map("n", "<leader>cxc", jdtls.extract_constant, "Extract Constant")
map("n", "<leader>co", jdtls.organize_imports, "Organize Imports")
map("n", "gI", jdtls.super_implementation, "Goto Super Implementation")

map("v", "<leader>cxm", function()
  jdtls.extract_method(true)
end, "Extract Method")
map("v", "<leader>cxv", function()
  jdtls.extract_variable_all(true)
end, "Extract Variable")
map("v", "<leader>cxc", function()
  jdtls.extract_constant(true)
end, "Extract Constant")
