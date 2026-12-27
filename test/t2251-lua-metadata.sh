#! /bin/sh -e

. ./tup.sh

# Metadata alone creates a parse dependency, even through nested lookups.
mkdir lib flags
cat > Tupfile.lua << 'HERE'
local lib = tup.getmetadata("lib")
assert(lib.name == "codec")
tup.rule("echo " .. lib.flag .. " > %o", {"result"})
HERE
cat > lib/Tupfile.lua << 'HERE'
tup.addmetadata { name = "codec" }
local flags = tup.getmetadata("../flags")
tup.addmetadata { flag = flags.flag }
tup.rule("echo generated > %o", {"archive"})
HERE
echo 'tup.addmetadata { flag = "one" }' > flags/Tupfile.lua

parse
tup_dep_exist . flags . lib
tup_dep_exist . lib 0 .
check_not_exist result lib/archive
update_partial result
gitignore_good one result
check_not_exist archive lib/archive
update
check_exist lib/archive

echo 'tup.addmetadata { flag = "two" }' > flags/Tupfile.lua
update
gitignore_good two result

# A read from a different Tup process with only the consumer out of date.
touch Tupfile.lua
update
gitignore_good two result

# Stop reading flags, then remove its publication.
echo 'tup.addmetadata { name = "codec", flag = "three" }' > lib/Tupfile.lua
update
gitignore_good three result
tup_dep_no_exist . flags . lib
echo '-- no metadata' > flags/Tupfile.lua
update
check_not_exist lib/archive

eotup
