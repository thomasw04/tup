#! /bin/sh -e

. ./tup.sh

mkdir lib debug release
echo 'CONFIG_OPT=debug' > debug/tup.config
echo 'CONFIG_OPT=release' > release/tup.config
echo 'tup.addmetadata { opt = tup.getconfig("OPT") }' > lib/Tupfile.lua
cat > Tupfile.lua << 'HERE'
local lib = tup.getmetadata("lib") or { opt = "empty" }
tup.rule("echo " .. lib.opt .. " > %o", {"out"})
HERE
update
gitignore_good debug debug/out
gitignore_good release release/out

echo 'CONFIG_OPT=changed' > debug/tup.config
update
gitignore_good changed debug/out
gitignore_good release release/out

# Switching parsers must clear each variant's previous publication.
mv lib/Tupfile.lua lib/saved.lua
touch lib/Tupfile
update
gitignore_good empty debug/out
gitignore_good empty release/out

rm lib/Tupfile
mv lib/saved.lua lib/Tupfile.lua
update
gitignore_good changed debug/out
gitignore_good release release/out

echo 'tup.getmetadata("../release/lib")' >> Tupfile.lua
parse_fail_msg 'another variant'

eotup
