-- Lets tools outside this Neovim (the `nv` script, Claude Code, Herdr link
-- clicks) open locations here instead of spawning a new editor. Inside Herdr,
-- the first Neovim in a workspace listens on a socket named for that workspace;
-- `nv` finds it there, calls M.open over RPC, then focuses this pane.
-- Installed into ~/.config/nvim/plugin/, so Neovim runs it at startup.
local M = {}

function M.socket_path(workspace)
  -- macOS caps Unix socket paths near 104 bytes, so stay in /tmp.
  return string.format("/tmp/nvim-herdr-%s-%s.sock", vim.env.USER or "user", workspace)
end

-- items: list of { filename, lnum?, col?, text? } with absolute filenames.
-- One item jumps straight there; several become the quickfix list.
-- Returns this Neovim's Herdr pane id so the caller can focus it.
function M.open(items)
  vim.schedule(function()
    if #items == 1 then
      local item = items[1]
      vim.cmd.edit(vim.fn.fnameescape(item.filename))
      if item.lnum then
        local last = vim.api.nvim_buf_line_count(0)
        vim.api.nvim_win_set_cursor(0, { math.min(item.lnum, last), math.max((item.col or 1) - 1, 0) })
        vim.cmd("normal! zz")
      end
    else
      vim.fn.setqflist({}, " ", { title = "nv", items = items })
      vim.cmd("botright copen")
      vim.cmd("cfirst")
    end
  end)
  return vim.env.HERDR_PANE_ID or ""
end

function M.setup()
  local workspace = vim.env.HERDR_WORKSPACE_ID
  if not workspace or vim.env.NVIM then
    return
  end
  local path = M.socket_path(workspace)
  -- Another live Neovim already owns this workspace; leave it alone.
  local ok, chan = pcall(vim.fn.sockconnect, "pipe", path, { rpc = true })
  if ok and chan > 0 then
    vim.fn.chanclose(chan)
    return
  end
  -- Nothing answered, so any file left there is stale from a crash.
  os.remove(path)
  pcall(vim.fn.serverstart, path)
end

package.loaded.nv_remote_open = M
M.setup()
