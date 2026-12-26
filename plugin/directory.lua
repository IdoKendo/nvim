local hide_hidden = false
local sort_order = "Directories first"

vim.api.nvim_create_autocmd("User", {
    pattern = "DirReadPost",
    callback = function()
        if hide_hidden then
            vim.cmd([[silent keepjumps keeppatterns g/^\./d _]])
        end
        if sort_order == "Name" then
            vim.cmd("keepjumps sort")
        elseif sort_order == "Name (descending)" then
            vim.cmd("keepjumps sort!")
        end
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "directory",
    callback = function(ev)
        local function map(key, action, desc)
            vim.keymap.set("n", key, action, { buffer = ev.buf, silent = true, desc = desc })
        end

        local function reload()
            vim.api.nvim_feedkeys(vim.keycode("<Plug>(nvim-dir-reload)"), "m", false)
        end

        map("<CR>", "<Plug>(nvim-dir-open)", "Open entry")
        map("-", "<Plug>(nvim-dir-up)", "Open parent directory")
        map("<C-s>", "<cmd>vsplit<CR><Plug>(nvim-dir-open)", "Open in vertical split")
        map("<C-d>", "<cmd>split<CR><Plug>(nvim-dir-open)", "Open in horizontal split")
        map("<C-c>", function()
            local alternate = vim.fn.bufnr("#")
            if alternate > 0 then
                vim.cmd.buffer(alternate)
            else
                vim.cmd.enew()
            end
        end, "Leave directory")
        map({ "<C-r>", "R" }, "<Plug>(nvim-dir-reload)", "Refresh directory")
        map("_", "1<Plug>(nvim-dir-up)", "Open working directory")
        map("`", "<cmd>cd %:p<CR>", "Set working directory")
        map("~", "<cmd>tcd %:p<CR>", "Set tab working directory")
        map("gx", function()
            local entry = vim.api.nvim_get_current_line()
            if entry ~= "" then
                vim.ui.open(vim.fs.joinpath(vim.api.nvim_buf_get_name(0), entry))
            end
        end, "Open externally")
        map("g.", function()
            hide_hidden = not hide_hidden
            reload()
        end, "Toggle hidden files")
        map("gs", function()
            vim.ui.select({ "Directories first", "Name", "Name (descending)" }, { prompt = "Sort by" }, function(order)
                if order and vim.api.nvim_get_current_buf() == ev.buf then
                    sort_order = order
                    reload()
                end
            end)
        end, "Change sort order")
        map("g?", "<cmd>nmap <buffer><CR>", "Show directory mappings")
    end,
})
