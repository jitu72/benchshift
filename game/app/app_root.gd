extends Node

var session: BenchshiftSession
var catalog: Catalog

func _ready() -> void:
	session = BenchshiftSession.new()
	catalog = Catalog.new()
