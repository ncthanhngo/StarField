class_name WorldCommand
extends RefCounted
## Every change to the farm's soil goes through here: one checked entry point, so a host can
## apply the same command for a visiting player (multiplayer) and a command that no longer
## fits the world (tilled twice, watered twice) changes nothing.
## A command is {"op": String, "cell": Vector2i, ...}; `apply` returns whether it changed the
## world and then emits `Farm.world_command` for whoever mirrors the world (the network later).

const OPS: Array[String] = ["till", "water", "plant", "cut_weed", "harvest", "fertilize", "uproot"]


## Whether `cmd` would change the world now.
static func can_apply(farm: Farm, cmd: Dictionary) -> bool:
	var cell: Vector2i = cmd.get("cell", Vector2i.ZERO)
	match cmd.get("op", ""):
		"till":
			return farm.can_till(cell)
		"water":
			return farm.plots.has(cell) and not farm.plots[cell].watered
		"plant":
			var crop: String = cmd.get("crop", "")
			return farm.plots.has(cell) and farm.plots[cell].crop == "" and ItemDB.CROPS.has(crop) \
				and (farm.greenhouse_beds.has(cell) or ItemDB.in_season(crop, GameTime.season()))
		"cut_weed":
			return farm.weeds.has(cell)
		"harvest":
			return farm.plots.has(cell) and farm.is_ripe(cell)
		"uproot": # pull a crop up with the hoe to free the soil
			return farm.plots.has(cell) and farm.plots[cell].crop != ""
		"fertilize": # guano on a growing crop ("days": how much it grows at once)
			return farm.plots.has(cell) and farm.plots[cell].crop != "" and not farm.is_ripe(cell) and cmd.get("days", 0) > 0
	return false


## Applies `cmd` for the player on this machine. A visitor may only do what the host allows
## (Visit.allows); `for_guest` is the host applying a visitor's command: the world changes,
## but what it yields (fiber, the crop) went to the visitor on their own machine.
static func apply(farm: Farm, cmd: Dictionary, for_guest := false) -> bool:
	if not for_guest and not Visit.allows(cmd.get("op", "")):
		GameState.notify(Visit.refusal())
		return false
	if not can_apply(farm, cmd):
		return false
	var cell: Vector2i = cmd.cell
	match cmd.op:
		"till":
			farm.till(cell)
		"water":
			farm.water_cell(cell)
		"plant":
			farm.plant(cell, cmd.crop)
			farm.plots[cell].idle = 0
		"cut_weed":
			if for_guest:
				farm.clear_weed(cell)
			else:
				farm.cut_weed(cell)
		"fertilize":
			var p: Dictionary = farm.plots[cell]
			p.growth = mini(p.growth + int(cmd.days), ItemDB.CROPS[p.crop].days)
			farm._refresh_plot(cell)
		"uproot":
			farm.uproot(cell)
			farm.fx.leaves(farm.cell_center(cell))
		"harvest" when for_guest:
			farm.take_crop(cell)
		"harvest":
			var crop: String = farm.plots[cell].crop
			var growth: int = farm.plots[cell].growth
			farm.harvest(cell)
			if farm.plots[cell].crop == crop and farm.plots[cell].growth == growth:
				return false # the bag was full: nothing picked
	farm.world_command.emit(cmd)
	return true
