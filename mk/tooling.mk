# Report and console tooling: Python scripts under scripts/, stdlib only, no mix.
# The CI treats this file like those scripts (their Python tests), not like the
# Makefile, which defines the CI itself. A target that compiles or tests Elixir
# does not belong here.

.PHONY: dup.report dup.test seo.snapshot seo.snapshot.all seo.compare seo.console seo.indexnow seo.sitemap.submit seo.test analytics.setup analytics.report analytics.test

seo.snapshot: ## Save the public pages that matter for search (BASE=http://localhost:4003 OUT=tmp/seo/before)
	python3 scripts/seo_compare.py snapshot --base $(or $(BASE),http://localhost:4003) --out $(or $(OUT),tmp/seo/before)

seo.snapshot.all: ## Save every page the sitemap lists (BASE=http://localhost:4003 OUT=tmp/seo/before; RESUME=1 keeps what OUT holds)
	python3 scripts/seo_compare.py snapshot --from-sitemap $(if $(RESUME),--resume) --base $(or $(BASE),http://localhost:4003) --out $(or $(OUT),tmp/seo/before)

seo.compare: ## Fail if a public page lost text or changed any SEO tag (BEFORE=tmp/seo/before AFTER=tmp/seo/after)
	python3 scripts/seo_compare.py compare $(or $(BEFORE),tmp/seo/before) $(or $(AFTER),tmp/seo/after)

seo.console: ## Read a webmaster console into reports/seo/<UTC stamp>-<source>.{md,json} (SOURCE=bing|google INSPECT=40)
	python3 scripts/seo_console.py $(or $(SOURCE),bing) --inspect $(or $(INSPECT),40)

seo.indexnow: ## Announce every sitemap URL to IndexNow, after a change that moves no page's date (ARGS=--dry-run)
	python3 scripts/seo_indexnow.py $(ARGS)

seo.sitemap.submit: ## Ask Google and Bing to read the sitemap again (needs GOOGLE_SERVICE_ACCOUNT_FILE or BING_WEBMASTER_API_KEY; make deploy runs it after the rollout)
	python3 scripts/seo_sitemap_submit.py

seo.test: ## Run the SEO tooling tests (no network)
	python3 -m unittest discover -s scripts -t scripts -p 'test_seo*.py'

analytics.setup: ## Register in GA4 the dimensions, metrics and key events the site sends (APPLY=1 writes; needs GOOGLE_SERVICE_ACCOUNT_FILE + GA_PROPERTY_ID)
	cd scripts && python3 analytics_console.py setup $(if $(APPLY),--apply)

analytics.report: ## Read GA4 visits, sources, sign-up funnel and feature use into reports/analytics/<UTC stamp>.{md,json} (DAYS=28)
	cd scripts && python3 analytics_console.py report --days $(or $(DAYS),28)

analytics.test: ## Run the GA4 read-back tests (no network)
	python3 -m unittest discover -s scripts -t scripts -p 'test_analytics*.py'

dup.report: ## Measure duplication (ExDNA, jscpd, helper census, plan markers) into reports/duplication/<UTC stamp>.{json,md}, compared with the previous run (BASELINE=path.json)
	python3 scripts/duplication_report.py $(if $(BASELINE),--baseline $(BASELINE))

dup.test: ## Run the duplication report's tests (no mix, no network)
	python3 -m unittest discover -s scripts -t scripts -p 'test_duplication*.py'
