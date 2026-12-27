#! /bin/sh -e

. ./tup.sh

# The same directory supplies both an explicit file and parse-time data.
mkdir codec
cat > codec/Tupfile.lua << 'HERE'
tup.rule("echo library > %o", {"libcodec.a"})
tup.include("link.lua")
HERE
echo 'tup.addmetadata { ldflags = {"-lz"} }' > codec/link.lua
cat > Tupfile.lua << 'HERE'
local codec = tup.getmetadata("codec")
local flags = table.concat(codec.ldflags, " ")
tup.rule("codec/libcodec.a", "echo %f " .. flags .. " > %o", "result")
HERE

update
gitignore_good 'libcodec.a -lz' result

# Only the flag changes. The producer's command must stay clean.
echo 'tup.addmetadata { ldflags = {"-lm"} }' > codec/link.lua
update > .tup/log
gitignore_bad 'echo library' .tup/log
gitignore_good 'libcodec.a -lm' result

# Recreating the archive uses the existing rules and metadata.
rm codec/libcodec.a
update
check_exist codec/libcodec.a
gitignore_good 'libcodec.a -lm' result

# Script generation parses the same metadata in an in-memory database.
rm result codec/libcodec.a
rm -rf .tup
generate "$generate_script_name"
gitignore_good 'libcodec.a -lm' "$generate_script_name"

eotup
