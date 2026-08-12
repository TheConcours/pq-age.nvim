-- lua/pq_age.lua
local M = {}

M.config = {
  identity_file = vim.fn.expand("~/.config/age/keys.txt"),
  public_key = nil, -- Set this to default to recipient encryption instead of passphrase
}

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})

  -- Command to Encrypt
  vim.api.nvim_create_user_command("PQAgeEncrypt", function(args)
    M.encrypt(args.args ~= "" and args.args or nil)
  end, { nargs = "?" })

  -- Command to Decrypt
  vim.api.nvim_create_user_command("PQAgeDecrypt", function()
    M.decrypt()
  end, {})
end

-- Utility to run interactive CLI commands in a centered floating window
local function run_in_float(cmd, callback)
  local buf = vim.api.nvim_create_buf(false, true)
  local width = math.floor(vim.o.columns * 0.6)
  local height = math.floor(vim.o.lines * 0.4)

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - height) / 2),
    style = "minimal",
    border = "rounded",
    title = " age ",
    title_pos = "center",
  })

  vim.fn.termopen(cmd, {
    on_exit = function(_, exit_code)
      vim.api.nvim_win_close(win, true)
      if exit_code == 0 then
        callback()
      else
        vim.notify("Encryption/Decryption aborted or failed.", vim.log.levels.ERROR)
      end
    end,
  })

  -- Start in insert mode so the user can immediately type the passphrase
  vim.cmd("startinsert")
end

function M.encrypt(recipient)
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    vim.notify("Buffer has no file name to encrypt.", vim.log.levels.ERROR)
    return
  end

  local out_file = file .. ".age"
  -- Use -a for ASCII armor, making it easier to view in Neovim
  local cmd = { "age", "-a", "-o", out_file }

  if recipient then
    table.insert(cmd, "-r")
    table.insert(cmd, recipient)
  elseif M.config.public_key then
    table.insert(cmd, "-r")
    table.insert(cmd, M.config.public_key)
  else
    table.insert(cmd, "-p") -- Trigger passphrase mode
  end

  table.insert(cmd, file)

  run_in_float(cmd, function()
    vim.notify("Encrypted successfully to " .. out_file, vim.log.levels.INFO)
    -- Delete the original unencrypted buffer/file for safety
    vim.cmd("bdelete!")
    os.remove(file)
    vim.cmd("edit " .. out_file)
  end)
end

function M.decrypt()
  local file = vim.api.nvim_buf_get_name(0)
  if not file:match("%.age$") then
    vim.notify("Not an .age file", vim.log.levels.ERROR)
    return
  end

  local out_file = file:gsub("%.age$", "")
  local cmd = { "age", "-d", "-o", out_file }

  -- Apply identity file if it exists (for recipient decryption)
  if M.config.identity_file and vim.fn.filereadable(M.config.identity_file) == 1 then
    table.insert(cmd, "-i")
    table.insert(cmd, M.config.identity_file)
  end

  table.insert(cmd, file)

  run_in_float(cmd, function()
    vim.notify("Decrypted successfully to " .. out_file, vim.log.levels.INFO)
    vim.cmd("edit " .. out_file)
  end)
end

return M
