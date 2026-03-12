local function debug_enabled()
  local s = settings and settings.startup and settings.startup["lo-ir3-molten-casts-debug-log"]
  return s and s.value == true
end

local function dbg(msg)
  if debug_enabled() then
    log("[lo_ir3_molten_casts:data] " .. msg)
  end
end

data:extend({
  {
    type = "recipe",
    name = "lo-steel-cast",
    enabled = false,
    ingredients = {
      {type = "item", name = "steel-plate", amount = 8},
      {type = "item", name = "iron-gear-wheel", amount = 4},
      {type = "item", name = "pipe", amount = 2}
    },
    results = {{type = "item", name = "lo-steel-cast", amount = 1}}
  }
})

dbg("Registered machine recipe: lo-steel-cast")

local automation_2 = data.raw.technology["automation-2"]
if automation_2 and automation_2.effects then
  automation_2.effects[#automation_2.effects + 1] = {type = "unlock-recipe", recipe = "lo-steel-cast"}
  dbg("Added unlock lo-steel-cast to technology automation-2")
else
  dbg("Technology automation-2 not found; machine recipe unlock was not added")
end
