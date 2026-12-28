// by Xeno
#include "..\x_setup.sqf"

disableSerialization;

while {d_scoreadd_qeue isNotEqualTo []} do {
	private _nextele = d_scoreadd_qeue deleteAt 0;
	private _disp = findDisplay 46;
	if (isNull _disp) exitWith {};

	_nextele params ["_txt", "_score"];

	private _isNeg = _score < 0;
	private _isBig = _score >= 20;
	private _sign = ["+", "-"] select _isNeg;
	private _absScore = abs _score;

	// Vibrant high-contrast colors on 100% transparent background (no box, no border)
	private _scoreCol = if (_isNeg) then {"#FF4D4D"} else {["#4EFF91", "#FFD84D"] select _isBig};
	private _glowCol = if (_isNeg) then {"#FF2626"} else {["#24FF78", "#FFBF00"] select _isBig};
	private _descFlashCol = if (_isNeg) then {"#FFD2D2"} else {["#D9FFE8", "#FFF3C4"] select _isBig};

	private _w = 0.62 min (safeZoneW * 0.52);
	private _h = 0.14;
	private _xPos = safeZoneX + 0.08;
	private _xIn = _xPos - 0.07;
	private _yStart = safeZoneY + safeZoneH - 0.45;
	private _yExit = safeZoneY + safeZoneH - 0.74;

	private _txtScoreBig = parseText format [
		"<t font='PuristaBold' size='2.05' color='#FFFFFF' shadow='2'>%1%2</t>",
		_sign, _absScore
	];
	private _txtShockwave = parseText format [
		"<t font='PuristaBold' size='2.35' color='%1' shadow='0'>%2%3</t>",
		_glowCol, _sign, _absScore
	];
	private _txtFlash = parseText format [
		"<t font='PuristaBold' size='1.62' color='#FFFFFF' shadow='2'>%1%2</t>  <t font='PuristaSemiBold' size='1.02' color='%3' shadow='2'>%4</t>",
		_sign, _absScore, _descFlashCol, _txt
	];
	private _txtFinal = parseText format [
		"<t font='PuristaBold' size='1.48' color='%1' shadow='2'>%2%3</t>  <t font='PuristaMedium' size='1.00' color='#FFFFFF' shadow='2'>%4</t>",
		_scoreCol, _sign, _absScore, _txt
	];

	// Shockwave glow echo layer (pure transparent text expanding outward on impact)
	private _glow = _disp ctrlCreate ["RscStructuredText", -1];
	_glow ctrlSetBackgroundColor [0, 0, 0, 0];
	_glow ctrlSetPosition [_xPos - 0.012, _yStart - 0.016, 0.25, _h];
	_glow ctrlSetStructuredText _txtShockwave;
	_glow ctrlSetFade 1;
	_glow ctrlCommit 0;

	// Main score text (100% transparent, no background, no border)
	private _ctrl = _disp ctrlCreate ["RscStructuredText", -1];
	_ctrl ctrlSetBackgroundColor [0, 0, 0, 0];
	_ctrl ctrlSetPosition [_xIn, _yStart - 0.012, _w, _h];
	_ctrl ctrlSetStructuredText _txtScoreBig;
	_ctrl ctrlSetFade 1;
	_ctrl ctrlCommit 0;

	// 1. Punch-in: score sweeps in bright white while glow shockwave bursts outward
	_ctrl ctrlSetPosition [_xPos, _yStart, _w, _h];
	_ctrl ctrlSetFade 0;
	_ctrl ctrlCommit 0.14;

	_glow ctrlSetFade 0.40;
	_glow ctrlCommit 0.06;
	sleep 0.07;

	if (!isNull _glow) then {
		_glow ctrlSetPosition [_xPos - 0.028, _yStart - 0.036, 0.30, _h];
		_glow ctrlSetFade 1;
		_glow ctrlCommit 0.24;
	};
	sleep 0.08;

	// 2. Crisp 3x blink right after appearing (clearly visible fade-dip + white flash)
	for "_i" from 1 to 3 do {
		if (isNull _ctrl) exitWith {};
		_ctrl ctrlSetStructuredText _txtFinal;
		_ctrl ctrlSetFade 0.85;
		_ctrl ctrlCommit 0.06;
		sleep 0.07;

		if (isNull _ctrl) exitWith {};
		_ctrl ctrlSetStructuredText _txtFlash;
		_ctrl ctrlSetFade 0;
		_ctrl ctrlCommit 0.06;
		sleep 0.07;
	};

	if (!isNull _glow) then {
		ctrlDelete _glow;
	};
	if (isNull _ctrl) exitWith {};

	// 3. Settle cleanly at focal position so the player can read the score & reason
	_ctrl ctrlSetStructuredText _txtFinal;
	_ctrl ctrlSetFade 0;
	_ctrl ctrlCommit 0.08;
	sleep ([1.45, 0.85] select (d_scoreadd_qeue isNotEqualTo []));

	if (isNull _ctrl) exitWith {};

	// 4. Brisk upward glide while fading out completely in one smooth motion
	_ctrl ctrlSetPosition [_xPos, _yExit, _w, _h];
	_ctrl ctrlSetFade 1;
	_ctrl ctrlCommit 0.42;

	_ctrl spawn {
		scriptName "spawn_scoreaddqeue";
		disableSerialization;
		sleep 0.50;
		if (!isNull _this) then {
			ctrlDelete _this;
		};
	};
};
