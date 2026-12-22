-- rex-ghq: pick a ghq repository and open a new tab with it as the working directory
--
-- Usage (init.lua), where <repo> is this repository's path:
--   package.path = "<repo>/lua/?/init.lua;" .. package.path
--   require("rex-ghq").setup{ key = "cmd+g" }

local M = {}

local MAX_ITEMS = 2000 -- the most items rex.ui.pick accepts

local defaults = {
  name = "ghq_open",
  title = "Open ghq Repository",
  key = nil,
  ghq = "ghq",
  flavor = "com.superlogical.terminal.shell",
}

local function lines(s)
  local result = {}
  for line in (s or ""):gmatch("[^\r\n]+") do
    table.insert(result, line)
  end
  return result
end

local function run(argv)
  local r, err = rex.exec(argv)
  if not r then
    return nil, err
  end
  if not r.ok then
    return nil, (r.stderr ~= "" and r.stderr) or ("exit " .. tostring(r.code))
  end
  return r.stdout
end

local function starts_with(s, prefix)
  return s:sub(1, #prefix) == prefix
end

-- Returns <host>/<org>/<repo> by stripping the ghq root from a full path
local function relative(path, roots)
  for _, root in ipairs(roots) do
    local prefix = root:gsub("/+$", "") .. "/"
    if starts_with(path, prefix) then
      return path:sub(#prefix + 1)
    end
  end
  return path
end

local function abbreviate_home(path)
  local home = os.getenv("HOME")
  if home and starts_with(path, home .. "/") then
    return "~" .. path:sub(#home + 1)
  end
  return path
end

-- The Rex server may not inherit the PATH that the shell's startup files set,
-- so it can miss ghq. In that case, ask the login shell where ghq is and
-- remember the answer.
local resolved_ghq

local function resolve_ghq(opts)
  if resolved_ghq then
    return resolved_ghq
  end
  if rex.exec({ opts.ghq, "root" }) then
    resolved_ghq = opts.ghq
    return resolved_ghq
  end
  local shell = os.getenv("SHELL") or "/bin/sh"
  local quoted = "'" .. opts.ghq:gsub("'", "'\\''") .. "'"
  local out = run({ shell, "-lc", "command -v " .. quoted })
  local path = out and lines(out)[1]
  if path and path:sub(1, 1) == "/" then
    resolved_ghq = path
    return resolved_ghq
  end
  return nil, opts.ghq .. ' not found. Set the full path with setup{ ghq = "/path/to/ghq" }'
end

local function list_items(opts)
  local ghq, err = resolve_ghq(opts)
  if not ghq then
    return nil, err
  end
  local out
  out, err = run({ ghq, "list", "--full-path" })
  if not out then
    return nil, "ghq list failed: " .. tostring(err)
  end
  local roots = lines(run({ ghq, "root", "--all" }))

  local items = {}
  for _, path in ipairs(lines(out)) do
    if #items >= MAX_ITEMS then
      rex.log("warn", "rex-ghq: too many repositories, showing the first " .. MAX_ITEMS)
      break
    end
    table.insert(items, {
      id = path,
      title = relative(path, roots),
      subtitle = abbreviate_home(path),
      icon = "folder",
    })
  end
  return items
end

function M.open(opts)
  local items, err = list_items(opts)
  if not items then
    error("rex-ghq: " .. tostring(err))
  end

  local dir, why, detail = rex.ui.pick({
    title = opts.title,
    placeholder = "Filter repositories",
    items = items,
  })
  if dir == nil then
    if why ~= "cancelled" then
      error("rex-ghq: picker failed: " .. tostring(why) .. " " .. tostring(detail))
    end
    return nil
  end

  return rex.session.new_window({
    layout = rex.layout.block({
      flavor = opts.flavor,
      options = { cwd = dir },
    }),
  })
end

function M.setup(user_opts)
  local opts = {}
  for k, v in pairs(defaults) do
    opts[k] = v
  end
  for k, v in pairs(user_opts or {}) do
    opts[k] = v
  end

  rex.action({
    name = opts.name,
    title = opts.title,
    category = "ghq",
    keywords = "ghq repository project cd",
    run = function()
      return M.open(opts)
    end,
  })

  if opts.key then
    rex.bind(opts.key, opts.name)
  end
end

return M
