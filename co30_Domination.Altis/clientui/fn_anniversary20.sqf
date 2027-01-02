// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface || {!isMultiplayer}) exitWith {};
if (!isNil "d_anniversary20_shown") exitWith {};
d_anniversary20_shown = true;

disableSerialization;

"d_anniversary20_rsc" cutRsc ["d_anniversary20_rsc", "PLAIN", 0, false];

private _disp = uiNamespace getVariable ["d_anniversary20_rsc", displayNull];
if (isNull _disp) exitWith {};

private _bgIds = [101, 102, 103, 104, 105];
private _lineTop = _disp displayCtrl 106;
private _lineBot = _disp displayCtrl 107;
private _watermark = _disp displayCtrl 108;
private _title = _disp displayCtrl 110;
private _rule = _disp displayCtrl 111;
private _years = _disp displayCtrl 112;
private _meta = _disp displayCtrl 113;

{
	private _c = _disp displayCtrl _x;
	_c ctrlSetFade 1;
	_c ctrlCommit 0;
} forEach (_bgIds + [106, 107, 108, 110, 111, 112, 113]);

private _cx = safeZoneX + 0.5 * safeZoneW;
private _posTop = ctrlPosition _lineTop;
private _posBot = ctrlPosition _lineBot;
private _posRule = ctrlPosition _rule;
private _posTitle = ctrlPosition _title;
private _posWm = ctrlPosition _watermark;

_lineTop ctrlSetPosition [_cx, _posTop # 1, 0, _posTop # 3];
_lineBot ctrlSetPosition [_cx, _posBot # 1, 0, _posBot # 3];
_rule ctrlSetPosition [_cx, _posRule # 1, 0, _posRule # 3];
_title ctrlSetPosition [_posTitle # 0, (_posTitle # 1) + 0.014 * safeZoneH, _posTitle # 2, _posTitle # 3];
_watermark ctrlSetPosition [_posWm # 0, (_posWm # 1) - 0.010 * safeZoneH, _posWm # 2, _posWm # 3];
{_x ctrlCommit 0} forEach [_lineTop, _lineBot, _rule, _title, _watermark];

// Phase 1: Cinema band fades in + subtle top/bottom gold hairlines sweep outward
{
	private _c = _disp displayCtrl _x;
	_c ctrlSetFade 0;
	_c ctrlCommit 0.65;
} forEach _bgIds;

_lineTop ctrlSetFade 0;
_lineTop ctrlSetPosition _posTop;
_lineTop ctrlCommit 0.75;

_lineBot ctrlSetFade 0;
_lineBot ctrlSetPosition _posBot;
_lineBot ctrlCommit 0.75;

// Phase 2: Giant subtle "20" watermark drifts into place
sleep 0.12;
if (isNull _disp) exitWith {};
_watermark ctrlSetFade 0;
_watermark ctrlSetPosition _posWm;
_watermark ctrlCommit 1.15;

// Phase 3: Main title rises cleanly into view
sleep 0.16;
if (isNull _disp) exitWith {};
_title ctrlSetFade 0;
_title ctrlSetPosition _posTitle;
_title ctrlCommit 0.55;

// Phase 4: Center gold divider sweeps outward
sleep 0.22;
if (isNull _disp) exitWith {};
_rule ctrlSetFade 0;
_rule ctrlSetPosition _posRule;
_rule ctrlCommit 0.65;

// Phase 5: Anniversary years "2007 - 2027"
sleep 0.18;
if (isNull _disp) exitWith {};
_years ctrlSetFade 0;
_years ctrlCommit 0.55;

// Phase 6: Metadata line
sleep 0.20;
if (isNull _disp) exitWith {};
_meta ctrlSetFade 0;
_meta ctrlCommit 0.55;

// Hold on screen
sleep 5.2;
if (isNull _disp) exitWith {};

// Smooth cinematic fade-out
_rule ctrlSetFade 1;
_rule ctrlSetPosition [_cx, _posRule # 1, 0, _posRule # 3];
_rule ctrlCommit 0.85;

_lineTop ctrlSetFade 1;
_lineTop ctrlCommit 0.9;
_lineBot ctrlSetFade 1;
_lineBot ctrlCommit 0.9;

{
	private _c = _disp displayCtrl _x;
	_c ctrlSetFade 1;
	_c ctrlCommit 1.0;
} forEach (_bgIds + [108, 110, 112, 113]);

sleep 1.15;
"d_anniversary20_rsc" cutText ["", "PLAIN"];
