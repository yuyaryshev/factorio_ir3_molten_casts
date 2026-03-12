local function layer(file, width, height, x, y, shift, draw_as_shadow, blend_mode)
  local l = {
    filename = "__lo_ir3_molten_casts__/graphics/entities/" .. file,
    width = width,
    height = height,
    x = x or 0,
    y = y or 0,
    frame_count = 1,
    line_length = 1,
    shift = shift or {0, 0},
    scale = 0.5
  }
  if draw_as_shadow then l.draw_as_shadow = true end
  if blend_mode then l.blend_mode = blend_mode end
  return l
end

local function anim_layer(file, frame_count, line_length, width, height, shift, apply_recipe_tint, blend_mode, animation_speed, frame_sequence)
  local l = {
    filename = "__lo_ir3_molten_casts__/graphics/entities/" .. file,
    frame_count = frame_count,
    line_length = line_length,
    width = width,
    height = height,
    shift = shift or {0, 0},
    scale = 0.5,
    animation_speed = animation_speed or 0.75
  }
  if apply_recipe_tint then l.apply_recipe_tint = apply_recipe_tint end
  if blend_mode then l.blend_mode = blend_mode end
  if frame_sequence then l.frame_sequence = frame_sequence end
  return l
end

local cast_sequence = {}
for i = 1, 5 do cast_sequence[#cast_sequence + 1] = 1 end
for i = 1, 30 do cast_sequence[#cast_sequence + 1] = (i >= 31) and i or 1 end
for i = 1, 15 do cast_sequence[#cast_sequence + 1] = 31 end
for i = 31, 60 do cast_sequence[#cast_sequence + 1] = (i >= 31) and i or 1 end

local metal_sequence = {}
for i = 1, 5 do metal_sequence[#metal_sequence + 1] = 1 end
for i = 1, 30 do metal_sequence[#metal_sequence + 1] = (i <= 41) and i or 1 end
for i = 1, 15 do metal_sequence[#metal_sequence + 1] = 31 end
for i = 31, 60 do metal_sequence[#metal_sequence + 1] = (i <= 41) and i or 1 end

local glow_sequence = {}
for i = 1, 5 do glow_sequence[#glow_sequence + 1] = 1 end
for i = 1, 30 do glow_sequence[#glow_sequence + 1] = i end
for i = 1, 15 do glow_sequence[#glow_sequence + 1] = 1 end
for i = 31, 60 do glow_sequence[#glow_sequence + 1] = 1 end

local base_animation = {
  layers = {
    layer("steel-cast-shadow.png", 128, 128, 0, 0, {0.25, 0.0}, true),
    layer("steel-cast-base.png", 64, 128, 0, 0, {0.0, 0.0})
  }
}

local casts = {
  { name = "lo-plate-cast", category = "lo-plate-casting", visual = "plate" },
  { name = "lo-molten-cast", category = "lo-plate-casting", visual = "plate" },
  { name = "lo-gear-wheel-cast", category = "lo-gear-wheel-casting", visual = "gear-wheel" },
  { name = "lo-rod-cast", category = "lo-rod-casting", visual = "rod" }
}

local out = {}
for _, c in pairs(casts) do
  out[#out + 1] = {
    type = "furnace",
    name = c.name,
    icon = "__lo_ir3_molten_casts__/graphics/icons/steel-cast.png",
    icon_size = 64,
    flags = {"placeable-neutral", "placeable-player", "player-creation", "not-upgradable"},
    minable = {mining_time = 0.2, result = "lo-steel-cast"},
    max_health = 350,
    corpse = "medium-remnants",
    dying_explosion = "medium-explosion",
    collision_box = {{-0.4, -0.4}, {0.4, 0.4}},
    selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
    fast_replaceable_group = "lo-cast",
    crafting_categories = {c.category},
    crafting_speed = 2,
    source_inventory_size = 0,
    result_inventory_size = 1,
    show_recipe_icon = false,
    energy_usage = "1W",
    energy_source = {type = "void"},
    fluid_boxes = {
      {
        production_type = "input",
        volume = 100,
        pipe_connections = {
          {flow_direction = "input", direction = defines.direction.north, position = {0, -0.35}}
        }
      }
    },
    impact_category = "metal",
    open_sound = {filename = "__base__/sound/machine-open.ogg", volume = 0.5},
    close_sound = {filename = "__base__/sound/machine-close.ogg", volume = 0.5},
    working_sound = {
      sound = {filename = "__lo_ir3_molten_casts__/sound/metal-hiss.ogg", volume = 0.75},
      max_sounds_per_type = 3,
      fade_in_ticks = 4,
      fade_out_ticks = 20
    },
    graphics_set = {
      animation = base_animation,
      working_visualisations = {
        {
          animation = anim_layer("steel-cast-" .. c.visual .. "-cast.png", 60, 10, 64, 96, {0, -0.25}, nil, nil, 0.75, cast_sequence),
          always_draw = true
        },
        {
          animation = anim_layer("steel-cast-" .. c.visual .. "-metal.png", 60, 10, 64, 96, {0, -0.25}, "primary", nil, 0.75, metal_sequence),
          always_draw = false,
          fadeout = true
        },
        {
          animation = anim_layer("steel-cast-" .. c.visual .. "-glow.png", 30, 10, 64, 96, {0, -0.25}, nil, "additive", 0.75, glow_sequence),
          always_draw = false,
          fadeout = true
        }
      }
    },
    match_animation_speed_to_activity = false,
    module_slots = 0,
    allowed_effects = {}
  }
end

data:extend(out)


