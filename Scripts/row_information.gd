extends VBoxContainer
class_name RowInformation

@export var name_label : Label
@export var profession_label : Label
@export var age_label : Label

func display_data(villager: Villager) -> void:
	print("%s %s %d" % [villager.name, villager.profession, villager.age])
	
	name_label.text = villager.name
	profession_label.text = villager.profession
	age_label.text = "%d" % villager.age
