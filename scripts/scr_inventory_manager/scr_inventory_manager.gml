function inventoryManagerCreateSingle()
{
	//если менеджер уже есть, закрываем его
	if (instance_exists(obj_inventory_manager))
		return;
	
	//создаем менеджер
	instance_create_layer(0, 0, "UI", obj_inventory_manager); //слой UI
	//если менеджер создан, он обязательно должен обрабатывать как минимум инвентарь игрока
	obj_inventory_manager.invPlayer = obj_player.inventory;
	inv_draw = true;
}

function inventoryManagerCreateDouble(_invOther = noone)
{
	if (instance_exists(obj_inventory_manager))
		return;
	
	var invOther = noone;
	//если инвентарь, с которым будем взаимодействовать, передан как аргумент, то менеджер обрабатывает его
	if (_invOther != noone)
	{
		invOther = _invOther;
	}
	//иначе ищем ближайший сундук. если можем дотянуться до него (InteractionDistance), то менеджер обрабатывает его
	else
	{
		var chest = instance_nearest(obj_player.x, obj_player.y, obj_chest);
		if (chest != noone && point_distance(obj_player.x, obj_player.y, obj_chest.chest_x, obj_chest.chest_y) < InteractionDistance)
			invOther = chest.inventory; //инвентарь сундука, с которым взаимодействуем
	}
	//если invOther так и остался noone, то и не создаем менеджер
	if (invOther == noone)
		return;
	
	instance_create_layer(0, 0, "UI", obj_inventory_manager); //слой UI
	obj_inventory_manager.invPlayer = obj_player.inventory;
	obj_inventory_manager.invOther = invOther;
	inv_draw = true;
}

function inventoryManagerDestroy()
{
	if (instance_exists(obj_inventory_manager))
		instance_destroy(obj_inventory_manager);
		inv_draw = false;
}