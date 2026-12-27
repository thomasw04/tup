#! /bin/sh -e

. ./tup.sh

mkdir lib
cat > lib/helper.lua << 'HERE'
local flags = {"a"}
flags += "b"
tup.addmetadata { flags = flags }
flags[1] = "changed"
HERE
cat > lib/Tupfile.lua << 'HERE'
tup.include("helper.lua")
local t = { [42] = false, [false] = 3.25, [true] = "yes", msg = "hi\0there", i = math.maxinteger }
t.self = t
tup.addmetadata { data = t, alias = t, empty = {} }
t.msg = "changed"
HERE
cat > Tupfile.lua << 'HERE'
local a = tup.getmetadata("lib")
assert(a.data == a.alias and a.data.self == a.data)
assert(a.data[42] == false and a.data[false] == 3.25 and a.data[true] == "yes")
assert(a.data.i == math.maxinteger and math.type(a.data.i) == "integer")
assert(a.data.msg == "hi\0there" and next(a.empty) == nil)
assert(a.flags .. " c" == "a b c")
a.data.msg = "changed"
a.flags[1] = "changed"
local b = tup.getmetadata("./lib")
assert(b.flags[1] == "a" and b.data.msg == "hi\0there")
HERE
update
touch Tupfile.lua
update

# References to the publication root also work when it is a table key.
mkdir cycle
cat > cycle/Tupfile.lua << 'HERE'
local root = {}
root.self = root
root.lookup = { [root] = "root" }
tup.addmetadata(root)
HERE
cat >> Tupfile.lua << 'HERE'
local root = tup.getmetadata("cycle")
assert(root.self == root and root.lookup[root] == "root")
HERE
update

# Adding fields must keep existing root references intact. Ordinary nested
# tables shared across calls are copied at the time of each call.
cat >> cycle/Tupfile.lua << 'HERE'
tup.addmetadata {}
assert(not pcall(tup.addmetadata, {alias = function() end}))
local other = { alias = root.lookup }
other.self2 = other
tup.addmetadata(other)
HERE
cat >> Tupfile.lua << 'HERE'
assert(root.self2 == root and root.alias ~= root.lookup)
HERE
update

echo 'tup.addmetadata { flags = "again" }' >> lib/Tupfile.lua
parse_fail_msg 'Duplicate metadata field: flags'
echo 'tup.addmetadata { [1] = "x" }' > lib/Tupfile.lua
parse_fail_msg 'non-empty string'
echo 'tup.addmetadata { x = { f = function() end } }' > lib/Tupfile.lua
parse_fail_msg 'Unsupported type in Tupfile metadata'
echo 'tup.addmetadata { t = setmetatable({}, {}) }' > lib/Tupfile.lua
parse_fail_msg 'Unsupported metatable'
cat > lib/Tupfile.lua << 'HERE'
local mt = setmetatable({}, { __eq = function() return true end })
tup.addmetadata { t = setmetatable({}, mt) }
HERE
parse_fail_msg 'Unsupported metatable'

eotup
