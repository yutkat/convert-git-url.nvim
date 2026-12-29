local function convert(url)
	local host, path = url:match("^git@([%w._-]+):(%S+)$")
	if host then
		return "https://" .. host .. "/" .. path
	end

	host, path = url:match("^https://([%w._-]+)/(%S+)$")
	if host then
		return "git@" .. host .. ":" .. path
	end
end

return { convert = convert }
