return {
  settings = {
    ansible = {
      validation = {
        enabled = true,
        lint = {
          enabled = vim.fn.executable("ansible-lint") == 1,
        },
      },
    },
  },
}
