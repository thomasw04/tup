#! /bin/sh -e

. ./tup.sh

# An existing directory is a dependency even before it publishes anything.
mkdir app lib
cat > app/Tupfile.lua << 'HERE'
local lib = tup.getmetadata("../lib") or { flag = "fallback" }
tup.rule("echo " .. lib.flag .. " > %o", {"result"})
HERE
update
gitignore_good fallback app/result
tup_dep_exist . lib . app

echo 'tup.addmetadata { flag = "present" }' > lib/Tupfile.lua
update
gitignore_good present app/result

rm lib/Tupfile.lua
update
gitignore_good fallback app/result

rmdir lib
parse_fail_msg 'No such metadata directory'
mkdir lib
update

eotup
