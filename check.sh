#!/bin/bash
# Fails if README.md links a repo a visitor cannot open (private or gone).
# Then lists public source repos the README leaves out, for a human read: most are kept public
# only because an application or an open upstream PR links them, and are left off on purpose.
set -u
bad=0
for repo in $(grep -o 'github.com/abhaymettu/[A-Za-z0-9._-]*' README.md | sed 's#.*/##' | sort -u); do
  code=$(curl -s -o /dev/null -w '%{http_code}' -A profile-check "https://github.com/abhaymettu/$repo")
  if [ "$code" != 200 ]; then echo "not public ($code): $repo"; bad=1; fi
done
echo "--- public, not in README"
gh repo list abhaymettu --limit 2000 --visibility public --no-archived --source \
  --json name --jq '.[].name' \
| grep -v -x -F -f <(grep -o 'github.com/abhaymettu/[A-Za-z0-9._-]*' README.md | sed 's#.*/##'; echo abhaymettu)
exit $bad
