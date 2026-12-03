local cmd = function(dispatchers)
  local port = math.random(50000, 59999)
  local started = false

  local obj = vim.system({ "scilab-cli", "-lsp", tostring(port) }, {
    stdin = true,
    text = true,
    stdout = function(err)
      assert(not err, err)
      started = true
    end,
    stderr = function(err, data)
      assert(not err, err)
      vim.notify("Scilab LS stderr: " .. data, vim.log.levels.WARN)
    end
  })

  vim.wait(5000, function()
    -- give scilab 5 seconds to start
    return started or obj:is_closing()
  end)

  if started then
    -- wait some more time as the startup message isn't
    -- a reliable indication of language server startup
    vim.wait(100)
  end

  return vim.lsp.rpc.connect("127.0.0.1", port)(dispatchers)
end

return {
  cmd = cmd,
  filetypes = { "scilab" },
  root_markers = { ".git" },
}
