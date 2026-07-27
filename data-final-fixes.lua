-- Real Rain uses a tiny trigger marker to notice newly-created fires and let rain put them out.
-- This follows Factorio's trigger_created_entity path and keeps the runtime scanner light.
-- Append our marker without overwriting effects or changing unrelated fire prototypes.
local fires = data.raw.fire

local marker_effect = {
  type = "direct",
  action_delivery = {
    type = "instant",
    source_effects = {
      type = "create-entity",
      entity_name = "real-rain-fire-marker",
      ignore_collision_condition = true,
      trigger_created_entity = true
    }
  }
}

local function has_real_rain_marker(effect)
  if type(effect) ~= "table" then return false end
  if effect.type == "create-entity" and effect.entity_name == "real-rain-fire-marker" then return true end
  for _, value in pairs(effect) do
    if type(value) == "table" and has_real_rain_marker(value) then return true end
  end
  return false
end

local function append_effect(existing, effect)
  if not existing then return effect end
  if existing.type then return { existing, effect } end

  local merged = {}
  for key, value in pairs(existing) do
    merged[key] = value
  end
  merged[#merged + 1] = effect
  return merged
end

if fires then
  for _, entity in pairs(fires) do
    if not has_real_rain_marker(entity.created_effect) then
      entity.created_effect = append_effect(entity.created_effect, marker_effect)
    end
  end
end
