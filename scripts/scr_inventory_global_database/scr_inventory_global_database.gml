function loadItemDefinitions()
{
	ini_open("items.ini");
	var i = 0;
	while (ini_section_exists(i))
	{
	    global.ItemDB[? i] =
		{
	        Name:			ini_read_string(i, "Name", "nameerror"),
	        Type:			ini_read_string(i, "Type", "typeerror"),
	        Width:			ini_read_real(i, "Width", 1),
	        Height:			ini_read_real(i, "Height", 1),
	        MaxStack:		ini_read_real(i, "MaxStack", 1),
	        Sprite:			asset_get_index(ini_read_string(i, "Sprite", "spItemError")),
			Description:	ini_read_string(i, "Description", "descrerror")
	    };
		++i;
	}
	ini_close();
}

function getItemFromGlobalDatabase(_itemID)
{
	if (ds_map_exists(global.ItemDB, _itemID))
		return global.ItemDB[? _itemID];
	return undefined;
}