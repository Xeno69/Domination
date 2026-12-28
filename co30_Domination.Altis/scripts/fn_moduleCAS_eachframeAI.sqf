//#define __DEBUG__
#include "..\x_setup.sqf"

if (isNil "d_cas_metadata_enemy" || {d_cas_metadata_enemy isEqualTo []}) exitWith {};

d_cas_metadata_enemy params ["_plane", "_planePos", "_targetPos", "_velocity", "_vectorDir", "_vectorUp", "_time", "_duration"];

if (isNull _plane || {!canMove _plane}) exitWith {};

//--- Set the plane approach vector
_plane setVelocityTransformation [
	_planePos, _targetPos,
	_velocity, _velocity,
	_vectorDir, _vectorDir,
	_vectorUp, _vectorUp,
	(time - _time) / _duration
];
_plane setVelocity (velocity _plane);
