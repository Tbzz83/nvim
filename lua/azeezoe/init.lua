require("azeezoe.remap")
print("hello from azeezoe")

-- Stop re-indenting the current line every time ':' is typed in insert mode.
-- Many indent scripts add ':' / '<:>' to indentkeys, and with treesitter's
-- indentexpr that makes lines jump around. Scheduled so it runs after the
-- filetype's indent script and treesitter have set their options.
-- (C/C++ are excluded: there ':' is what re-indents `public:` / `case x:`.)
vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
        if args.match == "c" or args.match == "cpp" then
            return
        end
        vim.schedule(function()
            if vim.api.nvim_buf_is_valid(args.buf) then
                vim.bo[args.buf].indentkeys = vim.bo[args.buf].indentkeys:gsub(",?<:>", ""):gsub(",?:", "")
                vim.bo[args.buf].cinkeys = vim.bo[args.buf].cinkeys:gsub(",?<:>", ""):gsub(",?:", "")
            end
        end)
    end,
})

-- C/C++: use Vim's built-in cindent instead of treesitter indent (disabled for
-- c/cpp in lua/plugins/init.lua), which copes much better with half-typed code.
--   g0   public:/private: flush with `class`
--   N-s  no extra indent inside namespace { }
--   :0   case labels flush with `switch`
--   (0   continuation lines line up after an open paren
--   j1   sane indent for lambdas / anonymous classes
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "c", "cpp" },
    callback = function()
        vim.bo.cindent = true
        vim.bo.cinoptions = "g0,N-s,:0,(0,j1,L0"
    end,
})
