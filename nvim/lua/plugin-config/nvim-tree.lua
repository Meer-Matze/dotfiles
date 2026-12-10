local status, nvim_tree = pcall(require, "nvim-tree")
if not status then
  vim.notify("没有找到 nvim-tree")
  return
end

-- 列表快捷键
local list_keys = require("keybindings").nvimTreeList

local function on_attach(bufnr)
  local api = require("nvim-tree.api")

  local function opts(desc)
    return { desc = "nvim-tree: " .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
  end

  -- Default mappings
  api.config.mappings.default_on_attach(bufnr)

  -- 自定义快捷键
  for _, v in ipairs(list_keys) do
    if type(v.key) == "table" then
      for _, key in ipairs(v.key) do
        vim.keymap.set("n", key, api.node.open[v.action] or api.tree[v.action] or api.fs[v.action] or v.action, opts(v.action))
      end
    else
      -- 特殊处理映射关系
      local action = v.action
      if action == "vsplit" then
        action = api.node.open.vertical
      elseif action == "split" then
        action = api.node.open.horizontal
      elseif action == "toggle_custom" then
        action = api.tree.toggle_custom_filter
      elseif action == "toggle_dotfiles" then
        action = api.tree.toggle_hidden_filter
      elseif action == "refresh" then
        action = api.tree.reload
      elseif action == "create" then
        action = api.fs.create
      elseif action == "remove" then
        action = api.fs.remove
      elseif action == "rename" then
        action = api.fs.rename
      elseif action == "cut" then
        action = api.fs.cut
      elseif action == "copy" then
        action = api.fs.copy.node
      elseif action == "paste" then
        action = api.fs.paste
      elseif action == "system_open" then
        action = api.node.run.system
      elseif action == "edit" then
        action = api.node.open.edit
      end
      vim.keymap.set("n", v.key, action, opts(v.action))
    end
  end
end

nvim_tree.setup({
    -- 不显示 git 状态图标
    git = {
        enable = false,
    },
    -- project plugin 需要这样设置
    sync_root_with_cwd = true,
    update_focused_file = {
        enable = true,
        update_root = true,
    },
    -- 隐藏 .文件 和 node_modules 文件夹
    filters = {
        dotfiles = true,
        custom = { 'node_modules' },
    },
    view = {
        -- 宽度
        width = 40,
        -- 也可以 'right'
        side = 'left',
        -- 不显示行数
        number = false,
        relativenumber = false,
        -- 显示图标
        signcolumn = 'yes',
    },
    renderer = {
        -- 类似原来的 hide_root_folder = false (显示根目录)
        -- 如果想隐藏，可以设置为 false 或者 ""
        root_folder_label = true,
    },
    actions = {
        open_file = {
            -- 首次打开大小适配
            resize_window = true,
            -- 打开文件时关闭
            quit_on_open = true,
        },
    },
    -- wsl install -g wsl-open
    -- https://github.com/4U6U57/wsl-open/
    --system_open = {
    --    cmd = 'wsl-open', -- mac 直接设置为 open
    --},
    on_attach = on_attach,
})
-- 自动关闭
vim.cmd([[
  autocmd BufEnter * ++nested if winnr('$') == 1 && bufname() == 'NvimTree_' . tabpagenr() | quit | endif
]])