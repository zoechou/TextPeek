.PHONY: build app install uninstall reload render clean

app:            ## Build dist/TextPeek.app + zip
	scripts/build-app.sh

install: app    ## Install into ~/Applications and register the Quick Look extension
	rm -rf ~/Applications/TextPeek.app
	mkdir -p ~/Applications && cp -R dist/TextPeek.app ~/Applications/
	/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f -R ~/Applications/TextPeek.app
	pluginkit -a ~/Applications/TextPeek.app/Contents/PlugIns/TextPeekPreview.appex
	$(MAKE) reload

uninstall:
	-pluginkit -r ~/Applications/TextPeek.app/Contents/PlugIns/TextPeekPreview.appex
	rm -rf ~/Applications/TextPeek.app
	$(MAKE) reload

reload:         ## Reset Quick Look caches
	qlmanage -r >/dev/null; qlmanage -r cache >/dev/null

render:         ## make render FILE=samples/README.md  → opens the rendered HTML in a browser
	swift build -c release --product textpeek-render
	.build/release/textpeek-render $(FILE) /tmp/textpeek-preview.html && open /tmp/textpeek-preview.html

clean:
	rm -rf .build dist
