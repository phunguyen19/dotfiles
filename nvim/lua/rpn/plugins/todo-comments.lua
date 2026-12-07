return {
  "folke/todo-comments.nvim",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = { "nvim-lua/plenary.nvim" },
  config = function()
    local todo_comments = require("todo-comments")
    
    -- set keymaps
    local keymap = vim.keymap -- for conciseness

    keymap.set("n", "]t", function()
      todo_comments.jump_next()
    end, { desc = "Next todo comment" })

    keymap.set("n", "[t", function()
      todo_comments.jump_prev()
    end, { desc = "Previous todo comment" })

    -- custom keywords are merged with the defaults (TODO, FIX, HACK, ...),
    -- so :TodoTelescope / <leader>ft picks them up too
    todo_comments.setup({
      keywords = {
        NEXT = { icon = "󰒭 ", color = "hint" },
        DOING = { icon = "󰔟 ", color = "warning" },
        FOLLOW = { icon = "󰁔 ", color = "test" },
        QUESTION = { icon = " ", color = "info" },
      },
    })

    -- markdown has no "comments", so treat every line as one there;
    -- other filetypes still only highlight inside real comments
    local hl = require("todo-comments.highlight")
    local is_comment = hl.is_comment
    hl.is_comment = function(buf, row, col)
      if vim.bo[buf].filetype == "markdown" then
        return true
      end
      return is_comment(buf, row, col)
    end
  end,
}
