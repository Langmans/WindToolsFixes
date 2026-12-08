-- Development dependencies only: the test tools, pinned. The addon itself is not a rock.
-- `luarocks install --only-deps windtoolsfixes-dev-1.rockspec` installs them (tests/setup-lua.ps1).
rockspec_format = "3.0"
package = "windtoolsfixes"
version = "dev-1"
source = { url = "git+https://github.com/Langmans/WindToolsFixes.git" }
description = { summary = "WindToolsFixes' test tooling", license = "MIT" }
dependencies = {
    "lua ~> 5.1",
    "busted == 2.2.0",
    "luacov == 0.17.0",
    "luacov-reporter-lcov == 0.2",
}
build = { type = "builtin", modules = {} }
