local function debug_enabled()
  local s = settings and settings.startup and settings.startup["lo-ir3-molten-casts-debug-log"]
  return s and s.value == true
end

local function dbg(msg)
  if debug_enabled() then
    log("[lo_ir3_molten_casts:data] " .. msg)
  end
end

local recipes = {
  {
    name = "lo-cast-iron-plate",
    category = "lo-plate-casting",
    fluid = "molten-iron",
    fluid_amount = 10,
    result = "iron-plate",
    result_amount = 1,
    energy = 1,
    tint = {primary = {r = 0.85, g = 0.45, b = 0.2, a = 1.0}}
  },
  {
    name = "lo-cast-copper-plate",
    category = "lo-plate-casting",
    fluid = "molten-copper",
    fluid_amount = 10,
    result = "copper-plate",
    result_amount = 1,
    energy = 1,
    tint = {primary = {r = 1.0, g = 0.45, b = 0.15, a = 1.0}}
  },
  {
    name = "lo-cast-copper-cable",
    category = "lo-plate-casting",
    fluid = "molten-copper",
    fluid_amount = 5,
    result = "copper-cable",
    result_amount = 2,
    energy = 0.5,
    tint = {primary = {r = 1.0, g = 0.45, b = 0.15, a = 1.0}}
  },
  {
    name = "lo-cast-iron-gear-wheel",
    category = "lo-gear-wheel-casting",
    fluid = "molten-iron",
    fluid_amount = 20,
    result = "iron-gear-wheel",
    result_amount = 1,
    energy = 2,
    tint = {primary = {r = 0.85, g = 0.45, b = 0.2, a = 1.0}}
  },
  {
    name = "lo-cast-iron-stick",
    category = "lo-rod-casting",
    fluid = "molten-iron",
    fluid_amount = 5,
    result = "iron-stick",
    result_amount = 1,
    energy = 0.5,
    tint = {primary = {r = 0.85, g = 0.45, b = 0.2, a = 1.0}}
  }
}

if mods["space-age"] then
  local to_extend = {}
  for _, r in pairs(recipes) do
    to_extend[#to_extend + 1] = {
      type = "recipe",
      name = r.name,
      category = r.category,
      enabled = false,
      energy_required = r.energy,
      ingredients = {
        {type = "fluid", name = r.fluid, amount = r.fluid_amount}
      },
      results = {
        {type = "item", name = r.result, amount = r.result_amount}
      },
      main_product = r.result,
      allow_productivity = true,
      crafting_machine_tint = r.tint
    }
  end
  data:extend(to_extend)
  dbg("Space Age detected; registered " .. tostring(#to_extend) .. " molten casting recipes")

  local foundry = data.raw.technology["foundry"]
  if foundry and foundry.effects then
    for _, r in pairs(recipes) do
      foundry.effects[#foundry.effects + 1] = {type = "unlock-recipe", recipe = r.name}
      dbg("Added unlock " .. r.name .. " to technology foundry")
    end
  else
    dbg("Technology foundry not found; molten casting recipes were not unlocked")
  end
else
  dbg("Space Age not present; molten casting recipes are skipped")
end
