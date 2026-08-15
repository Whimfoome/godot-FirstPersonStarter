extends Node3D

##Tutorial
# Add points by adding them directly
# in the main scene as children of this intance.
# All points should be the type of Marker3D

# Example:
# MovingPlatform (in the main scene)
# - Marker3D
# - Marker3D2
# - Marker3D3
# etc.

# The platform will go through marker's positions according to their index
# (Marker3D -> Marker3D2 -> etc)
##


# Points between which platform should go. You can put more than 2 points
var points: Array[Vector3]
# Next point's id
var nextPoint: int = 1

#speed of the platform
@export var SPEED: int = 5

func _ready() -> void:
	#clearing points so there wouldn't be any duplicates in case you run _ready() more than once
	points.clear()
	
	# get all the points
	for i in self.get_child_count():
		if self.get_child(i).get_class() == "Marker3D":
			points.append(self.get_child(i).position)
	
	
	# Check if there are any points at all
	if len(points) == 0:
		print("Please add points to " + self.name)
		self.set_physics_process(false)
	else:
		# sync_to_physics remembers platform's initial position which prevents it from teleporting to the first point's position
		# so it's better to turn it on only after the artificial position has been set
		$AnimatableBody3D.position = points[0]
		$AnimatableBody3D.sync_to_physics = true
		self.set_physics_process(true)
	
	
	# no need to waste resources on going to the same point over and over again
	# run _ready() if you added a new point to start the platform
	if len(points) == 1:
		self.set_physics_process(false)


func _physics_process(delta: float) -> void: 
	# calculating direction to the next point
	var direction: Vector3 = (points[nextPoint] - $AnimatableBody3D.position).normalized()
	$AnimatableBody3D.move_and_collide(direction * SPEED * delta)
	
	# cycling through the points 
	if $AnimatableBody3D.position.distance_to(points[nextPoint]) <= 0.1: 
		nextPoint = wrapi(nextPoint+1, 0, len(points))
