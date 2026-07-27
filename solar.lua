local M = {}

local weather_model = require("weather_model")
local SOLAR_PROPERTY = "solar-power"
local LEGACY_DEFAULT_SOLAR_POWER = 100

local function ensure_state()
  storage.real_rain_solar = storage.real_rain_solar or {}
  for _, surface in pairs(game.surfaces) do
    if weather_model.is_weather_surface(surface) then
      storage.real_rain_solar[surface.index] = storage.real_rain_solar[surface.index] or { active = false }
    end
  end
end

local function get_solar_property(surface)
  if not (surface and surface.valid) then return nil end
  local ok, value = pcall(function()
    return surface.get_property(SOLAR_PROPERTY)
  end)
  if ok and type(value) == "number" then return value end
  return nil
end

local function set_solar_property(surface, value)
  if not (surface and surface.valid and type(value) == "number") then return false end
  local ok = pcall(function()
    surface.set_property(SOLAR_PROPERTY, value)
  end)
  return ok
end

local function reset_surface(surface)
  if not (surface and surface.valid) then return end
  local st = storage.real_rain_solar and storage.real_rain_solar[surface.index]
  if st and st.active then
    -- Old saves only stored `active`; 100 preserves their previous reset behaviour.
    local baseline = st.baseline
    if type(baseline) ~= "number" then baseline = LEGACY_DEFAULT_SOLAR_POWER end
    if set_solar_property(surface, baseline) then
      st.active = false
      st.baseline = nil
      st.applied_value = nil
    end
  end
end

function M.on_init()
  ensure_state()
end

function M.on_configuration_changed()
  ensure_state()
  for surface_index, st in pairs(storage.real_rain_solar or {}) do
    local surface = game.surfaces[surface_index]
    if surface and surface.valid and st.active then
      reset_surface(surface)
    elseif not surface then
      storage.real_rain_solar[surface_index] = nil
    end
  end
  for _, surface in pairs(game.surfaces) do
    if weather_model.is_weather_surface(surface) then
      storage.real_rain_solar[surface.index] = storage.real_rain_solar[surface.index] or { active = false }
    end
  end
end

function M.on_surface_deleted(surface_index)
  if storage.real_rain_solar then
    storage.real_rain_solar[surface_index] = nil
  end
end

function M.on_surface_reset(surface)
  if not (surface and surface.valid) then return end
  reset_surface(surface)
  M.on_surface_deleted(surface.index)
end

function M.sync_surface(surface, is_raining)
  if not weather_model.is_weather_surface(surface) then return end

  storage.real_rain_solar = storage.real_rain_solar or {}
  storage.real_rain_solar[surface.index] = storage.real_rain_solar[surface.index] or { active = false }

  local st = storage.real_rain_solar[surface.index]
  local multiplier = storage.cfg.solar_power_multiplier
  if multiplier < 0 then
    if st.active then reset_surface(surface) end
    return
  end

  if is_raining then
    if not st.active then
      st.baseline = get_solar_property(surface)
      if type(st.baseline) ~= "number" then return end
    end

    local target = st.baseline * multiplier / 100
    if not st.active or st.applied_value ~= target then
      if set_solar_property(surface, target) then
        st.active = true
        st.applied_value = target
      end
    end
  elseif st.active then
    reset_surface(surface)
  end
end

return M
