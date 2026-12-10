extends Node3D

var car: CharacterBody3D
var camera: Camera3D
var speed_label: Label
var touch_actions := {"accelerate": false, "brake": false, "steer_left": false, "steer_right": false}
var world_materials := {}

func _ready() -> void:
    _setup_world()
    _make_car()
    _make_camera()
    _make_ui()

func _mat(color: Color, roughness: float = 0.85) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material, name: String = "Box") -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var node := MeshInstance3D.new()
    node.name = name
    node.mesh = mesh
    node.material_override = material
    node.position = pos
    parent.add_child(node)
    return node

func _cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, material: Material) -> MeshInstance3D:
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.material_override = material
    node.position = pos
    parent.add_child(node)
    return node

func _setup_world() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = environment
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.15
    add_child(sun)

    var grass := _mat(Color(0.22, 0.48, 0.20))
    var road := _mat(Color(0.12, 0.13, 0.15))
    var line := _mat(Color(0.95, 0.88, 0.55))
    var sidewalk := _mat(Color(0.58, 0.58, 0.55))
    var trunk := _mat(Color(0.30, 0.17, 0.08))
    var leaves := _mat(Color(0.08, 0.38, 0.15))
    var white := _mat(Color(0.88, 0.87, 0.78))
    var pastel := [_mat(Color(0.85,0.54,0.35)), _mat(Color(0.75,0.78,0.62)), _mat(Color(0.65,0.72,0.82)), _mat(Color(0.90,0.78,0.48))]

    _box(self, Vector3(240, 0.2, 240), Vector3(0, -0.25, 0), grass, "Ground")
    # Long road with a slight visual transition from town to village.
    _box(self, Vector3(12, 0.12, 220), Vector3(0, -0.08, 0), road, "MainRoad")
    _box(self, Vector3(0.18, 0.02, 220), Vector3(0, 0.0, 0), line, "CenterLine")
    _box(self, Vector3(2, 0.22, 220), Vector3(-7, -0.02, 0), sidewalk, "LeftWalk")
    _box(self, Vector3(2, 0.22, 220), Vector3(7, -0.02, 0), sidewalk, "RightWalk")

    # City blocks at the near end.
    for i in range(7):
        var z := -82.0 + float(i) * 12.0
        for side in [-1.0, 1.0]:
            var h := 8.0 + float((i * 3 + int(side)) % 5) * 2.2
            var w := 7.0 + float(i % 3)
            var building := _box(self, Vector3(w, h, 8), Vector3(side * 18, h / 2.0, z), pastel[i % pastel.size()], "CityBuilding")
            _box(self, Vector3(w * 0.7, 0.7, 0.12), Vector3(side * 18, h * 0.65, z - 4.06), _mat(Color(0.18,0.35,0.48)), "WindowBand")
    # Village houses, coconut-like trees and fields in the far end.
    for i in range(9):
        var z2 := 12.0 + float(i) * 11.0
        for side2 in [-1.0, 1.0]:
            var x := side2 * (17.0 + float(i % 2) * 3.0)
            _box(self, Vector3(8, 4.2, 7), Vector3(x, 2.1, z2), white if i % 2 == 0 else pastel[1], "VillageHouse")
            var roof := _box(self, Vector3(9, 0.65, 8), Vector3(x, 4.55, z2), _mat(Color(0.55,0.18,0.12)), "TerracottaRoof")
            roof.rotation_degrees.z = 0
            for t in range(2):
                var tx := side2 * (11.0 + float(t) * 7.0)
                _cylinder(self, 0.28, 5.0, Vector3(tx, 2.5, z2 + float(t) * 4.0), trunk)
                var crown := _cylinder(self, 1.8, 2.0, Vector3(tx, 5.4, z2 + float(t) * 4.0), leaves)
                crown.scale = Vector3(1.0, 1.0, 0.75)

    # Roadside lamps and occasional sign boards.
    for i in range(14):
        var z3 := -100.0 + float(i) * 15.0
        for side3 in [-1.0, 1.0]:
            _cylinder(self, 0.10, 5.0, Vector3(side3 * 9.2, 2.5, z3), _mat(Color(0.18,0.18,0.20)))
            _box(self, Vector3(1.0,0.12,0.12), Vector3(side3 * 9.0, 4.9, z3), _mat(Color(0.18,0.18,0.20)))

func _make_car() -> void:
    car = CharacterBody3D.new()
    car.name = "PlayerCar"
    car.position = Vector3(0, 0.65, -78)
    add_child(car)

    var body_mat := _mat(Color(0.82, 0.06, 0.045), 0.35)
    var glass_mat := _mat(Color(0.10, 0.20, 0.28), 0.25)
    var tire_mat := _mat(Color(0.025,0.025,0.03))
    _box(car, Vector3(2.0,0.55,4.0), Vector3(0,0.0,0), body_mat, "CarBody")
    _box(car, Vector3(1.55,0.72,1.9), Vector3(0,0.58,-0.15), glass_mat, "Cabin")
    _box(car, Vector3(1.8,0.12,0.35), Vector3(0,0.30,-1.95), _mat(Color(0.95,0.9,0.65)), "FrontBumper")
    for x in [-0.95, 0.95]:
        for z in [-1.25, 1.25]:
            var wheel := _cylinder(car, 0.42, 0.28, Vector3(x, -0.22, z), tire_mat)
            wheel.rotation_degrees.z = 90
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.0, 1.25, 4.0)
    collision.shape = shape
    collision.position.y = 0.2
    car.add_child(collision)

func _make_camera() -> void:
    camera = Camera3D.new()
    camera.position = Vector3(0, 5.0, 9.5)
    camera.rotation_degrees = Vector3(-19, 0, 0)
    camera.current = true
    car.add_child(camera)

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 16)
    panel.custom_minimum_size = Vector2(230, 64)
    layer.add_child(panel)
    speed_label = Label.new()
    speed_label.text = "SHABI CARS  |  0 km/h"
    speed_label.add_theme_font_size_override("font_size", 22)
    panel.add_child(speed_label)

    var hint := Label.new()
    hint.text = "WASD / Arrow keys  •  Touch controls below"
    hint.position = Vector2(18, 88)
    hint.add_theme_font_size_override("font_size", 16)
    layer.add_child(hint)

    _add_touch_button(layer, "◀", "steer_left", Vector2(28, -118), Vector2(76, 76))
    _add_touch_button(layer, "▶", "steer_right", Vector2(116, -118), Vector2(76, 76))
    _add_touch_button(layer, "BRAKE", "brake", Vector2(-208, -118), Vector2(92, 76), true)
    _add_touch_button(layer, "GO", "accelerate", Vector2(-108, -118), Vector2(92, 76), true)

func _add_touch_button(layer: CanvasLayer, caption: String, action: String, offset: Vector2, size: Vector2, right_side: bool = false) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = size
    b.anchor_left = 0.0 if not right_side else 1.0
    b.anchor_right = 0.0 if not right_side else 1.0
    b.anchor_top = 1.0
    b.anchor_bottom = 1.0
    b.position = offset
    b.add_theme_font_size_override("font_size", 20)
    layer.add_child(b)
    b.button_down.connect(func(): touch_actions[action] = true)
    b.button_up.connect(func(): touch_actions[action] = false)
    b.mouse_exited.connect(func():
        if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
            touch_actions[action] = false
    )

func _process(delta: float) -> void:
    if not is_instance_valid(car):
        return
    var accel := Input.is_action_pressed("accelerate") or touch_actions["accelerate"]
    var brake_pressed := Input.is_action_pressed("brake") or touch_actions["brake"]
    var left := Input.is_action_pressed("steer_left") or touch_actions["steer_left"]
    var right := Input.is_action_pressed("steer_right") or touch_actions["steer_right"]

    var forward_speed := -car.velocity.z
    if accel:
        forward_speed = move_toward(forward_speed, 24.0, 15.0 * delta)
    elif brake_pressed:
        forward_speed = move_toward(forward_speed, -5.0, 28.0 * delta)
    else:
        forward_speed = move_toward(forward_speed, 0.0, 5.0 * delta)

    var steer := Input.get_axis("steer_left", "steer_right")
    if left: steer -= 1.0
    if right: steer += 1.0
    steer = clampf(steer, -1.0, 1.0)
    var turn_strength := clampf(absf(forward_speed) / 10.0, 0.15, 1.0)
    car.rotation.y -= steer * turn_strength * 1.45 * delta * signf(forward_speed if absf(forward_speed) > 0.1 else 1.0)
    var direction := -car.global_transform.basis.z
    car.velocity.x = direction.x * forward_speed
    car.velocity.z = direction.z * forward_speed
    car.velocity.y = 0.0
    car.move_and_slide()

    # Keep the camera smoothly behind the vehicle.
    var desired := car.global_position + car.global_transform.basis * Vector3(0, 5.0, 9.5)
    camera.global_position = camera.global_position.lerp(desired, 5.0 * delta)
    camera.look_at(car.global_position + Vector3(0, 0.7, 0), Vector3.UP)
    speed_label.text = "SHABI CARS  |  %d km/h" % int(absf(forward_speed) * 4.0)
