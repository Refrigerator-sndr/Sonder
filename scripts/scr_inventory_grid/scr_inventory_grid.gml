//создание инвентаря размерами _width на _height
//возвращает созданную сетку инвентаря
function inventoryCreate(_width, _height)
{
    var grid = ds_grid_create(_width, _height);
    ds_grid_clear(grid, noone); //инициализируем все ячейки значением 'noone' (пусто)
    return grid;
}



//уничтожение инвентаря
//возвращает true в случае успешного удаления и false, если указанный инвентарь не существует
function inventoryDestroy(_inventoryGrid)
{
    //структуры, хранившиеся в сетке, будут удалены автоматически
    if (ds_exists(_inventoryGrid, ds_type_grid))
	{
        ds_grid_destroy(_inventoryGrid); //просто уничтожаем саму сетку
		return true;
	}
	else
	{
		return false;
	}
}



//получаем размеры предмета в клетках (ячейках)
//возвращает структуру, описывающую размеры предмета или undefined, если указанного предмета не существует
function inventoryGetItemDimensions(_itemID)
{
    var itemData = getItemFromGlobalDatabase(_itemID); //ищем предмет в ItemDB
    if (itemData != undefined) //нашли предмет в ItemDB
	{
        return
		{
			w : itemData.Width,
			h : itemData.Height
		};
	}
	else //не нашли (предмета нет)
	{
		return undefined;
	}
}



//можем ли разместить предмет _itemID в инвентаре _inventoryGrid в ячейке с координатами (_cellX;_cellY)
//возвращает true, если можем разместить предмет в указанном месте и false, если нет
function inventoryCanPlace(_inventoryGrid, _itemID, _quantity, _cellX, _cellY)
{
	//находим размеры предмета в ячейках
    var dims = inventoryGetItemDimensions(_itemID);
	if (dims == undefined)
		return false;
		
	var itemW = dims.w;
	var itemH = dims.h;
    
	//размеры сетки в клетках
    var gridW = ds_grid_width(_inventoryGrid);
    var gridH = ds_grid_height(_inventoryGrid);
    
    //проверка выхода за границы сетки
    if (_cellX < 0 || _cellY < 0 || _cellX + itemW > gridW || _cellY + itemH > gridH)
        return false;
    
    //проверка, не заняты ли ячейки
    for (var x_ = _cellX; x_ < _cellX + itemW; ++x_)
        for (var y_ = _cellY; y_ < _cellY + itemH; ++y_)
            if (_inventoryGrid[# x_, y_] != noone) //если ячейка занята
                return false; //место занято
	
    return true; //место свободно
}



//добавляем в инвентарь _inventoryGrid предмет _itemID в количестве _quantity единиц в ячейку (_cellX;_cellY)
//возвращает true при успешном добавлении и false, если предмет нельзя разместить
function inventoryAddItemTo(_inventoryGrid, _itemID, _quantity, _cellX, _cellY)
{
	//если не можем разместить предмет в указанной позиции
	if (!inventoryCanPlace(_inventoryGrid, _itemID, _quantity, _cellX, _cellY))
        return false; //не удалось разместить предмет (размеры или коллизия с другими предметами)
    
	//получаем размеры предмета
	//не проверяем случай dims == undefined, потому что в inventoryCanPlace уже была проверка
    var dims = inventoryGetItemDimensions(_itemID);
    
    //создаем структуру для хранения данных предмета
    var itemToBePlaced =
	{
        itemID : _itemID,
        quantity : _quantity
    };
    
    //помещаем предмет в основную ячейку
    _inventoryGrid[# _cellX, _cellY] = itemToBePlaced;
    
    //помечаем остальные ячейки так, чтобы они ссылались на основную ячейку
    for (var x_ = _cellX; x_ < _cellX + dims.w; ++x_)
	{
        for (var y_ = _cellY; y_ < _cellY + dims.h; ++y_)
		{
            if (x_ == _cellX && y_ == _cellY)
				continue; //пропускаем левую верхнюю (основную) ячейку
            _inventoryGrid[# x_, y_] =
			{
				refX: _cellX,
				refY: _cellY
			}; 
        }
    }
    
    return true; //предмет успешно добавлен
}



//находим основную ячейку предмета по указанным координатам
//возвращает:
//undefined, если вышли за пределы сетки;
//noone, если ячейка пустая;
//структуру, содержащую координаты основной ячейки, если по указанным координатам есть предмет
function inventoryGetMainItemCell(_inventoryGrid, _cellX, _cellY)
{
	//находим размеры сетки в ячейках
	var gridW = ds_grid_width(_inventoryGrid);
    var gridH = ds_grid_height(_inventoryGrid);

	//проверяем, не вышли ли мы за пределы сетки
    if (_cellX < 0 || _cellY < 0 || _cellX >= gridW || _cellY >= gridH)
        return undefined;
	
	//смотрим содержимое ячейки
    var cell = _inventoryGrid[# _cellX, _cellY];

	//проверяем, есть ли что-то в ячейке
    if (cell == noone)
        return noone; //ячейка пуста
	
	var mainX_, mainY_;
    //проверяем, является ли содержимое ячейки ссылкой на основную ячейку (структурой с ключами "refX" и "refY")
    if (variable_struct_exists(cell, "refX") && variable_struct_exists(cell, "refY"))
	{
		//находим координаты основной ячейки через побочную ячейку
        mainX_ = cell.refX;
        mainY_ = cell.refY;
	}
	else
	{
		//содержимое - и есть основная ячейка
		mainX_ = _cellX;
		mainY_ = _cellY;
	}
	
	return
	{
		mainX: mainX_,
		mainY: mainY_
	}
}



//получаем предмет из инвентаря _inventoryGrid в ячейке (_cellX;_cellY)
//возвращает:
//undefined, если вышли за пределы сетки;
//noone, если ячейка пустая;
//основную ячейку предмета (структуру, содержащую поля itemID и quantity), если по указанным координатам есть предмет
function inventoryGetItemAtCell(_inventoryGrid, _cellX, _cellY)
{
	//ищем основную ячейку этого предмета
    var mainItemCellCoords = inventoryGetMainItemCell(_inventoryGrid, _cellX, _cellY);
	
	//если нажали на пустую ячейку или вышли за пределы сетки
	if (mainItemCellCoords == noone || mainItemCellCoords == undefined)
		return mainItemCellCoords;
	
	//нашли основную ячейку
	var mainX = mainItemCellCoords.mainX;
	var mainY = mainItemCellCoords.mainY;
	
	var item = _inventoryGrid[# mainX, mainY]; //находим сам предмет
	
	return item; //возвращаем предмет
}



//убираем из инвентаря _inventoryGrid предмет в ячейке (_cellX;_cellY)
//возвращает:
//false, если передали координаты пустой ячейки или вышли за пределы сетки;
//основную ячейку удаленного предмета, если предмет успешно удален
function inventoryRemoveItemAt(_inventoryGrid, _cellX, _cellY)
{
	//ищем основную ячейку этого предмета
    var mainItemCellCoords = inventoryGetMainItemCell(_inventoryGrid, _cellX, _cellY);
	
	//если нажали на пустую ячейку или вышли за пределы сетки
	if (mainItemCellCoords == noone || mainItemCellCoords == undefined)
		return false;
	
	//нашли основную ячейку
	var mainX = mainItemCellCoords.mainX;
	var mainY = mainItemCellCoords.mainY;
	
    var item = _inventoryGrid[# mainX, mainY]; //находим сам предмет
	
    var dims = inventoryGetItemDimensions(item.itemID); //получаем размеры предмета для очистки всех ячеек
    //очищаем все ячейки, занятые этим предметом (ставим noone)
    for (var x_ = mainX; x_ < mainX + dims.w; ++x_)
        for (var y_ = mainY; y_ < mainY + dims.h; ++y_)
			_inventoryGrid[# x_, y_] = noone;
    
    return item; //возвращаем данные удаленного предмета
}



//переводим экранные координаты (в пикселях) в координаты сетки (в ячейках)
//возвращает:
//undefined, если рассматриваемые координаты за пределами области сетки инвентаря;
//структуру, хранящую координаты ячейки, которым соответствуют экранные координаты, если координаты точки расположены внутри сетки
//(например, при наведении мыши на инвентарь мы получаем координаты той ячейки, над которой "висит" мышь)
function inventoryScreenToGridCoords(_inventoryGrid, _screenX, _screenY, _gridStartX, _gridStartY, _cellSize)
{
	//находим размеры сетки инвентаря (в ячейках)
    var gridW = ds_grid_width(_inventoryGrid);
    var gridH = ds_grid_height(_inventoryGrid);
    
	//находим размеры сетки инвентаря (в пикселях)
    var totalW = gridW * _cellSize;
    var totalH = gridH * _cellSize;
    
	//если рассматриваемые координаты за пределами области сетки инвентаря
    if (_screenX < _gridStartX || _screenX >= _gridStartX + totalW ||
        _screenY < _gridStartY || _screenY >= _gridStartY + totalH)
        return undefined;
	
	//вычисляем координаты в ячейках
	var cellX_ = floor((_screenX - _gridStartX) / _cellSize);
    var cellY_ = floor((_screenY - _gridStartY) / _cellSize);
	
    return { x_ : cellX_, y_ : cellY_ };
}