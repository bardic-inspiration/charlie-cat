@tool
extends Resource
## The seven dials shown in the live monitor. Duplicate a .tres to start another look.
@export var title: String
@export_range(0,2,.01) var ink := 1.
@export_range(0,2,.01) var brush := 1.
@export_range(0,1,.01) var steps := 1.
@export_range(0,1,.01) var shade := .7
@export_range(-1,1,.01) var evening := 0.
@export_range(0,1,.01) var tape := .5
@export_range(0,1,.01) var wash := 0.
