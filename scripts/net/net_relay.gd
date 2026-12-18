class_name NetRelay
extends Node
## A realtime room ("match") that passes small packets between the players in it: the host
## of a world and its visitors. Two implementations: NakamaRelay (WebSocket to the Nakama
## server, the game) and LocalRelay (inside one process: tests). Packets are an op code and a
## JSON-safe Dictionary; peers are ids the relay gives (Nakama session ids).

## The room is open: `match_id` is the code others join with, `self_id` this peer,
## `peers` the ids already there.
signal opened(match_id: String, self_id: String, peers: Array)
signal received(op: int, data: Dictionary, sender: String)
signal peer_joined(id: String)
signal peer_left(id: String)
## The connection is gone (network down, server closed, left the room).
signal closed

var match_id := ""
var self_id := ""


## Opens a new room; `opened` follows (or `closed` on failure). With `room_name` everyone who
## creates that name lands in the same room (the public meeting place, Plaza).
func create(_room_name := "") -> void:
	pass


func join(id: String) -> void:
	pass


## Sends to `to` (peer ids), or to everyone else in the room when empty.
func send(op: int, data: Dictionary, to: Array = []) -> void:
	pass


func leave() -> void:
	pass
