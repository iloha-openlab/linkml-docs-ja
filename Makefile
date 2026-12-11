# linkml-docs-ja — LinkML ドキュメント日本語訳のビルド
#
# 上流 docs/README.md の注意に従い、Sphinx は必ず `uv run` 経由で
# 上流 docs/Makefile を呼ぶ（linkml が import できないと
# docstring や CLI オプションがページから抜け落ちるため）。

LANGUAGE   ?= ja
UPSTREAM   := upstream
DOCS       := $(UPSTREAM)/docs
BUILDDIR   := $(CURDIR)/_build
LOCALES    := $(CURDIR)/locales
RUN        := uv run
PORT       ?= 8000

I18N_OPTS  := -D language=$(LANGUAGE) -D locale_dirs=$(LOCALES)

.PHONY: help init sync gettext update-po stat html serve check clean

help:
	@echo "make init       上流サブモジュールを浅く取得し、依存を入れる"
	@echo "make sync       依存を同期（uv sync）"
	@echo "make gettext    上流原文から .pot を生成"
	@echo "make update-po  .pot から locales/$(LANGUAGE) の .po を作成・更新"
	@echo "make stat       翻訳の進捗を表示"
	@echo "make html       日本語 HTML をビルド（_build/$(LANGUAGE)/html）"
	@echo "make serve      ビルド結果をローカルで表示（http://localhost:$(PORT)/）"
	@echo "make check      CLI オプション等が抜けていないか確認"
	@echo "make clean      ビルド成果物を削除"

init:
	git submodule update --init --depth 1 $(UPSTREAM)
	uv sync

sync:
	uv sync

gettext:
	$(RUN) $(MAKE) -C $(DOCS) gettext BUILDDIR=$(BUILDDIR)

update-po: gettext
	$(RUN) sphinx-intl update -p $(BUILDDIR)/gettext -l $(LANGUAGE) -d $(LOCALES)

stat:
	@# 未訳があると終了コード 1 を返すため無視する
	-@$(RUN) sphinx-intl stat -l $(LANGUAGE) -d $(LOCALES)

html:
	$(RUN) $(MAKE) -C $(DOCS) html \
		BUILDDIR=$(BUILDDIR)/$(LANGUAGE) \
		SPHINXOPTS="$(I18N_OPTS) $(SPHINXOPTS)"

serve:
	$(RUN) python -m http.server $(PORT) -d $(BUILDDIR)/$(LANGUAGE)/html

# 上流 README の「generator のページに CLI オプションが載っているか確認せよ」を自動化
check:
	@grep -q -- "mergeimports" $(BUILDDIR)/$(LANGUAGE)/html/generators/json-schema.html \
		&& echo "OK: CLI オプションが含まれています" \
		|| (echo "NG: CLI オプションがありません（uv run 経由でビルドしたか確認）"; exit 1)

clean:
	rm -rf $(BUILDDIR)
