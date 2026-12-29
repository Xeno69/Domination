/*
	WS_fnc_briefing
	Erstellt das deutsche Kalte-Krieg-Briefing im Tagebuch (M-Taste).
*/

if (!hasInterface) exitWith {};

private _scale = [] call WS_fnc_getScaling;
private _village = if (!isNil "ws_kranichVillageName") then { ws_kranichVillageName } else { "Grenzdorf Ost" };

player createDiaryRecord ["Diary", [
	"4. Dynamische Skalierung & Technik",
	format [
		"Diese Mission skaliert vor jeder Einsatzphase automatisch auf die aktuell verbundene Spielerzahl (2 bis 12 Spieler).<br/><br/>" +
		"Aktuelle Spielerzahl: %1<br/>" +
		"Aktuelle Skalierungsstufe: Stufe %2 / 4 (Lobby-Faktor %3x)<br/><br/>" +
		"- Stufe 1 (2-3 Spieler): Kleinsttrupp-Stealth, reduzierte NVA-Streifen, unbemannte/wartungsbereite Schilka, moderate QRF.<br/>" +
		"- Stufe 2 (4-6 Spieler): Klassischer Fernspaehtrupp, aktive BRDM-2 & Schilka, Mi-2 Fallschirmjaeger-QRF.<br/>" +
		"- Stufe 3 (7-9 Spieler): Verstaerkte Sicherung, BMP-1 & motorisierte Verfolgung.<br/>" +
		"- Stufe 4 (10-12 Spieler): Volle NVA-Gefechtsbereitschaft, doppelte Luftabwehr & massive Luftlande-Jagd.<br/><br/>" +
		"Tipp: Ueber das Mausrad-Menue '[Funk] Lage- & Skalierungsstatus pruefen' koennen Sie jederzeit Alarmstatus und Skalierung abrufen.",
		_scale # 0, _scale # 1, _scale # 2
	]
]];

player createDiaryRecord ["Diary", [
	"3. Alarmstufen & Stealth",
	"Die NVA arbeitet mit einem dreistufigen Alarmsystem:<br/><br/>" +
	"STUFE 0 - RUHIG: Ihre Praesenz ist unentdeckt. Grenztruppen und Wachen folgen normalen Streifenrouten.<br/>" +
	"STUFE 1 - VERDACHT: Schuesse oder Sichtungen wurden gemeldet. Leuchtraketen erhellen das Gebiet und nahe Trupps schwaermen aus.<br/>" +
	"STUFE 2 - ALARMSTUFE ROT: Der Gefechtsstand hat Alarm geschlagen. NVA-Fallschirmjaeger (Luftsturmregiment 40) und motorisierte QRF jagen aktiv in Richtung Ihrer letzten bekannten Position.<br/><br/>" +
	"WICHTIG: Wenn Sie eine Feindstreife schnell und komplett ausschalten, bevor sie funken kann (~15-20 Sekunden), bleibt der globale Alarm aus!"
]];

player createDiaryRecord ["Diary", [
	"2. Auftrag & Durchfuehrung",
	format [
		"PHASE 1 - GRENZUEBERTRITT: Durchbrechen Sie unbemerkt den Grenzabschnitt bei Weferlingen in Richtung DDR.<br/><br/>" +
		"PHASE 2 - KONTAKT 'KRANICH': Suchen Sie im Grenzdorf %1 nach unserem BND-Informanten 'Kranich' oder seiner versteckten Kartenmappe, um die exakte Lage des getarnten Waldlagers zu ermitteln.<br/><br/>" +
		"PHASE 3 - GEHEIMES FELDLAGER:<br/>" +
		"  a) Schluesselunterlagen & Chiffriercodes aus dem Fuehrungsfahrzeug (SPW-60PU-12) sichern.<br/>" +
		"  b) Richtfunk-Relais und Treibstoffdepot mittels Zeitzuender-Sprengladung (30s) oder Sprengmitteln sabotieren.<br/>" +
		"  c) Fla-SFL ZSU-23-4 'Schilka' ausschalten, um den Luftraum fuer die Abholung zu oeffnen.<br/><br/>" +
		"PHASE 4 - EXFILTRATION: Schlagen Sie sich zur Not-LZ durch, markieren Sie die Zone mit Rauch / Funk und steigen Sie in den anfliegenden CH-53G ein.",
		_village
	]
]];

player createDiaryRecord ["Diary", [
	"1. Lage (9. November 1983)",
	"DECKNAME: OPERATION WINTERSCHATTEN<br/>" +
	"ZEIT: 9. November 1983 - Hoehepunkt der Krise um das NATO-Manoever 'Able Archer 83'.<br/><br/>" +
	"Die Aufklaerung des Warschauer Paktes haelt das laufende NATO-Manoever moeglicherweise fuer die Tarnung eines nuklearen Erstschlags. Auf DDR-Seite wurden Verbaende in erhoehte Gefechtsbereitschaft versetzt.<br/><br/>" +
	"Ein Informant im Raum Weferlingen ('Kranich') meldete vor Abbruch seines Funkkontakts eine getarnte mobile Fuehrungs- und Richtfunkstaffel hinter der innerdeutschen Grenze.<br/><br/>" +
	"Ein offener NATO-Einsatz ist politisch ausgeschlossen. Ihr Fernspaehtrupp (Callsign 'MARDER') operiert verdeckt. An der Bereitstellungskiste finden Sie zusaetzliche Munition, PzF 44, Rauch und Sprengladungen."
]];
