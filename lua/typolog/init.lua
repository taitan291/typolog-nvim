local M = {}
local logs_path = vim.fn.stdpath("data") .. "/typolog/logs.jsonl"
local logs_cache = {}
local session_pid

local function time()
	local sec, usec = vim.uv.gettimeofday()
	local ms = math.floor(sec * 1000 + usec / 1000)
	return ms
end

function M.setup()
	require("typolog.command")
	local kns = vim.api.nvim_create_namespace("key_logger")
	local ens = vim.api.nvim_create_namespace("error_logger")
	local error_kinds = {
		emsg = true,
		lua_error = true,
		echoerr = true,
	}
	vim.fn.mkdir(vim.fn.stdpath("data") .. "/typolog/", "p")
	-- vim.fn.mkdir(vim.fn.stdpath("data") .. "/typolog/logs_zip/", "p")

	vim.on_key(function(key, typed)
		local readable = vim.fn.keytrans(typed ~= "" and typed or key)
		local mode = vim.api.nvim_get_mode()
		local log = { type = "key", t = time(), mode = mode.mode, key = readable }
		table.insert(logs_cache, vim.json.encode(log))
		if #logs_cache >= 50 then
			local text = table.concat(logs_cache, "\n") .. "\n"
			local f = io.open(logs_path, "a")
			f:write(text)
			f:close()
			logs_cache = {}
		end
	end, kns)

	vim.ui_attach(ens, { ext_messages = false }, function(event, kind, content)
		if event == "msg_show" and error_kinds[kind] then
			local chunks = {}
			for _, chunk in ipairs(content) do
				table.insert(chunks, chunk[2])
			end

			local log = { type = "error", t = time(), kind = kind, msg = table.concat(chunks) }
			table.insert(logs_cache, vim.json.encode(log))
		end
	end)
end

vim.api.nvim_create_autocmd("VimEnter", {
	callback = function()
		session_pid = time() .. vim.fn.getpid()
		local log = { type = "session_start", t = time(), session = session_pid }
		table.insert(logs_cache, vim.json.encode(log))
	end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function()
		local log = { type = "session_end", t = time(), session = session_pid }
		table.insert(logs_cache, vim.json.encode(log))
		local text = table.concat(logs_cache, "\n") .. "\n"
		local f = io.open(logs_path, "a")
		f:write(text)
		f:close()
	end,
})

return M
