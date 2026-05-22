local vv = {
  colo = {}, -- utilities related to colors
  math = {}, -- high-level mathematical operations
  nvim = {}, -- helpers for Neovim 0.11+
  seq = {},  -- operate across sequences/arrays
  tbl = {},  -- operate across tables/hashmaps
}

local ord = string.byte
local chr = string.char

local function hexdigit(b)
  if ord"0" <= b and b <= ord"9" then
    return b - ord"0"
  elseif ord"A" <= b and b <= ord"F" then
    return b - ord"A" + 10
  elseif ord"a" <= b and b <= ord"f" then
    return b - ord"a" + 10
  else
    error("digit not in range")
  end
end

function vv.tbl.up(acc, ...)
  local xs = {...}
  for i = 1,#xs do
    for k, v in pairs(xs[i]) do acc[k] = v; end
  end
  return acc
end

if type(unpack) == "function" then
  vv.splat = unpack          -- Nvim
elseif type(table) == "table" and type(table.unpack) == "function" then
  vv.splat = table.unpack    -- Lua
else
  local function _splatInner(t, i, j)
    if i <= j then return t[i], vv.splat(t, i + 1, j) end
  end
  function vv.splat(t, i, j) -- Pure Lua alternative
    i, j = vv.nonnil(i, 1), vv.nonnil(j, #t)
    return _splatInner(t, i, j)
  end
end

function vv.splatRepeat(n, x)
  if n >= 1 then return
    x, vv.splatRepeat(n - 1, x)
  end
end

local function _elemInner(x, xs, i, j)
  if i <= j then return x == xs[i] or _elemInner(x, xs, i + 1, j) end
  return false
end
function vv.elem(x, xs, i, j)
  i, j = vv.nonnil(i, 1), vv.nonnil(j, #xs)
  return _elemInner(x, xs, i, j)
end

function vv.seq.push(s, ...)
  local xs, n = {...}, #s
  for i = 1,#xs do s[n + i] = xs[i]; end
end
function vv.seq.pop(s, k)
  k = vv.nonnil(k, 1); if k > #s then k = #s; end
  local acc, n = {}, #s + 1
  for i = 1,k do acc[i] = s[n - i]; s[n - i] = nil; end
  return vv.splat(acc)
end
function vv.seq.cat(...)
  local ss, acc = {...}, {}
  for i = 1,#ss do vv.seq.push(acc, vv.splat(ss[i])) end
  return acc
end
function vv.seq.splat(...) return vv.splat(vv.seq.cat(...)) end
function vv.seq.flat(ss) return vv.seq.cat(vv.splat(ss)) end
function vv.seq.fold(f, z, xs)
  for i = 1,#xs do z = f(z, xs[i]) end
  return z
end
function vv.seq.mul(n, x) return vv.seq.cat(vv.splatRepeat(n, x)) end

vv.tbl.up(vv, {
  nonnil = function(x, y) if x == nil then return y end return x end,
  select = function(c, x, y) if c then return x else return y end end,
  branch = function(...)
    local xs, i = {...}, 1
    while i < #xs do
      if xs[i] then return xs[i + 1] end
      i = i + 2
    end
    if i <= #xs then return xs[i] end
    return nil
  end,
  method = function(x, k, ...) return vv.cur(x[k], x, ...) end,
  cur = function(f, ...)
    local xs = {...}
    return function(...) return f(vv.seq.splat(xs, {...})) end
  end,
  arg = function(...)
    local xs = {...}
    return function(f) return vv.cur(f, vv.splat(xs)) end
  end,
})

vv.seq.m = {
  pure = function(...) return {...} end,
  purify = function(f) return function(...) return {f(...)} end end,
  ap = function(f, xs, ...)
    local ys = {}
    if #{...} == 0 then
      if xs == nil then return f(); end
      for i = 1,#xs do ys[i] = f(xs[i]); end
    else
      for i = 1,#xs do ys[i] = vv.seq.m.ap(vv.cur(f, xs[i]), ...); end
    end
    return vv.seq.flat(ys)
  end,
  cur = function(f, ...) return vv.cur(vv.seq.m.ap, f, ...) end,
  arg = function(...)
    local xs = {...}
    return function(f) return vv.seq.m.cur(f, vv.splat(xs)) end
  end,
  fmap = function(f, ...) return vv.seq.m.ap(vv.seq.m.purify(f), ...) end,
  lift = function(f, ...) return vv.seq.m.cur(vv.seq.m.purify(f), ...) end,
}

vv.map = vv.seq.m.fmap  -- shorthand

function vv.nvim.set_indent(size, hard)
  if size < 0 then error("indent must be positive, or 0 for unchanged") end
  if size == 0 then vim.opt_local.et = not hard; return end
  vv.tbl.up(vim.opt_local, {ts=size, sts=size, sw=size, et=not hard})
end
function vv.nvim.show_opts(keys, loc)
  local o = vv.select(loc, vim.opt, vim.opt_local)
  local function f(k) return k.."="..vim.inspect(o[k]:get()) end
  local body = table.concat(vv.seq.m.fmap(f, keys), " ")
  print(vv.select(loc, "(setl) ", "(se) ")..body)
end
function vv.nvim.indent_bycount(hard)
  local size = vim.v.count
  vv.nvim.set_indent(size, hard)
  vv.nvim.show_opts({"ts", "sts", "sw", "et"}, true)
end

vv.tbl.up(vv.math, {
  lerp = function(x, ys)
    return (1 - x) * ys[1] + x * ys[2]
  end,
  cuberp = function(x, ys)
    local y1, y2, y3, y4 = vv.splat(ys)
    local a3 = 0.5 * (-1*y1 + 3*y2 - 3*y3 + y4)
    local a2 = 0.5 * ( 2*y1 - 5*y2 + 4*y3 - y4)
    local a1 = 0.5 * (-1*y1        + 1*y3)
    local a0 = y2
    return ((a3 * x + a2) * x + a1) * x + a0
  end,
})

vv.tbl.up(vv.colo, {
  hex = {
    dec = function(s)
      local hexds = vv.map(hexdigit, {ord(s, 1, string.len(s))})
      local rgb = vv.select(#hexds <= 4, {
        r = hexds[1] / 15.0,
        g = hexds[2] / 15.0,
        b = hexds[3] / 15.0,
      }, {
        r = (hexds[1] * 16 + hexds[2]) / 255.0,
        g = (hexds[3] * 16 + hexds[4]) / 255.0,
        b = (hexds[5] * 16 + hexds[6]) / 255.0,
      })
      if #hexds == 4 then
        rgb.a = hexds[4] / 15.0
      elseif #hexds == 8 then
        rgb.a = (hexds[7] * 16 + hexds[8]) / 255.0
      end
      return rgb
    end,
    enc = function(rgb)
      -- https://lomont.org/posts/2023/accuratecolorconversions/
      local r = math.min(math.floor(rgb.r * 256.0), 255)
      local g = math.min(math.floor(rgb.g * 256.0), 255)
      local b = math.min(math.floor(rgb.b * 256.0), 255)
      local s = string.format("%02X%02X%02X", r, g, b)
      if rgb.a ~= nil then
        return s .. string.format("%02X", math.round(rgb.a * 255.0))
      end
      return s
    end,
  },
  hexhash = {
    dec = function(s) return vv.colo.hex.dec(string.sub(s, 2)) end,
    enc = function(rgb) return "#" .. vv.colo.hex.enc(rgb) end,
    hsvlerp = function(t, hxs)
      local hsv1 = vv.colo.hsv.enc(vv.colo.hexhash.dec(hxs[1]))
      local hsv2 = vv.colo.hsv.enc(vv.colo.hexhash.dec(hxs[2]))
      local hsv = vv.colo.hsv.lerp(t, {hsv1, hsv2})
      return vv.colo.hexhash.enc(vv.colo.hsv.dec(hsv))
    end,
    hsvllerp = function(t, hxs)
      local hsv1 = vv.colo.hsv.enc(vv.colo.rgb.s2l(vv.colo.hexhash.dec(hxs[1])))
      local hsv2 = vv.colo.hsv.enc(vv.colo.rgb.s2l(vv.colo.hexhash.dec(hxs[2])))
      local hsv = vv.colo.hsv.lerp(t, {hsv1, hsv2})
      return vv.colo.hexhash.enc(vv.colo.rgb.l2s(vv.colo.hsv.dec(hsv)))
    end,
  },
  hex0x = {
    dec = function(s) return vv.colo.hex.dec(string.sub(s, 3)) end,
    enc = function(rgb) return "0x" .. vv.colo.hex.enc(rgb) end,
    hsvlerp = function(t, hxs)
      local hsv1 = vv.colo.hsv.enc(vv.colo.hex0x.dec(hxs[1]))
      local hsv2 = vv.colo.hsv.enc(vv.colo.hex0x.dec(hxs[2]))
      local hsv = vv.colo.hsv.lerp(t, {hsv1, hsv2})
      return vv.colo.hex0x.enc(vv.colo.hsv.dec(hsv))
    end,
    hsvllerp = function(t, hxs)
      local hsv1 = vv.colo.hsv.enc(vv.colo.rgb.s2l(vv.colo.hex0x.dec(hxs[1])))
      local hsv2 = vv.colo.hsv.enc(vv.colo.rgb.s2l(vv.colo.hex0x.dec(hxs[2])))
      local hsv = vv.colo.hsv.lerp(t, {hsv1, hsv2})
      return vv.colo.hex0x.enc(vv.colo.rgb.l2s(vv.colo.hsv.dec(hsv)))
    end,
  },
  chan = {
    s2l = function(c)
      if c <= 0.04045 then return c / 12.92 end
      return ((c + 0.055) / 1.055) ^ 2.4
    end,
    l2s = function(c)
      if c <= 0.0031308 then return c * 12.92 end
      return 1.055 * (c ^ (1.0 / 2.4)) - 0.055
    end,
  },
  rgb = {
    s2l = function(srgb) return {
      r = vv.colo.chan.s2l(srgb.r),
      g = vv.colo.chan.s2l(srgb.g),
      b = vv.colo.chan.s2l(srgb.b),
      a = srgb.a,
    } end,
    l2s = function(linrgb) return {
      r = vv.colo.chan.l2s(linrgb.r),
      g = vv.colo.chan.l2s(linrgb.g),
      b = vv.colo.chan.l2s(linrgb.b),
      a = linrgb.a,
    } end,
    lerp = function(x, rgbs)
      local rgb1, rgb2 = vv.splat(rgbs)
      local rgb_out = {
        r = vv.math.lerp(x, {rgb1.r, rgb2.r}),
        g = vv.math.lerp(x, {rgb1.g, rgb2.g}),
        b = vv.math.lerp(x, {rgb1.b, rgb2.b}),
      }
      local a1, a2 = rgb1.a, rgb2.a
      if a1 ~= nil or a2 ~= nil then
        rgb_out.a = vv.math.lerp(x, {vv.nonnil(a1, 1), vv.nonnil(a2, 1)})
      end
      return rgb_out
    end,
  },
  hsv = {
    enc = function(srgb)
      local value = math.max(srgb.r, srgb.g, srgb.b)
      local min = math.min(srgb.r, srgb.g, srgb.b)
      local chroma, hue = value - min, 0
      if chroma ~= 0 then
        if value == srgb.r then
          hue = (1 / 6.0) * (((srgb.g - srgb.b) / chroma) % 6)
        elseif value == srgb.g then
          hue = (1 / 6.0) * ((srgb.b - srgb.r) / chroma + 2)
        else
          hue = (1 / 6.0) * ((srgb.r - srgb.g) / chroma + 4)
        end
      end
      local sat = 0
      if value ~= 0 then sat = chroma / value; end
      return { h = hue, s = sat, v = value, a = srgb.a }
    end,
    dec = function(hsv)
      local hue, chroma = hsv.h, hsv.v * hsv.s
      local mid = chroma * (1 - math.abs((hue * 6) % 2 - 1))
      local min = hsv.v - chroma
      local c_r, c_g, c_b = vv.splat(vv.branch(
        0/6.0 <= hue and hue < 1/6.0, {chroma, mid, 0},
        1/6.0 <= hue and hue < 2/6.0, {mid, chroma, 0},
        2/6.0 <= hue and hue < 3/6.0, {0, chroma, mid},
        3/6.0 <= hue and hue < 4/6.0, {0, mid, chroma},
        4/6.0 <= hue and hue < 5/6.0, {mid, 0, chroma},
        true, {chroma, 0, mid}
      ))
      return { r = c_r + min, g = c_g + min, b = c_b + min, a = hsv.a }
    end,
    lerp = function(t, hsvs)
      local hsv1, hsv2 = vv.splat(hsvs)
      local h1, s1, v1, a1 = hsv1.h % 1.0, hsv1.s, hsv1.v, hsv1.a
      local h2, s2, v2, a2 = hsv2.h % 1.0, hsv2.s, hsv2.v, hsv2.a
      if     h2 - h1 >= 0.5 then h1 = h1 + 1.0
      elseif h1 - h2 >= 0.5 then h2 = h2 + 1.0
      end
      local c1, c2 = s1 * v1, s2 * v2
      local x1, x2 = h1 * c1, h2 * c2
      local v = vv.math.lerp(t, {v1, v2})
      local c = vv.math.lerp(t, {c1, c2})
      local x = vv.math.lerp(t, {x1, x2})
      local s = 0; if v ~= 0 then s = c / v end
      local h = 0; if c ~= 0 then h = (x / c) % 1.0 end
      local hsv = { h = h, s = s, v = v }
      if a1 ~= nil or a2 ~= nil then
        hsv.a = vv.math.lerp(t, {a1, a2})
      end
      return hsv
    end,
  },
})

return vv
