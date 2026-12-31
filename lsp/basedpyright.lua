return {
  settings = {
    basedpyright = {
      analysis = {
        autoImportCompletions = true,
        autoSearchPaths = true,
        diagnosticMode = "workspace",
        logLevel = "Warning",
        typeCheckingMode = "strict",
        reportUnusedFunction = "warning",
        reportUnusedVariable = "warning",
        reportUnusedImport = "warning",
        reportUnusedParameter = "warning",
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
