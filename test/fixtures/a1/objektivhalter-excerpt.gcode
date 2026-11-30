; HEADER_BLOCK_START
; BambuStudio 02.08.04.57
; model printing time: 4h 11m 35s; total estimated time: 4h 17m 54s
; total layer number: 75
; total filament length [mm] : 32510.78
; total filament volume [cm^3] : 78197.59
; total filament weight [g] : 97.75
; model label id: 199,210,238,249,260
; object max height: 15.00,14.00,10.00,5.00,5.00
; filament_density: 1.25
; filament_diameter: 1.75
; max_z_height: 15.00
; filament: 1
; support_material_on_wipe_tower: 0
; HEADER_BLOCK_END
; CONFIG_BLOCK_START
; accel_to_decel_enable = 0
; accel_to_decel_factor = 50%
; activate_air_filtration = 0
; additional_cooling_fan_speed = 0
; additional_fan_full_speed_layer = 0
; alternate_extra_wall = 0
; ams_filament_load_time_ams = 0
; ams_filament_load_time_ams_lite = 0
; ams_filament_load_time_n3f_s = 0
; ams_filament_unload_time_ams = 0
; ams_filament_unload_time_ams_lite = 0
; ams_filament_unload_time_n3f_s = 0
; apply_scarf_seam_on_circles = 1
; auxiliary_fan = 0
; avoid_crossing_wall_includes_support = 0
; bed_custom_model = 
; bed_custom_texture = 
; bed_exclude_area = 
; bed_heat_soak_area = 
; bed_temperature_formula = by_first_filament
; before_layer_change_gcode = 
; best_object_pos = 0.5,0.5
; bottom_color_penetration_layers = 3
; bottom_shell_layers = 3
; bottom_shell_thickness = 0
; bottom_surface_density = 100%
; bottom_surface_pattern = monotonic
; bridge_angle = 0
; bridge_flow = 1
; bridge_no_support = 0
; bridge_speed = 50
; brim_object_gap = 0.1
; brim_type = auto_brim
; brim_width = 5
; chamber_temperatures = 0
; change_filament_gcode = ;===== A1 20251031 =======================\nM1007 S0 ; turn off mass estimation\nG392 S0\nM620 S[next_extruder]A\nM204 S9000\nG1 Z{max_layer_z + 3.0} F1200\n\nM400\nM106 P1 S0\nM106 P2 S0\n{if old_filament_temp > 142 && next_extruder < 255}\nM104 S[old_filament_temp]\n{endif}\n\nG1 X267 F18000\n\n{if long_retractions_when_cut[previous_extruder]}\nM620.11 S1 I[previous_extruder] E-{retraction_distances_when_cut[previous_extruder]} F1200\n{else}\nM620.11 S0\n{endif}\nM400\n\nM620.1 E F{flush_volumetric_speeds[previous_extruder]/2.4053*60} T{flush_temperatures[previous_extruder]}\nM620.10 A0 F{flush_volumetric_speeds[previous_extruder]/2.4053*60}\nT[next_extruder]\nM620.1 E F{flush_volumetric_speeds[next_extruder]/2.4053*60} T{flush_temperatures[next_extruder]}\nM620.10 A1 F{flush_volumetric_speeds[next_extruder]/2.4053*60} L[flush_length] H[nozzle_diameter] T{flush_temperatures[next_extruder]}\n\nG1 Y128 F9000\n\n{if next_extruder < 255}\n\n{if long_retractions_when_cut[previous_extruder]}\nM620.11 S1 I[previous_extruder] E{retraction_distances_when_cut[previous_extruder]} F{flush_volumetric_speeds[previous_extruder]/2.4053*60}\nM628 S1\nG92 E0\nG1 E{retraction_distances_when_cut[previous_extruder]} F{flush_volumetric_speeds[previous_extruder]/2.4053*60}\nM400\nM629 S1\n{else}\nM620.11 S0\n{endif}\n\nM400\nG92 E0\nM628 S0\n\n{if flush_length_1 > 1}\n; FLUSH_START\n; always use highest temperature to flush\nM400\nM1002 set_filament_type:UNKNOWN\nM109 S[flush_temperatures[next_extruder]]\nM106 P1 S60\n{if flush_length_1 > 23.7}\nG1 E23.7 F{flush_volumetric_speeds[previous_extruder]/2.4053*60} ; do not need pulsatile flushing for start part\nG1 E{(flush_length_1 - 23.7) * 0.02} F50\nG1 E{(flush_length_1 - 23.7) * 0.23} F{flush_volumetric_speeds[previous_extruder]/2.4053*60}\nG1 E{(flush_length_1 - 23.7) * 0.02} F50\nG1 E{(flush_length_1 - 23.7) * 0.23} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{(flush_length_1 - 23.7) * 0.02} F50\nG1 E{(flush_length_1 - 23.7) * 0.23} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{(flush_length_1 - 23.7) * 0.02} F50\nG1 E{(flush_length_1 - 23.7) * 0.23} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\n{else}\nG1 E{flush_length_1} F{flush_volumetric_speeds[previous_extruder]/2.4053*60}\n{endif}\n; FLUSH_END\nG1 E-[old_retract_length_toolchange] F1800\nG1 E[old_retract_length_toolchange] F300\nM400\nM1002 set_filament_type:{filament_type[next_extruder]}\n{endif}\n\n{if flush_length_1 > 45 && flush_length_2 > 1}\n; WIPE\nM400\nM106 P1 S178\nM400 S3\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nM400\nM106 P1 S0\n{endif}\n\n{if flush_length_2 > 1}\nM106 P1 S60\n; FLUSH_START\nG1 E{flush_length_2 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_2 * 0.02} F50\nG1 E{flush_length_2 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_2 * 0.02} F50\nG1 E{flush_length_2 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_2 * 0.02} F50\nG1 E{flush_length_2 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_2 * 0.02} F50\nG1 E{flush_length_2 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_2 * 0.02} F50\n; FLUSH_END\nG1 E-[new_retract_length_toolchange] F1800\nG1 E[new_retract_length_toolchange] F300\n{endif}\n\n{if flush_length_2 > 45 && flush_length_3 > 1}\n; WIPE\nM400\nM106 P1 S178\nM400 S3\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nM400\nM106 P1 S0\n{endif}\n\n{if flush_length_3 > 1}\nM106 P1 S60\n; FLUSH_START\nG1 E{flush_length_3 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_3 * 0.02} F50\nG1 E{flush_length_3 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_3 * 0.02} F50\nG1 E{flush_length_3 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_3 * 0.02} F50\nG1 E{flush_length_3 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_3 * 0.02} F50\nG1 E{flush_length_3 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_3 * 0.02} F50\n; FLUSH_END\nG1 E-[new_retract_length_toolchange] F1800\nG1 E[new_retract_length_toolchange] F300\n{endif}\n\n{if flush_length_3 > 45 && flush_length_4 > 1}\n; WIPE\nM400\nM106 P1 S178\nM400 S3\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nM400\nM106 P1 S0\n{endif}\n\n{if flush_length_4 > 1}\nM106 P1 S60\n; FLUSH_START\nG1 E{flush_length_4 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_4 * 0.02} F50\nG1 E{flush_length_4 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_4 * 0.02} F50\nG1 E{flush_length_4 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_4 * 0.02} F50\nG1 E{flush_length_4 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_4 * 0.02} F50\nG1 E{flush_length_4 * 0.18} F{flush_volumetric_speeds[next_extruder]/2.4053*60}\nG1 E{flush_length_4 * 0.02} F50\n; FLUSH_END\n{endif}\n\nM629\n\nM400\nM106 P1 S60\nM109 S[new_filament_temp]\nG1 E6 F{flush_volumetric_speeds[next_extruder]/2.4053*60} ;Compensate for filament spillage during waiting temperature\nM400\nG92 E0\nG1 E-[new_retract_length_toolchange] F1800\nM400\nM106 P1 S178\nM400 S3\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nG1 X-38.2 F18000\nG1 X-48.2 F3000\nM400\nG1 Z{max_layer_z + 3.0} F3000\nM106 P1 S0\n{if layer_z <= (initial_layer_print_height + 0.001)}\nM204 S[initial_layer_acceleration]\n{else}\nM204 S[default_acceleration]\n{endif}\n{else}\nG1 X[x_after_toolchange] Y[y_after_toolchange] Z[z_after_toolchange] F12000\n{endif}\n\nM622.1 S0\nM9833 F{outer_wall_volumetric_speed/2.4} A0.3 ; cali dynamic extrusion compensation\nM1002 judge_flag filament_need_cali_flag\nM622 J1\n  G92 E0\n  G1 E-[new_retract_length_toolchange] F1800\n  M400\n  \n  M106 P1 S178\n  M400 S4\n  G1 X-38.2 F18000\n  G1 X-48.2 F3000\n  G1 X-38.2 F18000 ;wipe and shake\n  G1 X-48.2 F3000\n  G1 X-38.2 F12000 ;wipe and shake\n  G1 X-48.2 F3000\n  M400\n  M106 P1 S0 \nM623\n\nM621 S[next_extruder]A\nG392 S0\n\nM1007 S1\n
; circle_compensation_manual_offset = 0
; circle_compensation_speed = 200
; close_additional_fan_first_x_layers = 3
; close_fan_the_first_x_layers = 3
; complete_print_exhaust_fan_speed = 70
; conformal_hub_radius = 0
; conformal_infill = 0
; conformal_link_flip_layers = 0
; conformal_link_keep_layers = 1
; conformal_pole = layer
; conformal_ray_count = 0
; conformal_stagger = none
; cool_plate_temp = 0
; cool_plate_temp_initial_layer = 0
; cooling_filter_enabled = 0
; cooling_perimeter_transition_distance = 10
; cooling_slowdown_logic = uniform_cooling
; counter_coef_1 = 0
; counter_coef_2 = 0.008
; counter_coef_3 = -0.041
; counter_limit_max = 0.033
; counter_limit_min = -0.035
; counterbore_hole_bridging = none
; curr_bed_type = Textured PEI Plate
; default_acceleration = 6000
; default_ams_type = -1
; default_filament_colour = ""
; default_filament_profile = "Bambu PLA Basic @BBL A1"
; default_jerk = 0
; default_nozzle_volume_type = Standard
; default_print_profile = 0.20mm Standard @BBL A1
; deretraction_speed = 30
; detect_floating_vertical_shell = 1
; detect_narrow_internal_solid_infill = 1
; detect_overhang_wall = 1
; detect_thin_wall = 0
; diameter_limit = 50
; different_settings_to_system = enable_support;skeleton_infill_density;skin_infill_density;sparse_infill_density;sparse_infill_pattern;wall_loops;;
; draft_shield = disabled
; during_print_exhaust_fan_speed = 70
; elefant_foot_compensation = 0.075
; embedding_wall_into_infill = 0
; enable_arc_fitting = 1
; enable_circle_compensation = 0
; enable_filament_dynamic_map = 0
; enable_height_slowdown = 0
; enable_long_retraction_when_cut = 2
; enable_mixed_color_sublayer = 0
; enable_order_independent_overlap_carving = 0
; enable_overhang_bridge_fan = 1
; enable_overhang_speed = 1
; enable_pre_heating = 0
; enable_pressure_advance = 0
; enable_prime_tower = 0
; enable_support = 1
; enable_support_ironing = 0
; enable_tower_interface_features = 0
; enable_wrapping_detection = 0
; enforce_support_layers = 0
; eng_plate_temp = 70
; eng_plate_temp_initial_layer = 70
; ensure_vertical_shell_thickness = enabled
; exclude_object = 1
; extruder_ams_count = 1#0|4#0;1#0|4#0
; extruder_clearance_dist_to_rod = 56.5
; extruder_clearance_height_to_lid = 256
; extruder_clearance_height_to_rod = 25
; extruder_clearance_max_radius = 73
; extruder_colour = #018001
; extruder_max_nozzle_count = 1
; extruder_nozzle_stats = Standard#1
; extruder_nozzle_stats_new = Standard#1
; extruder_offset = 0x0
; extruder_printable_area = 
; extruder_type = Direct Drive
; extruder_variant_list = "Direct Drive Standard"
; fan_cooling_layer_time = 30
; fan_direction = undefine
; fan_max_speed = 40
; fan_min_speed = 5
; farthest_point_timelapse = 0
; filament_adaptive_volumetric_speed = 0
; filament_adhesiveness_category = 300
; filament_bridge_speed = 25
; filament_change_length = 10
; filament_change_length_nc = 10
; filament_colour = #000000
; filament_colour_type = 2
; filament_cooling_before_tower = 0
; filament_cost = 31.99
; filament_density = 1.25
; filament_dev_ams_drying_ams_limitations = 1;0
; filament_dev_ams_drying_heat_distortion_temperature = 75
; filament_dev_ams_drying_temperature = 65,65,55,55
; filament_dev_ams_drying_time = 12,12,12,12
; filament_dev_chamber_drying_bed_temperature = 80
; filament_dev_chamber_drying_time = 12
; filament_dev_drying_cooling_temperature = 55
; filament_dev_drying_softening_temperature = 60
; filament_diameter = 1.75
; filament_enable_overhang_speed = 1
; filament_end_gcode = "; filament end gcode \n\n"
; filament_extruder_compatibility = 0
; filament_extruder_variant = "Direct Drive Standard"
; filament_flow_ratio = 0.95
; filament_flush_temp = 0
; filament_flush_temp_fast = 0
; filament_flush_volumetric_speed = 0
; filament_ids = GFG50
; filament_is_mixed = 0
; filament_is_support = 0
; filament_long_retractions_when_cut = 1
; filament_map = 1
; filament_map_2 = 0
; filament_map_mode = Auto For Flush
; filament_max_volumetric_speed = 9
; filament_metal_stickiness = High
; filament_minimal_purge_on_wipe_tower = 15
; filament_mixed_components = ""
; filament_mixed_gradient = 0
; filament_mixed_gradient_curve = ""
; filament_mixed_gradient_per_part = 0
; filament_mixed_gradient_range = ""
; filament_mixed_sublayer_ratios = ""
; filament_multi_colour = #000000
; filament_notes = 
; filament_nozzle_map = 0
; filament_overhang_1_4_speed = 0
; filament_overhang_2_4_speed = 50
; filament_overhang_3_4_speed = 30
; filament_overhang_4_4_speed = 10
; filament_overhang_totally_speed = 10
; filament_pre_cooling_temperature = 0
; filament_pre_cooling_temperature_nc = 0
; filament_preheat_temperature_delta = 0
; filament_prime_volume = 45
; filament_prime_volume_nc = 60
; filament_printable = 3
; filament_ramming_travel_time = 0
; filament_ramming_travel_time_nc = 0
; filament_ramming_volumetric_speed = -1
; filament_ramming_volumetric_speed_nc = -1
; filament_retract_length_nc = 14
; filament_retraction_distances_when_cut = 18
; filament_scarf_gap = 0%
; filament_scarf_height = 10%
; filament_scarf_length = 10
; filament_scarf_seam_type = none
; filament_self_index = 1
; filament_settings_id = "Bambu PETG-CF @BBL A1 0.4 nozzle"
; filament_shrink = 100%
; filament_soluble = 0
; filament_start_gcode = "; filament start gcode\n{if (bed_temperature[current_extruder] >80)||(bed_temperature_initial_layer[current_extruder] >80)}M106 P3 S255\n{elsif (bed_temperature[current_extruder] >60)||(bed_temperature_initial_layer[current_extruder] >60)}M106 P3 S180\n{endif}\n\n{if activate_air_filtration[current_extruder] && support_air_filtration}\nM106 P3 S{during_print_exhaust_fan_speed_num[current_extruder]} \n{endif}"
; filament_tower_interface_pre_extrusion_dist = 10
; filament_tower_interface_pre_extrusion_length = 0
; filament_tower_interface_print_temp = -1
; filament_tower_interface_purge_volume = 20
; filament_tower_ironing_area = 4
; filament_type = PETG-CF
; filament_velocity_adaptation_factor = 1
; filament_vendor = "Bambu Lab"
; filament_volume_map = 0
; filename_format = {input_filename_base}_{filament_type[0]}_{print_time}.gcode
; fill_multiline = 1
; filter_out_gap_fill = 0
; first_layer_print_sequence = 0
; first_x_layer_fan_speed = 0
; first_x_layer_part_fan_speed = 0
; flush_into_infill = 0
; flush_into_objects = 0
; flush_into_support = 1
; flush_multiplier = 1
; flush_multiplier_fast = 1.2
; flush_volumes_matrix = 0
; flush_volumes_vector = 140,140
; full_fan_speed_layer = 0
; fuzzy_skin = none
; fuzzy_skin_first_layer = 0
; fuzzy_skin_mode = displacement
; fuzzy_skin_noise_type = classic
; fuzzy_skin_octaves = 4
; fuzzy_skin_persistence = 0.5
; fuzzy_skin_point_distance = 0.8
; fuzzy_skin_scale = 1
; fuzzy_skin_thickness = 0.3
; gap_infill_speed = 250
; gcode_add_line_number = 0
; gcode_flavor = marlin
; grab_length = 17.4
; group_algo_with_time = 0
; has_filament_switcher = 0
; has_scarf_joint_seam = 0
; head_wrap_detect_zone = 226x224,256x224,256x256,226x256
; hole_coef_1 = 0
; hole_coef_2 = -0.008
; hole_coef_3 = 0.23415
; hole_limit_max = 0.22
; hole_limit_min = 0.088
; host_type = octoprint
; hot_plate_temp = 70
; hot_plate_temp_initial_layer = 70
; hotend_cooling_rate = 2
; hotend_heating_rate = 2
; impact_strength_z = 10.7
; independent_support_layer_height = 1
; infill_combination = 0
; infill_direction = 45
; infill_instead_top_bottom_surfaces = 0
; infill_jerk = 9
; infill_lock_depth = 1
; infill_rotate_step = 0
; infill_shift_step = 0.4
; infill_wall_overlap = 15%
; initial_layer_acceleration = 500
; initial_layer_flow_ratio = 1
; initial_layer_infill_line_width = 0.5
; initial_layer_infill_speed = 105
; initial_layer_jerk = 9
; initial_layer_line_width = 0.5
; initial_layer_print_height = 0.2
; initial_layer_speed = 50
; initial_layer_travel_acceleration = 6000
; inner_wall_acceleration = 0
; inner_wall_jerk = 9
; inner_wall_line_width = 0.45
; inner_wall_speed = 300
; interface_shells = 0
; interlocking_beam = 0
; interlocking_beam_layer_count = 2
; interlocking_beam_width = 0.8
; interlocking_boundary_avoidance = 2
; interlocking_depth = 2
; interlocking_orientation = 22.5
; internal_bridge_support_thickness = 0.8
; internal_solid_infill_line_width = 0.42
; internal_solid_infill_pattern = zig-zag
; internal_solid_infill_speed = 250
; ironing_direction = 45
; ironing_fan_speed = -1
; ironing_flow = 10%
; ironing_inset = 0.21
; ironing_pattern = zig-zag
; ironing_spacing = 0.15
; ironing_speed = 30
; ironing_type = no ironing
; is_infill_first = 0
; layer_change_gcode = ; layer num/total_layer_count: {layer_num+1}/[total_layer_count]\n; update layer progress\nM73 L{layer_num+1}\nM991 S0 P{layer_num} ;notify layer change
; layer_height = 0.2
; line_width = 0.42
; locked_skeleton_infill_pattern = zigzag
; locked_skin_infill_pattern = crosszag
; long_retractions_when_cut = 0
; long_retractions_when_ec = 0
; machine_bed_mass_Y = 0
; machine_end_gcode = ;===== date: 20260513 =====================\nG392 S0 ;turn off nozzle clog detect\n\nM400 ; wait for buffer to clear\nG92 E0 ; zero the extruder\nG90\nG1 Z{max_layer_z + 0.4} F900 ; lower z a little\nG1 X0 Y{first_layer_center_no_wipe_tower[1]} F18000 ; move to safe pos\nG1 X-13.0 F3000 ; move to safe pos\n{if !spiral_mode && print_sequence != \"by object\"}\nM1002 judge_flag timelapse_record_flag\nM622 J1\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM400 P100\nM971 S11 C11 O0\nM991 S0 P-1 ;end timelapse at safe pos\nM623\n{endif}\n\nM140 S0 ; turn off bed\nM106 S0 ; turn off fan\nM106 P2 S0 ; turn off remote part cooling fan\nM106 P3 S0 ; turn off chamber cooling fan\n\n;G1 X27 F15000 ; wipe\n\n; pull back filament to AMS\nM620 S255\nG1 X267 F15000\nT255\nG1 X-28.5 F18000\nG1 X-48.2 F3000\nG1 X-28.5 F18000\nG1 X-48.2 F3000\nM621 S255\n\nM104 S0 ; turn off hotend\n\nM400 ; wait all motion done\nM17 S\nM17 Z0.4 ; lower z motor current to reduce impact if there is something in the bottom\n{if (max_layer_z + 100.0) < 256}\n    G1 Z{max_layer_z + 100.0} F600\n    G1 Z{max_layer_z +98.0}\n{else}\n    G1 Z256 F600\n    G1 Z256\n{endif}\nM400 P100\nM17 R ; restore z current\n\nG90\nG1 X-48 Y180 F3600\n\nM220 S100  ; Reset feedrate magnitude\nM201.2 K1.0 ; Reset acc magnitude\nM73.2   R1.0 ;Reset left time magnitude\nM1002 set_gcode_claim_speed_level : 0\n\n;=====printer finish  sound=========\nM17\nM400 S1\nM1006 S1\nM1006 A0 B20 L100 C37 D20 M40 E42 F20 N60\nM1006 A0 B10 L100 C44 D10 M60 E44 F10 N60\nM1006 A0 B10 L100 C46 D10 M80 E46 F10 N80\nM1006 A44 B20 L100 C39 D20 M60 E48 F20 N60\nM1006 A0 B10 L100 C44 D10 M60 E44 F10 N60\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N60\nM1006 A0 B10 L100 C39 D10 M60 E39 F10 N60\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N60\nM1006 A0 B10 L100 C44 D10 M60 E44 F10 N60\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N60\nM1006 A0 B10 L100 C39 D10 M60 E39 F10 N60\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N60\nM1006 A0 B10 L100 C48 D10 M60 E44 F10 N80\nM1006 A0 B10 L100 C0 D10 M60 E0 F10  N80\nM1006 A44 B20 L100 C49 D20 M80 E41 F20 N80\nM1006 A0 B20 L100 C0 D20 M60 E0 F20 N80\nM1006 A0 B20 L100 C37 D20 M30 E37 F20 N60\nM1006 W\n;=====printer finish  sound=========\n\n;M17 X0.8 Y0.8 Z0.5 ; lower motor current to 45% power\nM400\nM18 X Y Z\n\n
; machine_hotend_change_time = 0
; machine_load_filament_time = 25
; machine_max_acceleration_e = 5000,5000
; machine_max_acceleration_extruding = 12000,12000
; machine_max_acceleration_retracting = 5000,5000
; machine_max_acceleration_travel = 9000,9000
; machine_max_acceleration_x = 12000,12000
; machine_max_acceleration_y = 12000,12000
; machine_max_acceleration_z = 1500,1500
; machine_max_force_Y = 0
; machine_max_jerk_e = 3,3
; machine_max_jerk_x = 9,9
; machine_max_jerk_y = 9,9
; machine_max_jerk_z = 3,3
; machine_max_printed_mass = 0
; machine_max_speed_e = 30,30
; machine_max_speed_x = 500,200
; machine_max_speed_y = 500,200
; machine_max_speed_z = 30,30
; machine_min_extruding_rate = 0,0
; machine_min_travel_rate = 0,0
; machine_pause_gcode = M400 U1
; machine_prepare_compensation_time = 260
; machine_start_gcode = ;===== machine: A1 =========================\n;===== date: 20260513 ==================\nG392 S0\nM9833.2\n;M400\n;M73 P1.717\n\n;===== start to heat heatbead&hotend==========\nM1002 gcode_claim_action : 2\nM1002 set_filament_type:{filament_type[initial_no_support_extruder]}\nM104 S140\nM140 S[bed_temperature_initial_layer_single]\n\n;=====start printer sound ===================\nM17\nM400 S1\nM1006 S1\nM1006 A0 B10 L100 C37 D10 M60 E37 F10 N60\nM1006 A0 B10 L100 C41 D10 M60 E41 F10 N60\nM1006 A0 B10 L100 C44 D10 M60 E44 F10 N60\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N60\nM1006 A43 B10 L100 C46 D10 M70 E39 F10 N80\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N80\nM1006 A0 B10 L100 C43 D10 M60 E39 F10 N80\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N80\nM1006 A0 B10 L100 C41 D10 M80 E41 F10 N80\nM1006 A0 B10 L100 C44 D10 M80 E44 F10 N80\nM1006 A0 B10 L100 C49 D10 M80 E49 F10 N80\nM1006 A0 B10 L100 C0 D10 M80 E0 F10 N80\nM1006 A44 B10 L100 C48 D10 M60 E39 F10 N80\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N80\nM1006 A0 B10 L100 C44 D10 M80 E39 F10 N80\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N80\nM1006 A43 B10 L100 C46 D10 M60 E39 F10 N80\nM1006 W\nM18 \n;=====start printer sound ===================\n\n;=====avoid end stop =================\nG91\nG380 S2 Z40 F1200\nG380 S3 Z-15 F1200\nG90\n\n;===== reset machine status =================\n;M290 X39 Y39 Z8\nM204 S6000\n\nM630 S0 P0\nG91\nM17 Z0.3 ; lower the z-motor current\n\nG90\nM17 X0.65 Y1.2 Z0.6 ; reset motor current to default\nM960 S5 P1 ; turn on logo lamp\nG90\nM220 S100 ;Reset Feedrate\nM221 S100 ;Reset Flowrate\nM73.2   R1.0 ;Reset left time magnitude\n;M211 X0 Y0 Z0 ; turn off soft endstop to prevent protential logic problem\n\n;====== cog noise reduction=================\nM982.2 S1 ; turn on cog noise reduction\n\nM1002 gcode_claim_action : 13\n\nG28 X\nG91\nG1 Z5 F1200\nG90\nG0 X128 F30000\nG0 Y254 F3000\nG91\nG1 Z-5 F1200\n\nM109 S25 H140\n\nM17 E0.3\nM83\nG1 E10 F1200\nG1 E-0.5 F30\nM17 D\n\nG28 Z P0 T140; home z with low precision,permit 300deg temperature\nM104 S{nozzle_temperature_initial_layer[initial_extruder]}\n\nM1002 judge_flag build_plate_detect_flag\nM622 S1\n  G39.4\n  G90\n  G1 Z5 F1200\nM623\n\n;M400\n;M73 P1.717\n\n;===== prepare print temperature and material ==========\nM1002 gcode_claim_action : 24\n\nM400\n;G392 S1\nM211 X0 Y0 Z0 ;turn off soft endstop\nM975 S1 ; turn on\n\nG90\nG1 X-28.5 F30000\nG1 X-48.2 F3000\n\nM620 M ;enable remap\nM620 S[initial_no_support_extruder]A   ; switch material if AMS exist\n    M1002 gcode_claim_action : 4\n    M400\n    M1002 set_filament_type:UNKNOWN\n    M109 S[nozzle_temperature_initial_layer]\n{if (filament_type[initial_no_support_extruder] == \"PLA\") && (nozzle_diameter != 0.2)}\n    M104 S220\n{else}\n    M104 S250\n{endif}\n    M400\n    T[initial_no_support_extruder]\n    G1 X-48.2 F3000\n    M400\n\n{if (filament_type[initial_no_support_extruder] == \"PLA\") && (nozzle_diameter != 0.2)}\n    M620.1 E F{flush_volumetric_speeds[initial_no_support_extruder]/2.4053*60} T220\n    M109 S220 ;set nozzle to common flush temp\n{else}\n    M620.1 E F{flush_volumetric_speeds[initial_no_support_extruder]/2.4053*60} T{flush_temperatures[initial_no_support_extruder]}\n    M109 S250 ;set nozzle to common flush temp\n{endif}\n    M106 P1 S0\n    G92 E0\n    G1 E50 F200\n    M400\n    M1002 set_filament_type:{filament_type[initial_no_support_extruder]}\nM621 S[initial_no_support_extruder]A\n\n{if (filament_type[initial_no_support_extruder] == \"PLA\") && (nozzle_diameter != 0.2)}\n    M109 S220 H300\n{else}\n    M109 S{flush_temperatures[initial_no_support_extruder]} H300\n{endif}\nG92 E0\nG1 E50 F200 ; lower extrusion speed to avoid clog\nM400\nM106 P1 S178\nG92 E0\nG1 E5 F200\nM104 S{nozzle_temperature_initial_layer[initial_no_support_extruder]}\nG92 E0\nG1 E-0.5 F300\n\nG1 X-28.5 F30000\nG1 X-48.2 F3000\nG1 X-28.5 F30000 ;wipe and shake\nG1 X-48.2 F3000\nG1 X-28.5 F30000 ;wipe and shake\nG1 X-48.2 F3000\n\n;G392 S0\n\nM400\nM106 P1 S0\n;===== prepare print temperature and material end =====\n\n;M400\n;M73 P1.717\n\n;===== auto extrude cali start =========================\nM975 S1\n;G392 S1\n\nG90\nM83\nT1000\nG1 X-48.2 Y0 Z10 F10000\nM400\nM1002 set_filament_type:UNKNOWN\n\nM412 S1 ;  ===turn on  filament runout detection===\nM400 P10\nM620.3 W1; === turn on filament tangle detection===\nM400 S2\n\nM1002 set_filament_type:{filament_type[initial_no_support_extruder]}\n\n;M1002 set_flag extrude_cali_flag=1\nM1002 judge_flag extrude_cali_flag\n\nM622 J1\n    M1002 gcode_claim_action : 8\n\n    M109 S{nozzle_temperature[initial_extruder]}\n    G1 E10 F{outer_wall_volumetric_speed/2.4*60}\n    M983 F{outer_wall_volumetric_speed/2.4} A0.3 H[nozzle_diameter]; cali dynamic extrusion compensation\n\n    M106 P1 S255\n    M400 S5\n    G1 X-28.5 F18000\n    G1 X-48.2 F3000\n    G1 X-28.5 F18000 ;wipe and shake\n    G1 X-48.2 F3000\n    G1 X-28.5 F12000 ;wipe and shake\n    G1 X-48.2 F3000\n    M400\n    M106 P1 S0\n\n    M1002 judge_last_extrude_cali_success\n    M622 J0\n        M983 F{outer_wall_volumetric_speed/2.4} A0.3 H[nozzle_diameter]; cali dynamic extrusion compensation\n        M106 P1 S255\n        M400 S5\n        G1 X-28.5 F18000\n        G1 X-48.2 F3000\n        G1 X-28.5 F18000 ;wipe and shake\n        G1 X-48.2 F3000\n        G1 X-28.5 F12000 ;wipe and shake\n        M400\n        M106 P1 S0\n    M623\n    \n    G1 X-48.2 F3000\n    M400\n    M984 A0.1 E1 S1 F{outer_wall_volumetric_speed/2.4} H[nozzle_diameter]\n    M106 P1 S178\n    M400 S7\n    G1 X-28.5 F18000\n    G1 X-48.2 F3000\n    G1 X-28.5 F18000 ;wipe and shake\n    G1 X-48.2 F3000\n    G1 X-28.5 F12000 ;wipe and shake\n    G1 X-48.2 F3000\n    M400\n    M106 P1 S0\nM623 ; end of \"draw extrinsic para cali paint\"\n\n;G392 S0\n;===== auto extrude cali end ========================\n\n;M400\n;M73 P1.717\n\nM104 S170 ; prepare to wipe nozzle\nM106 S255 ; turn on fan\n\n;===== mech mode fast check start =====================\nM1002 gcode_claim_action : 3\n\nG1 X128 Y128 F20000\nG1 Z5 F1200\nM400 P200\nM970.3 Q1 A5 K0 O3\nM974 Q1 S2 P0\n\nM970.2 Q1 K1 W58 Z0.1\nM974 S2\n\nG1 X128 Y128 F20000\nG1 Z5 F1200\nM400 P200\nM970.3 Q0 A10 K0 O1\nM974 Q0 S2 P0\n\nM970.2 Q0 K1 W78 Z0.1\nM974 S2\n\nM975 S1\nG1 F30000\nG1 X0 Y5\nG28 X ; re-home XY\n\nG1 Z4 F1200\n\n;===== mech mode fast check end =======================\n\n;M400\n;M73 P1.717\n\n;===== wipe nozzle ===============================\nM1002 gcode_claim_action : 14\n\nM975 S1\nM106 S255 ; turn on fan (G28 has turn off fan)\nM211 S; push soft endstop status\nM211 X0 Y0 Z0 ;turn off Z axis endstop\n\n;===== remove waste by touching start =====\n\nM104 S170 ; set temp down to heatbed acceptable\n\nM83\nG1 E-1 F500\nG90\nM83\n\nM109 S170\nG0 X108 Y-0.5 F30000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X110 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X112 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X114 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X116 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X118 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X120 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X122 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X124 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X126 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X128 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X130 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X132 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X134 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X136 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X138 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X140 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X142 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X144 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X146 F10000\nG380 S3 Z-5 F1200\nG1 Z2 F1200\nG1 X148 F10000\nG380 S3 Z-5 F1200\n\nG1 Z5 F30000\n;===== remove waste by touching end =====\n\nG1 Z10 F1200\nG0 X118 Y261 F30000\nG1 Z5 F1200\nM109 S{nozzle_temperature_initial_layer[initial_extruder]-50}\n\nG28 Z P0 T300; home z with low precision,permit 300deg temperature\nG29.2 S0 ; turn off ABL\nM104 S140 ; prepare to abl\nG0 Z5 F20000\n\nG0 X128 Y261 F20000  ; move to exposed steel surface\nG0 Z-1.01 F1200      ; stop the nozzle\n\nG91\nG2 I1 J0 X2 Y0 F2000.1\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\n\nG90\nG1 Z10 F1200\n\n;===== brush material wipe nozzle =====\n\nG90\nG1 Y250 F30000\nG1 X55\nG1 Z1.300 F1200\nG1 Y262.5 F6000\nG91\nG1 X-35 F30000\nG1 Y-0.5\nG1 X45\nG1 Y-0.5\nG1 X-45\nG1 Y-0.5\nG1 X45\nG1 Y-0.5\nG1 X-45\nG1 Y-0.5\nG1 X45\nG1 Z5.000 F1200\n\nG90\nG1 X30 Y250.000 F30000\nG1 Z1.300 F1200\nG1 Y262.5 F6000\nG91\nG1 X35 F30000\nG1 Y-0.5\nG1 X-45\nG1 Y-0.5\nG1 X45\nG1 Y-0.5\nG1 X-45\nG1 Y-0.5\nG1 X45\nG1 Y-0.5\nG1 X-45\nG1 Z10.000 F1200\n\n;===== brush material wipe nozzle end =====\n\nG90\n;G0 X128 Y261 F20000  ; move to exposed steel surface\nG1 Y250 F30000\nG1 X138\nG1 Y261\nG0 Z-1.01 F1200      ; stop the nozzle\n\nG91\nG2 I1 J0 X2 Y0 F2000.1\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\nG2 I1 J0 X2\nG2 I-0.75 J0 X-1.5\n\nM109 S140\nM106 S255 ; turn on fan (G28 has turn off fan)\n\nM211 R; pop softend status\n\n;===== wipe nozzle end ================================\n\n;M400\n;M73 P1.717\n\n;===== bed leveling ==================================\nM1002 judge_flag g29_before_print_flag\n\nG90\nG1 Z5 F1200\nG1 X0 Y0 F30000\nG29.2 S1 ; turn on ABL\n\nM190 S[bed_temperature_initial_layer_single]; ensure bed temp\nM109 S140\nM106 S0 ; turn off fan , too noisy\n\nM622 J1\n    M1002 gcode_claim_action : 1\n    G29 A1 X{first_layer_print_min[0]} Y{first_layer_print_min[1]} I{first_layer_print_size[0]} J{first_layer_print_size[1]}\n    M400\n    M500 ; save cali data\nM623\n;===== bed leveling end ================================\n\n;===== home after wipe mouth============================\nM1002 judge_flag g29_before_print_flag\nM622 J0\n\n    M1002 gcode_claim_action : 13\n    G28\n\nM623\n\n;===== home after wipe mouth end =======================\n\n;M400\n;M73 P1.717\n\nG1 X108.000 Y-0.500 F30000\nG1 Z0.300 F1200\nM400\nG2814 Z0.32\n\nM104 S{nozzle_temperature_initial_layer[initial_extruder]} ; prepare to print\n\n;===== nozzle load line ===============================\n;G90\n;M83\n;G1 Z5 F1200\n;G1 X88 Y-0.5 F20000\n;G1 Z0.3 F1200\n\n;M109 S{nozzle_temperature_initial_layer[initial_extruder]}\n\n;G1 E2 F300\n;G1 X168 E4.989 F6000\n;G1 Z1 F1200\n;===== nozzle load line end ===========================\n\n;===== extrude cali test ===============================\n\nM400\n    M900 S\n    M900 C\n    G90\n    M83\n\n    M109 S{nozzle_temperature_initial_layer[initial_extruder]}\n    G0 X128 E8  F{outer_wall_volumetric_speed/(24/20)    * 60}\n    G0 X133 E.3742  F{outer_wall_volumetric_speed/(0.3*0.5)/4     * 60}\n    G0 X138 E.3742  F{outer_wall_volumetric_speed/(0.3*0.5)     * 60}\n    G0 X143 E.3742  F{outer_wall_volumetric_speed/(0.3*0.5)/4     * 60}\n    G0 X148 E.3742  F{outer_wall_volumetric_speed/(0.3*0.5)     * 60}\n    G0 X153 E.3742  F{outer_wall_volumetric_speed/(0.3*0.5)/4     * 60}\n    G91\n    G1 X1 Z-0.300\n    G1 X4\n    G1 Z1 F1200\n    G90\n    M400\n\nM900 R\n\nM1002 judge_flag extrude_cali_flag\nM622 J1\n    G90\n    G1 X108.000 Y1.000 F30000\n    G91\n    G1 Z-0.700 F1200\n    G90\n    M83\n    G0 X128 E10  F{outer_wall_volumetric_speed/(24/20)    * 60}\n    G0 X133 E.3742  F{outer_wall_volumetric_speed/(0.3*0.5)/4     * 60}\n    G0 X138 E.3742  F{outer_wall_volumetric_speed/(0.3*0.5)     * 60}\n    G0 X143 E.3742  F{outer_wall_volumetric_speed/(0.3*0.5)/4     * 60}\n    G0 X148 E.3742  F{outer_wall_volumetric_speed/(0.3*0.5)     * 60}\n    G0 X153 E.3742  F{outer_wall_volumetric_speed/(0.3*0.5)/4     * 60}\n    G91\n    G1 X1 Z-0.300\n    G1 X4\n    G1 Z1 F1200\n    G90\n    M400\nM623\n\nG1 Z0.2\n\n;M400\n;M73 P1.717\n\n;========turn off light and wait extrude temperature =============\nM1002 gcode_claim_action : 0\nM400\n\n;===== for Textured PEI Plate , lower the nozzle as the nozzle was touching topmost of the texture when homing ==\n;curr_bed_type={curr_bed_type}\n{if curr_bed_type==\"Textured PEI Plate\"}\nG29.1 Z{-0.02} ; for Textured PEI Plate\n{endif}\n\nM960 S1 P0 ; turn off laser\nM960 S2 P0 ; turn off laser\nM106 S0 ; turn off fan\nM106 P2 S0 ; turn off big fan\nM106 P3 S0 ; turn off chamber fan\n\nM975 S1 ; turn on mech mode supression\nG90\nM83\nT1000\n\nM211 X0 Y0 Z0 ;turn off soft endstop\n;G392 S1 ; turn on clog detection\nM1007 S1 ; turn on mass estimation\nG29.4\n
; machine_switch_extruder_time = 0
; machine_unload_filament_time = 29
; master_extruder_id = 1
; max_bridge_length = 0
; max_layer_height = 0.28
; max_travel_detour_distance = 0
; min_bead_width = 85%
; min_feature_size = 25%
; min_layer_height = 0.08
; minimum_sparse_infill_area = 15
; mmu_segmented_region_interlocking_depth = 0
; mmu_segmented_region_max_width = 0
; modifier_ignore_infill = 0
; monotonic_travel_into_wall = 0%
; no_slow_down_for_cooling_on_outwalls = 0
; nozzle_diameter = 0.4
; nozzle_flush_dataset = 0
; nozzle_height = 4.76
; nozzle_temperature = 255
; nozzle_temperature_initial_layer = 255
; nozzle_temperature_range_high = 270
; nozzle_temperature_range_low = 240
; nozzle_volume = 92
; nozzle_volume_type = Standard
; only_one_wall_first_layer = 0
; ooze_prevention = 0
; other_layers_print_sequence = 0
; other_layers_print_sequence_nums = 0
; outer_wall_acceleration = 5000
; outer_wall_jerk = 9
; outer_wall_line_width = 0.42
; outer_wall_speed = 200
; overhang_1_4_speed = 0
; overhang_2_4_speed = 50
; overhang_3_4_speed = 30
; overhang_4_4_speed = 10
; overhang_fan_speed = 100
; overhang_fan_threshold = 10%
; overhang_threshold_participating_cooling = 95%
; overhang_totally_speed = 10
; override_filament_scarf_seam_setting = 0
; override_process_overhang_speed = 0
; periodic_modifier = 0
; periodic_modifier_apply_layers = 1
; periodic_modifier_skip_layers = 1
; physical_extruder_map = 0
; post_process = 
; pre_start_fan_time = 0
; precise_outer_wall = 0
; precise_z_height = 0
; pressure_advance = 0.02
; prime_tower_brim_width = 3
; prime_tower_enable_framework = 0
; prime_tower_extra_rib_length = 0
; prime_tower_fillet_wall = 1
; prime_tower_flat_ironing = 0
; prime_tower_infill_gap = 150%
; prime_tower_lift_height = -1
; prime_tower_lift_speed = 90
; prime_tower_max_speed = 90
; prime_tower_rib_wall = 1
; prime_tower_rib_width = 8
; prime_tower_skip_points = 1
; prime_tower_width = 35
; prime_volume_mode = Default
; print_compatible_printers = "Bambu Lab A1 0.4 nozzle"
; print_extruder_id = 1
; print_extruder_variant = "Direct Drive Standard"
; print_flow_ratio = 1
; print_in_clockwise = 0
; print_sequence = by layer
; print_settings_id = 0.20mm Standard @BBL A1
; printable_area = 0x0,256x0,256x256,0x256
; printable_height = 256
; printer_extruder_id = 1
; printer_extruder_variant = "Direct Drive Standard"
; printer_model = Bambu Lab A1
; printer_notes = 
; printer_settings_id = Bambu Lab A1 0.4 nozzle
; printer_structure = i3
; printer_technology = FFF
; printer_variant = 0.4
; printhost_authorization_type = key
; printhost_ssl_ignore_revoke = 0
; printing_by_object_gcode = 
; process_notes = 
; raft_contact_distance = 0.1
; raft_expansion = 1.5
; raft_first_layer_density = 90%
; raft_first_layer_expansion = -1
; raft_layers = 0
; reduce_crossing_wall = 0
; reduce_fan_stop_start_freq = 1
; reduce_infill_retraction_mode = Auto
; required_nozzle_HRC = 40
; resolution = 0.012
; retract_before_wipe = 0%
; retract_length_toolchange = 2
; retract_lift_above = 0
; retract_lift_below = 255
; retract_restart_extra = 0
; retract_restart_extra_toolchange = 0
; retract_when_changing_layer = 1
; retraction_distances_when_cut = 18
; retraction_distances_when_ec = 0
; retraction_length = 0.8
; retraction_minimum_travel = 1
; retraction_speed = 30
; role_base_wipe_speed = 1
; scan_first_layer = 0
; scarf_angle_threshold = 155
; seam_gap = 15%
; seam_placement_away_from_overhangs = 0
; seam_position = aligned
; seam_slope_conditional = 1
; seam_slope_entire_loop = 0
; seam_slope_gap = 0
; seam_slope_inner_walls = 1
; seam_slope_min_length = 10
; seam_slope_start_height = 10%
; seam_slope_steps = 10
; seam_slope_type = none
; silent_mode = 0
; single_extruder_multi_material = 1
; skeleton_infill_density = 25%
; skeleton_infill_line_width = 0.45
; skin_infill_density = 25%
; skin_infill_depth = 2
; skin_infill_line_width = 0.45
; skirt_distance = 2
; skirt_height = 1
; skirt_loops = 0
; skirt_per_object = 1
; slice_closing_radius = 0.049
; slicing_mode = regular
; slow_down_for_layer_cooling = 1
; slow_down_layer_time = 6
; slow_down_min_speed = 10
; slowdown_end_acc = 100000
; slowdown_end_height = 400
; slowdown_end_speed = 1000
; slowdown_start_acc = 100000
; slowdown_start_height = 0
; slowdown_start_speed = 1000
; small_perimeter_speed = 50%
; small_perimeter_threshold = 0
; smooth_coefficient = 80
; smooth_speed_discontinuity_area = 1
; solid_infill_filament = 0
; sparse_infill_acceleration = 100%
; sparse_infill_anchor = 400%
; sparse_infill_anchor_max = 20
; sparse_infill_density = 25%
; sparse_infill_filament = 0
; sparse_infill_lattice_angle_1 = -45
; sparse_infill_lattice_angle_2 = 45
; sparse_infill_line_width = 0.45
; sparse_infill_pattern = gyroid
; sparse_infill_speed = 270
; spiral_mode = 0
; spiral_mode_max_xy_smoothing = 200%
; spiral_mode_smooth = 0
; standby_temperature_delta = -5
; start_end_points = 30x-3,54x245
; sub_top_surface_pattern = monotonic
; supertack_plate_temp = 70
; supertack_plate_temp_initial_layer = 70
; support_air_filtration = 0
; support_angle = 0
; support_base_pattern = default
; support_base_pattern_spacing = 2.5
; support_bottom_interface_spacing = 0.5
; support_bottom_z_distance = 0.2
; support_chamber_temp_control = 0
; support_cooling_filter = 0
; support_critical_regions_only = 0
; support_expansion = 0
; support_fast_purge_mode = 0
; support_filament = 0
; support_interface_bottom_layers = 2
; support_interface_filament = 0
; support_interface_loop_pattern = 0
; support_interface_not_for_body = 1
; support_interface_pattern = auto
; support_interface_spacing = 0.5
; support_interface_speed = 80
; support_interface_top_layers = 2
; support_ironing_direction = 0
; support_ironing_flow = 10%
; support_ironing_inset = 0
; support_ironing_pattern = zig-zag
; support_ironing_spacing = 0.15
; support_ironing_speed = 30
; support_line_width = 0.42
; support_object_first_layer_gap = 0.2
; support_object_skip_flush = 0
; support_object_xy_distance = 0.35
; support_on_build_plate_only = 0
; support_remove_small_overhang = 1
; support_speed = 150
; support_style = default
; support_threshold_angle = 30
; support_top_z_distance = 0.2
; support_type = tree(auto)
; symmetric_infill_y_axis = 0
; temperature_vitrification = 70
; template_custom_gcode = 
; textured_plate_temp = 70
; textured_plate_temp_initial_layer = 70
; thick_bridges = 0
; thumbnail_size = 50x50
; time_lapse_gcode = ;===================== date: 20250206 =====================\n{if !spiral_mode && print_sequence != \"by object\"}\n; don't support timelapse gcode in spiral_mode and by object sequence for I3 structure printer\n; SKIPPABLE_START\n; SKIPTYPE: timelapse\nM622.1 S1 ; for prev firmware, default turned on\nM1002 judge_flag timelapse_record_flag\nM622 J1\nG92 E0\nG1 Z{max_layer_z + 0.4}\nG1 X0 Y{first_layer_center_no_wipe_tower[1]} F18000 ; move to safe pos\nG1 X-48.2 F3000 ; move to safe pos\nM400\nM1004 S5 P1  ; external shutter\nM400 P300\nM971 S11 C11 O0\nG92 E0\nG1 X0 F18000\nM623\n\n; SKIPTYPE: head_wrap_detect\nM622.1 S1\nM1002 judge_flag g39_3rd_layer_detect_flag\nM622 J1\n    ; enable nozzle clog detect at 3rd layer\n    {if layer_num == 2}\n      M400\n      G90\n      M83\n      M204 S5000\n      G0 Z2 F4000\n      G0 X261 Y250 F20000\n      M400 P200\n      G39 S1\n      G0 Z2 F4000\n    {endif}\n\n\n    M622.1 S1\n    M1002 judge_flag g39_detection_flag\n    M622 J1\n      {if !in_head_wrap_detect_zone}\n        M622.1 S0\n        M1002 judge_flag g39_mass_exceed_flag\n        M622 J1\n        {if layer_num > 2}\n            G392 S0\n            M400\n            G90\n            M83\n            M204 S5000\n            G0 Z{max_layer_z + 0.4} F4000\n            G39.3 S1\n            G0 Z{max_layer_z + 0.4} F4000\n            G392 S0\n          {endif}\n        M623\n    {endif}\n    M623\nM623\n; SKIPPABLE_END\n{endif}\n
; timelapse_type = 0
; top_area_threshold = 200%
; top_color_penetration_layers = 5
; top_one_wall_type = all top
; top_shell_layers = 5
; top_shell_thickness = 1
; top_solid_infill_flow_ratio = 1
; top_surface_acceleration = 2000
; top_surface_density = 100%
; top_surface_jerk = 9
; top_surface_line_width = 0.42
; top_surface_pattern = monotonicline
; top_surface_speed = 200
; top_z_overrides_xy_distance = 0
; travel_acceleration = 10000
; travel_jerk = 9
; travel_short_distance_acceleration = 250
; travel_speed = 700
; travel_speed_z = 0
; tree_support_branch_angle = 45
; tree_support_branch_diameter = 2
; tree_support_branch_diameter_angle = 5
; tree_support_branch_distance = 5
; tree_support_wall_count = -1
; upward_compatible_machine = "Bambu Lab H2D 0.4 nozzle";"Bambu Lab H2D Pro 0.4 nozzle";"Bambu Lab H2S 0.4 nozzle";"Bambu Lab P2S 0.4 nozzle";"Bambu Lab H2C 0.4 nozzle";"Bambu Lab X2D 0.4 nozzle";"Bambu Lab A2L 0.4 nozzle"
; use_firmware_retraction = 0
; use_relative_e_distances = 1
; vertical_shell_speed = 80%
; volumetric_speed_coefficients = "0 0 0 0 0 0"
; wall_distribution_count = 1
; wall_filament = 0
; wall_generator = classic
; wall_loops = 4
; wall_sequence = inner wall/outer wall
; wall_transition_angle = 10
; wall_transition_filter_deviation = 25%
; wall_transition_length = 100%
; wipe = 1
; wipe_distance = 2
; wipe_speed = 80%
; wipe_tower_no_sparse_layers = 0
; wipe_tower_rotation_angle = 0
; wipe_tower_x = 14.9999,14.9999,14.9999
; wipe_tower_y = 216.972,216.972,216.972
; wrapping_detection_gcode = 
; wrapping_detection_layers = 20
; wrapping_exclude_area = 
; xy_contour_compensation = 0
; xy_hole_compensation = 0
; z_direction_outwall_speed_continuous = 0
; z_hop = 0.4
; z_hop_types = Auto Lift
; CONFIG_BLOCK_END
; --- Ausschnitt Layer 1 ---
; CHANGE_LAYER
; Z_HEIGHT: 0.2
; LAYER_HEIGHT: 0.2
G1 E-.8 F1800
; layer num/total_layer_count: 1/75
; update layer progress
M73 L1
M991 S0 P0 ;notify layer change
M106 S0
; OBJECT_ID: 199
; start printing object, unique label id: 199
M624 AQAAAAAAAAA=
G1 X60.394 Y142.064 F42000
M204 S6000
G1 Z.4
G1 Z.2
G1 E.8 F1800
; FEATURE: Inner wall
; LINE_WIDTH: 0.5
G1 F3000
M204 S500
G1 X61.325 Y142.051 E.0336
G1 X61.795 Y142.044 E.01699
G1 X63.817 Y142.129 E.07305
G1 X65.83 Y142.325 E.07305
G1 X67.83 Y142.633 E.07306
G1 X69.81 Y143.052 E.07305
G1 X71.763 Y143.581 E.07307
G1 X73.684 Y144.216 E.07304
G1 X75.566 Y144.958 E.07305
G1 X77.405 Y145.803 E.07307
G1 X79.193 Y146.749 E.07305
G1 X80.926 Y147.793 E.07304
G1 X82.216 Y148.672 E.05636
G1 X82.276 Y147.766 E.03275
G3 X87.289 Y143.325 I5.092 J.698 E.26338
G1 X91.345 Y143.325 E.14644
G3 X96.398 Y148.379 I-.047 J5.1 E.28589
G1 X96.398 Y152.434 E.14644
G3 X91.957 Y157.448 I-5.139 J-.079 E.26338
G1 X91.064 Y157.506 E.03229
G1 X92.2 Y159.225 E.07438
G1 X93.22 Y160.972 E.07304
G1 X94.141 Y162.774 E.07307
G1 X94.961 Y164.624 E.07307
G1 X95.676 Y166.516 E.07303
G1 X96.285 Y168.446 E.07307
G1 X96.786 Y170.406 E.07305
G1 X97.177 Y172.391 E.07304
G1 X97.458 Y174.396 E.07308
G1 X97.626 Y176.411 E.07303
G1 X97.682 Y178.434 E.07306
G1 X97.626 Y180.457 E.07306
G1 X97.458 Y182.472 E.07303
G1 X97.177 Y184.477 E.07308
G1 X96.786 Y186.462 E.07305
G1 X96.285 Y188.422 E.07304
G1 X95.676 Y190.352 E.07308
G1 X94.961 Y192.244 E.07303
G1 X94.141 Y194.094 E.07307
G1 X93.22 Y195.896 E.07307
G1 X92.2 Y197.643 E.07303
G1 X91.085 Y199.331 E.07307
G1 X90.769 Y199.756 E.0191
G3 X96.398 Y204.773 I.52 J5.083 E.30624
G1 X96.398 Y228.489 E.85628
G3 X91.345 Y233.543 I-5.1 J-.047 E.28589
G1 X69.755 Y233.543 E.7795
G3 X65.6 Y225.537 I.074 J-5.119 E.39843
G1 X65.996 Y225.038 E.02298
G1 X79.478 Y210.221 E.72331
G1 X79.327 Y210.038 E.00856
G1 X77.405 Y211.065 E.0787
G1 X75.566 Y211.91 E.07306
G1 X73.684 Y212.651 E.07306
G1 X71.763 Y213.287 E.07305
G1 X69.81 Y213.816 E.07306
G1 X67.83 Y214.234 E.07305
G1 X65.83 Y214.543 E.07306
G1 X63.817 Y214.739 E.07305
G1 X61.795 Y214.824 E.07305
G1 X59.772 Y214.795 E.07307
G1 X57.754 Y214.655 E.07304
G1 X55.746 Y214.402 E.07306
G1 X53.756 Y214.039 E.07305
G1 X51.789 Y213.565 E.07305
G1 X49.851 Y212.983 E.07306
G1 X47.949 Y212.294 E.07304
G1 X46.087 Y211.5 E.07307
G1 X44.273 Y210.604 E.07304
G1 X43.22 Y210.009 E.0437
G1 X43.074 Y210.191 E.00844
G1 X56.583 Y225.038 E.72476
G3 X53.458 Y233.499 I-3.827 J3.394 E.39868
G1 X52.823 Y233.543 E.02296
G1 X31.234 Y233.543 E.7795
G3 X26.181 Y228.489 I.047 J-5.1 E.28589
G1 X26.181 Y204.773 E.85628
G3 X30.768 Y199.744 I5.108 J.053 E.269
G3 X31.809 Y199.756 I.463 J5.253 E.03763
G1 X30.925 Y198.495 E.0556
G1 X29.857 Y196.776 E.07306
G1 X28.886 Y195.001 E.07306
G1 X28.015 Y193.175 E.07306
G1 X27.248 Y191.303 E.07304
G1 X26.585 Y189.391 E.07305
G1 X26.029 Y187.445 E.07308
G1 X25.583 Y185.472 E.07302
G1 X25.247 Y183.476 E.07308
G1 X25.023 Y181.466 E.07303
G1 X24.911 Y179.453 E.07279
G1 X24.911 Y177.415 E.07361
G1 X25.023 Y175.402 E.07279
G1 X25.247 Y173.392 E.07303
G1 X25.583 Y171.396 E.07308
G1 X26.029 Y169.423 E.07302
G1 X26.585 Y167.477 E.07308
G1 X27.247 Y165.565 E.07305
G1 X28.015 Y163.693 E.07305
G1 X28.886 Y161.867 E.07305
G1 X29.857 Y160.092 E.07306
G1 X30.925 Y158.373 E.07306
G1 X31.532 Y157.507 E.03817
G1 X30.622 Y157.448 E.03292
G3 X26.181 Y152.434 I.696 J-5.09 E.2634
G1 X26.181 Y148.379 E.14644
G3 X31.234 Y143.325 I5.1 J.047 E.28589
G1 X35.29 Y143.325 E.14644
G3 X40.303 Y147.766 I-.079 J5.139 E.26338
G1 X40.362 Y148.673 E.0328
G1 X40.808 Y148.351 E.01985
G1 X42.503 Y147.264 E.07271
G1 X44.273 Y146.264 E.07341
G1 X46.087 Y145.368 E.07304
G1 X47.949 Y144.574 E.07307
G1 X49.851 Y143.885 E.07304
G1 X51.789 Y143.303 E.07306
G1 X53.756 Y142.829 E.07305
G1 X55.746 Y142.466 E.07305
G1 X57.754 Y142.213 E.07306
G1 X59.772 Y142.073 E.07304
G1 X60.334 Y142.065 E.02031
M204 S6000
G1 X60.401 Y142.521 F42000
G1 F3000
M204 S500
G1 X61.331 Y142.508 E.0336
G1 X61.789 Y142.502 E.01653
G1 X63.785 Y142.585 E.07213
G1 X65.773 Y142.779 E.07213
G1 X67.748 Y143.083 E.07214
G1 X69.703 Y143.497 E.07213
G1 X71.631 Y144.018 E.07215
G1 X73.528 Y144.646 E.07212
G1 X75.387 Y145.379 E.07214
G1 X77.202 Y146.213 E.07214
G1 X78.968 Y147.147 E.07214
G1 X80.679 Y148.178 E.07212
G3 X82.863 Y149.71 I-22.936 J35.021 E.09631
G1 X82.73 Y149.042 E.02459
G3 X87.304 Y143.782 I4.633 J-.589 E.28408
G1 X91.33 Y143.782 E.14536
G3 X95.941 Y148.394 I-.034 J4.645 E.26101
G1 X95.941 Y152.419 E.14536
G3 X91.897 Y156.994 I-4.68 J-.063 E.24015
G3 X90.012 Y156.86 I-.572 J-5.309 E.06859
G3 X91.093 Y158.378 I-13.097 J10.468 E.0673
G1 X91.812 Y159.466 E.0471
G1 X92.819 Y161.192 E.07213
G1 X93.728 Y162.971 E.07214
G1 X94.537 Y164.798 E.07214
G1 X95.244 Y166.666 E.07212
G1 X95.845 Y168.572 E.07215
G1 X96.34 Y170.507 E.07213
G1 X96.726 Y172.467 E.07213
G1 X97.003 Y174.446 E.07216
G1 X97.17 Y176.437 E.07212
G1 X97.225 Y178.434 E.07214
G1 X97.17 Y180.431 E.07214
G1 X97.003 Y182.422 E.07212
G1 X96.726 Y184.401 E.07215
G1 X96.34 Y186.361 E.07214
G1 X95.845 Y188.296 E.07212
G1 X95.244 Y190.202 E.07215
G1 X94.537 Y192.07 E.07212
G1 X93.728 Y193.897 E.07214
G1 X92.818 Y195.676 E.07215
G1 X91.812 Y197.402 E.07212
G1 X90.71 Y199.069 E.07214
G1 X89.694 Y200.435 E.06148
G1 X90.525 Y200.239 E.03083
G3 X95.941 Y204.789 I.745 J4.611 E.28972
G1 X95.941 Y228.474 E.85519
G3 X91.33 Y233.086 I-4.645 J-.034 E.26101
G1 X69.771 Y233.086 E.7784
G3 X66.344 Y225.334 I.054 J-4.657 E.38439
G1 X82.106 Y208.011 E.84563
G1 X81.946 Y207.827 E.0088
G1 X80.679 Y208.69 E.05534
G1 X78.968 Y209.72 E.07213
G1 X77.202 Y210.655 E.07214
G1 X75.387 Y211.489 E.07214
G1 X73.528 Y212.222 E.07214
G1 X71.631 Y212.849 E.07213
G1 X69.703 Y213.371 E.07214
G1 X67.748 Y213.785 E.07213
G1 X65.773 Y214.089 E.07214
G1 X63.785 Y214.283 E.07213
G1 X61.789 Y214.366 E.07213
G1 X59.791 Y214.339 E.07215
G1 X59.276 Y214.303 E.01865
G1 X57.798 Y214.2 E.05347
G1 X55.816 Y213.95 E.07214
G1 X53.85 Y213.591 E.07213
G1 X51.908 Y213.124 E.07213
G1 X49.995 Y212.549 E.07214
G1 X48.116 Y211.868 E.07213
G1 X46.278 Y211.084 E.07215
G1 X44.487 Y210.2 E.07212
G1 X42.739 Y209.212 E.0725
G1 X41.065 Y208.139 E.07179
G1 X40.644 Y207.835 E.01876
G1 X40.48 Y208.019 E.00893
G1 X56.234 Y225.334 E.84525
G3 X57.332 Y227.532 I-3.445 J3.093 E.08978
G1 X57.383 Y227.933 E.01459
G3 X52.808 Y233.086 I-4.626 J.5 E.28014
G1 X31.249 Y233.086 E.7784
G3 X26.638 Y228.474 I.034 J-4.645 E.261
G1 X26.638 Y204.789 E.85519
G3 X32.606 Y200.369 I4.647 J.036 E.31064
G1 X32.711 Y200.205 E.00703
G1 X32.453 Y199.879 E.01502
G1 X31.306 Y198.243 E.07213
G1 X30.252 Y196.546 E.07214
G1 X29.293 Y194.793 E.07214
G1 X28.433 Y192.989 E.07214
G1 X27.675 Y191.141 E.07212
G1 X27.021 Y189.253 E.07214
G1 X26.472 Y187.332 E.07215
G1 X26.032 Y185.384 E.07211
G1 X25.7 Y183.413 E.07216
G1 X25.478 Y181.428 E.07212
G1 X25.368 Y179.441 E.07186
G1 X25.368 Y177.427 E.0727
G1 X25.478 Y175.44 E.07186
G1 X25.7 Y173.455 E.07212
G1 X26.032 Y171.484 E.07216
G1 X26.472 Y169.536 E.07211
G1 X27.021 Y167.614 E.07216
G1 X27.675 Y165.727 E.07214
G1 X28.433 Y163.879 E.07213
G1 X29.293 Y162.075 E.07214
G1 X30.252 Y160.322 E.07214
G1 X31.306 Y158.625 E.07214
G1 X32.54 Y156.866 E.07759
G3 X26.638 Y152.42 I-1.232 J-4.505 E.30779
G1 X26.638 Y148.394 E.14536
G3 X31.249 Y143.782 I4.645 J.034 E.261
G1 X35.275 Y143.782 E.14536
G3 X39.534 Y146.653 I-.068 J4.697 E.19622
G3 X39.717 Y149.703 I-4.532 J1.802 E.11221
G1 X41.065 Y148.729 E.06004
G1 X42.739 Y147.656 E.07179
G1 X44.487 Y146.668 E.0725
G1 X46.278 Y145.783 E.07212
G1 X48.116 Y145 E.07215
G1 X49.995 Y144.319 E.07213
G1 X51.908 Y143.744 E.07214
G1 X53.85 Y143.276 E.07214
G1 X55.816 Y142.917 E.07213
G1 X57.798 Y142.668 E.07214
G1 X59.791 Y142.529 E.07212
G1 X60.341 Y142.522 E.01985
; WIPE_START
G1 X61.331 Y142.508 E-.37645
G1 X61.789 Y142.502 E-.17401
G1 X62.34 Y142.525 E-.20954
; WIPE_END
G1 E-.04 F1800
M204 S6000
G1 X62.708 Y150.148 Z.6 F42000
G1 X66.375 Y226.032 Z.6
G1 Z.2
G1 E.8 F1800
G1 F3000
M204 S500
G1 X66.693 Y225.631 E.01848
G1 X88.204 Y201.988 E1.15411
G3 X90.965 Y200.655 I3.049 J2.79 E.1134
G3 X95.484 Y204.804 I.323 J4.184 E.24839
G1 X95.484 Y228.459 E.8541
G3 X91.315 Y232.628 I-4.191 J-.021 E.23612
G1 X69.786 Y232.628 E.7773
G3 X66.342 Y226.082 I.038 J-4.199 E.32675
M204 S6000
G1 X66.735 Y226.317 F42000
; FEATURE: Outer wall
G1 F3000
M204 S500
G3 X67.041 Y225.927 I3.089 J2.112 E.01793
G1 X88.532 Y202.307 E1.153
G3 X91.01 Y201.11 I2.73 J2.487 E.10181
G3 X95.027 Y204.819 I.278 J3.729 E.22141
G1 X95.027 Y228.445 E.85301
G3 X91.3 Y232.171 I-3.736 J-.009 E.21124
G1 X69.802 Y232.171 E.7762
G3 X66.701 Y226.367 I.022 J-3.742 E.29033
; WIPE_START
G1 X67.041 Y225.927 E-.21128
G1 X68.013 Y224.859 E-.54872
; WIPE_END
G1 E-.04 F1800
M204 S6000
G1 X61.638 Y220.662 Z.6 F42000
G1 X31.228 Y200.643 Z.6
G1 Z.2
G1 E.8 F1800
; FEATURE: Inner wall
G1 F3000
M204 S500
G3 X34.374 Y201.988 I.051 J4.233 E.12718
G1 X55.886 Y225.631 E1.1541
G3 X56.93 Y227.991 I-3.206 J2.829 E.09466
G3 X52.792 Y232.628 I-4.172 J.442 E.25269
G1 X31.264 Y232.628 E.7773
G3 X27.095 Y228.459 I.021 J-4.191 E.23612
G1 X27.095 Y204.804 E.8541
G3 X31.168 Y200.644 I4.202 J.041 E.23222
M204 S6000
G1 X31.244 Y201.1 F42000
; FEATURE: Outer wall
G1 F3000
M204 S500
G3 X34.046 Y202.307 I.034 J3.777 E.1134
G1 X55.537 Y225.927 E1.153
G3 X52.777 Y232.171 I-2.783 J2.502 E.31043
G1 X31.279 Y232.171 E.7762
G3 X27.552 Y228.445 I.009 J-3.736 E.21124
G1 X27.552 Y204.819 E.85301
G3 X31.184 Y201.101 I3.745 J.025 E.20743
; WIPE_START
G1 X31.407 Y201.094 E-.08459
G1 X31.903 Y201.143 E-.1895
G1 X32.389 Y201.257 E-.18953
G1 X32.854 Y201.436 E-.18954
G1 X33.101 Y201.57 E-.10684
; WIPE_END
G1 E-.04 F1800
M204 S6000
G1 X36.325 Y194.652 Z.6 F42000
G1 X60.407 Y142.978 Z.6
G1 Z.2
G1 E.8 F1800
; FEATURE: Inner wall
G1 F3000
M204 S500
G1 X61.338 Y142.965 E.0336
G1 X61.783 Y142.959 E.01607
G1 X63.753 Y143.041 E.07122
G1 X65.716 Y143.233 E.07122
G1 X67.666 Y143.533 E.07122
G1 X69.596 Y143.941 E.07122
G1 X71.5 Y144.456 E.07122
G1 X73.372 Y145.076 E.07121
G1 X75.207 Y145.799 E.07122
G1 X77 Y146.623 E.07122
G1 X78.743 Y147.546 E.07122
G1 X80.433 Y148.563 E.07121
G1 X82.063 Y149.673 E.07123
G1 X83.695 Y150.922 E.0742
G1 X83.865 Y150.763 E.0084
G3 X87.319 Y144.239 I3.487 J-2.33 E.32586
G1 X91.315 Y144.239 E.14428
G3 X95.484 Y148.408 I-.021 J4.191 E.23612
G1 X95.484 Y152.405 E.14428
G3 X88.932 Y155.84 I-4.194 J-.034 E.32707
G1 X88.773 Y156.017 E.00857
G1 X89.159 Y156.479 E.02174
G1 X90.336 Y158.062 E.07122
G1 X91.423 Y159.708 E.07122
G1 X92.417 Y161.411 E.07121
G1 X93.315 Y163.167 E.07123
G1 X94.114 Y164.971 E.07122
G1 X94.812 Y166.816 E.07121
G1 X95.406 Y168.697 E.07123
G1 X95.894 Y170.608 E.07121
G1 X96.275 Y172.543 E.07121
G1 X96.549 Y174.497 E.07123
G1 X96.713 Y176.462 E.07121
G1 X96.768 Y178.434 E.07122
G1 X96.713 Y180.406 E.07122
G1 X96.549 Y182.371 E.07121
G1 X96.275 Y184.325 E.07123
G1 X95.894 Y186.26 E.07122
G1 X95.406 Y188.171 E.07121
G1 X94.812 Y190.052 E.07123
G1 X94.114 Y191.897 E.07121
G1 X93.315 Y193.7 E.07122
G1 X92.417 Y195.457 E.07123
G1 X91.423 Y197.16 E.07121
G1 X90.336 Y198.806 E.07122
G1 X89.159 Y200.389 E.07122
G1 X87.896 Y201.904 E.07122
G1 X86.55 Y203.346 E.07121
G1 X85.127 Y204.712 E.07123
G1 X83.63 Y205.996 E.07121
G1 X82.063 Y207.195 E.07122
G1 X80.433 Y208.305 E.07123
G1 X78.743 Y209.322 E.07121
G1 X77 Y210.245 E.07122
G1 X75.207 Y211.069 E.07122
G1 X73.372 Y211.792 E.07122
G1 X71.5 Y212.412 E.07122
G1 X69.596 Y212.927 E.07122
G1 X67.666 Y213.335 E.07122
G1 X65.716 Y213.635 E.07122
G1 X63.753 Y213.827 E.07122
G1 X61.783 Y213.909 E.07121
G1 X59.81 Y213.882 E.07123
G1 X57.843 Y213.745 E.07121
G1 X55.885 Y213.499 E.07122
G1 X53.945 Y213.144 E.07121
G1 X52.027 Y212.682 E.07122
G1 X50.138 Y212.115 E.07122
G1 X48.284 Y211.443 E.07121
G1 X46.469 Y210.669 E.07122
G1 X44.701 Y209.796 E.07121
G1 X42.975 Y208.82 E.07158
G1 X41.323 Y207.761 E.07087
G1 X39.724 Y206.606 E.07121
G1 X38.192 Y205.364 E.07122
G1 X36.731 Y204.039 E.07121
G1 X35.346 Y202.634 E.07122
G1 X34.041 Y201.155 E.07122
G1 X32.82 Y199.606 E.07121
G1 X31.688 Y197.991 E.07122
G1 X30.647 Y196.315 E.07122
G1 X29.7 Y194.585 E.07122
G1 X28.851 Y192.804 E.07123
G1 X28.103 Y190.98 E.0712
G1 X27.88 Y190.336 E.02459
G1 X27.457 Y189.116 E.04664
G1 X26.916 Y187.219 E.07123
G1 X26.481 Y185.295 E.0712
G1 X26.153 Y183.35 E.07123
G1 X25.934 Y181.39 E.07121
G1 X25.825 Y179.428 E.07094
G1 X25.825 Y177.44 E.07178
G1 X25.934 Y175.478 E.07094
G1 X26.153 Y173.518 E.07121
G1 X26.481 Y171.573 E.07123
G1 X26.916 Y169.649 E.0712
G1 X27.457 Y167.752 E.07123
G1 X28.103 Y165.888 E.07122
G1 X28.851 Y164.064 E.0712
G1 X29.7 Y162.283 E.07122
G1 X30.647 Y160.552 E.07122
G1 X31.688 Y158.877 E.07122
G1 X32.82 Y157.262 E.07122
G1 X33.805 Y156.012 E.05744
G1 X33.646 Y155.841 E.00845
G3 X27.095 Y152.405 I-2.364 J-3.456 E.32744
G1 X27.095 Y148.408 E.14428
G3 X31.264 Y144.239 I4.191 J.021 E.23612
G1 X35.26 Y144.239 E.14428
G3 X38.689 Y150.8 I-.034 J4.194 E.32747
G1 X38.863 Y150.959 E.00851
G1 X39.724 Y150.262 E.03999
G1 X41.323 Y149.107 E.07121
G1 X42.975 Y148.048 E.07087
G1 X44.701 Y147.072 E.07158
G1 X46.469 Y146.199 E.07121
G1 X48.284 Y145.425 E.07122
G1 X50.138 Y144.753 E.07122
G1 X52.027 Y144.186 E.07122
G1 X53.945 Y143.724 E.07122
G1 X55.885 Y143.369 E.07121
G1 X57.843 Y143.123 E.07122
G1 X59.81 Y142.986 E.07121
G1 X60.347 Y142.979 E.01939
M204 S6000
G1 X60.413 Y143.435 F42000
; FEATURE: Outer wall
G1 F3000
M204 S500
G1 X61.344 Y143.422 E.0336
G1 X61.776 Y143.416 E.01561
G1 X63.722 Y143.497 E.0703
G1 X65.659 Y143.686 E.0703
G1 X67.584 Y143.983 E.0703
G1 X69.489 Y144.386 E.0703
G1 X71.368 Y144.894 E.0703
G1 X73.217 Y145.506 E.0703
G1 X75.028 Y146.22 E.0703
G1 X76.797 Y147.033 E.0703
G1 X78.518 Y147.944 E.0703
G1 X80.186 Y148.948 E.0703
G1 X80.991 Y149.496 E.03515
G1 X81.796 Y150.044 E.03515
G1 X83.342 Y151.227 E.0703
G1 X84.819 Y152.495 E.0703
G1 X86.225 Y153.843 E.0703
G1 X87.553 Y155.267 E.0703
G1 X88.8 Y156.762 E.0703
G1 X89.962 Y158.324 E.0703
G1 X90.33 Y158.882 E.02412
G1 X91.035 Y159.949 E.04618
G1 X92.016 Y161.631 E.0703
G1 X92.903 Y163.364 E.0703
G1 X93.691 Y165.144 E.0703
G1 X94.38 Y166.966 E.07029
G1 X94.966 Y168.822 E.07031
G1 X95.448 Y170.709 E.0703
G1 X95.825 Y172.619 E.0703
G1 X96.094 Y174.547 E.07031
G1 X96.257 Y176.488 E.0703
G1 X96.311 Y178.434 E.0703
G1 X96.257 Y180.38 E.0703
G1 X96.094 Y182.32 E.0703
G1 X95.825 Y184.249 E.0703
G1 X95.448 Y186.159 E.07031
G1 X94.966 Y188.045 E.07029
G1 X94.38 Y189.902 E.07031
G1 X93.691 Y191.723 E.07029
G1 X92.903 Y193.504 E.0703
G1 X92.016 Y195.237 E.0703
G1 X91.035 Y196.919 E.0703
G1 X89.962 Y198.543 E.0703
G1 X88.8 Y200.106 E.0703
G1 X87.553 Y201.601 E.0703
G1 X86.225 Y203.025 E.0703
G1 X84.819 Y204.373 E.0703
G1 X83.342 Y205.64 E.0703
G1 X81.796 Y206.824 E.0703
G1 X80.186 Y207.92 E.0703
G1 X78.518 Y208.924 E.0703
G1 X76.797 Y209.835 E.0703
G1 X75.028 Y210.648 E.0703
G1 X73.217 Y211.362 E.0703
G1 X71.368 Y211.974 E.0703
G1 X69.489 Y212.482 E.0703
G1 X68.064 Y212.783 E.05256
G1 X67.584 Y212.885 E.01774
G1 X65.659 Y213.182 E.0703
G1 X63.722 Y213.371 E.0703
G1 X61.776 Y213.452 E.0703
G1 X59.829 Y213.425 E.07031
G1 X59.339 Y213.391 E.01774
G1 X57.887 Y213.29 E.05256
G1 X55.955 Y213.047 E.07031
G1 X54.04 Y212.697 E.0703
G1 X52.147 Y212.241 E.0703
G1 X50.282 Y211.681 E.0703
G1 X48.451 Y211.017 E.0703
G1 X46.66 Y210.254 E.0703
G1 X44.915 Y209.391 E.0703
G1 X43.211 Y208.429 E.07066
G1 X41.58 Y207.383 E.06995
G1 X40.002 Y206.243 E.0703
G1 X38.489 Y205.017 E.0703
G1 X37.047 Y203.709 E.07029
G1 X35.68 Y202.322 E.07031
M73 P2 R250
G1 X34.392 Y200.862 E.0703
G1 X33.187 Y199.333 E.07029
G1 X32.069 Y197.739 E.07031
G1 X31.041 Y196.085 E.0703
G1 X30.107 Y194.377 E.0703
G1 X29.269 Y192.619 E.07031
G1 X28.531 Y190.818 E.07029
G1 X28.312 Y190.186 E.02413
G1 X27.893 Y188.978 E.04618
G1 X27.359 Y187.106 E.0703
G1 X26.929 Y185.207 E.0703
G1 X26.606 Y183.287 E.0703
G1 X26.39 Y181.351 E.07031
G1 X26.282 Y179.415 E.07001
G1 X26.282 Y177.453 E.07087
G1 X26.39 Y175.516 E.07001
G1 X26.606 Y173.581 E.07031
G1 X26.929 Y171.661 E.0703
G1 X27.359 Y169.762 E.0703
G1 X27.893 Y167.89 E.0703
G1 X28.531 Y166.05 E.07031
G1 X29.269 Y164.249 E.07029
G1 X30.107 Y162.491 E.0703
G1 X31.041 Y160.783 E.0703
G1 X32.069 Y159.129 E.0703
G1 X33.187 Y157.535 E.07031
G1 X34.392 Y156.006 E.07029
G1 X35.68 Y154.546 E.0703
G1 X37.047 Y153.159 E.07031
G1 X38.489 Y151.851 E.07029
G1 X40.002 Y150.625 E.0703
G1 X41.58 Y149.485 E.0703
G1 X43.211 Y148.439 E.06995
G1 X44.915 Y147.476 E.07066
G1 X46.66 Y146.614 E.0703
G1 X48.451 Y145.85 E.0703
G1 X50.282 Y145.187 E.0703
G1 X52.147 Y144.627 E.0703
G1 X54.04 Y144.171 E.0703
G1 X55.955 Y143.821 E.0703
G1 X57.887 Y143.578 E.07031
G1 X59.829 Y143.443 E.07029
G1 X60.353 Y143.436 E.01893
; WIPE_START
G1 X61.344 Y143.422 E-.37645
G1 X61.776 Y143.416 E-.1643
G1 X62.353 Y143.44 E-.21925
; WIPE_END
G1 E-.04 F1800
M204 S6000
G1 X69.913 Y144.484 Z.6 F42000
G1 X94.995 Y147.946 Z.6
G1 Z.2
G1 E.8 F1800
G1 F3000
M204 S500
G3 X95.027 Y148.423 I-3.704 J.486 E.01728
G1 X95.027 Y152.39 E.14321
G3 X88.654 Y155.029 I-3.737 J-.01 E.31723
G1 X84.694 Y151.069 E.20222
G3 X87.334 Y144.696 I2.649 J-2.636 E.31723
G1 X91.3 Y144.696 E.14321
G3 X94.987 Y147.887 I-.009 J3.736 E.19179
; WIPE_START
G1 X95.027 Y148.423 E-.2045
G1 X95.027 Y149.885 E-.5555
; WIPE_END
G1 E-.04 F1800
M204 S6000
G1 X87.395 Y149.942 Z.6 F42000
G1 X38.471 Y150.303 Z.6
G1 Z.2
G1 E.8 F1800
G1 F3000
M204 S500
G3 X37.885 Y151.069 I-3.236 J-1.869 E.03494
G1 X33.925 Y155.029 E.20222
G3 X27.552 Y152.39 I-2.631 J-2.661 E.31679
G1 X27.552 Y148.423 E.14321
G3 X31.279 Y144.696 I3.736 J.009 E.21124
G1 X35.245 Y144.696 E.14321
G3 X38.501 Y150.251 I-.01 J3.737 E.28012
; WIPE_START
G1 X38.2 Y150.71 E-.2085
G1 X37.885 Y151.069 E-.18176
G1 X37.197 Y151.757 E-.36974
; WIPE_END
G1 E-.04 F1800
M204 S6000
G1 X41.647 Y157.958 Z.6 F42000
G1 X98.181 Y236.738 Z.6
G1 Z.2
G1 E.8 F1800
; FEATURE: Inner wall
G1 F3000
M204 S500
G1 X24.398 Y236.738 E2.664
G1 X24.398 Y148.479 E3.18668
G3 X31.334 Y141.543 I6.92 J-.016 E.39363
G1 X91.245 Y141.543 E2.16313
G1 X91.513 Y141.557 E.0097
G3 X98.181 Y148.479 I-.225 J6.889 E.38398
G1 X98.181 Y236.678 E3.18452
M204 S6000
G1 X98.638 Y237.195 F42000
G1 F3000
M204 S500
G1 X23.941 Y237.195 E2.697
G1 X23.941 Y148.467 E3.20362
G3 X31.322 Y141.086 I7.377 J-.004 E.41868
G1 X91.257 Y141.086 E2.164
G1 X91.537 Y141.1 E.01013
G1 X92.057 Y141.127 E.01881
G3 X98.638 Y148.467 I-.799 J7.336 E.38973
G1 X98.638 Y237.135 E3.20146
M204 S6000
G1 X99.095 Y237.652 F42000
G1 F3000
M204 S500
G1 X23.484 Y237.652 E2.73001
G1 X23.484 Y148.455 E3.22056
G3 X31.31 Y140.628 I7.834 J.008 E.44374
G1 X91.269 Y140.628 E2.16487
G1 X91.561 Y140.644 E.01056
G1 X92.105 Y140.672 E.01968
G3 X99.095 Y148.455 I-.848 J7.792 E.4135
G1 X99.095 Y237.592 E3.21839
M204 S6000
G1 X99.552 Y238.109 F42000
; FEATURE: Outer wall
G1 F3000
M204 S500
G1 X23.027 Y238.109 E2.76301
G1 X23.027 Y148.443 E3.2375
G3 X31.298 Y140.171 I8.291 J.02 E.46879
G1 X91.281 Y140.171 E2.16574
G1 X91.585 Y140.187 E.01099
G1 X92.153 Y140.217 E.02054
G3 X99.552 Y148.442 I-.897 J8.248 E.43726
G1 X99.552 Y238.049 E3.23533
; WIPE_START
G1 X97.552 Y238.051 E-.76
; WIPE_END
G1 E-.04 F1800
M204 S6000
G17
G3 Z.6 I1.217 J0 P1  F42000
; stop printing object, unique label id: 199
M625
; object ids of layer 1 start: 199,210,238,249,260
M624 HwAAAAAAAAA=
;===================== date: 20250206 =====================

; don't support timelapse gcode in spiral_mode and by object sequence for I3 structure printer
; SKIPPABLE_START
; SKIPTYPE: timelapse
M622.1 S1 ; for prev firmware, default turned on
M1002 judge_flag timelapse_record_flag
M622 J1
G92 E0
G1 Z0.6
G1 X0 Y134.443 F18000 ; move to safe pos
G1 X-48.2 F3000 ; move to safe pos
M400
M1004 S5 P1  ; external shutter
M400 P300
M971 S11 C11 O0
G92 E0
G1 X0 F18000
M623

; SKIPTYPE: head_wrap_detect
M622.1 S1
M1002 judge_flag g39_3rd_layer_detect_flag
M622 J1
    ; enable nozzle clog detect at 3rd layer
    


    M622.1 S1
    M1002 judge_flag g39_detection_flag
    M622 J1
      
    M623
M623
; SKIPPABLE_END
; --- Ausschnitt Layer 2 ---
; CHANGE_LAYER
; Z_HEIGHT: 0.4
; LAYER_HEIGHT: 0.2
; WIPE_START
G1 F3000
G1 X45.561 Y32.509 E-.76
; WIPE_END
G1 E-.04 F1800
; stop printing object, unique label id: 260
M625
; layer num/total_layer_count: 2/75
; update layer progress
M73 L2
M991 S0 P1 ;notify layer change
; open powerlost recovery
M1003 S1
; OBJECT_ID: 199
; start printing object, unique label id: 199
M624 AQAAAAAAAAA=
M204 S10000
G17
G3 Z.6 I-1.206 J.162 P1  F42000
G1 X60.397 Y142.632 Z.6
G1 Z.4
G1 E.8 F1800
; FEATURE: Inner wall
; LINE_WIDTH: 0.45
G1 F6632.609
M204 S6000
G1 X62.313 Y142.632 E.0616
G1 X64.355 Y142.749 E.06579
G1 X66.387 Y142.982 E.06577
G1 X68.4 Y143.33 E.06568
G1 X70.396 Y143.794 E.06591
G1 X72.359 Y144.371 E.06577
G1 X74.283 Y145.057 E.0657
G1 X76.168 Y145.854 E.06579
G1 X78.003 Y146.756 E.06578
G1 X79.787 Y147.763 E.06586
G1 X81.506 Y148.868 E.06572
G1 X83.073 Y150.007 E.06229
G1 X83.217 Y149.901 E.00574
G3 X87.298 Y144.048 I4.136 J-1.465 E.26791
G1 X91.336 Y144.048 E.12984
G3 X95.676 Y148.388 I-.058 J4.398 E.21843
G1 X95.676 Y152.425 E.12983
G3 X89.806 Y156.501 I-4.376 J-.038 E.26884
G1 X89.7 Y156.648 E.00583
G1 X90.266 Y157.382 E.0298
G1 X91.421 Y159.071 E.06578
G1 X92.477 Y160.823 E.06578
G1 X93.431 Y162.63 E.0657
G1 X94.28 Y164.49 E.06577
G1 X95.023 Y166.397 E.0658
G1 X95.655 Y168.342 E.06577
G1 X96.176 Y170.324 E.06589
G1 X96.581 Y172.326 E.06567
G1 X96.873 Y174.351 E.0658
G1 X97.048 Y176.389 E.06577
G1 X97.106 Y178.431 E.06569
G1 X97.048 Y180.479 E.06589
G1 X96.873 Y182.517 E.06578
G1 X96.581 Y184.543 E.0658
G1 X96.175 Y186.548 E.06579
G1 X95.656 Y188.523 E.06569
G1 X95.023 Y190.471 E.06587
G1 X94.282 Y192.375 E.06569
G1 X93.432 Y194.236 E.06579
G1 X92.477 Y196.045 E.06578
G1 X91.421 Y197.797 E.06579
G1 X90.264 Y199.488 E.06588
G1 X89.33 Y200.7 E.0492
G1 X89.44 Y200.848 E.00595
G3 X95.676 Y204.783 I1.844 J3.986 E.28137
G1 X95.676 Y228.48 E.76201
G3 X91.336 Y232.82 I-4.403 J-.063 E.21837
G1 X69.765 Y232.82 E.69363
G3 X65.893 Y226.459 I.063 J-4.397 E.28556
G1 X66.196 Y225.947 E.01916
G1 X66.536 Y225.518 E.01761
G1 X83.719 Y206.634 E.82099
G1 X83.562 Y206.469 E.0073
G1 X83.16 Y206.798 E.0167
G1 X81.508 Y207.998 E.06568
G1 X79.784 Y209.106 E.06588
G1 X78.002 Y210.112 E.06581
G1 X76.167 Y211.015 E.06577
G1 X74.282 Y211.811 E.06578
G1 X72.358 Y212.497 E.0657
G1 X70.396 Y213.074 E.06577
G1 X68.402 Y213.537 E.06581
G1 X66.384 Y213.887 E.06587
G1 X64.355 Y214.119 E.06567
G1 X62.312 Y214.236 E.06579
G1 X60.266 Y214.236 E.06579
G1 X58.227 Y214.119 E.0657
G1 X56.192 Y213.886 E.06587
G1 X54.176 Y213.537 E.06578
G1 X52.183 Y213.074 E.0658
G1 X50.221 Y212.497 E.06577
G1 X48.296 Y211.811 E.0657
G1 X46.412 Y211.015 E.06578
G1 X44.576 Y210.112 E.06577
G1 X42.792 Y209.105 E.0659
G1 X41.073 Y208 E.0657
G1 X39.419 Y206.798 E.06577
G1 X39.016 Y206.469 E.01671
G1 X38.86 Y206.634 E.0073
G1 X56.042 Y225.518 E.82098
G3 X53.943 Y232.662 I-3.296 J2.912 E.28554
G1 X53.36 Y232.783 E.01915
G1 X52.814 Y232.82 E.01761
G1 X31.243 Y232.82 E.69363
G3 X26.903 Y228.48 I.039 J-4.379 E.21869
G1 X26.903 Y204.783 E.76201
G3 X33.138 Y200.848 I4.391 J.051 E.28137
G1 X33.249 Y200.7 E.00595
G1 X32.313 Y199.486 E.0493
G1 X31.16 Y197.8 E.06569
G1 X30.102 Y196.046 E.06586
G1 X29.147 Y194.236 E.0658
G1 X28.297 Y192.375 E.06579
G1 X27.555 Y190.468 E.06579
G1 X26.924 Y188.526 E.06567
G1 X26.404 Y186.547 E.0658
G1 X25.997 Y184.542 E.06578
G1 X25.706 Y182.514 E.0659
G1 X25.531 Y180.479 E.06567
G1 X25.473 Y178.434 E.06579
G1 X25.531 Y176.389 E.06579
G1 X25.706 Y174.351 E.06577
G1 X25.997 Y172.326 E.0658
G1 X26.403 Y170.324 E.06568
G1 X26.924 Y168.342 E.06589
G1 X27.556 Y166.397 E.06578
G1 X28.298 Y164.49 E.0658
G1 X29.148 Y162.63 E.06576
G1 X30.101 Y160.823 E.06571
G1 X31.158 Y159.071 E.06578
G1 X32.312 Y157.382 E.06578
G1 X32.878 Y156.648 E.0298
G1 X32.773 Y156.501 E.00583
G3 X26.903 Y152.425 I-1.483 J-4.129 E.26853
G1 X26.903 Y148.388 E.12983
G3 X30.474 Y144.13 I4.394 J.059 E.19344
G3 X31.243 Y144.048 I.699 J2.882 E.02493
G1 X35.281 Y144.048 E.12984
G3 X39.362 Y149.901 I-.053 J4.386 E.26796
G1 X39.506 Y150.007 E.00574
G1 X41.073 Y148.868 E.06229
G1 X42.794 Y147.762 E.0658
G1 X44.575 Y146.756 E.06577
G1 X46.411 Y145.853 E.06579
G1 X48.293 Y145.058 E.06569
G1 X50.223 Y144.37 E.06589
G1 X52.185 Y143.794 E.06577
G1 X54.176 Y143.331 E.0657
G1 X56.191 Y142.982 E.06579
G1 X58.223 Y142.749 E.06578
G1 X60.268 Y142.632 E.06587
G1 X60.337 Y142.632 E.00221
; WIPE_START
G1 X62.313 Y142.632 E-.75074
G1 X62.337 Y142.633 E-.00926
; WIPE_END
G1 E-.04 F1800
M204 S10000
G17
G3 Z.8 I-1.103 J.514 P1  F42000
G1 X89.623 Y201.215 Z.8
G1 Z.4
G1 E.8 F1800
G1 F6632.609
M204 S6000
G3 X90.941 Y200.873 I1.627 J3.555 E.04401
G3 X95.268 Y204.797 I.347 J3.966 E.21091
G1 X95.268 Y228.467 E.76115
G3 X91.322 Y232.413 I-3.995 J-.049 E.19866
G1 X69.779 Y232.413 E.69276
G3 X66.847 Y225.781 I.048 J-3.985 E.29283
G1 X88.369 Y202.127 E1.02836
G3 X89.568 Y201.241 I2.881 J2.643 E.04825
M204 S10000
G1 X89.794 Y201.586 F42000
G1 F6632.609
M204 S6000
G3 X90.981 Y201.278 I1.463 J3.197 E.03964
G3 X94.671 Y203.701 I.329 J3.522 E.15332
G1 X94.736 Y203.887 E.00635
G3 X94.861 Y205.41 I-5.393 J1.21 E.04929
G1 X94.861 Y228.454 E.74099
G3 X92.214 Y231.886 I-3.571 J-.018 E.14976
G3 X90.709 Y232.006 I-1.205 J-5.594 E.0487
G1 X69.793 Y232.006 E.67259
G3 X66.622 Y226.826 I.034 J-3.581 E.23309
G3 X67.561 Y225.601 I4.619 J2.569 E.04982
G1 X88.661 Y202.411 E1.00818
G3 X89.739 Y201.611 I2.596 J2.372 E.04344
M204 S250
G1 X89.958 Y201.943 F42000
; FEATURE: Overhang wall
G1 F600
M204 S5000
G3 X91.019 Y201.668 I1.306 J2.856 E.03542
G3 X94.469 Y204.823 I.268 J3.171 E.16886
G1 X94.469 Y228.441 E.75945
G3 X91.296 Y231.614 I-3.196 J-.022 E.15998
G1 X69.806 Y231.614 E.69105
G3 X67.456 Y226.299 I.021 J-3.186 E.23524
G1 X88.942 Y202.685 E1.02662
G3 X89.904 Y201.969 I2.323 J2.115 E.03881
; WIPE_START
M204 S6000
G1 X90.354 Y201.79 E-.18396
G1 X90.767 Y201.693 E-.16125
G1 X91.019 Y201.668 E-.09618
G1 X91.189 Y201.651 E-.06505
G1 X91.613 Y201.666 E-.16127
G1 X91.853 Y201.707 E-.09229
; WIPE_END
G1 E-.04 F1800
M204 S10000
G17
G3 Z.8 I1.217 J-.001 P1  F42000
G1 X91.808 Y156.318 Z.8
G1 Z.4
G1 E.8 F1800
; FEATURE: Inner wall
G1 F6632.609
M204 S6000
G3 X88.499 Y155.216 I-.523 J-3.949 E.11608
G1 X84.507 Y151.224 E.18154
G3 X87.311 Y144.455 I2.834 J-2.792 E.29947
G1 X91.322 Y144.455 E.12898
G3 X95.268 Y148.401 I-.045 J3.991 E.19872
G1 X95.268 Y152.412 E.12898
G3 X91.867 Y156.31 I-3.983 J-.043 E.18104
M204 S10000
G1 X91.755 Y155.916 F42000
G1 F6632.609
M204 S6000
G3 X89.503 Y155.474 I-.473 J-3.548 E.07514
G3 X88.353 Y154.495 I2.998 J-4.683 E.0487
G1 X84.804 Y150.946 E.16139
M73 P7 R237
G3 X87.324 Y144.862 I2.538 J-2.513 E.26944
G1 X91.309 Y144.862 E.12813
G3 X94.741 Y147.509 I-.04 J3.601 E.14956
G3 X94.861 Y149.014 I-5.431 J1.192 E.04871
G1 X94.861 Y152.399 E.10883
G3 X91.814 Y155.907 I-3.58 J-.032 E.16262
M204 S250
G1 X91.704 Y155.526 F42000
; FEATURE: Overhang wall
G1 F600
M204 S5000
G3 X89.046 Y154.633 I-.418 J-3.156 E.09337
G1 X85.091 Y150.678 E.17985
G3 X87.337 Y145.254 I2.253 J-2.244 E.24051
G1 X91.296 Y145.254 E.1273
G3 X94.469 Y148.427 I-.02 J3.193 E.16001
G1 X94.469 Y152.386 E.1273
G3 X91.763 Y155.517 I-3.184 J-.016 E.14488
; WIPE_START
M204 S6000
G1 X91.289 Y155.56 E-.18073
G1 X90.874 Y155.532 E-.15804
G1 X90.466 Y155.451 E-.15811
G1 X90.072 Y155.317 E-.15808
G1 X89.824 Y155.195 E-.10504
; WIPE_END
G1 E-.04 F1800
M204 S10000
G17
G3 Z.8 I.465 J-1.125 P1  F42000
G1 X60.397 Y143.039 Z.8
G1 Z.4
G1 E.8 F1800
; FEATURE: Inner wall
G1 F6632.609
M204 S6000
G1 X62.301 Y143.039 E.06123
G1 X64.32 Y143.154 E.06504
G1 X66.33 Y143.385 E.06503
G1 X68.319 Y143.729 E.06493
G1 X70.293 Y144.188 E.06515
G1 X72.233 Y144.758 E.06503
G1 X74.135 Y145.437 E.06495
G1 X75.998 Y146.224 E.06504
G1 X77.813 Y147.116 E.06504
G1 X79.576 Y148.112 E.06511
G1 X81.276 Y149.204 E.06496
G1 X82.912 Y150.393 E.06503
G1 X84.478 Y151.673 E.06504
G1 X85.968 Y153.041 E.06503
G1 X87.377 Y154.491 E.06504
G1 X88.7 Y156.018 E.06495
G1 X89.937 Y157.622 E.06513
G1 X91.078 Y159.291 E.06503
G1 X92.123 Y161.023 E.06503
G1 X93.065 Y162.809 E.06496
G1 X93.905 Y164.649 E.06502
G1 X94.639 Y166.534 E.06505
G1 X95.264 Y168.457 E.06503
G1 X95.779 Y170.416 E.06514
G1 X96.18 Y172.395 E.06493
G1 X96.468 Y174.398 E.06505
G1 X96.641 Y176.412 E.06503
G1 X96.699 Y178.431 E.06494
G1 X96.641 Y180.456 E.06514
G1 X96.468 Y182.471 E.06503
G1 X96.18 Y184.473 E.06505
G1 X95.778 Y186.455 E.06504
G1 X95.265 Y188.409 E.06494
G1 X94.639 Y190.335 E.06512
G1 X93.906 Y192.217 E.06494
G1 X93.066 Y194.056 E.06504
G1 X92.122 Y195.845 E.06504
G1 X91.078 Y197.577 E.06503
G1 X89.935 Y199.249 E.06514
G1 X88.702 Y200.848 E.06494
G1 X87.377 Y202.377 E.06504
G1 X85.967 Y203.827 E.06503
G1 X84.477 Y205.195 E.06504
G1 X82.912 Y206.475 E.06503
G1 X81.278 Y207.662 E.06493
G1 X79.574 Y208.757 E.06514
G1 X77.812 Y209.752 E.06505
G1 X75.998 Y210.644 E.06503
G1 X74.135 Y211.431 E.06503
G1 X72.232 Y212.11 E.06495
G1 X70.292 Y212.68 E.06503
G1 X68.322 Y213.138 E.06505
G1 X66.326 Y213.483 E.06513
G1 X64.32 Y213.714 E.06492
G1 X62.301 Y213.829 E.06504
G1 X60.278 Y213.829 E.06504
G1 X58.262 Y213.714 E.06495
G1 X56.25 Y213.483 E.06512
G1 X54.257 Y213.138 E.06503
G1 X52.287 Y212.68 E.06505
G1 X50.346 Y212.11 E.06503
G1 X48.444 Y211.431 E.06495
G1 X46.581 Y210.644 E.06503
G1 X44.766 Y209.752 E.06503
G1 X43.002 Y208.756 E.06514
G1 X41.303 Y207.664 E.06495
G1 X39.667 Y206.475 E.06502
G1 X38.101 Y205.195 E.06505
G1 X36.611 Y203.827 E.06503
G1 X35.202 Y202.377 E.06503
G1 X33.877 Y200.848 E.06504
G1 X32.642 Y199.247 E.06504
G1 X31.502 Y197.58 E.06494
G1 X30.456 Y195.846 E.06512
G1 X29.512 Y194.056 E.06505
G1 X28.672 Y192.217 E.06504
G1 X27.938 Y190.332 E.06504
G1 X27.315 Y188.411 E.06492
G1 X26.8 Y186.455 E.06505
G1 X26.399 Y184.473 E.06503
G1 X26.11 Y182.467 E.06515
G1 X25.938 Y180.456 E.06492
G1 X25.88 Y178.434 E.06504
G1 X25.938 Y176.412 E.06504
G1 X26.111 Y174.398 E.06503
G1 X26.398 Y172.395 E.06505
G1 X26.8 Y170.416 E.06493
G1 X27.314 Y168.457 E.06514
G1 X27.939 Y166.534 E.06503
G1 X28.673 Y164.649 E.06505
G1 X29.513 Y162.81 E.06502
G1 X30.456 Y161.023 E.06496
G1 X31.5 Y159.291 E.06503
G1 X32.642 Y157.622 E.06503
G1 X33.879 Y156.017 E.06514
G1 X35.201 Y154.491 E.06493
G1 X36.611 Y153.041 E.06505
G1 X38.101 Y151.673 E.06503
G1 X39.667 Y150.393 E.06504
G1 X41.303 Y149.204 E.06503
G1 X43.005 Y148.111 E.06504
G1 X44.765 Y147.116 E.06503
G1 X46.58 Y146.224 E.06504
G1 X48.441 Y145.438 E.06494
G1 X50.348 Y144.757 E.06513
G1 X52.289 Y144.187 E.06504
G1 X54.256 Y143.73 E.06495
G1 X56.249 Y143.385 E.06504
G1 X58.258 Y143.154 E.06503
G1 X60.28 Y143.039 E.06512
G1 X60.337 Y143.039 E.00184
M204 S10000
G1 X60.397 Y143.446 F42000
G1 F6632.609
M204 S6000
G1 X62.29 Y143.446 E.06085
G1 X64.286 Y143.56 E.06429
G1 X66.272 Y143.788 E.06428
G1 X68.238 Y144.128 E.06419
G1 X70.189 Y144.582 E.0644
G1 X72.107 Y145.145 E.06428
G1 X73.987 Y145.816 E.0642
G1 X75.829 Y146.594 E.06429
G1 X77.623 Y147.476 E.06429
G1 X79.366 Y148.461 E.06437
G1 X81.046 Y149.54 E.0642
G1 X82.663 Y150.715 E.06429
G1 X84.211 Y151.981 E.06429
G1 X85.684 Y153.333 E.06428
G1 X87.077 Y154.767 E.06429
G1 X88.385 Y156.276 E.0642
G1 X89.607 Y157.861 E.06438
G1 X90.736 Y159.511 E.06429
G1 X91.768 Y161.223 E.06428
G1 X92.7 Y162.989 E.06421
G1 X93.53 Y164.807 E.06428
G1 X94.256 Y166.671 E.06429
G1 X94.874 Y168.572 E.06428
G1 X95.383 Y170.509 E.0644
G1 X95.779 Y172.465 E.06418
G1 X96.064 Y174.444 E.0643
G1 X96.235 Y176.436 E.06428
G1 X96.292 Y178.431 E.06419
G1 X96.235 Y180.433 E.06439
G1 X96.063 Y182.425 E.06429
G1 X95.779 Y184.404 E.0643
G1 X95.382 Y186.363 E.06429
G1 X94.874 Y188.294 E.06419
G1 X94.256 Y190.198 E.06438
G1 X93.531 Y192.058 E.06419
G1 X92.701 Y193.877 E.06429
G1 X91.768 Y195.645 E.06429
G1 X90.736 Y197.357 E.06428
G1 X89.605 Y199.01 E.0644
G1 X88.386 Y200.591 E.06419
G1 X87.077 Y202.102 E.06429
G1 X85.684 Y203.535 E.06429
G1 X84.211 Y204.887 E.06429
G1 X82.663 Y206.153 E.06429
G1 X81.048 Y207.326 E.06418
G1 X79.364 Y208.409 E.06439
G1 X77.623 Y209.392 E.0643
G1 X75.828 Y210.274 E.06429
G1 X73.987 Y211.052 E.06428
G1 X72.107 Y211.723 E.0642
G1 X70.188 Y212.286 E.06428
G1 X68.241 Y212.739 E.0643
G1 X66.268 Y213.08 E.06439
G1 X64.285 Y213.308 E.06418
G1 X62.289 Y213.422 E.06429
G1 X60.29 Y213.422 E.06429
G1 X58.297 Y213.308 E.0642
G1 X56.307 Y213.08 E.06438
G1 X54.338 Y212.739 E.06428
G1 X52.39 Y212.286 E.0643
G1 X50.472 Y211.723 E.06428
G1 X48.592 Y211.052 E.0642
G1 X46.75 Y210.274 E.06428
G1 X44.956 Y209.392 E.06429
G1 X43.213 Y208.407 E.06439
G1 X41.533 Y207.328 E.0642
G1 X39.916 Y206.153 E.06428
G1 X38.368 Y204.887 E.0643
G1 X36.895 Y203.535 E.06429
G1 X35.502 Y202.102 E.06429
G1 X34.192 Y200.591 E.06429
G1 X32.972 Y199.007 E.06428
G1 X31.845 Y197.36 E.06419
G1 X30.811 Y195.645 E.06437
G1 X29.878 Y193.877 E.0643
G1 X29.047 Y192.058 E.06429
G1 X28.322 Y190.195 E.06429
G1 X27.705 Y188.297 E.06418
G1 X27.197 Y186.363 E.0643
G1 X26.8 Y184.404 E.06428
G1 X26.515 Y182.421 E.0644
G1 X26.344 Y180.433 E.06418
G1 X26.287 Y178.434 E.06429
G1 X26.344 Y176.436 E.06429
G1 X26.515 Y174.444 E.06428
G1 X26.8 Y172.465 E.06429
G1 X27.196 Y170.509 E.06419
G1 X27.705 Y168.572 E.06439
G1 X28.323 Y166.671 E.06429
G1 X29.048 Y164.807 E.06429
G1 X29.879 Y162.989 E.06428
G1 X30.811 Y161.223 E.06421
G1 X31.843 Y159.511 E.06428
G1 X32.971 Y157.861 E.06429
G1 X34.194 Y156.275 E.06438
G1 X35.501 Y154.767 E.06419
G1 X36.895 Y153.333 E.0643
G1 X38.368 Y151.981 E.06428
G1 X39.915 Y150.715 E.06429
G1 X41.533 Y149.54 E.06429
G1 X43.215 Y148.459 E.06429
G1 X44.955 Y147.476 E.06428
G1 X46.75 Y146.594 E.06429
G1 X48.589 Y145.817 E.0642
G1 X50.474 Y145.144 E.06438
G1 X52.393 Y144.581 E.06428
G1 X54.337 Y144.129 E.0642
G1 X56.307 Y143.788 E.06429
G1 X58.293 Y143.56 E.06429
G1 X60.292 Y143.446 E.06437
G1 X60.337 Y143.446 E.00146
M204 S250
G1 X60.397 Y143.838 F42000
; FEATURE: Outer wall
; LINE_WIDTH: 0.42
G1 F960
M204 S5000
G1 X60.903 Y143.838 E.01507
G3 X62.877 Y143.872 I.537 J25.926 E.05883
G3 X64.848 Y144.019 I-.944 J25.936 E.05888
G1 X66.216 Y144.176 E.04101
G1 F1080
G1 X66.807 Y144.279 E.01787
G1 F960
G3 X68.745 Y144.649 I-3.892 J25.635 E.05878
G3 X70.665 Y145.13 I-5.358 J25.425 E.05898
G3 X72.551 Y145.72 I-6.801 J25.069 E.05888
G3 X74.398 Y146.415 I-8.209 J24.605 E.05879
G3 X76.205 Y147.216 I-9.603 J24.109 E.05888
G3 X77.963 Y148.118 I-10.951 J23.494 E.05888
G3 X79.669 Y149.121 I-12.326 J22.92 E.05896
G3 X81.31 Y150.217 I-13.56 J22.093 E.05879
G3 X82.888 Y151.406 I-14.822 J21.318 E.05888
G3 X84.396 Y152.683 I-16.01 J20.43 E.05888
G3 X85.829 Y154.044 I-17.15 J19.482 E.05887
G1 X86.37 Y154.602 E.02315
G1 F1080
G1 X86.788 Y155.032 E.01787
G1 F960
G1 X87.688 Y156.07 E.04093
G1 F1080
G1 X88.081 Y156.524 E.01787
G1 F960
G1 X88.448 Y156.999 E.01787
G3 X89.629 Y158.587 I-20.229 J16.281 E.05896
G3 X90.716 Y160.237 I-21.124 J15.096 E.05888
G3 X91.706 Y161.947 I-21.951 J13.865 E.05887
G1 X92.348 Y163.162 E.04094
G1 F840
G1 X92.597 Y163.708 E.01787
G1 F960
G1 X93.169 Y164.96 E.04101
G1 F840
G1 X93.387 Y165.519 E.01787
G1 F960
G1 X93.886 Y166.802 E.04101
G1 F840
G1 X94.072 Y167.373 E.01787
G1 F960
G1 X94.497 Y168.682 E.04101
G1 F840
G1 X94.65 Y169.263 E.01787
G1 F960
G1 X95 Y170.597 E.04111
G1 F840
G1 X95.12 Y171.185 E.01787
G1 F960
G1 X95.392 Y172.532 E.04091
G1 F840
G1 X95.478 Y173.125 E.01787
G1 F960
G3 X95.725 Y175.086 I-25.609 J4.226 E.05888
G3 X95.86 Y177.058 I-25.813 J2.757 E.05888
G3 X95.882 Y179.031 I-25.921 J1.278 E.05879
G3 X95.792 Y181.008 I-25.966 J-.2 E.05897
G3 X95.588 Y182.974 I-25.907 J-1.685 E.05888
G1 X95.478 Y183.743 E.02314
G1 F840
G1 X95.392 Y184.337 E.01787
G1 F960
G1 X95.119 Y185.686 E.04101
G1 F840
G1 X95 Y186.274 E.01787
G1 F960
G1 X94.65 Y187.603 E.04092
G1 F840
G1 X94.498 Y188.183 E.01787
G1 F960
G1 X94.072 Y189.495 E.0411
G1 F840
G1 X93.886 Y190.066 E.01787
G1 F960
G1 X93.388 Y191.346 E.04092
G1 F840
G1 X93.17 Y191.905 E.01787
G1 F960
G1 X92.598 Y193.158 E.04101
G1 F840
G1 X92.349 Y193.704 E.01787
G1 F960
G1 X92.069 Y194.234 E.01787
G3 X91.116 Y195.966 I-23.197 J-11.63 E.05888
G3 X90.067 Y197.64 I-22.472 J-12.922 E.05886
G3 X88.921 Y199.255 I-21.786 J-14.244 E.05898
G1 X88.083 Y200.342 E.04091
G1 F1080
G1 X87.69 Y200.796 E.01787
G1 F960
G1 X86.788 Y201.836 E.04102
G1 F1080
G1 X86.37 Y202.267 E.01787
G1 F960
G3 X84.968 Y203.66 I-18.984 J-17.699 E.05888
G3 X83.489 Y204.971 I-17.942 J-18.753 E.05888
G3 X81.938 Y206.195 I-16.856 J-19.765 E.05888
G3 X80.322 Y207.327 I-15.68 J-20.669 E.05878
G3 X78.639 Y208.368 I-14.486 J-21.539 E.05897
G3 X76.901 Y209.31 I-13.228 J-22.332 E.05888
G3 X75.113 Y210.151 I-11.938 J-23.064 E.05888
G3 X73.28 Y210.888 I-10.602 J-23.707 E.05887
G3 X71.41 Y211.519 I-9.222 J-24.249 E.0588
G3 X69.504 Y212.043 I-7.828 J-24.747 E.05888
G1 X68.748 Y212.219 E.02314
G1 F1080
G1 X68.163 Y212.355 E.01787
G1 F960
G1 X67.572 Y212.457 E.01787
G3 X65.616 Y212.76 I-4.969 J-25.558 E.05897
G3 X63.652 Y212.951 I-3.486 J-25.676 E.05878
G3 X61.678 Y213.03 I-2.019 J-25.865 E.05888
G1 X60.301 Y213.03 E.04101
G1 F840
G1 X59.702 Y212.996 E.01787
G1 F960
G1 X58.33 Y212.917 E.04093
G1 F840
G1 X57.734 Y212.849 E.01787
G1 F960
G1 X56.363 Y212.692 E.0411
G1 F840
G1 X55.772 Y212.589 E.01787
G1 F960
G1 X54.416 Y212.355 E.04101
G1 F840
G1 X53.831 Y212.219 E.01787
G1 F960
G1 X52.49 Y211.907 E.04101
G1 F840
G1 X51.914 Y211.738 E.01787
G1 F960
G1 X50.593 Y211.35 E.04101
G1 F840
G1 X50.028 Y211.148 E.01787
G1 F960
G1 X48.734 Y210.686 E.04093
G1 F840
G1 X48.181 Y210.453 E.01787
G1 F960
G3 X46.375 Y209.652 I9.602 J-24.106 E.05887
G3 X44.617 Y208.75 I10.956 J-23.506 E.05888
G3 X42.91 Y207.747 I12.314 J-22.902 E.05897
G3 X41.269 Y206.651 I13.565 J-22.1 E.05879
G3 X39.691 Y205.462 I14.814 J-21.307 E.05888
G1 X39.089 Y204.971 E.02314
G1 F840
G1 X38.625 Y204.591 E.01787
G1 F960
G1 X37.61 Y203.66 E.04101
G1 F840
G1 X37.168 Y203.254 E.01787
G1 F960
G1 X36.209 Y202.267 E.04101
G1 F840
G1 X35.791 Y201.836 E.01787
G1 F960
G1 X34.889 Y200.796 E.04102
G1 F840
G1 X34.496 Y200.342 E.01787
G1 F960
G1 X33.655 Y199.252 E.041
G1 F840
G1 X33.289 Y198.777 E.01787
G1 F960
G1 X32.513 Y197.643 E.04092
G1 F840
G1 X32.175 Y197.148 E.01787
G1 F960
G1 X31.865 Y196.634 E.01787
G3 X30.872 Y194.922 I21.945 J-13.865 E.05896
G3 X29.981 Y193.158 I22.705 J-12.588 E.05889
G3 X29.191 Y191.346 I23.372 J-11.265 E.05888
G1 X28.692 Y190.063 E.04102
G1 F1080
G1 X28.506 Y189.492 E.01787
G1 F960
G1 X28.082 Y188.186 E.04092
G1 F1080
G1 X27.929 Y187.606 E.01787
G1 F960
G3 X27.46 Y185.686 I24.961 J-7.119 E.05888
G3 X27.101 Y183.743 I25.296 J-5.675 E.05887
G3 X26.853 Y181.779 I25.679 J-4.236 E.05898
G3 X26.719 Y179.81 I25.776 J-2.752 E.05878
G3 X26.696 Y177.834 I25.923 J-1.279 E.05888
G3 X26.787 Y175.86 I25.953 J.203 E.05888
G3 X26.99 Y173.895 I25.899 J1.684 E.05888
G3 X27.305 Y171.944 I25.781 J3.163 E.05888
G3 X27.731 Y170.017 I25.53 J4.626 E.05878
G1 X27.929 Y169.263 E.02324
G1 F1080
G1 X28.081 Y168.682 E.01787
G1 F960
G1 X28.507 Y167.373 E.04101
G1 F1080
G1 X28.692 Y166.802 E.01787
G1 F960
G1 X28.91 Y166.243 E.01787
G3 X29.659 Y164.414 I24.376 J8.913 E.05888
G3 X30.511 Y162.632 I23.846 J10.3 E.05887
G3 X31.462 Y160.902 I23.179 J11.623 E.05881
G1 X32.173 Y159.723 E.041
G1 F840
G1 X32.512 Y159.228 E.01787
G1 F960
G1 X33.289 Y158.091 E.04101
G1 F840
G1 X33.655 Y157.616 E.01787
G1 F960
G1 X34.498 Y156.524 E.04109
G1 F840
G1 X34.89 Y156.07 E.01787
G1 F960
G1 X35.79 Y155.032 E.04093
G1 F840
G1 X36.208 Y154.602 E.01787
G1 F960
G1 X37.168 Y153.614 E.04102
G1 F840
G1 X37.61 Y153.208 E.01787
G1 F960
G1 X38.624 Y152.277 E.04101
G1 F840
G1 X39.089 Y151.898 E.01787
G1 F960
G3 X40.64 Y150.673 I16.84 J19.744 E.05888
G3 X42.259 Y149.54 I15.694 J20.686 E.05888
G3 X43.94 Y148.5 I14.477 J21.531 E.05887
G3 X45.677 Y147.559 I13.227 J22.328 E.05887
G3 X47.465 Y146.718 I11.936 J23.058 E.05888
G3 X49.296 Y145.981 I10.583 J23.664 E.0588
G1 X50.031 Y145.719 E.02323
G1 F840
G1 X50.596 Y145.517 E.01787
G1 F960
; --- Ausschnitt erster Düsenwechsel ---
; filament end gcode 

;===== date: 20260513 =====================
G392 S0 ;turn off nozzle clog detect

M400 ; wait for buffer to clear
G92 E0 ; zero the extruder
G90
G1 Z15.4 F900 ; lower z a little
G1 X0 Y134.443 F18000 ; move to safe pos
G1 X-13.0 F3000 ; move to safe pos

M1002 judge_flag timelapse_record_flag
M622 J1
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M400 P100
M971 S11 C11 O0
M991 S0 P-1 ;end timelapse at safe pos
M623


M140 S0 ; turn off bed
M106 S0 ; turn off fan
M106 P2 S0 ; turn off remote part cooling fan
M106 P3 S0 ; turn off chamber cooling fan

;G1 X27 F15000 ; wipe

; pull back filament to AMS
M620 S255
G1 X267 F15000
T255
G1 X-28.5 F18000
G1 X-48.2 F3000
G1 X-28.5 F18000
G1 X-48.2 F3000
M621 S255
