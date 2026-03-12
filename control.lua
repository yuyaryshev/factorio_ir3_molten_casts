local function debug_enabled()
  local s = settings and settings.startup and settings.startup["lo-ir3-molten-casts-debug-log"]
  return s and s.value == true
end

local function dbg(msg)
  if debug_enabled() then
    log("[lo_ir3_molten_casts:control] " .. msg)
  end
end

local function are_friends(force1, force2)
  return force1 == force2 or force1.get_friend(force2)
end

local cast_cycle = {
  ["lo-plate-cast"] = "lo-rod-cast",
  ["lo-molten-cast"] = "lo-rod-cast",
  ["lo-rod-cast"] = "lo-gear-wheel-cast",
  ["lo-gear-wheel-cast"] = "lo-plate-cast"
}

local function cycle_selected_cast(player)
  if not (player and player.valid and player.selected and player.selected.valid) then return end

  local selected = player.selected
  local selected_name = selected.name
  local new_name = cast_cycle[selected_name]
  if not new_name then return end
  if not are_friends(player.force, selected.force) then return end
  if not player.can_reach_entity(selected) then return end

  local health = selected.health
  local fluid_contents = {}
  if selected.fluidbox and #selected.fluidbox > 0 then
    for i = 1, #selected.fluidbox do
      fluid_contents[i] = selected.fluidbox[i]
    end
  end

  selected.clear_fluid_inside()
  local new = player.surface.create_entity({
    name = new_name,
    position = selected.position,
    direction = selected.direction,
    force = selected.force,
    player = nil,
    raise_built = false,
    create_build_effect_smoke = false,
    fast_replace = true,
    spill = false
  })

  if not (new and new.valid) then
    dbg("cast cycle failed: could not replace " .. selected_name .. " with " .. new_name)
    return
  end

  new.health = health
  for _, fluid in pairs(fluid_contents) do
    if fluid then
      new.insert_fluid(fluid)
    end
  end

  pcall(function()
    player.play_sound({path = "__lo_ir3_molten_casts__/sound/squeak.ogg"})
  end)
  dbg("cycled cast " .. selected_name .. " -> " .. new_name)
end

script.on_init(function()
  dbg("on_init")
end)

script.on_configuration_changed(function(cfg)
  local old_ver = "nil"
  local new_ver = "nil"
  if cfg and cfg.mod_changes and cfg.mod_changes["lo_ir3_molten_casts"] then
    local change = cfg.mod_changes["lo_ir3_molten_casts"]
    old_ver = tostring(change.old_version)
    new_ver = tostring(change.new_version)
  end
  dbg("on_configuration_changed old=" .. old_ver .. " new=" .. new_ver)
end)

script.on_event("lo-ir3-entity-adjustment", function(event)
  local player = game.get_player(event.player_index)
  cycle_selected_cast(player)
end)

script.on_event(defines.events.on_research_finished, function(event)
  if not debug_enabled() then return end
  if not event or not event.research then return end
  local name = event.research.name
  if name == "foundry" or name == "automation-2" then
    dbg("research finished: " .. name .. " force=" .. event.research.force.name)
  end
end)
