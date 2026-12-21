--- Preview HTML as rendered by headless Chrome (scripts/html-shot: a 1600x1800
--- screenshot), cached like yazi's own image previews.
local M = {}

function M:peek(job)
	local start, cache = os.clock(), ya.file_cache(job)
	if not cache then
		return
	end
	local ok, err = self:preload(job)
	if not ok or err then
		return ya.preview_widget(job, err)
	end
	ya.sleep(math.max(0, rt.preview.image_delay / 1000 + start - os.clock()))
	local _, err = ya.image_show(cache, job.area)
	ya.preview_widget(job, err)
end

function M:seek() end

function M:preload(job)
	local cache = ya.file_cache(job)
	if not cache or fs.cha(cache) then
		return true
	end
	local png = Url(cache .. ".png")
	local status, err = Command(os.getenv("HOME") .. "/.config/yazi/scripts/html-shot")
		:arg({ tostring(job.file.path), tostring(png) })
		:status()
	if not status or not status.success then
		fs.remove("file", png)
		return true, Err("html-shot could not render it: %s", err or status.code)
	end
	local ok, err = ya.image_precache(png, cache)
	fs.remove("file", png)
	return ok, err
end

function M:spot(job) require("file"):spot(job) end

return M
