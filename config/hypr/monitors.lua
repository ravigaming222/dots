-- Monitors. The rules below are for my laptop (HDMI 200Hz + USB-C 119Hz),
-- anything not listed falls back to the catch-all rule right here.
-- `hyprctl monitors` shows your output names.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- HDR/color management disabled: on NVIDIA 620 + Hyprland 0.57 it caused banding stripes
hl.config({ render = { cm_enabled = false } })
-- Hardware cursor didn't work on DP (DP hangs off the AMD GPU, rendering is on NVIDIA)
-- hl.config({ cursor = { no_hardware_cursors = true } })

-- Run a command and return its output
local function sh(cmd)
  local p = io.popen(cmd)
  if not p then return "" end
  local o = p:read("*a")
  p:close()
  return o
end

-- Read kernel parameters: video=eDP... means the built-in screen is disabled
local function cmdline_has(s)
  local f = io.open("/proc/cmdline", "r")
  if not f then return false end
  local c = f:read("*a")
  f:close()
  return c:find(s, 1, true) ~= nil
end

-- Find the actually connected connector of a type, e.g. "DP" or "eDP"
local function connected(kind)
  local out = sh("grep -l '^connected' /sys/class/drm/card*-" .. kind .. "-*/status 2>/dev/null")
  return out:match("card%d+%-(" .. kind .. "%-%d+)/status")
end

local edp_off = cmdline_has("video=eDP")
local dp  = connected("DP")   -- USB-C monitor (on the AMD GPU), e.g. "DP-1"
local edp = connected("eDP")  -- built-in screen, "eDP-1" or "eDP-2"

-- HDMI (NVIDIA)
hl.monitor({
  output = "HDMI-A-1",
  mode = "1920x1080@200",
  position = "0x0",
  scale = 1,
})

-- DP over USB-C (AMD). bitdepth = 8: in 10-bit (XB30) aquamarine 0.16
-- can't pass the frame from NVIDIA to AMD -> falls back to 1680x1050 and "zoomed in"
if dp then
  hl.monitor({
    output = dp,
    mode = "1920x1080@119",
    position = "1920x0",
    scale = 1,
    bitdepth = 8,
  })
  hl.workspace_rule({ workspace = "2", monitor = dp })
  hl.workspace_rule({ workspace = "4", monitor = dp })
end

-- Built-in screen
if edp_off then
  -- disable it under any name, even if the kernel already turned it off
  hl.monitor({ output = "eDP-1", disabled = true })
  hl.monitor({ output = "eDP-2", disabled = true })
elseif edp then
  hl.monitor({
    output = edp,
    mode = "preferred",
    position = "auto",
    scale = 1,
    bitdepth = 8,
  })
  hl.workspace_rule({ workspace = "8", monitor = edp })
  hl.workspace_rule({ workspace = "9", monitor = edp })
end

-- Workspaces on HDMI
hl.workspace_rule({ workspace = "1", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "3", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "5", monitor = "HDMI-A-1" })
