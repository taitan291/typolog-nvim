local M = {}
local logs_path = vim.fn.stdpath("data") .. "/typolog/logs.jsonl"
local logs_cache = {}
local session_pid

local default_config = {
  top_n = 5,
  commands = {
    stop_maps = {"<CR>","<C-m>","<C-j>","<NL>"},
    exec_maps = {"<Esc>","<C-[>","<C-c>"}
  }
}

M.config = vim.deepcopy(default_config)

local function time()
	local sec, usec = vim.uv.gettimeofday()
	local ms = math.floor(sec * 1000 + usec / 1000)
	return ms
end

function M.setup()
  M.config = vim.tbl_deep_extend("force", default_config, user_opts or {})
	local kns = vim.api.nvim_create_namespace("key_logger")
	local ens = vim.api.nvim_create_namespace("error_logger")
	local error_kinds = {
		emsg = true,
		lua_error = true,
		echoerr = true,
	}
	vim.fn.mkdir(vim.fn.stdpath("data") .. "/typolog/", "p")
	-- vim.fn.mkdir(vim.fn.stdpath("data") .. "/typolog/logs_zip/", "p")
	require("typolog.command")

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

	vim.ui_attach(ens, { ext_cmdline = true }, function(event, kind, content)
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

vim.api.nvim_create_autocmd("CmdlineLeave", {
  pattern = ":",
  callback = function()
    event = vim.v.event.abort
    if event then
      local log = { type = "cmd", t = time(), cmd = vim.fn.getcmdline(),isExec = event }
      table.insert(logs_cache, vim.json.encode(log))
    end

    vim.v.errmsg = ""

    vim.schedule(function()
      local success = (vim.v.errmsg == "")
        local log = { type = "cmd", t = time(), cmd = vim.fn.getcmdline(),isExec = event, isSuccess = success }
        table.insert(logs_cache, vim.json.encode(log))
    end)
  end,
})
return M
