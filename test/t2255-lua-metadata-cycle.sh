#! /bin/sh -e

. ./tup.sh

# The back edge to a recursively parsed directory can be an ordinary input.
# Reject the cycle before committing any of its links.
mkdir a b
echo 'tup.getmetadata("a")' > Tupfile.lua
echo 'tup.addmetadata(tup.getmetadata("../b"))' > a/Tupfile.lua
echo 'tup.addmetadata { count = #tup.glob("../a/*.o") }' > b/Tupfile.lua
parse_fail_msg 'Circular dependency'

# Conversely, a rule can trigger a recursive metadata read. Preserve the
# original diagnostic even with the rule arguments on the Lua stack.
echo 'tup.rule("a/output", "cat %f > %o", "result")' > Tupfile.lua
echo 'tup.getmetadata("..")' > a/Tupfile.lua
echo 'tup.addmetadata {}' > b/Tupfile.lua
parse_fail_msg 'Circular dependency'

echo 'tup.rule("echo ok > %o", {"output"})' > a/Tupfile.lua
update
gitignore_good ok result

eotup
