-- Neovim's two Markdown ftplugins both unmap [[ and ]] on FileType reload.
-- Keep the Lua cleanup for these normal-mode maps and the legacy visual maps.
local undo = vim.b.undo_ftplugin
if type(undo) ~= "string" then
    return
end

local legacy = "|sil! nunmap <buffer> [[|sil! nunmap <buffer> ]]"
local lua_cleanup = '\n sil! exe "nunmap <buffer> ]]" | sil! exe "nunmap <buffer> [["'
local first, last = undo:find(legacy, 1, true)
if first and undo:find(lua_cleanup, last + 1, true) then
    vim.b.undo_ftplugin = undo:sub(1, first - 1) .. undo:sub(last + 1)
end
