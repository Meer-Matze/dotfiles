vim.g.mapleader = " "
vim.g.maplocalleader = " "

local map = vim.api.nvim_set_keymap
-- 复用 opt 参数
local opt = { noremap = true, silent = true }

-- 取消 s 默认功能
map("n", "s", "", opt)
-- Windows 窗口管理
-- sv 水平分屏
map("n", "sv", ":vsp<CR>", opt)
-- sh 垂直分屏
map("n", "sh", ":sp<CR>", opt)
-- sc 关闭当前窗口
map("n", "sc", "<C-w>c", opt)
-- so 关闭其他窗口
map("n", "so", "<C-w>o", opt)

-- Alt + hjkl 窗口之间跳转
map("n", "<A-h>", "<C-w>h", opt)
map("n", "<A-j>", "<C-w>j", opt)
map("n", "<A-k>", "<C-w>k", opt)
map("n", "<A-l>", "<C-w>l", opt)

-- 窗口比例控制
-- Ctrl + 方向键：微调窗口大小
map("n", "<C-Left>", ":vertical resize -2<CR>", opt)
map("n", "<C-Right>", ":vertical resize +2<CR>", opt)
map("n", "<C-Down>", ":resize +2<CR>", opt)
map("n", "<C-Up>", ":resize -2<CR>", opt)
-- s + 逗号/句号：大幅调整宽度
map("n", "s,", ":vertical resize -20<CR>", opt)
map("n", "s.", ":vertical resize +20<CR>", opt)
-- sj/sk：大幅调整高度
map("n", "sj", ":resize +10<CR>", opt)
map("n", "sk", ":resize -10<CR>", opt)
-- s= 所有窗口等比例
map("n", "s=", "<C-w>=", opt)

-- Terminal 终端相关
-- <leader>t 下方开启终端
map("n", "<leader>t", ":sp | terminal<CR>", opt)
-- <leader>vt 右侧开启终端
map("n", "<leader>vt", ":vsp | terminal<CR>", opt)
-- Terminal 模式下 Esc 退出到 Normal 模式
map("t", "<Esc>", "<C-\\><C-n>", opt)
-- Terminal 模式下窗口跳转
map("t", "<A-h>", [[ <C-\><C-N><C-w>h ]], opt)
map("t", "<A-j>", [[ <C-\><C-N><C-w>j ]], opt)
map("t", "<A-k>", [[ <C-\><C-N><C-w>k ]], opt)
map("t", "<A-l>", [[ <C-\><C-N><C-w>l ]], opt)

-- Visual 模式下缩进代码
map("v", "<", "<gv", opt)
map("v", ">", ">gv", opt)
-- Visual 模式下上下移动选中文本
map("v", "J", ":move '>+1<CR>gv-gv", opt)
map("v", "K", ":move '<-2<CR>gv-gv", opt)

-- 浏览辅助
-- Ctrl + j/k 上下移动 4 行
map("n", "<C-j>", "4j", opt)
map("n", "<C-k>", "4k", opt)
-- Ctrl + u/d 上下移动 9 行 (翻页微调)
map("n", "<C-u>", "9k", opt)
map("n", "<C-d>", "9j", opt)

-- Visual 模式里粘贴时不覆盖剪贴板 (保持原有拷贝内容)
map("v", "p", '"_dP', opt)

-- 退出管理
-- q 关闭当前窗口
map("n", "q", ":q<CR>", opt)
-- qq 强制关闭当前窗口
map("n", "qq", ":q!<CR>", opt)
-- Q 强制退出所有
map("n", "Q", ":qa!<CR>", opt)

-- Insert 模式下跳转到行首行尾
map("i", "<C-h>", "<ESC>I", opt)
map("i", "<C-l>", "<ESC>A", opt)

-- 插件快捷键
local pluginKeys = {}

-- nvim-tree
-- Alt + m 键打开/关闭文件树
map("n", "<A-m>", ":NvimTreeToggle<CR>", opt)
-- 列表快捷键
pluginKeys.nvimTreeList = {
  -- Enter/o/双击：打开文件或文件夹
  { key = { "<CR>", "o", "<2-LeftMouse>" }, action = "edit" },
  -- v: 垂直分屏打开
  { key = "v", action = "vsplit" },
  -- h: 水平分屏打开
  { key = "h", action = "split" },
  -- i: 显示/隐藏忽略名单 (如 node_modules)
  { key = "i", action = "toggle_custom" },
  -- .: 显示/隐藏点文件 (dotfiles)
  { key = ".", action = "toggle_dotfiles" },
  -- F5: 刷新
  { key = "<F5>", action = "refresh" },
  -- a: 创建文件/文件夹
  { key = "a", action = "create" },
  -- d: 删除
  { key = "d", action = "remove" },
  -- r: 重命名
  { key = "r", action = "rename" },
  -- x: 剪切
  { key = "x", action = "cut" },
  -- c: 复制
  { key = "c", action = "copy" },
  -- p: 粘贴
  { key = "p", action = "paste" },
  -- s: 使用系统默认应用打开
  { key = "s", action = "system_open" },
}

-- bufferline (标签页管理)
-- Ctrl + h/l 左右标签页切换
map("n", "<C-h>", ":BufferLineCyclePrev<CR>", opt)
map("n", "<C-l>", ":BufferLineCycleNext<CR>", opt)
-- Ctrl + w 关闭当前标签页 (配合 vim-bbye)
map("n", "<C-w>", ":Bdelete!<CR>", opt)
-- <leader>b + l/h/c 关闭右侧/左侧/选取关闭
map("n", "<leader>bl", ":BufferLineCloseRight<CR>", opt)
map("n", "<leader>bh", ":BufferLineCloseLeft<CR>", opt)
map("n", "<leader>bc", ":BufferLinePickClose<CR>", opt)

return pluginKeys
