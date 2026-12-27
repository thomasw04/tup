#! /bin/sh -e

. ./tup.sh

mkdir lib
# A caught Lua error cannot make a partially parsed directory valid.
echo 'pcall(tup.getmetadata, "lib")' > Tupfile.lua
cat > lib/Tupfile.lua << 'HERE'
tup.rule("echo partial > %o", {"partial"})
tup.addmetadata { a = 1 }
error("failed recursively")
HERE
parse_fail_msg 'failed recursively'
tup_object_no_exist lib partial

echo 'tup.getmetadata("lib")' > Tupfile.lua
echo 'tup.addmetadata { a = 1 }' > lib/Tupfile.lua
update
echo 'tup.addmetadata { a = 2 }; error("failed after add")' > lib/Tupfile.lua
parse_fail_msg 'failed after add'
echo 'tup.getmetadata("..")' > lib/Tupfile.lua
parse_fail_msg 'Circular dependency'
echo 'tup.getmetadata(".")' > lib/Tupfile.lua
parse_fail_msg 'Circular dependency'
echo 'pcall(tup.getmetadata, ".")' > lib/Tupfile.lua
parse_fail_msg 'Circular dependency'
echo 'tup.getmetadata("nonexistent")' > lib/Tupfile.lua
parse_fail_msg 'No such metadata directory'
echo 'tup.addmetadata {}' > lib/Tupfile.lua
echo 'assert(next(tup.getmetadata("lib")) == nil)' > Tupfile.lua
update
# A missing publication returns one nil value. Callers can require it.
echo 'assert(tup.getmetadata("lib"), "metadata required")' > Tupfile.lua
echo '-- no metadata' > lib/Tupfile.lua
parse_fail_msg 'metadata required'
cat > Tupfile.lua << 'HERE'
assert(select("#", tup.getmetadata("lib")) == 1)
assert(tup.getmetadata("lib") == nil)
assert(not pcall(tup.getmetadata, "nonexistent"))
assert(not pcall(tup.getmetadata, 123))
HERE
update
tup_object_no_exist . nonexistent

eotup
