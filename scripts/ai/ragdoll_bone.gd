class_name RagdollBone
extends PhysicalBone3D
## D-105: world-clock integration without slowing the player through Engine.time_scale.

var clock_scale := 1.0


func _init() -> void:
    custom_integrator = true
    linear_damp = 0.25
    angular_damp = 1.6
    friction = 0.85
    bounce = 0.0
    clock_scale = WorldClock.scale


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
    var rate := WorldClock.scale
    if not is_equal_approx(rate, clock_scale):
        state.linear_velocity *= rate / clock_scale
        state.angular_velocity *= rate / clock_scale
        clock_scale = rate
    state.linear_velocity += state.total_gravity * rate * rate * state.step
    state.linear_velocity *= maxf(0.0, 1.0 - state.total_linear_damp * rate * state.step)
    state.angular_velocity *= maxf(0.0, 1.0 - state.total_angular_damp * rate * state.step)
