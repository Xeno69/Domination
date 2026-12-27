// Server-authoritative group leader management across unconsciousness, revive, respawn, manual switch & disconnect
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

params [["_mode", "", [""]], ["_arg1", objNull], ["_arg2", false]];

// Helper: pick highest-ranked awake human player in group (excluding optional unit)
private _fnc_pickBestAwake = {
	params ["_grp", ["_exclude", objNull]];
	private _candidates = (units _grp) select {
		_x != _exclude
		&& {alive _x
		&& {isPlayer _x
		&& {!(_x getVariable ["xr_pluncon", false])
		&& {!(_x getVariable ["ace_isunconscious", false])}}}}
	};
	if (_candidates isEqualTo []) exitWith {objNull};

	private _best = _candidates # 0;
	private _bestRank = rankId _best;
	private _bestScore = score _best;
	{
		private _r = rankId _x;
		private _s = score _x;
		if (_r > _bestRank || {_r == _bestRank && {_s > _bestScore}}) then {
			_best = _x;
			_bestRank = _r;
			_bestScore = _s;
		};
	} forEach _candidates;
	_best
};

switch (_mode) do {
	case "INIT": {
		private _unit = _arg1;
		if (isNull _unit || {!isPlayer _unit}) exitWith {};
		private _grp = group _unit;
		if (isNull _grp) exitWith {};
		private _curLead = leader _grp;
		if (!isNull _curLead && {isPlayer _curLead && {(_grp getVariable ["d_cur_leader_uid", ""]) isEqualTo ""}}) then {
			private _luid = getPlayerUID _curLead;
			if (_luid isNotEqualTo "") then {
				_grp setVariable ["d_cur_leader_uid", _luid, true];
			};
		};
	};

	case "UNCON": {
		private _unit = _arg1;
		private _wasClientLeader = _arg2;
		if (isNull _unit || {!isPlayer _unit}) exitWith {};
		private _grp = group _unit;
		if (isNull _grp) exitWith {};

		private _uid = getPlayerUID _unit;
		if (_uid isEqualTo "") exitWith {};

		private _curLead = leader _grp;
		private _trackedLeadUid = _grp getVariable ["d_cur_leader_uid", ""];
		private _origLeadUid = _grp getVariable ["d_orig_leader_uid", ""];

		private _wasLeader = (_curLead == _unit) || {_trackedLeadUid == _uid} || {_wasClientLeader};
		if (_wasLeader && {_origLeadUid isEqualTo ""}) then {
			// Record the true original team leader once; do not overwrite if a deputy also goes down
			_grp setVariable ["d_orig_leader_uid", _uid, true];
		};

		// Transfer leadership if the downed player is currently leader, or if current leader is incapacitated/non-player
		private _curLeadBad = isNull _curLead
			|| {_curLead == _unit}
			|| {!alive _curLead}
			|| {!isPlayer _curLead}
			|| {_curLead getVariable ["xr_pluncon", false]}
			|| {_curLead getVariable ["ace_isunconscious", false]};

		if (_wasLeader || {_curLeadBad}) then {
			private _best = [_grp, _unit] call _fnc_pickBestAwake;
			if (!isNull _best && {leader _grp != _best}) then {
				[_grp, _best] call d_fnc_selectLeader;
				// Verify after short delay in case engine auto-reassigned leader on death/respawn
				[_grp, _best, _unit] spawn {
					params ["_g", "_target", "_downed"];
					sleep 0.7;
					if (isNull _g || {isNull _target || {!alive _target || {group _target != _g}}}) exitWith {};
					if (_target getVariable ["xr_pluncon", false] || {_target getVariable ["ace_isunconscious", false]}) exitWith {};
					// Only re-apply if the original downed unit is still down/dead and leader drifted
					if (
						(isNull _downed || {!alive _downed || {_downed getVariable ["xr_pluncon", false] || {_downed getVariable ["ace_isunconscious", false]}}})
						&& {leader _g != _target}
					) then {
						private _l = leader _g;
						if (isNull _l || {!alive _l || {!isPlayer _l || {_l == _downed || {_l getVariable ["xr_pluncon", false]}}}}) then {
							[_g, _target] call d_fnc_selectLeader;
						};
					};
				};
			};
		};
	};

	case "REVIVED": {
		private _unit = _arg1;
		if (isNull _unit || {!alive _unit || {!isPlayer _unit}}) exitWith {};
		if (_unit getVariable ["xr_pluncon", false] || {_unit getVariable ["ace_isunconscious", false]}) exitWith {};

		private _grp = group _unit;
		if (isNull _grp) exitWith {};
		private _uid = getPlayerUID _unit;
		if (_uid isEqualTo "") exitWith {};

		private _origLeadUid = _grp getVariable ["d_orig_leader_uid", ""];

		if (_origLeadUid isNotEqualTo "" && {_origLeadUid == _uid}) then {
			// Original team leader is back on their feet -> cleanly restore leadership
			_grp setVariable ["d_orig_leader_uid", "", true];
			[_grp, _unit] call d_fnc_selectLeader;

			// Verify after short delay in case groupOwner just transitioned
			[_grp, _unit, _uid] spawn {
				params ["_g", "_u", "_uId"];
				sleep 0.6;
				if (isNull _g || {isNull _u || {!alive _u || {group _u != _g}}}) exitWith {};
				if (_u getVariable ["xr_pluncon", false] || {_u getVariable ["ace_isunconscious", false]}) exitWith {};
				if ((_g getVariable ["d_cur_leader_uid", ""]) == _uId && {leader _g != _u}) then {
					[_g, _u] call d_fnc_selectLeader;
				};
			};
		} else {
			// Clean up stale orig_leader_uid if original leader is no longer in this group
			if (_origLeadUid isNotEqualTo "") then {
				private _stillInGrp = (units _grp) findIf {isPlayer _x && {getPlayerUID _x == _origLeadUid}} != -1;
				if (!_stillInGrp) then {
					_grp setVariable ["d_orig_leader_uid", "", true];
				};
			};

			// If current leader is AI, dead, or unconscious, promote highest-ranked awake player
			private _curLead = leader _grp;
			if (
				isNull _curLead
				|| {!alive _curLead}
				|| {!isPlayer _curLead}
				|| {_curLead getVariable ["xr_pluncon", false]}
				|| {_curLead getVariable ["ace_isunconscious", false]}
			) then {
				private _best = [_grp, objNull] call _fnc_pickBestAwake;
				if (!isNull _best) then {
					[_grp, _best] call d_fnc_selectLeader;
				};
			};
		};
	};

	case "MANUAL_CHANGE": {
		private _grp = _arg1;
		private _newLead = _arg2;
		if (isNull _grp || {isNull _newLead || {group _newLead != _grp}}) exitWith {};
		// Explicit user action overrides any saved unconscious leader
		_grp setVariable ["d_orig_leader_uid", "", true];
		[_grp, _newLead] call d_fnc_selectLeader;
	};

	case "LEAVE";
	case "DISCONNECT": {
		private _grp = _arg1;
		private _uid = _arg2;
		if (isNull _grp) exitWith {};
		if (_uid isEqualType "" && {_uid isNotEqualTo ""}) then {
			if ((_grp getVariable ["d_orig_leader_uid", ""]) == _uid) then {
				_grp setVariable ["d_orig_leader_uid", "", true];
			};
			if ((_grp getVariable ["d_cur_leader_uid", ""]) == _uid) then {
				_grp setVariable ["d_cur_leader_uid", "", true];
			};
		};
		// Wait briefly for unit departure/disconnect to settle, then ensure an awake player leads
		[_grp, _uid] spawn {
			params ["_g", "_leftUid"];
			sleep 1;
			if (isNull _g) exitWith {};
			private _curLead = leader _g;
			private _needSwitch = isNull _curLead
				|| {!alive _curLead}
				|| {!isPlayer _curLead}
				|| {getPlayerUID _curLead == _leftUid}
				|| {_curLead getVariable ["xr_pluncon", false]}
				|| {_curLead getVariable ["ace_isunconscious", false]};
			if (_needSwitch) then {
				private _candidates = (units _g) select {
					alive _x
					&& {isPlayer _x
					&& {getPlayerUID _x != _leftUid
					&& {!(_x getVariable ["xr_pluncon", false])
					&& {!(_x getVariable ["ace_isunconscious", false])}}}}
				};
				if (_candidates isNotEqualTo []) then {
					private _best = _candidates # 0;
					private _bestRank = rankId _best;
					private _bestScore = score _best;
					{
						private _r = rankId _x;
						private _s = score _x;
						if (_r > _bestRank || {_r == _bestRank && {_s > _bestScore}}) then {
							_best = _x;
							_bestRank = _r;
							_bestScore = _s;
						};
					} forEach _candidates;
					[_g, _best] call d_fnc_selectLeader;
				};
			};
		};
	};
};
