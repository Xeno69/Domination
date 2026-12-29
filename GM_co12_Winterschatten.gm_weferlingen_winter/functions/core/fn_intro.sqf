/*
	WS_fnc_intro
	Atmosphaerische 1983-Kalter-Krieg-Einblendung fuer Spieler.
*/

params [["_didJIP", false, [false]]];

if (!hasInterface) exitWith {};

if (_didJIP) exitWith {
	cutText ["", "BLACK IN", 2];
};

sleep 1.5;

private _titleHtml = parseText (
	"<t font='PuristaBold' size='2.0' color='#DDEEFF' align='center'>OPERATION WINTERSCHATTEN</t><br/>" +
	"<t font='PuristaMedium' size='1.1' color='#AABBCC' align='center'>9. NOVEMBER 1983  |  INNERDEUTSCHE GRENZE (WEFERLINGEN)</t><br/>" +
	"<t font='PuristaLight' size='0.95' color='#8899AA' align='center'>Fernspaehkompanie 100 — Callsign MARDER</t>"
);

[_titleHtml, -1, -1, 5, 1.5, 0, 789] spawn BIS_fnc_dynamicText;
sleep 3;
cutText ["", "BLACK IN", 4];
