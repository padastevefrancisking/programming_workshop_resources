extends CanvasLayer

@export var list_container : VBoxContainer
@export var row_template : PackedScene
@export var villagers_dir : String

func _ready() -> void:
	var villagers : Array[Villager]
	var dir = DirAccess.open(villagers_dir)
	
	if dir:
		dir.list_dir_begin()
		var file_name := dir.get_next()
		
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".tres"):
				var villager = ResourceLoader.load("%s/%s" % [villagers_dir, file_name])
				villagers.append(villager as Villager)
			file_name = dir.get_next()
	
	for villager in villagers:
		var row_element = row_template.instantiate()
		if row_element is RowInformation:
			var temp = row_element as RowInformation
			temp.display_data(villager)
			list_container.add_child(temp)
		
