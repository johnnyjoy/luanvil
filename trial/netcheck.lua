-- A mod for the check: fetch a page over https, say how it went, and stop the server.
core.request_http_api().fetch({ url = "https://content.luanti.org/", timeout = 20 }, function(answer)
	print("HTTPS " .. (answer.succeeded and answer.code == 200 and "ok" or "failed") .. ", code " .. answer.code)
	core.request_shutdown()
end)
