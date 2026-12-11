local logs_path = vim.fn.stdpath("data") .. "/typolog/logs.jsonl"
-- local logs_zip_path = vim.fn.stdpath("data") .. "/typolog/logs.zip"

-- local function save()
--   if io.open(logs_buckup_path, "r") ~= nil then
--     io.open(logs_buckup_path, "r"):close()
--
--     os.remove()
--   end
--   vim.fn.filecopy(logs_path, logs_buckup_path)
--   local f = io.open(logs_path, "w")
--   f:write()
--   f:close()
--   vim.system(
--     { "python3", vim.api.nvim_get_runtime_file("python/save.py", false)[1] , logs_buckup_path, logs_zip_path },
--     { text = true },
--     function(obj)
--       vim.schedule(function()
--         print(obj.stdout)
--       end)
--     end
--   )
-- end

-- vim.api.nvim_create_user_command("SaveLogs", save, {})

vim.api.nvim_create_user_command("CountChar", function()
  local logs_buckup_path = vim.fn.stdpath("data") .. "/typolog/" .. os.time() .. "logs_backup.jsonl"
	local f = io.open(logs_buckup_path, "r")
	if f ~= nil then
		f:close()
		os.remove(logs_buckup_path)
	end
	vim.fn.filecopy(logs_path, logs_buckup_path)
	vim.system(
		{
			"python3",
			vim.api.nvim_get_runtime_file("python/count_char.py", false)[1],
			logs_buckup_path,
		},
		{ text = true },
		function(obj)
			os.remove(logs_buckup_path)

		  vim.schedule(function()
        if obj.code ~= 0 then
          vim.notify(obj.stderr, vim.log.levels.ERROR)
          return
        end
			  vim.notify(vim.trim(obj.stdout), vim.log.levels.INFO)
		  end)
    end)
end, {})
