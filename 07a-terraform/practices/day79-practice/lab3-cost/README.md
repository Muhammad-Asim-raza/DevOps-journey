# Infracost in a PR (concept lab)

1. Free account and API key: https://www.infracost.io
2. Local run:
     infracost auth login
     infracost breakdown --path ../../day78-practice/live/staging
3. Diff against main:
     infracost breakdown --path . --format json --out-file base.json
     (on the branch)
     infracost diff --path . --compare-to base.json
4. CI: store INFRACOST_API_KEY as a repository SECRET (it is a credential)
   and post the diff as a PR comment with the infracost/actions setup.
