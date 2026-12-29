-- S.T.A.L.K.E.R. the Local Project
Schema.name = "S.T.A.L.K.E.R. the Local Project"
Schema.author = "Dentsonnes"
Schema.description = "A custom STALKER roleplay schema built on Helix."

ix.faction.LoadFromDir("schema/factions")

ix.util.Include("cl_schema.lua")
ix.util.Include("sv_schema.lua")
ix.util.Include("cl_hooks.lua")
ix.util.Include("sh_hooks.lua")
ix.util.Include("sv_hooks.lua")
ix.util.Include("meta/sh_character.lua")
ix.util.Include("meta/sh_player.lua")
