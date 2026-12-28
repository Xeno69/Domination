// by Longtime (optimized)
//#define __DEBUG__
//#include "..\x_setup.sqf"

// get all buildings with positions (for unit garrison later)
params ["_pos", "_radius", ["_blacklist", d_object_spawn_blacklist_common]];

if (_radius isEqualType objNull) then {
	_radius = -1;
};

private _buildingsArrayRaw = nearestObjects [_pos, ["Building", "House"], _radius, true];
if (_buildingsArrayRaw isEqualTo []) exitWith { [] };

// Cache default common blacklist as HashMap for O(1) lookups
private _blMap = nil;
if (_blacklist isEqualTo d_object_spawn_blacklist_common) then {
	if (isNil "d_bldg_blacklist_common_hm") then {
		d_bldg_blacklist_common_hm = createHashMap;
		{ d_bldg_blacklist_common_hm set [_x, true]; } forEach d_object_spawn_blacklist_common;
	};
	_blMap = d_bldg_blacklist_common_hm;
};

private _res = [];
{
	if ((_x buildingPos -1) isNotEqualTo []) then {
		private _mdl = (getModelInfo _x) # 0;
		private _mdlLower = toLowerANSI _mdl;
		if (_mdlLower find "dyke" == -1 && {_mdlLower find "container" == -1}) then {
			private _blocked = if (!isNil "_blMap") then {
				_mdl in _blMap
			} else {
				_mdl in _blacklist
			};
			if (!_blocked) then {
				_res pushBack _x;
			};
		};
	};
} forEach _buildingsArrayRaw;

_res
