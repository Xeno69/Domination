// by Xenoa
//#define __DEBUG__
#include "..\x_setup.sqf"

params ["_vec", "_grp", ["_nocargo", false]];

__TRACE_1("","typeOf _vec")

_grp createVehicleCrew _vec;
private _crew = crew _vec;
__TRACE_1("","_crew")
if (count _crew > 0) then {
	private _isAir = _vec isKindOf "Air";
	private _isStatic = _vec isKindOf "StaticWeapon";
	private _isUAV = unitIsUAV _vec;
	private _nightorfog = call d_fnc_nightfograin;

	// Air vehicle crews / pilots keep their original untouched skill profile
	private _airSkillArr = [];
	private _airSubskill = 0.1;
	if (_isAir) then {
		_airSkillArr = [[0.1,0.05], [0.2,0.1], [0.4,0.2], [0.6,0.3], [0.65,0.3]] select d_EnemySkill;
		_airSubskill = if (diag_fps > 25) then {
			0.1 + (random 0.1)
		} else {
			0.12 + (random 0.04)
		};
	};

	private _addus = [];
	if (!_nocargo && {(call d_fnc_PlayersNumber) < 25}) then {
		private _ran =
#ifdef __IFA3__
			random 100 > 80;
#else
			random 100 > 59;
#endif
		if (_ran && {_vec isKindOf "Wheeled_APC" || {_vec isKindOf "Wheeled_APC_F" || {_vec isKindOf "Tracked_APC" || {_vec isKindOf "APC_Tracked_01_base_F" || {_vec isKindOf "APC_Tracked_02_base_F" || {_vec isKindOf "APC_Tracked_03_base_F" || {_vec isKindOf "SPE_WheeledTracked_APC_base"}}}}}}}) then {
			private _counter = _vec emptyPositions "cargo";
			__TRACE_2("","typeOf _vec","_counter")
			if (_counter > 0) then {
				_counter = (ceil (random _counter)) min 4;
				if (_counter > 0) then {
					private _munits = ["allmen", side _grp] call d_fnc_getunitlistm;
					__TRACE_1("","_munits")
					if (_munits isNotEqualTo []) then {
						private _pos = getPos _vec;
						for "_i" from 1 to _counter do {
							private _one_unit = _grp createUnit [selectRandom _munits, _grp, [], 0, "CARGO"];
							//[_one_unit] joinSilent _grp;
							_one_unit call d_fnc_removenvgoggles_fak;
							//_one_unit enableStamina false;
							//_one_unit enableFatigue false;
							_one_unit disableAI "RADIOPROTOCOL";
							[_one_unit, 0, _nightorfog] call d_fnc_setaiskill;
#ifdef __TT__
							[_one_unit, 0] call d_fnc_setekmode;
#endif
							if (d_with_ai && {d_with_ranked}) then {
								[_one_unit, 4] call d_fnc_setekmode;
							};
							if (d_with_dynsim == 0) then {
								[_one_unit, 20] spawn d_fnc_enabledynsim;
							};
							if (d_doairagdoll == 1) then {
								_one_unit addEventHandler ["HandleDamage", {call d_fnc_airagdoll}];
							};
#ifdef __GROUPDEBUG__
							// does not subtract if a unit dies!
							if (side _grp == d_side_enemy) then {
								d_infunitswithoutleader = d_infunitswithoutleader + 1;
							};
#endif
							_addus pushBack _one_unit;
						};
					};
				};
			};
		};
	};
	
	private _dopers = d_ai_persistent_corpses == 0 && {isServer || {!hasInterface}};

	{
		_x call d_fnc_removenvgoggles_fak;
#ifdef __TT__
		[_x, 0] call d_fnc_setekmode;
#endif
		if (d_with_ai && {d_with_ranked}) then {
			[_x, 4] call d_fnc_setekmode;
		};
		if (_isAir) then {
			_x setUnitAbility ((_airSkillArr # 0) + (random (_airSkillArr # 1)));
			_x setSkill ["aimingAccuracy", _airSubskill];
			_x setSkill ["spotTime", 0.4 + _airSubskill];
			if (_isUAV) then {
				_x setSkill ["spotDistance", 1];
			};
		} else {
			[_x, [1, 2] select _isStatic, _nightorfog, _isUAV] call d_fnc_setaiskill;
			if (_isUAV) then {
				_x setSkill ["spotDistance", 1];
			};
		};
		//_x enableStamina false;
		//_x enableFatigue false;
		_x disableAI "RADIOPROTOCOL";
		if (_dopers) then {
			removeFromRemainsCollector [_x];
		};
	} forEach _crew;
	
	if (_addus isNotEqualTo []) then {
		_crew append _addus;
	};
	if !(isNull (driver _vec)) then {(driver _vec) setRank "LIEUTENANT"};
	if !(isNull (gunner _vec)) then {(gunner _vec) setRank "SERGEANT"};
	if !(isNull (effectiveCommander _vec)) then {(effectiveCommander _vec) setRank "CORPORAL"};
#ifdef __TT__
	if (d_with_ace) then {
		_grp setVariable ["d_ktypett", 1];
	};
#endif
};

__TRACE_1("","fullCrew _vec")

_crew
