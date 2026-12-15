local genv = getgenv()
genv.__lm_dump_n = 0
local function log(msg)
	print("[lm-dump] " .. tostring(msg))
end
pcall(makefolder, "luarmor_dumps")
local use_dir = false
pcall(function()
	if isfolder("luarmor_dumps") then
		use_dir = true
	end
end)
log("dir=" .. tostring(use_dir))
local function save(tag, src)
	if type(src) ~= "string" or #src < 500 then
		return
	end
	if string.find(src, "<!doctype", 1, true) or string.find(src, "<html", 1, true) then
		return
	end
	genv.__lm_dump_n = genv.__lm_dump_n + 1
	local name
	if use_dir then
		name = string.format("luarmor_dumps/%s_%03d_%d.lua", tag, genv.__lm_dump_n, #src)
	else
		name = string.format("lm_%s_%03d_%d.lua", tag, genv.__lm_dump_n, #src)
	end
	local ok, err = pcall(writefile, name, src)
	if ok then
		log("SAVED " .. name)
	else
		log("write fail " .. tostring(err))
	end
end
local old_ls = loadstring
genv.loadstring = function(s, n)
	if type(s) == "string" then
		save("ls", s)
	end
	return old_ls(s, n)
end
log("loadstring hooked")
if hookmetamethod and getnamecallmethod then
	local old
	old = hookmetamethod(game, "__namecall", function(self, ...)
		local m = getnamecallmethod()
		if m == "HttpGet" or m == "HttpGetAsync" then
			local body = old(self, ...)
			if type(body) == "string" then
				save("http", body)
			end
			return body
		end
		return old(self, ...)
	end)
	log("HttpGet hooked")
end
log("armed")
script_key = "IuZBDMoFClWCjkNYIlrndrKUGQlKYQVd"
getgenv().script_key = script_key
local ok, err = pcall(function()
	local src = game:HttpGet("https://api.luarmor.net/files/v4/loaders/fd267154028152fd90ab2efb59754bd0.lua")
	save("loader", src)
	local fn = old_ls(src)
	if fn then
		fn()
	end
end)
if ok then
	log("loader finished")
else
	log("loader err " .. tostring(err))
end
log("done count=" .. tostring(genv.__lm_dump_n))
