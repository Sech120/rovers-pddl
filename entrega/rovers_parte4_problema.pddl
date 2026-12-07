; Parte 4.3: caso de prueba para rovers_parte4_dominio.pddl
; El lander empieza en waypoint5, que no es apto. Para comunicar o recargar
; hay que remolcarlo con los dos rovers hasta waypoint0, el unico punto apto.

(define (problem roverprob-parte4) (:domain Rover-battery)
(:objects
	general - lander
	colour high_res low_res - mode
	rover0 rover1 - rover
	; cada rover lleva su propio almacen
	rover0store rover1store - store
	waypoint0 waypoint1 waypoint2 waypoint3 waypoint4 waypoint5 - waypoint
	camera0 - camera
	objective0 - objective
	b0 b1 b2 b3 - blevel
	bat0 bat1 - battery
)
(:init
	; mapa en estrella: waypoint0 en el centro conectado con el resto
	(visible waypoint0 waypoint1) (visible waypoint1 waypoint0)
	(visible waypoint0 waypoint2) (visible waypoint2 waypoint0)
	(visible waypoint0 waypoint3) (visible waypoint3 waypoint0)
	(visible waypoint0 waypoint4) (visible waypoint4 waypoint0)
	(visible waypoint0 waypoint5) (visible waypoint5 waypoint0)

	(can_traverse rover0 waypoint0 waypoint1) (can_traverse rover0 waypoint1 waypoint0)
	(can_traverse rover0 waypoint0 waypoint2) (can_traverse rover0 waypoint2 waypoint0)
	(can_traverse rover0 waypoint0 waypoint3) (can_traverse rover0 waypoint3 waypoint0)
	(can_traverse rover0 waypoint0 waypoint4) (can_traverse rover0 waypoint4 waypoint0)
	(can_traverse rover0 waypoint0 waypoint5) (can_traverse rover0 waypoint5 waypoint0)

	(can_traverse rover1 waypoint0 waypoint1) (can_traverse rover1 waypoint1 waypoint0)
	(can_traverse rover1 waypoint0 waypoint2) (can_traverse rover1 waypoint2 waypoint0)
	(can_traverse rover1 waypoint0 waypoint3) (can_traverse rover1 waypoint3 waypoint0)
	(can_traverse rover1 waypoint0 waypoint4) (can_traverse rover1 waypoint4 waypoint0)
	(can_traverse rover1 waypoint0 waypoint5) (can_traverse rover1 waypoint5 waypoint0)

	; solo waypoint0 es apto para el lander
	(suitable_for_lander waypoint0)

	; el lander esta en un punto no apto, sin moverlo no sirve
	(at_lander general waypoint5)
	(channel_free general)

	; rover0: roca y camara
	(at rover0 waypoint1)
	(available rover0)
	(store_of rover0store rover0)
	(empty rover0store)
	(equipped_for_rock_analysis rover0)
	(equipped_for_imaging rover0)
	(on_board camera0 rover0)
	(supports camera0 colour)
	(supports camera0 high_res)
	(calibration_target camera0 objective0)

	; rover1: suelo
	(at rover1 waypoint1)
	(available rover1)
	(store_of rover1store rover1)
	(empty rover1store)
	(equipped_for_soil_analysis rover1)

	; baterias llenas. Ir a waypoint5 y volver remolcando gasta los 3 niveles,
	; asi que hay que recargar en waypoint0 despues del remolque
	(battery_installed rover0 bat0 b3 b3)
	(battery_installed rover1 bat1 b3 b3)
	(lower b0 b1) (lower b1 b2) (lower b2 b3)

	(at_soil_sample waypoint2)
	(at_rock_sample waypoint3)
	(visible_from objective0 waypoint4)
)

(:goal (and
	(communicated_soil_data waypoint2)
	(communicated_rock_data waypoint3)
	(communicated_image_data objective0 high_res)
	)
)
)
