#! /bin/sh -e

. ./tup.sh

# Like glob, a lookup in a generated directory is allowed for its writer.
cat > Tupfile.lua << 'HERE'
tup.rule("echo artifact > %o", {"lib/generated"})
assert(tup.getmetadata("lib") == nil)
HERE
update
check_exist lib/generated
tup_dep_exist . lib 0 .

# A caught lookup failure in another Tupfile must not keep lib alive.
mkdir app
cat > app/Tupfile.lua << 'HERE'
assert(not pcall(tup.getmetadata, "../lib"))
assert(not pcall(tup.getmetadata, "../missing"))
HERE
update
tup_dep_no_exist . lib . app
tup_object_no_exist . missing

rm Tupfile.lua
update
check_not_exist lib
tup_object_no_exist . lib

eotup
