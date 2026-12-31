return {
  settings = {
    basedpyright = {
      analysis = {
        autoImportCompletions = true,
        autoSearchPaths = true,
        diagnosticMode = "workspace",
        logLevel = "Warning",
        typeCheckingMode = "strict",
        reportUnusedFunction = "none",
        reportUnusedVariable = "none",
        reportUnusedImport = "none",
        reportUnusedParameter = "none",
        useLibraryCodeForTypes = true,
        inlayHints = {
          variableTypes = true,
          callArgumentNames = true,
          callArgumentNamesMatching = true,
          functionReturnTypes = true,
          genericTypes = true,
          autoFormatStrings = true,
        },
      },
    },
  },
}
