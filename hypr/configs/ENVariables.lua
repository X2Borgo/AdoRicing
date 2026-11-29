---@diagnostic disable: undefined-global
---@type HL.API
local hl = hl
local ctx = rawget(_G, "ADO_HYPR") or { vars = {}, autostart = {}, loaded = {} }
_G.ADO_HYPR = ctx
local vars = ctx.vars
local function home()
  return os.getenv("HOME") or ""
end
local function require_once(module)
  if not ctx.loaded[module] then
    ctx.loaded[module] = true
    require(module)
  end
end

-- Converted from configs/ENVariables.conf
-- /* ---- 💫 https://github.com/LinuxBeginnings 💫 ---- */  #
-- Environment variables. See https://wiki.hyprland.org/Configuring/Environment-variables/
-- Set your defaults editor through ENV in ~/.config/hypr/UserConfigs/01-UserDefaults.conf
-- environment-variables
-- Current Version of JakooLit Dotfiles:
hl.env("DOTS_VERSION", "2.3.21")
-- ## Toolkit Backend Variables ###
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("CLUTTER_BACKEND", "wayland")
-- Run SDL2 applications on Wayland.
-- Remove or set to x11 if games that provide older versions of SDL cause compatibility issues
-- env = SDL_VIDEODRIVER,wayland
-- ## XDG Specifications ###
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
-- ## QT Variables ###
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
-- ## hyprland-qt-support ###
hl.env("QT_QUICK_CONTROLS_STYLE", "org.hyprland.style")
-- ## xwayland apps scale fix (useful if you are use monitor scaling) ###
-- Set same value if you use scaling in Monitors.conf
-- 1 is 100% 1.5 is 150%
-- see https://wiki.hyprland.org/Configuring/XWayland/
hl.env("GDK_SCALE", "1")
hl.env("QT_SCALE_FACTOR", "1")
-- Bibata-Modern-Ice-Cursor
-- NOTE! You must have the hyprcursor version to activate this.
-- https://wiki.hyprland.org/Hypr-Ecosystem/hyprcursor/
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("HYPRCURSOR_SIZE", "24")
-- ## firefox ###
hl.env("MOZ_ENABLE_WAYLAND", "1")
-- ## electron >28 apps (may help) ###
-- https://www.electronjs.org/docs/latest/api/environment-variables
-- ## Optional NVIDIA Wayland support ###
-- Detect the device without pinning a PCI address. Keep the desktop on the integrated
-- GPU on hybrid laptops; use `prime-run` for games and other GPU-heavy applications.
local function readable(path)
  local file = io.open(path, "r")
  if not file then return false end
  file:close()
  return true
end

local nvidia_present = readable("/dev/nvidia0")
if not nvidia_present then
  local probe = io.popen("lspci 2>/dev/null | grep -qi nvidia")
  if probe then
    local _, _, status = probe:close()
    nvidia_present = status == true or status == 0
  end
end

if nvidia_present then
  hl.env("LIBVA_DRIVER_NAME", "nvidia")
  hl.env("NVD_BACKEND", "direct")
  hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
end
hl.env("GSK_RENDERER", "ngl")
-- Do not set __GLX_VENDOR_LIBRARY_NAME globally: that can keep a hybrid laptop's
-- discrete GPU awake and drain battery. Use `prime-run <app>` for explicit offload.
-- ## additional ENV's for nvidia. Caution, activate with care ###
-- env = __GL_GSYNC_ALLOWED,1 #adaptive Vsync
-- env = __NV_PRIME_RENDER_OFFLOAD,1
-- env = __VK_LAYER_NV_optimus,NVIDIA_only
-- env = WLR_DRM_NO_ATOMIC,1
-- ## FOR VM and POSSIBLY NVIDIA ###
-- LIBGL_ALWAYS_SOFTWARE software mesa rendering
-- env = LIBGL_ALWAYS_SOFTWARE,1 # Warning. May cause hyprland to crash
-- env = WLR_RENDERER_ALLOW_SOFTWARE,1
-- ## nvidia firefox ###
-- check this post https://github.com/elFarto/nvidia-vaapi-driver#configuration
-- env = MOZ_DISABLE_RDD_SANDBOX,1
-- env = EGL_PLATFORM,wayland
-- ## Aquamarine Environment Variables (Hyprland > 0.45) ###
-- https://wiki.hyprland.org/Configuring/Environment-variables/#aquamarine-environment-variables----ref-httpsgithubcomhyprwmaquamarineblobmaindocsenvmd---
-- env = AQ_TRACE,1 # Enables more verbose logging.
-- env = AQ_DRM_DEVICES,/dev/dri/card1:/dev/dri/card0 # Set an explicit list of DRM devices (GPUs) to use. It’s a colon-separated list of paths, with the first being the primary. E.g. /dev/dri/card1:/dev/dri/card0
-- env = AQ_MGPU_NO_EXPLICIT,1 # Disables explicit syncing on mgpu buffers
-- env = AQ_NO_MODIFIERS,1 # Disables modifiers for DRM buffers
-- ### Hyprland Environment Variables ####
-- https://wiki.hyprland.org/Configuring/Environment-variables/#hyprland-environment-variables
-- env = HYPRLAND_TRACE,1 # Enables more verbose logging.
-- env = HYPRLAND_NO_RT,1 # Disables realtime priority setting by Hyprland.
-- env = HYPRLAND_NO_SD_NOTIFY,1 # If systemd, disables the 'sd_notify' calls.
-- env = HYPRLAND_NO_SD_VARS,1 # Disables management of variables in systemd and dbus activation environments.
return true
