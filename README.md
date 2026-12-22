# rex-ghq

English | [日本語](README.ja.md)

A plugin for [Rex](https://www.superlogical.com/rex), the terminal by Superlogical: pick a repository managed by [ghq](https://github.com/x-motemen/ghq) from Rex's palette, and a new tab opens with it as the working directory.

Open **Open ghq Repository** from the command palette (or the key you bind), type to filter the repositories, and press Enter. The tab opens in the current session. Press Esc to cancel.

## Requirements

- Rex with [custom UI support](https://www.superlogical.com/rex/docs/customize/custom-ui)
- ghq on the machine that runs the Rex server

The Rex server may not have the `PATH` that your shell's startup files set, so it may not find ghq on its own. rex-ghq then asks your login shell (`$SHELL -lc 'command -v ghq'`) where ghq is. If that fails too, set its full path with the `ghq` option.

## Installation

The plugin is a Lua module, `lua/rex-ghq/init.lua`, with a `setup` function.

### Amber

With [Amber](https://github.com/rawnly/amber), add it to your plugins and run `amber install`:

```lua
amber.setup({
  plugins = {
    { "p-chan/rex-ghq", opts = { key = "cmd+g" } },
  },
})
```

### rexd

With [rexd](https://github.com/tornikegomareli/rexd):

```sh
rexd install p-chan/rex-ghq
```

### Manually

Clone the repository, for example with `ghq get p-chan/rex-ghq`, and add the following to `~/.config/rex/init.lua`, replacing the path with where you cloned it:

```lua
local dir = os.getenv("HOME") .. "/ghq/github.com/p-chan/rex-ghq"
package.path = dir .. "/lua/?/init.lua;" .. package.path

require("rex-ghq").setup({
  key = "cmd+g",
})
```

Then run `rex config reload`.

## Options

| Option | Default | Description |
|---|---|---|
| `key` | none | A key to bind to the action, such as `"cmd+g"` |
| `name` | `"ghq_open"` | The name of the action |
| `title` | `"Open ghq Repository"` | The title shown in the palette and the picker |
| `ghq` | `"ghq"` | The ghq command, or its full path |
| `flavor` | `"com.superlogical.terminal.shell"` | The block flavor of the new tab |

You can also bind the action yourself:

```lua
rex.bind("cmd+g", "ghq_open")
```

## Development

The formatter ([StyLua](https://github.com/JohnnyMorganz/StyLua)) and the linter ([selene](https://github.com/Kampfkarren/selene)) are managed with [mise](https://mise.jdx.dev), at the versions pinned in `mise.toml`. CI runs the same checks.

```sh
mise install           # Install StyLua and selene
mise run format        # Format the Lua files
mise run format:check  # Check that the Lua files are formatted
mise run lint          # Lint the Lua files
```

selene knows the `rex` global from `rex.yml`, which lists the functions this plugin calls with their arguments. Before calling another one, add it there, following the [Rex Lua API reference](https://www.superlogical.com/rex/docs/reference/lua).

## License

[MIT](LICENSE)
