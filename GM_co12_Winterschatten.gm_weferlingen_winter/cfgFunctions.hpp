class CfgFunctions
{
	class WS
	{
		tag = "WS";
		class Core
		{
			file = "functions\core";
			class resolveClass {};
			class getScaling {};
			class setupLocations {};
			class applyWinterLoadout {};
			class briefing {};
			class radioMsg {};
			class intro {};
		};
		class Mission
		{
			file = "functions\mission";
			class alarmSystem {};
			class spawnPatrolGroup {};
			class phase1_border {};
			class phase2_kranich {};
			class phase3_camp {};
			class phase4_exfil {};
		};
	};
};
