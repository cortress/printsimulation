; HEADER_BLOCK_START
; BambuStudio 02.09.01.70
; model printing time: 10h 24m 4s; total estimated time: 10h 29m 22s
; total layer number: 57
; total filament length [mm] : 14367.23,35185.40
; total filament volume [cm^3] : 34557.24,84630.82
; total filament weight [g] : 45.62,103.25
; model label id: 908,937,995,1053,1111,1169,1227,1343,1401,1459,1517,1575,1633,1691,1749,1807,1865,1923,1981,2039,2155,2213,2271
; object max height: 11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40,11.40
; filament_density: 1.32,1.22
; filament_diameter: 1.75,1.75
; max_z_height: 11.40
; filament: 1,2
; support_material_on_wipe_tower: 0
; HEADER_BLOCK_END
; CONFIG_BLOCK_START
; accel_to_decel_enable = 0
; accel_to_decel_factor = 50%
; activate_air_filtration = 0,0
; additional_cooling_fan_speed = 75,100
; additional_fan_full_speed_layer = 0,0
; alternate_extra_wall = 0
; ams_filament_load_time_ams = 0
; ams_filament_load_time_ams_lite = 0
; ams_filament_load_time_n3f_s = 0
; ams_filament_unload_time_ams = 0
; ams_filament_unload_time_ams_lite = 0
; ams_filament_unload_time_n3f_s = 0
; ams_nozzle_idx = 0
; apply_scarf_seam_on_circles = 1
; aux_fan_independent_control = 0
; aux_fan_standard_side = right
; auxiliary_fan = 1
; avoid_crossing_wall_includes_support = 0
; bed_custom_model = 
; bed_custom_texture = 
; bed_exclude_area = 
; bed_heat_soak_area = 
; bed_temperature_formula = by_highest_temp
; before_layer_change_gcode = 
; best_object_pos = 0.3,0.5
; bottom_color_penetration_layers = 3
; bottom_shell_layers = 3
; bottom_shell_thickness = 0
; bottom_surface_density = 100%
; bottom_surface_pattern = monotonic
; bridge_angle = 0
; bridge_flow = 1
; bridge_no_support = 0
; bridge_speed = 50,50
; brim_object_gap = 0.1
; brim_type = auto_brim
; brim_width = 5
; chamber_temperatures = 0,0
; change_filament_gcode = ;======== H2D ========\n;===== 20260528 =====\nM993 A2 B2 C2 ; nozzle cam detection allow status save.\nM993 A0 B0 C0 ; nozzle cam detection not allowed.\n\n{if (filament_type[next_filament_id] == \"PLA\") ||  (filament_type[next_filament_id] == \"PETG\")\n ||  (filament_type[next_filament_id] == \"PLA-CF\")  ||  (filament_type[next_filament_id] == \"PETG-CF\")}\nM1015.4 S1 K0 ;disable E air printing detect\n{else}\nM1015.4 S0 ; disable E air printing detect\n{endif}\n\nM620 S[next_filament_id]A H[next_hotend]\nM1002 gcode_claim_action : 4\nM204 S9000\n\nG1 Z{max_layer_z + 3.0} F1200\n\nM400\nM106 P1 S0\nM106 P2 S0\n\n{if toolchange_count == 2}\n; get travel path for change filament\n;M620.1 X[travel_point_1_x] Y[travel_point_1_y] F21000 P0\n;M620.1 X[travel_point_2_x] Y[travel_point_2_y] F21000 P1\n;M620.1 X[travel_point_3_x] Y[travel_point_3_y] F21000 P2\n{endif}\n\n{if ((filament_type[current_filament_id] == \"PLA\") || (filament_type[current_filament_id] == \"PLA-CF\") || (filament_type[current_filament_id] == \"PETG\")) && (nozzle_diameter_at_nozzle_id[current_nozzle_id] == 0.2)}\nM620.10 A0 F74.8347 L[flush_length] H{nozzle_diameter_at_nozzle_id[current_nozzle_id]} T{flush_temperatures[current_filament_id]} P[old_filament_temp] S1\n{else}\nM620.10 A0 F{flush_volumetric_speeds[current_filament_id]/2.4053*60*0.8} L[flush_length] H{nozzle_diameter_at_nozzle_id[current_nozzle_id]} T{flush_temperatures[current_filament_id]} P[old_filament_temp] S1\n{endif}\n\n{if ((filament_type[next_filament_id] == \"PLA\") || (filament_type[next_filament_id] == \"PLA-CF\") || (filament_type[next_filament_id] == \"PETG\")) && (nozzle_diameter_at_nozzle_id[next_nozzle_id] == 0.2)}\nM620.10 A1 F74.8347 L[flush_length] H{nozzle_diameter_at_nozzle_id[next_nozzle_id]} T{flush_temperatures[next_filament_id]} P[new_filament_temp] S1\n{else}\nM620.10 A1 F{flush_volumetric_speeds[next_filament_id]/2.4053*60*0.8} L[flush_length] H{nozzle_diameter_at_nozzle_id[next_nozzle_id]} T{flush_temperatures[next_filament_id]} P[new_filament_temp] S1\n{endif}\n\n{if long_retraction_when_cut}\nM620.11 P1 I[current_filament_id] B[current_hotend] E-{retraction_distance_when_cut} F{max((flush_volumetric_speeds[current_filament_id]/2.4053*60), 200)}\n{else}\nM620.11 P0 I[current_filament_id] B[current_hotend] E0\n{endif}\n\n{if long_retraction_when_ec}\nM620.11 K1 I[current_filament_id] B[current_hotend] R{retraction_distance_when_ec} F{max((flush_volumetric_speeds[current_filament_id]/2.4053*60), 200)}\n{else}\nM620.11 K0 I[current_filament_id] B[current_hotend] R0\n{endif}\n\nM620.15 C{new_filament_temp - filament_cooling_before_tower[next_filament_id]}\n\nM628 S1\n{if filament_type[current_filament_id] == \"TPU\"}\nM620.11 S0 L0 I[current_filament_id] B[current_hotend] E-{retraction_distances_when_cut[current_filament_id]} F{max((flush_volumetric_speeds[current_filament_id]/2.4053*60), 200)}\n{else}\n{if (filament_type[current_filament_id] == \"PA\") || (filament_type[current_filament_id] == \"PA-GF\")}\nM620.11 S1 L0 I[current_filament_id] B[current_hotend] R4 D2 E-{retraction_distances_when_cut[current_filament_id]} F{max((flush_volumetric_speeds[current_filament_id]/2.4053*60), 200)}\n{else}\nM620.11 S1 L0 I[current_filament_id] B[current_hotend] R10 D8 E-{retraction_distances_when_cut[current_filament_id]} F{max((flush_volumetric_speeds[current_filament_id]/2.4053*60), 200)}\n{endif}\n{endif}\nM629\n\n{if (filament_type[current_filament_id] == \"TPU\") && (filament_map[current_filament_id] == 2) && (nozzle_volume_types[current_nozzle_id] != \"TPU High Flow\")}\nM620.11 H2 C331\n{else}\nM620.11 H0\n{endif}\n\n{if  (nozzle_volume_types[current_nozzle_id] == \"TPU High Flow\") && (filament_map[current_filament_id] == 2) && (filament_map[next_filament_id] == 1)}\n;sw from R2L&TPU kit, travel run a distance for sketch TPU\nG1 X30 Y30 F5000\nM400\nG1 X300 Y30 F5000\nM400\n{endif}\n\nT[next_filament_id] H[next_hotend]\n\n;deretract\n{if filament_type[next_filament_id] == \"TPU\"}\n{else}\n{if (filament_type[next_filament_id] == \"PA\") || (filament_type[next_filament_id] == \"PA-GF\")}\n;VG1 E1 F{max(new_filament_e_feedrate, 200)}\n;VG1 E1 F{max(new_filament_e_feedrate/2, 100)}\n{else}\n;VG1 E4 F{max(new_filament_e_feedrate, 200)}\n;VG1 E4 F{max(new_filament_e_feedrate/2, 100)}\n{endif}\n{endif}\n\n; VFLUSH_START\n\n{if flush_length>41.5}\n;VG1 E41.5 F{min(old_filament_e_feedrate,new_filament_e_feedrate)}\n;VG1 E{flush_length-41.5} F{new_filament_e_feedrate}\n{else}\n;VG1 E{flush_length} F{min(old_filament_e_feedrate,new_filament_e_feedrate)}\n{endif}\n\nSYNC T{ceil(flush_length / 125) * 5}\n\n; compensate for heating and cooling\n{if flush_length > 0}\n{if flush_temperatures[next_filament_id] > new_filament_temp}\nSYNC T{(flush_temperatures[next_filament_id]-(new_filament_temp - filament_cooling_before_tower[next_filament_id]))/hotend_cooling_rate[filament_map[next_filament_id]-1]}\nSYNC T{(flush_temperatures[next_filament_id]-(new_filament_temp - filament_cooling_before_tower[next_filament_id]))/hotend_heating_rate[filament_map[next_filament_id]-1]}\n{else}\nSYNC T{(new_filament_temp - filament_cooling_before_tower[next_filament_id] -flush_temperatures[next_filament_id])/hotend_cooling_rate[filament_map[next_filament_id]-1]}\nSYNC T{(new_filament_temp - filament_cooling_before_tower[next_filament_id] -flush_temperatures[next_filament_id])/hotend_heating_rate[filament_map[next_filament_id]-1]}\n{endif}\n{endif}\n\n\n; VFLUSH_END\n\nM1002 set_filament_type:{filament_type[next_filament_id]}\n\nM400\nM83\n{if next_filament_id < 255}\n\nM620.10 R{new_extruder_retracted_length}\nM628 S0\n;VM109 S[new_filament_temp]\nM629\nM400\n\n;prime_tower_interface\n{if is_prime_tower_interface && filament_tower_interface_purge_volume !=0}\nG150.1\nM620.13 W0 L{filament_tower_interface_purge_volume} T{filament_tower_interface_print_temp} R0.0\n{endif}\n;prime_tower_interface\n\nM983.3 F{filament_max_volumetric_speed[next_filament_id]/2.4} A0.4 R{new_extruder_retracted_length}\n\nM400\n{if wipe_avoid_perimeter}\nG1 Y320 F30000\nG1 X{wipe_avoid_pos_x} F30000\n{endif}\nG1 Y295 F30000\nG1 Y265 F18000\nG1 Z{max_layer_z + 3.0} F3000\n{if layer_z <= (initial_layer_print_height + 0.001)}\nM204 S[initial_layer_acceleration]\n{else}\nM204 S[default_acceleration]\n{endif}\n{else}\nG1 X[x_after_toolchange] Y[y_after_toolchange] Z[z_after_toolchange] F12000\n{endif}\nM621 S[next_filament_id]A\n\nM622.1 S0 ;for prev version, default skip\nM1002 judge_flag powerloss_resume_flag\nM622 J1\nM983.3 F{filament_max_volumetric_speed[next_filament_id]/2.4} A0.4 R{new_extruder_retracted_length}\nM400\n{if wipe_avoid_perimeter}\nG1 Y320 F30000\nG1 X{wipe_avoid_pos_x} F30000\n{endif}\nG1 Y295 F30000\nG1 Y265 F18000\nG1 Z{max_layer_z + 3.0} F3000\n{if layer_z <= (initial_layer_print_height + 0.001)}\nM204 S[initial_layer_acceleration]\n{else}\nM204 S[default_acceleration]\n{endif}\nM1002 set_flag powerloss_resume_flag=0\nM623\n\nM993 A3 B3 C3 ; nozzle cam detection allow status restore.\n\n{if (filament_type[next_filament_id]  == \"TPU\")}\nM1015.3 S1;enable tpu clog detect\n{else}\nM1015.3 S0;disable tpu clog detect\n{endif}\n\n{if (filament_type[next_filament_id] == \"PLA\") ||  (filament_type[next_filament_id] == \"PETG\")\n ||  (filament_type[next_filament_id] == \"PLA-CF\")  ||  (filament_type[next_filament_id] == \"PETG-CF\")}\nM1015.4 S1 K1 H{nozzle_diameter_at_nozzle_id[next_nozzle_id]} ;enable E air printing detect\n{else}\nM1015.4 S0 ; disable E air printing detect\n{endif}\n\nM620.6 I[next_filament_id] H[next_hotend] W1 ;enable ams air printing detect\nM620 Q{toolchange_count + 1}\nM1002 gcode_claim_action : 0\n
; circle_compensation_manual_offset = 0
; circle_compensation_speed = 200,200
; close_additional_fan_first_x_layers = 1,1
; close_fan_the_first_x_layers = 1,1
; close_optional_fan_first_x_layers = 1,1
; complete_print_exhaust_fan_speed = 70,70
; conformal_hub_radius = 0
; conformal_infill = 0
; conformal_link_flip_layers = 0
; conformal_link_keep_layers = 1
; conformal_pole = layer
; conformal_ray_count = 0
; conformal_stagger = none
; cool_plate_temp = 35,30
; cool_plate_temp_initial_layer = 35,30
; cooling_filter_enabled = 0
; cooling_perimeter_transition_distance = 10,10
; cooling_slowdown_logic = uniform_cooling,uniform_cooling
; counter_coef_1 = 0,0
; counter_coef_2 = 0.003,0.008
; counter_coef_3 = 0.0066,-0.041
; counter_limit_max = 0.082,0.033
; counter_limit_min = 0.0066,-0.035
; counterbore_hole_bridging = none
; curr_bed_type = Textured PEI Plate
; default_acceleration = 8000,8000
; default_ams_type = -1
; default_filament_colour = ;
; default_filament_profile = "Bambu PLA Basic @BBL H2D"
; default_jerk = 0
; default_nozzle_volume_type = Standard,Standard
; default_print_profile = 0.20mm Standard @BBL H2D
; default_wipe_tower_pos = 0.644,0.977
; deretraction_speed = 30,30
; detect_floating_vertical_shell = 1
; detect_narrow_internal_solid_infill = 1
; detect_overhang_wall = 1
; detect_thin_wall = 0
; diameter_limit = 50,50
; draft_shield = disabled
; during_print_exhaust_fan_speed = 70,70
; elefant_foot_compensation = 0.15
; embedding_wall_into_infill = 0
; enable_arc_fitting = 0
; enable_circle_compensation = 0
; enable_filament_dynamic_map = 0
; enable_height_slowdown = 0,0
; enable_long_retraction_when_cut = 2
; enable_mixed_color_sublayer = 0
; enable_order_independent_overlap_carving = 0
; enable_overhang_bridge_fan = 1,1
; enable_overhang_speed = 1,1
; enable_pre_heating = 1
; enable_pressure_advance = 0,0
; enable_prime_tower = 1
; enable_support = 0
; enable_support_ironing = 0
; enable_tower_interface_features = 1
; enable_wrapping_detection = 0
; enforce_support_layers = 0
; eng_plate_temp = 55,35
; eng_plate_temp_initial_layer = 55,35
; ensure_vertical_shell_thickness = enabled
; exclude_object = 1
; extruder_ams_count = 1#0|4#1;1#0|4#0
; extruder_clearance_dist_to_rod = 50
; extruder_clearance_height_to_lid = 201
; extruder_clearance_height_to_rod = 47.4
; extruder_clearance_max_radius = 96
; extruder_colour = #018001;#018001
; extruder_max_nozzle_count = 1,1
; extruder_nozzle_count = 1,1
; extruder_nozzle_diameter = 0.4,0.4
; extruder_nozzle_slot = 0,1
; extruder_nozzle_stats = Standard#1;Standard#1
; extruder_nozzle_stats_new = Standard#1;Standard#1
; extruder_nozzle_volume_type = Standard,Standard
; extruder_offset = 0x0,0x0
; extruder_printable_area = 0x0,325x0,325x320,0x320#25x0,350x0,350x320,25x320
; extruder_printable_height = 320,325
; extruder_type = Direct Drive,Direct Drive
; extruder_variant_list = "Direct Drive Standard,Direct Drive High Flow,Direct Drive E3D High Flow";"Direct Drive Standard,Direct Drive High Flow,Direct Drive TPU High Flow,Direct Drive E3D High Flow"
; fan_cooling_layer_time = 100,100
; fan_direction = left
; fan_max_speed = 80,100
; fan_min_speed = 60,100
; farthest_point_timelapse = 1
; filament_adaptive_volumetric_speed = 0,0
; filament_adhesiveness_category = 100,600
; filament_bridge_speed = 25,25
; filament_change_length = 4,10
; filament_change_length_nc = 10,10
; filament_colour = #FF8000;#FFFF00
; filament_colour_type = 1;1
; filament_cooling_before_tower = 10,10
; filament_cost = 15.99,41.99
; filament_density = 1.32,1.22
; filament_deretraction_speed = nil,10
; filament_dev_ams_drying_ams_limitations = 1;0;2;3;1;2;3
; filament_dev_ams_drying_heat_distortion_temperature = 45,45,60,45,45,45,70,45
; filament_dev_ams_drying_temperature = 45,45,45,45,55,55,45,45,65,75,45,45,75,65,65,45
; filament_dev_ams_drying_time = 12,12,12,12,12,12,12,12,12,18,12,18,18,18,12,12
; filament_dev_chamber_drying_bed_temperature = 70,90
; filament_dev_chamber_drying_time = 12,16
; filament_dev_drying_cooling_temperature = 45,40
; filament_dev_drying_softening_temperature = 50,50,65,50,50,50,70,50
; filament_diameter = 1.75,1.75
; filament_diameter_map = ;
; filament_enable_overhang_speed = 1,1
; filament_end_gcode = "; filament end gcode \n";"; filament end gcode \n"
; filament_extruder_compatibility = 0,0
; filament_extruder_variant = "Direct Drive Standard";"Direct Drive Standard"
; filament_flow_ratio = 0.98,1
; filament_flush_temp = 0,0
; filament_flush_temp_fast = 0,0
; filament_flush_volumetric_speed = 0,0
; filament_idle_travel_cooling_enabled = 1,1
; filament_ids = GFA01;GFU01
; filament_is_mixed = 0,0
; filament_is_support = 0,0
; filament_map = 1,2
; filament_map_2 = 0,1
; filament_map_mode = Manual
; filament_max_volumetric_speed = 25,3.6
; filament_metal_stickiness = None,High
; filament_minimal_purge_on_wipe_tower = 15,15
; filament_mixed_components = ;
; filament_mixed_gradient = 0,0
; filament_mixed_gradient_curve = ;
; filament_mixed_gradient_per_part = 0,0
; filament_mixed_gradient_range = ;
; filament_mixed_sublayer_ratios = ;
; filament_multi_colour = #FF8000;#FFFF00
; filament_notes = 
; filament_nozzle_map = 0,1
; filament_overhang_1_4_speed = 0,0
; filament_overhang_2_4_speed = 50,50
; filament_overhang_3_4_speed = 30,30
; filament_overhang_4_4_speed = 10,10
; filament_overhang_totally_speed = 10,10
; filament_pre_cooling_temperature = 0,200
; filament_pre_cooling_temperature_nc = 0,0
; filament_pre_heating_enabled = 1,1
; filament_preheat_temperature_delta = 10,10
; filament_prime_tower_speed_factor_curve = ;
; filament_prime_volume = 30,45
; filament_prime_volume_nc = 60,60
; filament_printable = 3,3
; filament_ramming_travel_time = 0,20
; filament_ramming_travel_time_nc = 0,0
; filament_ramming_volumetric_speed = -1,0.9
; filament_ramming_volumetric_speed_nc = -1,-1
; filament_retract_length_nc = 14,14
; filament_retraction_length = 0.4,2
; filament_retraction_speed = nil,10
; filament_scarf_gap = 0%,0%
; filament_scarf_height = 5%,10%
; filament_scarf_length = 10,10
; filament_scarf_seam_type = none,none
; filament_self_index = 1,2
; filament_settings_id = "Bambu PLA Matte @BBL H2D";"Bambu TPU 95A @BBL H2D"
; filament_shrink = 100%,100%
; filament_soluble = 0,0
; filament_start_gcode = "; filament start gcode\n";"; filament start gcode\n"
; filament_tower_interface_pre_extrusion_dist = 10,10
; filament_tower_interface_pre_extrusion_length = 0,0
; filament_tower_interface_print_temp = -1,-1
; filament_tower_interface_purge_volume = 20,20
; filament_tower_ironing_area = 4,4
; filament_type = PLA;TPU
; filament_velocity_adaptation_factor = 1,1
; filament_vendor = "Bambu Lab";"Bambu Lab"
; filament_volume_map = 0,0
; filament_wipe = 1,nil
; filament_wipe_distance = 1,nil
; filament_z_hop_types = Spiral Lift,nil
; filename_format = {input_filename_base}_{filament_type[0]}_{print_time}.gcode
; fill_multiline = 1
; filter_out_gap_fill = 0
; fins_extrude_safe_temp = 57,60
; first_layer_print_sequence = 0
; first_x_layer_fan_speed = 0,0
; first_x_layer_optional_fan_speed = 0,0
; first_x_layer_part_fan_speed = 0,0
; flush_into_infill = 0
; flush_into_objects = 0
; flush_into_support = 1
; flush_multiplier = 1,1
; flush_multiplier_fast = 1.2,1.2
; flush_volumes_matrix = 0,330,150,0,0,330,150,0
; flush_volumes_vector = 140,140,140,140
; full_fan_speed_layer = 0,0
; fuzzy_skin = none
; fuzzy_skin_first_layer = 0
; fuzzy_skin_mode = displacement
; fuzzy_skin_noise_type = classic
; fuzzy_skin_octaves = 4
; fuzzy_skin_persistence = 0.5
; fuzzy_skin_point_distance = 0.8
; fuzzy_skin_scale = 1
; fuzzy_skin_thickness = 0.3
; gap_infill_speed = 250,250
; gcode_add_line_number = 0
; gcode_flavor = marlin
; grab_length = 0,0
; group_algo_with_time = 0
; handle_hotend_as_extruder = 0
; has_filament_switcher = 0
; has_scarf_joint_seam = 0
; head_wrap_detect_zone = 
; hole_coef_1 = 0,0
; hole_coef_2 = -0.0026,-0.008
; hole_coef_3 = 0.1116,0.23415
; hole_limit_max = 0.1116,0.22
; hole_limit_min = 0.046,0.088
; host_type = octoprint
; hot_plate_temp = 55,35
; hot_plate_temp_initial_layer = 55,35
; hotend_cooling_rate = 2,2
; hotend_cooling_rate_on_rack = 2,2
; hotend_heating_rate = 3.6,3.6
; impact_strength_z = 6.6,88.7
; independent_support_layer_height = 0
; infill_combination = 0
; infill_direction = 45
; infill_instead_top_bottom_surfaces = 0
; infill_jerk = 9
; infill_lock_depth = 1
; infill_rotate_step = 0
; infill_shift_step = 0.4
; infill_wall_overlap = 15%
; initial_layer_acceleration = 500,500
; initial_layer_flow_ratio = 1
; initial_layer_infill_line_width = 0.5
; initial_layer_infill_speed = 105,105
; initial_layer_jerk = 9
; initial_layer_line_width = 0.5
; initial_layer_print_height = 0.2
; initial_layer_speed = 50,50
; initial_layer_travel_acceleration = 6000,6000
; inner_wall_acceleration = 0,0
; inner_wall_jerk = 9
; inner_wall_line_width = 0.45
; inner_wall_speed = 300,300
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
; internal_solid_infill_speed = 250,250
; ironing_direction = 45
; ironing_fan_speed = -1,-1
; ironing_flow = 10%
; ironing_inset = 0.21
; ironing_pattern = zig-zag
; ironing_spacing = 0.15
; ironing_speed = 30
; ironing_type = no ironing
; is_infill_first = 0
; layer_change_gcode = ;======== H2D 20250710 layer_change ========\n; layer num/total_layer_count: {layer_num+1}/[total_layer_count]\n; update layer progress\nM73 L{layer_num+1}\nM991 S0 P{layer_num} ;notify layer change\n
; layer_height = 0.2
; line_width = 0.42
; locked_skeleton_infill_pattern = zigzag
; locked_skin_infill_pattern = crosszag
; long_retractions_when_cut = 0,0
; long_retractions_when_ec = 1,1
; machine_bed_mass_Y = 0
; machine_end_gcode = ;========== H2D end ==========\n;===== date: 2026/07/29 =====\n\nM1003 S0\nM73 P100 R0\n\nG392 S0 ;turn off nozzle clog detect\nM993 A0 B0 C0 ; nozzle cam detection not allowed.\n\nM400 ; wait for buffer to clear\nG92 E0 ; zero the extruder\nM211 Z1\n\nG90\nG1 Z{max_layer_z + 0.4} F900 ; lower z a little\nM1002 judge_flag timelapse_record_flag\nM622 J1\n    G150.3\n    M400 ; wait all motion done\n    M991 S0 P-1 ;end smooth timelapse at safe pos\n    M400 S5 ;wait for last picture to be taken\nM623  ;end of \"timelapse_record_flag\"\n\nG90\nG1 Z{max_layer_z + 10} F900 ; lower z a little\n\nG90\nM141 S0 ; turn off chamber heating\nM140 S0 ; turn off bed\nM106 S0 ; turn off fan\nM106 P2 S0 ; turn off remote part cooling fan\nM106 P3 S0 ; turn off chamber cooling fan\nM106 P9 S0 ; turn off ext toodhead cooling fan\n; pull back filament to AMS\nM620 S65535\nT65535\nG150.2\nM621 S65535\n\nM620 S65279\nT65279\nG150.2\nM621 S65279\n\nG150.3\n\nM104 S0 T0; turn off hotend\nM104 S0 T1; turn off hotend\n\nM400 ; wait all motion done\nM17 S\nM17 Z0.4 ; lower z motor current to reduce impact if there is something in the bottom\n{if (100.0 - max_layer_z/2) > 0}\n    {if (max_layer_z + 100.0 - max_layer_z/2) < 320}\n        G1 Z{max_layer_z + 100.0 - max_layer_z/2} F600\n        G1 Z{max_layer_z + 98.0 - max_layer_z/2}\n    {else}\n        G1 Z320 F600\n        G1 Z320\n    {endif}\n{else}\n    {if (max_layer_z + 4.0) < 320}\n        G1 Z{max_layer_z + 4.0} F600\n        G1 Z{max_layer_z + 2.0}\n    {else}\n        G1 Z320 F600\n        G1 Z320\n    {endif}\n{endif}\nM400 P100\nM17 R ; restore z current\n\nM220 S100  ; Reset feedrate magnitude\nM201.2 K1.0 ; Reset acc magnitude\nM73.2   R1.0 ;Reset left time magnitude\n\nM1015.4 S0 K0 ;disable air printing detect\n\n;=====printer finish air purification=========\nM622.1 S0\nM1002 judge_flag print_finish_air_filt_flag\n\nM622 J1\nM1002 gcode_claim_action : 66\nM145 P1\nM106 P6 S255\nM400 S180\nM106 P6 S0\nM623\n\nM622 J2\nM1002 gcode_claim_action : 66\nM145 P0\nM106 P3 S127\nM400 S180\nM106 P3 S0\nM623\n;=====printer finish air purification=========\n\n\n;=====printer finish  sound=========\nM17\nM400 S1\nM1006 S1\nM1006 A53 B10 L99 C53 D10 M99 E53 F10 N99 \nM1006 A57 B10 L99 C57 D10 M99 E57 F10 N99 \nM1006 A0 B15 L0 C0 D15 M0 E0 F15 N0 \nM1006 A53 B10 L99 C53 D10 M99 E53 F10 N99 \nM1006 A57 B10 L99 C57 D10 M99 E57 F10 N99 \nM1006 A0 B15 L0 C0 D15 M0 E0 F15 N0 \nM1006 A48 B10 L99 C48 D10 M99 E48 F10 N99 \nM1006 A0 B15 L0 C0 D15 M0 E0 F15 N0 \nM1006 A60 B10 L99 C60 D10 M99 E60 F10 N99 \nM1006 W\n;=====printer finish  sound=========\nM400\nM18\n\n
; machine_hotend_change_time = 0
; machine_load_filament_time = 26
; machine_max_acceleration_e = 5000,5000,5000,5000
; machine_max_acceleration_extruding = 20000,20000,20000,20000
; machine_max_acceleration_retracting = 5000,5000,5000,5000
; machine_max_acceleration_travel = 9000,9000,9000,9000
; machine_max_acceleration_x = 20000,20000,20000,20000
; machine_max_acceleration_y = 20000,20000,20000,20000
; machine_max_acceleration_z = 500,500,500,500
; machine_max_force_Y = 0
; machine_max_jerk_e = 2.5,2.5,2.5,2.5
; machine_max_jerk_x = 9,9,9,9
; machine_max_jerk_y = 9,9,9,9
; machine_max_jerk_z = 3,3,3,3
; machine_max_printed_mass = 0
; machine_max_speed_e = 50,50,50,50
; machine_max_speed_x = 1000,1000,1000,1000
; machine_max_speed_y = 1000,1000,1000,1000
; machine_max_speed_z = 30,30,30,30
; machine_min_extruding_rate = 0,0
; machine_min_travel_rate = 0,0
; machine_pause_gcode = M400 U1
; machine_prepare_compensation_time = 260
; machine_start_gcode = ;===== machine: H2D =========================\n;===== date: 20261022 =====================\n\n;M1002 set_flag extrude_cali_flag=1\n;M1002 set_flag g29_before_print_flag=1\n;M1002 set_flag auto_cali_toolhead_offset_flag=1\n;M1002 set_flag build_plate_detect_flag=1\n\nM993 A0 B0 C0 ; nozzle cam detection not allowed.\n\nM400\n;M73 P99\n\nM960 S10 P1 ; ext fan led\n\n;=====printer start sound ===================\nM17\nM400 S1\nM1006 S1\nM1006 A53 B9 L99 C53 D9 M99 E53 F9 N99\nM1006 A56 B9 L99 C56 D9 M99 E56 F9 N99\nM1006 A61 B9 L99 C61 D9 M99 E61 F9 N99\nM1006 A53 B9 L99 C53 D9 M99 E53 F9 N99\nM1006 A56 B9 L99 C56 D9 M99 E56 F9 N99\nM1006 A61 B18 L99 C61 D18 M99 E61 F18 N99\nM1006 W\n;=====printer start sound ===================\n\n;===== reset machine status =================\nM204 S10000\nM630 S0 P0\n\nG90\nM17 D ; reset motor current to default\nM960 S5 P1 ; turn on logo lamp\nG90\nM1002 set_gcode_claim_speed_level 5 ;Reset speed level\nM220 S100 ;Reset Feedrate\nM221 S100 ;Reset Flowrate\nM73.2   R1.0 ;Reset left time magnitude\nG29.1 Z{+0.0} ; clear z-trim value first\nM983.1 M1\nM901 D4\nM481 S0 ; turn off cutter pos comp\nG28.140 D0; reset pre-extrude z pos\nM9714 A0\n;===== reset machine status =================\n\nM620 M ;enable remap\n\n;===== avoid end stop =================\nG91\nG380 S2 Z42 F1200\nG380 S2 Z-12 F1200\nG90\n;===== avoid end stop =================\n\n;==== set airduct mode ====\n\n{if (overall_chamber_temperature >= 40)}\n\n    M145 P1 ; set airduct mode to heating mode for heating\n    M106 P2 S0 ; turn off auxiliary fan\n    M106 P3 S0 ; turn off chamber fan\n\n{else}\n    M145 P0 ; set airduct mode to cooling mode for cooling\n    M106 P2 S178 ; turn on auxiliary fan for cooling\n    M106 P3 S127 ; turn on chamber fan for cooling\n    M140 S0 ; stop heatbed from heating\n\n    M1002 gcode_claim_action : 29\n    M191 S0 ; wait for chamber temp\n    M106 P2 S0 ; turn off auxiliary fan\n    {if (min_vitrification_temperature <= 50)}\n        {if (nozzle_diameter_at_nozzle_id[initial_nozzle_id] == 0.2)}\n            M142 P1 R30 S35 T40 U0.3 V0.5 W0.8 O40 ; set PLA/TPU ND0.2 chamber autocooling\n        {else}\n            M142 P1 R30 S40 T45 U0.3 V0.5 W0.8 O45; set PLA/TPU ND0.4 chamber autocooling\n        {endif}\n    {else}\n        {if (!is_all_bbl_filament)}\n            M142 P1 R35 S40 T45 U0.3 V0.5 W0.8 O45 L1 ; set third-party PETG chamber autocooling\n        {else}\n            {if (nozzle_diameter_at_nozzle_id[initial_nozzle_id] == 0.2)}\n                M142 P1 R35 S45 T50 U0.3 V0.5 W0.8 O50 L1 ; set PETG ND0.2 chamber autocooling\n            {else}\n                M142 P1 R35 S50 T55 U0.3 V0.5 W0.8 O55 L1 ; set PETG ND0.4 chamber autocooling\n            {endif}\n        {endif}\n    {endif}\n    {if(cooling_filter_enabled)}\n        M145.2 P0 F0\n    {else}\n        M145.2 P0 F1\n    {endif}\n{endif}\n\n;==== set airduct mode ====\n\n;===== start to heat heatbed & hotend==========\n\n    M1002 set_filament_type:{filament_type[initial_no_support_filament_id]}\n\n    M104 S140 A\n    M140 S[bed_temperature_initial_layer_single]\n\n    ;===== set chamber temperature ==========\n    {if (overall_chamber_temperature >= 40)}\n        M145 P1 ; set airduct mode to heating mode\n        M141 S[overall_chamber_temperature] ; Let Chamber begin to heat\n    {endif}\n    ;===== set chamber temperature ==========\n\n;===== start to heat heatbead & hotend==========\n\n;====== cog noise reduction=================\nM982.2 S1 ; turn on cog noise reduction\n\n;===== first homing start =====\nM1002 gcode_claim_action : 13\n\nG28 X T300\n\nG150.1 F18000 ; wipe mouth to avoid filament stick to heatbed\nG150.3 F18000\nM400 P200\nM972 S24 P0 T2000\n\nM1002 gcode_claim_action : 74 ; Heatbed surface foreign object detection\n{if curr_bed_type==\"Textured PEI Plate\"}\nM972 S26 P0 C0\n{else}\nM972 S36 P0 C0 X1\n{endif}\nM972 S35 P0 C0\n\nM972 S41 P0 T5000 ; trash can anti-collision\n\nM1009 Q1 L1\nG91\nG380 S2 Z30 F1200 ; lower heatbed to move toolhead\nG90\nG1 X175 Y160 F30000\nG28 Z P0 T250\nM1009 Q1 L0\n\n;===== first homing end =====\n\nM400\n;M73 P99\n\n;===== detection start =====\n\nM1002 judge_flag build_plate_detect_flag\nM622 S1\n    ;M1002 gcode_claim_action : 11 ; Indentifying build plate type\n    M972 S19 P0 C0    ; heatbed presence detection\n    M972 S31 P0 T5000 ; toolhead camera dirty detection\n    ;M1002 gcode_claim_action : 73 ; Build plate alignment detection\n    M972 S34 P0 T5000 ; heatbed plate offset detection\nM623\n\nM1002 gcode_claim_action : 72 ; Hotend Type Detection\nT1001 O0\nM972 S14 P0 T5000 ; nozzle type detection\n\nM104 S{nozzle_temperature_initial_layer[initial_no_support_filament_id]} T{filament_map[initial_no_support_filament_id] % 2} ; rise temp in advance\n\nG151 P{filament_map[initial_no_support_filament_id] % 2} M ; plug the heat nozzle\n\n{if max_print_z >= 145}\nM1002 gcode_claim_action : 75 ; Heatbed underside foreign object detection\nG3811 Z{max_print_z}  ; Detect obstacles at the bottom of the heated bed\n{endif}\n\n;===== detection end =====\n\nM400\n;M73 P99\n\n;===== prepare print temperature and material ==========\nM400\nM211 X0 Y0 Z0 ;turn off soft endstop\nM975 S1 ; turn on input shaping\n\nG29.2 S0 ; avoid invalid abl data\n\n{if ((filament_type[initial_no_support_filament_id] == \"PLA\") || (filament_type[initial_no_support_filament_id] == \"PLA-CF\") || (filament_type[initial_no_support_filament_id] == \"PETG\")) && (nozzle_diameter_at_nozzle_id[initial_nozzle_id] == 0.2)}\nM620.10 A0 F74.8347 H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]} T{flush_temperatures[initial_no_support_filament_id]} P{nozzle_temperature_initial_layer[initial_no_support_filament_id]} S1\nM620.10 A1 F74.8347 H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]} T{flush_temperatures[initial_no_support_filament_id]} P{nozzle_temperature_initial_layer[initial_no_support_filament_id]} S1\n{else}\nM620.10 A0 F{flush_volumetric_speeds[initial_no_support_filament_id]/2.4053*60*0.8} H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]} T{flush_temperatures[initial_no_support_filament_id]} P{nozzle_temperature_initial_layer[initial_no_support_filament_id]} S1\nM620.10 A1 F{flush_volumetric_speeds[initial_no_support_filament_id]/2.4053*60*0.8} H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]} T{flush_temperatures[initial_no_support_filament_id]} P{nozzle_temperature_initial_layer[initial_no_support_filament_id]} S1\n{endif}\n\nM620.11 P0 I[initial_no_support_filament_id] B[initial_no_support_hotend] E0\n\n{if long_retraction_when_ec }\nM620.11 K1 I[initial_no_support_filament_id] B[initial_no_support_hotend] R{retraction_distance_when_ec} F{max((flush_volumetric_speeds[initial_no_support_filament_id]/2.4053*60), 200)}\n{else}\nM620.11 K0 I[initial_no_support_filament_id] B[initial_no_support_hotend] R0\n{endif}\n\nM628 S1\n{if filament_type[initial_no_support_filament_id] == \"TPU\"}\n    M620.11 S0 L0 I[initial_no_support_filament_id] B[initial_no_support_hotend] E-{retraction_distances_when_cut[initial_no_support_filament_id]} F{flush_volumetric_speeds[initial_no_support_filament_id]/2.4053*60}\n{else}\n{if (filament_type[initial_no_support_filament_id] == \"PA\") ||  (filament_type[initial_no_support_filament_id] == \"PA-GF\")}\n    M620.11 S1 L0 I[initial_no_support_filament_id] B[initial_no_support_hotend] R4 D2 E-{retraction_distances_when_cut[initial_no_support_filament_id]} F{flush_volumetric_speeds[initial_no_support_filament_id]/2.4053*60}\n{else}\n    M620.11 S1 L0 I[initial_no_support_filament_id] B[initial_no_support_hotend] R10 D8 E-{retraction_distances_when_cut[initial_no_support_filament_id]} F{flush_volumetric_speeds[initial_no_support_filament_id]/2.4053*60}\n{endif}\n{endif}\nM629\n\nM620 S[initial_no_support_filament_id]A H[initial_no_support_hotend] ; switch material if AMS exist\nM1002 gcode_claim_action : 4\nM1002 set_filament_type:UNKNOWN\nM400\nT[initial_no_support_filament_id] H[initial_no_support_hotend]\nM400\nM628 S0\nM629\nM400\nM1002 set_filament_type:{filament_type[initial_no_support_filament_id]}\nM621 S[initial_no_support_filament_id]A\n\nM104 S{nozzle_temperature_initial_layer[initial_no_support_filament_id]}\nM400\nM106 P1 S0\n\nG29.2 S1\n;===== prepare print temperature and material ==========\n\nM400\n;M73 P99\n\n;===== auto extrude cali start =========================\nM975 S1\nM1002 judge_flag extrude_cali_flag\n\nM622 J0\n    M983.3 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2.4} A0.4 ; cali dynamic extrusion compensation\nM623\n\nM622 J1\n    M1002 set_filament_type:{filament_type[initial_no_support_filament_id]}\n    M1002 gcode_claim_action : 8\n\n    M109 S{nozzle_temperature[initial_no_support_filament_id]}\n\n    G90\n    M83\n    M983.3 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2.4} A0.4 ; cali dynamic extrusion compensation\n\n    M400\n    M106 P1 S255\n    M400 S5\n    M106 P1 S0\n    G150.3\nM623\n\nM622 J2\n    M1002 set_filament_type:{filament_type[initial_no_support_filament_id]}\n    M1002 gcode_claim_action : 8\n\n    M109 S{nozzle_temperature[initial_no_support_filament_id]}\n\n    G90\n    M83\n    M983.3 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2.4} A0.4 ; cali dynamic extrusion compensation\n\n    M400\n    M106 P1 S255\n    M400 S5\n    M106 P1 S0\n    G150.3\nM623\n\n;===== auto extrude cali end =========================\n\n{if filament_type[initial_no_support_filament_id] == \"TPU\"}\n    G150.2\n    G150.1\n    G150.2\n    G150.1\n    G150.2\n    G150.1\n{else}\n    M106 P1 S0\n    M400 S2\n    M109 S{nozzle_temperature[initial_no_support_filament_id]} ; wait tmpr to extrude\n    M83\n    {if(nozzle_diameter_at_nozzle_id[initial_nozzle_id] == 0.8)}\n        G1 E60 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2.4053*60}\n    {else}\n        G1 E45 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2.4053*60}\n    {endif}\n    G1 E-3 F1800\n    M400 P500\n    G150.2\n    G150.1\n{endif}\n\nG91\nG1 Y-16 F12000 ; move away from the trash bin\nG90\n\nM400\n;M73 P99\n\n;===== wipe right nozzle start =====\n\nM1002 gcode_claim_action : 14\n    G150 T{nozzle_temperature_initial_layer[initial_no_support_filament_id]}\n    {if (overall_chamber_temperature >= 40)}\n        G150 T{nozzle_temperature_initial_layer[initial_no_support_filament_id] - 80}\n    {endif}\nM106 S255 ; turn on fan to cool the nozzle\n\n;===== wipe left nozzle end =====\n\nM400\n;M73 P99\n\n{if (overall_chamber_temperature >= 40)}\n    M1002 gcode_claim_action : 49\n    M191 S[overall_chamber_temperature] ; wait for chamber temp\n{endif}\n\nM400\n;M73 P99\n\n;===== bed leveling ==================================\n\nM1002 judge_flag g29_before_print_flag\n\nM190 S[bed_temperature_initial_layer_single]; ensure bed temp\nM109 S140 A\nM106 S0 ; turn off fan , too noisy\n\nG91\nG1 Z5 F1200\nG90\nG1 X175 Y160 F30000\n\nM622 J1\n    M1002 gcode_claim_action : 1\n    G29.20 A3\n    G29 A1 O X{first_layer_print_min[0]} Y{first_layer_print_min[1]} I{first_layer_print_size[0]} J{first_layer_print_size[1]} R\n    M400\nM623\n\nM622 J2\n    M1002 gcode_claim_action : 1\n    {if has_tpu_in_first_layer}\n        G29.20 A3\n        G29 A1 O X{first_layer_print_min[0]} Y{first_layer_print_min[1]} I{first_layer_print_size[0]} J{first_layer_print_size[1]} R\n    {else}\n        G29.20 A4\n        G29 A2 O X{first_layer_print_min[0]} Y{first_layer_print_min[1]} I{first_layer_print_size[0]} J{first_layer_print_size[1]} R\n    {endif}\n    M400\nM623\n\nM622 J0\n    G28 R\nM623\n\n;===== bed leveling end ================================\n\n;===== z ofst cali start =====\n\n    M190 S[bed_temperature_initial_layer_single]; ensure bed temp\n\n    G383 O0 M2 T140\n\n;===== z ofst cali end =====\n\nG39.1 ; cali nozzle wrapped detection pos\n\nG90\nG1 Z5 F1200\nG1 X270 Y-0.5 F60000\nG28.140 S0 ; cali pre-extrude z pos\n\nM141 S[overall_chamber_temperature]\nM104 S{nozzle_temperature_initial_layer[initial_no_support_filament_id]} A\n\n;===== mech mode sweep start =====\n    M1002 gcode_claim_action : 3\n\n    G90\n    G1 Z5 F1200\n    G1 X187 Y160 F20000\n    T1000\n    M400 P200\n\n    M970.3 Q1 A5 K0 O1\n    M974 Q1 S2 P0\n\n    M970.3 Q0 A5 K0 O1\n    M974 Q0 S2 P0\n\n    M970.2 Q2 K0 W38 Z0.01\n    M974 Q2 S2 P0\n\n    M975 S1\n;===== mech mode sweep end =====\n\nM400\n;M73 P99\n\nG150.3 ; move to garbage can to wait for temp\nM1026\nG29.9\n\n;===== xy ofst cali start =====\n\nM1002 judge_flag auto_cali_toolhead_offset_flag\n\nM622 J0\n    M1012.5 N1 R1\nM623\n\nM622 J1\n    M1002 gcode_claim_action : 39\n    M141 S0\n    M620.17 T0 S{nozzle_temperature_initial_layer[(first_non_support_filaments[0] != -1 ? first_non_support_filaments[0] : (first_filaments[0] != -1 ? first_filaments[0] : 0))]} L{(first_non_support_filaments[0] != -1 ? first_non_support_filaments[0] : (first_filaments[0] != -1 ? first_filaments[0] : 0))}\n    M620.17 T1 S{nozzle_temperature_initial_layer[(first_non_support_filaments[1] != -1 ? first_non_support_filaments[1] : (first_filaments[1] != -1 ? first_filaments[1] : 0))]} L{(first_non_support_filaments[1] != -1 ? first_non_support_filaments[1] : (first_filaments[1] != -1 ? first_filaments[1] : 0))}\n    M620 D[initial_no_support_hotend]\n    G383 O1 T{nozzle_temperature_initial_layer[initial_no_support_filament_id]} L{initial_no_support_filament_id}\n    M141 S[overall_chamber_temperature]\nM623\n\nM622 J2\n    M1002 gcode_claim_action : 39\n    M141 S0\n    M620.17 T0 S{nozzle_temperature_initial_layer[(first_non_support_filaments[0] != -1 ? first_non_support_filaments[0] : (first_filaments[0] != -1 ? first_filaments[0] : 0))]} L{(first_non_support_filaments[0] != -1 ? first_non_support_filaments[0] : (first_filaments[0] != -1 ? first_filaments[0] : 0))}\n    M620.17 T1 S{nozzle_temperature_initial_layer[(first_non_support_filaments[1] != -1 ? first_non_support_filaments[1] : (first_filaments[1] != -1 ? first_filaments[1] : 0))]} L{(first_non_support_filaments[1] != -1 ? first_non_support_filaments[1] : (first_filaments[1] != -1 ? first_filaments[1] : 0))}\n    M620 D[initial_no_support_hotend]\n    G383.3 T{nozzle_temperature_initial_layer[initial_no_support_filament_id]} L{initial_no_support_filament_id}\n    M141 S[overall_chamber_temperature]\nM623\n;===== xy ofst cali end =====\n\nM400\n;M73 P99\n\nM1002 gcode_claim_action : 0\nM400\n\n;============switch again==================\nM211 X0 Y0 Z0 ;turn off soft endstop\nG91\nG1 Z6 F1200\nG90\nM1002 set_filament_type:{filament_type[initial_no_support_filament_id]}\nM620 S[initial_no_support_filament_id]A H[initial_no_support_hotend]\nM400\nT[initial_no_support_filament_id] H[initial_no_support_hotend]\nM400\nM628 S0\nM629\nM400\nM621 S[initial_no_support_filament_id]A\n\n;============switch again==================\n\nM400\n;M73 P99\n\n;===== wait temperature reaching the reference value =======\n\nM104 S{nozzle_temperature_initial_layer[initial_no_support_filament_id]} ; rise to print tmpr\n\nM140 S[bed_temperature_initial_layer_single]\nM190 S[bed_temperature_initial_layer_single]\n\n    ;========turn off light and fans =============\n    M960 S1 P0 ; turn off laser\n    M960 S2 P0 ; turn off laser\n    M106 S0 ; turn off fan\n    M106 P2 S0 ; turn off big fan\n    ;==== set ext toodhead cooling fan ====\n    {if (min_vitrification_temperature <= 50)}\n    M106 P9 S255\n    {endif}\n    ;============set motor current==================\n    M400 S1\n\n;===== wait temperature reaching the reference value =======\n\nM400\n;M73 P99\n\n;===== for Textured PEI Plate , lower the nozzle as the nozzle was touching topmost of the texture when homing ==\n    {if curr_bed_type==\"Textured PEI Plate\"}\n        {if nozzle_diameter_at_nozzle_id[initial_nozzle_id] == 0.2}\n            G29.1 Z{-0.01} ; for Textured PEI Plate\n        {else}\n            G29.1 Z{-0.02} ; for Textured PEI Plate\n        {endif}\n    {else}\n        {if nozzle_diameter_at_nozzle_id[initial_nozzle_id] == 0.2}\n            G29.1 Z{0.01}\n        {endif}\n    {endif}\n\nG150.1\n\nM975 S1 ; turn on mech mode supression\nM983.4 S1 ; turn on deformation compensation\nG29.2 S1 ; turn on pos comp\nG29.7 S1\n\nG90\nG1 Z5 F1200\nG1 Y295 F30000\nG1 Y265 F18000\n\n;===== nozzle load line ===============================\n    G29.2 S1 ; ensure z comp turn on\n    G90\n    M83\n    G1 Z5 F1200\n    G1 X270 Y-0.5 F60000\n    G28.14 R0\n    G29.2 S0\n    G91\n    G1 Z0.8 F1200\n    G90\n    G1 X250 F60000\n    M400 P50\n    M500 D1\n    M400 S3\n    M109 S{nozzle_temperature_initial_layer[initial_no_support_filament_id]}\n    M83\n{if nozzle_diameter_at_nozzle_id[initial_nozzle_id] == 0.8}\n    G1 E5 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2.4053*60}\n{endif}\n{if (filament_type[initial_no_support_filament_id] == \"TPU\")}\n    G1 E5 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2.4053*60}\n{endif}\n    G1 E5 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2.4053*60}\n    G1 X290 E10 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2.4053*60}\n    G91\n    G3 Z0.4 I1.217 J0 P1 F60000\n    G90\n    M83\n    G29.2 S1 ; ensure z comp turn on\n;===== noozle load line end ===========================\n\nM400\n;M73 P99\n\nM993 A1 B1 C1 ; nozzle cam detection allowed.\n\n{if (filament_type[initial_no_support_filament_id] == \"TPU\")}\nM1015.3 S1;enable tpu clog detect\n{else}\nM1015.3 S0;disable tpu clog detect\n{endif}\n\n{if (filament_type[initial_no_support_filament_id] == \"PLA\") ||  (filament_type[initial_no_support_filament_id] == \"PETG\")\n ||  (filament_type[initial_no_support_filament_id] == \"PLA-CF\")  ||  (filament_type[initial_no_support_filament_id] == \"PETG-CF\")}\nM1015.4 S1 K1 H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]} ;enable E air printing detect\n{else}\nM1015.4 S0 K0 H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]} ;disable E air printing detect\n{endif}\n\nM620.6 I[initial_no_support_filament_id] H[initial_no_support_hotend] W1 ;enable ams air printing detect\nM620 Q1\n\nM211 Z1\nG29.99\n
; machine_switch_extruder_time = 5.6
; machine_unload_filament_time = 26
; master_extruder_id = 2
; max_bridge_length = 0
; max_layer_height = 0.28,0.28
; max_travel_detour_distance = 0
; min_bead_width = 85%
; min_feature_size = 25%
; min_layer_height = 0.08,0.08
; min_temperature_when_ec = -1,-1
; minimum_sparse_infill_area = 15
; mmu_segmented_region_interlocking_depth = 0
; mmu_segmented_region_max_width = 0
; modifier_ignore_infill = 0
; monotonic_travel_into_wall = 45%
; multi_nozzle_diameter_mode = 0
; no_slow_down_for_cooling_on_outwalls = 0,0
; nozzle_diameter = 0.4,0.4
; nozzle_flush_dataset = 1,1
; nozzle_height = 4
; nozzle_temperature = 220,230
; nozzle_temperature_initial_layer = 220,230
; nozzle_temperature_range_high = 240,250
; nozzle_temperature_range_low = 190,200
; nozzle_volume = 130,145
; nozzle_volume_type = Standard,Standard
; only_one_wall_first_layer = 0
; ooze_prevention = 0
; optional_cooling_fan_speed = 75,100
; optional_fan_full_speed_layer = 0,0
; other_layers_print_sequence = 0
; other_layers_print_sequence_nums = 0
; outer_wall_acceleration = 5000,5000
; outer_wall_jerk = 9
; outer_wall_line_width = 0.42
; outer_wall_speed = 200,200
; overhang_1_4_speed = 0,0
; overhang_2_4_speed = 50,50
; overhang_3_4_speed = 30,30
; overhang_4_4_speed = 10,10
; overhang_fan_speed = 100,100
; overhang_fan_threshold = 50%,95%
; overhang_threshold_participating_cooling = 95%,95%
; overhang_totally_speed = 10,10
; override_filament_scarf_seam_setting = 0
; override_process_overhang_speed = 0,0
; periodic_modifier = 0
; periodic_modifier_apply_layers = 1
; periodic_modifier_skip_layers = 1
; physical_extruder_map = 1,0
; post_process = 
; pre_start_fan_time = 2,0
; precise_outer_wall = 0
; precise_z_height = 0
; pressure_advance = 0.02,0.02
; prime_tower_acceleration = 0
; prime_tower_brim_width = -1
; prime_tower_enable_framework = 0
; prime_tower_extra_rib_length = 0
; prime_tower_feedrate_factor = 1
; prime_tower_fillet_wall = 1
; prime_tower_flat_ironing = 1
; prime_tower_infill_gap = 150%
; prime_tower_ironing_speed = 10
; prime_tower_lift_height = -1
; prime_tower_lift_speed = 90
; prime_tower_line_ironing = 1
; prime_tower_line_width = 0
; prime_tower_max_speed = 90
; prime_tower_ramming_line_width = 0
; prime_tower_rib_wall = 1
; prime_tower_rib_width = 8
; prime_tower_side_scrape = 0
; prime_tower_side_scrape_along_length = 2
; prime_tower_side_scrape_face = front_back
; prime_tower_side_scrape_height = 1.5
; prime_tower_side_scrape_length = 2
; prime_tower_side_scrape_point_spacing = 1
; prime_tower_side_scrape_speed = 1400
; prime_tower_side_scrape_wall_gap = 0.2
; prime_tower_skip_points = 1
; prime_tower_tail_slowdown_volume = 10
; prime_tower_tail_speed_factor = 100%
; prime_tower_width = 60
; prime_tower_wipe_distance = 0
; prime_tower_wipe_speed = 0
; prime_volume_mode = Default
; print_compatible_printers = "Bambu Lab H2D 0.4 nozzle"
; print_extruder_id = 1,2
; print_extruder_variant = "Direct Drive Standard";"Direct Drive Standard"
; print_flow_ratio = 1
; print_in_clockwise = 0
; print_sequence = by layer
; print_settings_id = 0.20mm Standard @BBL H2D
; printable_area = 0x0,350x0,350x320,0x320
; printable_height = 325
; printer_extruder_id = 1,2
; printer_extruder_variant = "Direct Drive Standard";"Direct Drive Standard"
; printer_model = Bambu Lab H2D
; printer_notes = 
; printer_nozzle_diameter_mode = 
; printer_settings_id = Bambu Lab H2D 0.4 nozzle
; printer_structure = corexy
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
; reduce_fan_stop_start_freq = 1,1
; reduce_infill_retraction_mode = Auto
; required_nozzle_HRC = 3,3
; resolution = 0.012
; retract_before_wipe = 0%,0%
; retract_length_toolchange = 2,2
; retract_lift_above = 0,0
; retract_lift_below = 319,319
; retract_restart_extra = 0,0
; retract_restart_extra_toolchange = 0,0
; retract_when_changing_layer = 1,1
; retraction_distances_when_cut = 10,10
; retraction_distances_when_ec = 10,0
; retraction_length = 0.8,0.8
; retraction_minimum_travel = 1,1
; retraction_speed = 30,30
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
; skeleton_infill_density = 15%
; skeleton_infill_line_width = 0.45
; skin_infill_density = 15%
; skin_infill_depth = 2
; skin_infill_line_width = 0.45
; skirt_distance = 2
; skirt_height = 1
; skirt_loops = 0
; skirt_per_object = 1
; slice_closing_radius = 0.049
; slicing_mode = regular
; slow_down_for_layer_cooling = 1,1
; slow_down_layer_time = 4,8
; slow_down_min_speed = 20,10
; slowdown_end_acc = 100000,100000
; slowdown_end_height = 400,400
; slowdown_end_speed = 1000,1000
; slowdown_start_acc = 100000,100000
; slowdown_start_height = 0,0
; slowdown_start_speed = 1000,1000
; small_perimeter_speed = 50%,50%
; small_perimeter_threshold = 0,0
; smooth_coefficient = 4
; smooth_speed_discontinuity_area = 1
; solid_infill_filament = 0
; sparse_infill_acceleration = 100%,100%
; sparse_infill_anchor = 400%
; sparse_infill_anchor_max = 20
; sparse_infill_density = 15%
; sparse_infill_filament = 0
; sparse_infill_lattice_angle_1 = -45
; sparse_infill_lattice_angle_2 = 45
; sparse_infill_line_width = 0.45
; sparse_infill_pattern = grid
; sparse_infill_speed = 350,350
; spiral_mode = 0
; spiral_mode_max_xy_smoothing = 200%
; spiral_mode_smooth = 0
; standby_temperature_delta = -5
; start_end_points = 30x-3,54x245
; sub_top_surface_pattern = monotonic
; supertack_plate_temp = 40,0
; supertack_plate_temp_initial_layer = 40,0
; support_air_filtration = 0
; support_angle = 0
; support_base_pattern = default
; support_base_pattern_spacing = 2.5
; support_bottom_interface_spacing = 0.5
; support_bottom_z_distance = 0.2
; support_chamber_temp_control = 1
; support_cooling_filter = 1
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
; support_interface_speed = 80,80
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
; support_speed = 150,150
; support_style = default
; support_threshold_angle = 30
; support_top_z_distance = 0.2
; support_type = tree(auto)
; symmetric_infill_y_axis = 0
; sync_auxiliary_fan_to_second_fan = 0
; temperature_vitrification = 45,30
; template_custom_gcode = 
; textured_plate_temp = 55,35
; textured_plate_temp_initial_layer = 55,35
; thick_bridges = 0
; thumbnail_size = 50x50
; time_lapse_gcode = ;======== H2D 20260812========\n; SKIPPABLE_START\n; SKIPTYPE: timelapse\nM622.1 S1 ; for prev firmware, default turned on\n\nM1002 judge_flag timelapse_record_flag\nM622 J1\n    {if !spiral_mode && !timelapse_inline_photo}\n        M993 A2 B2 C2\n        M993 A0 B0 C0\n    {endif}\n\n    {if timelapse_inline_photo}\n        M971 S11 C10 O0 T0\n        M1004 S5 P1  ; external shutter\n    {else}\n        M622.1 S0 ; for prev firmware, default turn off\n        M1002 set_flag smooth_safe_pos_suppoprt_flag=1\n        M1002 judge_flag smooth_safe_pos_suppoprt_flag\n        \n        M622 J0\n            {if !spiral_mode && !(has_timelapse_safe_pos && timelapse_type == 0) }\n                {if most_used_physical_extruder_id!= curr_physical_extruder_id || timelapse_type == 1}\n                    M83\n                    G1 Z{max_layer_z + 0.4} F1200\n                    M400\n                {endif}\n            {endif}\n\n            {if has_timelapse_safe_pos && timelapse_type == 0 && !spiral_mode}\n                M9711 M{timelapse_type} E{most_used_physical_extruder_id} X{timelapse_pos_x} Y{timelapse_pos_y} Z{layer_z + (farthest_point_timelapse_enabled ? 0.0 : 0.4)} S11 C10 O0 T3000\n            {else}\n                {if spiral_mode}\n                    M971 S11 C10 O0 T0\n                    M1004 S5 P1  ; external shutter\n                {else}\n                    M9711 M{timelapse_type} E{most_used_physical_extruder_id} Z{layer_z + (farthest_point_timelapse_enabled ? 0.0 : 0.4)} S11 C10 O0 T3000\n                {endif}\n            {endif}\n\n            {if !spiral_mode && !(has_timelapse_safe_pos && timelapse_type == 0) }\n                {if most_used_physical_extruder_id!= curr_physical_extruder_id || timelapse_type == 1}\n                    G90\n                    G1 Z{max_layer_z + 3.0} F1200\n                    G1 Y295 F30000\n                    G1 Y265 F18000\n                    M83\n                {endif}\n            {endif}\n        M623\n\n        M622 J1\n            {if !spiral_mode && !(has_timelapse_safe_pos) }\n                {if most_used_physical_extruder_id!= curr_physical_extruder_id || timelapse_type == 1}\n                    M83\n                    G1 Z{max_layer_z + 0.4} F1200\n                    M400\n                {endif}\n            {endif}\n\n            {if has_timelapse_safe_pos && !spiral_mode}\n                M9711 M{timelapse_type} E{most_used_physical_extruder_id} U{timelapse_pos_x} V{timelapse_pos_y} Z{layer_z + (farthest_point_timelapse_enabled ? 0.0 : 0.4)} S11 C10 O0 T3000\n            {else}\n                {if spiral_mode}\n                    M971 S11 C10 O0 T0\n                    M1004 S5 P1  ; external shutter\n                {else}\n                    M9711 M{timelapse_type} E{most_used_physical_extruder_id} Z{layer_z + (farthest_point_timelapse_enabled ? 0.0 : 0.4)} S11 C10 O0 T3000\n                {endif}\n            {endif}\n\n            {if !spiral_mode && !(has_timelapse_safe_pos) }\n                {if most_used_physical_extruder_id!= curr_physical_extruder_id || timelapse_type == 1}\n                    G90\n                    G1 Z{max_layer_z + 3.0} F1200\n                    G1 Y295 F30000\n                    G1 Y265 F18000\n                    M83\n                {endif}\n            {endif}\n        M623\n    {endif}\n    \n    {if !spiral_mode && !timelapse_inline_photo}\n        M993 A3 B3 C3\n    {endif}\nM623\n; SKIPPABLE_END\n
; timelapse_type = 0
; top_area_threshold = 200%
; top_color_penetration_layers = 5
; top_one_wall_type = all top
; top_shell_layers = 5
; top_shell_thickness = 1
; top_solid_infill_flow_ratio = 1,1
; top_surface_acceleration = 2000,2000
; top_surface_density = 100%
; top_surface_jerk = 9
; top_surface_line_width = 0.42
; top_surface_pattern = monotonicline
; top_surface_speed = 200,200
; top_z_overrides_xy_distance = 0
; travel_acceleration = 10000,10000
; travel_jerk = 9
; travel_short_distance_acceleration = 250,250
; travel_speed = 1000,1000
; travel_speed_z = 0,0
; tree_support_branch_angle = 45
; tree_support_branch_diameter = 2
; tree_support_branch_diameter_angle = 5
; tree_support_branch_distance = 5
; tree_support_tip_diameter = 0.8
; tree_support_wall_count = -1
; upward_compatible_machine = "Bambu Lab H2D Pro 0.4 nozzle"
; use_firmware_retraction = 0
; use_relative_e_distances = 1
; vertical_shell_speed = 80%,80%
; volumetric_speed_coefficients = "0 0 0 0 0 0";"0 0 0 0 0 0"
; wall_distribution_count = 1
; wall_filament = 0
; wall_generator = classic
; wall_loops = 2
; wall_sequence = inner wall/outer wall
; wall_transition_angle = 10
; wall_transition_filter_deviation = 25%
; wall_transition_length = 100%
; wipe = 1,1
; wipe_distance = 2,2
; wipe_speed = 80%
; wipe_tower_no_sparse_layers = 0
; wipe_tower_rotation_angle = 0
; wipe_tower_x = 227.43
; wipe_tower_y = 254.841
; wrapping_detection_gcode = ;======== H2D 20250729 clumping ========\n{if !spiral_mode}\n    M622.1 S0 ; for previous firmware, default turn off\n    M1002 set_flag g39_forced_detection_flag=1\n    M1002 judge_flag g39_forced_detection_flag\n    M622 J1\n        {if layer_num == 3 || layer_num == 10 || layer_num == 19}\n            M993 A2 B2 C2 ; nozzle cam detection allow status save.\n            M993 A0 B0 C0 ; nozzle cam detection not allowed.\n\n            M400 P100\n\n            G39\n\n            G90\n            G1 Y295 F30000\n            G1 Y265 F18000\n            \n            M993 A3 B3 C3 ; nozzle cam detection allow status restore.\n        {endif}\n    M623\n{endif}\n
; wrapping_detection_layers = 20
; wrapping_exclude_area = 145x310,256x310,256x326,145x326
; xy_contour_compensation = 0
; xy_hole_compensation = 0
; z_direction_outwall_speed_continuous = 1
; z_hop = 0.4,0.4
; z_hop_types = Auto Lift,Auto Lift
; CONFIG_BLOCK_END
; --- Ausschnitt Layer 1 ---
; CHANGE_LAYER
; Z_HEIGHT: 0.2
; LAYER_HEIGHT: 0.2
G1 E-.4 F1800
;======== H2D 20250710 layer_change ========
; layer num/total_layer_count: 1/57
; update layer progress
M73 L1
M991 S0 P0 ;notify layer change

M106 S0
M106 P2 S0
; OBJECT_ID: 1401
; start printing object, unique label id: 1401
M624 AAEAAAAAAAA=
G1 X207.75 Y209.191 F60000
M204 S6000
G1 Z1
G1 Z.2
G1 E.4 F1800
; FEATURE: Inner wall
; LINE_WIDTH: 0.5
; LAYER_HEIGHT: 0.2
G1 F3000
M204 S500
G1 X208.033 Y209 E.01273
G1 X208.589 Y208.246 E.03487
G1 X208.953 Y207.835 E.02044
G1 X209.356 Y207.452 E.02074
G1 X209.636 Y207.219 E.01355
G1 X209.958 Y206.792 E.01993
G1 X210.23 Y206.492 E.01509
G1 X210.457 Y206.278 E.0116
G1 X210.843 Y205.973 E.01831
G1 X211.218 Y205.733 E.01659
G1 X211.499 Y205.585 E.01184
G1 X211.749 Y205.473 E.01021
G1 X212.172 Y205.322 E.01671
G1 X212.606 Y205.213 E.01666
G1 X212.912 Y205.162 E.01157
G1 X213.404 Y205.124 E.0184
G1 X213.711 Y205.127 E.01143
G1 X214.281 Y205.188 E.02134
G1 X214.827 Y205.314 E.02088
G1 X215.403 Y205.527 E.02287
G1 X215.719 Y205.683 E.01311
G1 X216.024 Y205.864 E.01322
G1 X216.485 Y206.205 E.02134
G1 X216.838 Y206.534 E.01797
G1 X217.102 Y206.832 E.01485
G1 X217.417 Y207.258 E.01971
G1 X217.858 Y207.647 E.02191
G1 X218.317 Y208.133 E.02492
G1 X218.69 Y208.618 E.02279
G1 X218.896 Y208.928 E.01386
G1 X219.099 Y209.143 E.01103
G1 X219.44 Y209.337 E.01459
G1 X219.568 Y209.36 E.00485
G1 X219.586 Y209.766 E.01512
G1 X219.562 Y210.287 E.01943
G1 X219.48 Y210.896 E.02287
G1 X219.465 Y213.61 E.10111
G1 X219.543 Y214.273 E.02487
G1 X219.556 Y214.85 E.02146
G1 X219.534 Y215.148 E.01115
G1 X219.415 Y215.168 E.00451
G1 X219.075 Y215.352 E.01439
G1 X218.878 Y215.55 E.01042
G1 X218.374 Y216.238 E.03175
G1 X218.043 Y216.61 E.01856
G1 X217.858 Y216.794 E.00972
G1 X217.36 Y217.228 E.02461
G1 X217.041 Y217.649 E.01965
G1 X216.773 Y217.945 E.01489
G1 X216.411 Y218.275 E.01824
G1 X216.163 Y218.464 E.01163
G1 X215.787 Y218.704 E.0166
G1 X215.389 Y218.908 E.01666
G1 X215.099 Y219.027 E.01168
G1 X214.679 Y219.161 E.01641
G1 X214.076 Y219.279 E.02288
G1 X213.638 Y219.315 E.01639
G1 X213.279 Y219.313 E.01336
G1 X212.919 Y219.283 E.01347
G1 X212.57 Y219.226 E.01317
G1 X211.979 Y219.064 E.0228
G1 X211.423 Y218.831 E.02248
G1 X210.935 Y218.549 E.02096
G1 X210.516 Y218.237 E.01948
G1 X210.163 Y217.908 E.01798
G1 X209.898 Y217.609 E.01489
G1 X209.583 Y217.183 E.0197
G1 X209.136 Y216.788 E.02224
G1 X208.794 Y216.435 E.01832
G1 X208.514 Y216.099 E.01627
G1 X208.093 Y215.5 E.02728
G1 X207.892 Y215.291 E.01078
G1 X207.552 Y215.101 E.01453
G1 X207.433 Y215.08 E.0045
G1 X207.413 Y214.642 E.01633
G1 X207.444 Y209.566 E.18908
G1 X207.465 Y209.297 E.01003
G1 X207.7 Y209.224 E.00917
M204 S6000
G1 X207.232 Y208.868 F60000
; FEATURE: Outer wall
G1 F3000
M204 S500
G1 X207.328 Y208.861 E.00359
G1 X207.502 Y208.806 E.0068
G1 X207.712 Y208.665 E.00942
G1 X208.233 Y207.959 E.03269
G1 X208.623 Y207.518 E.02192
G1 X209.052 Y207.11 E.02204
G1 X209.303 Y206.901 E.01215
G1 X209.606 Y206.5 E.01874
G1 X209.904 Y206.172 E.01651
G1 X210.158 Y205.932 E.01301
G1 X210.577 Y205.601 E.0199
G1 X210.988 Y205.338 E.01816
G1 X211.299 Y205.174 E.0131
G1 X211.579 Y205.048 E.01143
G1 X212.039 Y204.884 E.0182
G1 X212.512 Y204.765 E.01818
G1 X212.857 Y204.708 E.01301
G1 X213.389 Y204.667 E.01988
G1 X213.738 Y204.671 E.01299
G1 X214.357 Y204.736 E.02319
G1 X214.958 Y204.876 E.02299
G1 X215.584 Y205.107 E.02483
G1 X215.937 Y205.281 E.01467
G1 X216.277 Y205.483 E.01474
G1 X216.777 Y205.853 E.02315
G1 X217.165 Y206.214 E.01975
G1 X217.458 Y206.544 E.01643
G1 X217.755 Y206.947 E.01866
G1 X218.176 Y207.318 E.02088
G1 X218.665 Y207.836 E.02655
G1 X219.062 Y208.352 E.02423
G1 X219.255 Y208.642 E.013
G1 X219.385 Y208.78 E.00704
G1 X219.598 Y208.901 E.00913
G1 X219.854 Y208.947 E.00969
G1 X219.985 Y208.925 E.00497
G1 X220.016 Y209.147 E.00836
G1 X220.044 Y209.766 E.02309
G1 X220.017 Y210.328 E.02095
G1 X219.937 Y210.927 E.02252
G1 X219.922 Y213.585 E.09898
G1 X220 Y214.241 E.02463
G1 X220.014 Y214.861 E.02308
G1 X219.951 Y215.59 E.02724
G1 X219.817 Y215.565 E.00507
G1 X219.565 Y215.606 E.0095
G1 X219.352 Y215.722 E.00905
G1 X219.226 Y215.848 E.00664
G1 X218.73 Y216.526 E.03127
G1 X218.375 Y216.925 E.0199
G1 X218.169 Y217.129 E.01079
G1 X217.696 Y217.542 E.0234
G1 X217.394 Y217.941 E.01864
G1 X217.097 Y218.268 E.01647
G1 X216.704 Y218.626 E.01979
G1 X216.425 Y218.839 E.01307
G1 X216.015 Y219.101 E.01812
G1 X215.58 Y219.323 E.01818
G1 X215.255 Y219.457 E.01309
G1 X214.793 Y219.604 E.01807
G1 X214.139 Y219.733 E.02481
G1 X213.655 Y219.772 E.01809
G1 X213.259 Y219.77 E.01477
G1 X212.863 Y219.737 E.01481
G1 X212.472 Y219.673 E.01473
G1 X211.83 Y219.497 E.02481
G1 X211.219 Y219.241 E.02467
G1 X210.684 Y218.932 E.02304
G1 X210.223 Y218.588 E.0214
G1 X209.835 Y218.227 E.01973
G1 X209.542 Y217.897 E.01646
G1 X209.244 Y217.494 E.01866
G1 X208.82 Y217.119 E.0211
G1 X208.453 Y216.741 E.01961
G1 X208.151 Y216.378 E.01761
G1 X207.739 Y215.791 E.02668
G1 X207.61 Y215.657 E.00693
G1 X207.397 Y215.538 E.00911
G1 X207.145 Y215.493 E.00953
G1 X207.014 Y215.517 E.00495
G1 X206.986 Y215.315 E.00763
G1 X206.956 Y214.651 E.02475
G1 X206.987 Y209.547 E.19011
G1 X207.048 Y208.852 E.02597
G1 X207.151 Y208.874 E.00393
G1 X207.172 Y208.872 E.00077
; WIPE_START
G1 X207.328 Y208.861 E-.05947
G1 X207.502 Y208.806 E-.06942
G1 X207.712 Y208.665 E-.09607
G1 X207.954 Y208.337 E-.15505
; WIPE_END
G1 E-.02 F1800
M204 S6000
G17
G3 Z.6 I-.066 J1.215 P1  F60000
G1 X218.67 Y208.918 Z.6
G1 Z.2
G1 E.4 F1800
; FEATURE: Bottom surface
; LINE_WIDTH: 0.50375
G1 F6300
M204 S500
G1 X216.525 Y206.773 E.1139
G1 X216.236 Y206.504 E.01484
G1 X215.809 Y206.188 E.01996
G1 X215.533 Y206.025 E.01202
G1 X215.25 Y205.885 E.01189
G1 X214.83 Y205.729 E.01681
G1 X219.182 Y210.082 E.23117
G1 X219.119 Y210.67 E.02221
G1 X213.997 Y205.548 E.272
G1 X213.689 Y205.516 E.01163
G1 X213.317 Y205.521 E.01395
G1 X219.09 Y211.293 E.30655
G1 X219.086 Y211.941 E.02434
G1 X212.731 Y205.586 E.33749
G1 X212.213 Y205.72 E.02009
G1 X219.082 Y212.589 E.3648
G1 X219.079 Y213.237 E.02434
G1 X211.743 Y205.901 E.38958
G1 X211.319 Y206.13 E.01807
G1 X219.111 Y213.921 E.41376
G1 X219.155 Y214.3 E.01435
G1 X219.163 Y214.624 E.01217
G1 X210.934 Y206.396 E.43698
G1 X210.581 Y206.695 E.01736
G1 X218.895 Y215.008 E.4415
G1 X218.84 Y215.038 E.00233
G1 X218.561 Y215.326 E.01507
G1 X210.266 Y207.031 E.44051
G1 X209.984 Y207.401 E.01747
G1 X218.285 Y215.702 E.44084
M73 P0 R623
G1 X218.003 Y216.072 E.01746
G1 X209.647 Y207.715 E.44378
G1 X209.31 Y208.031 E.01731
G1 X217.692 Y216.412 E.44509
G1 X217.35 Y216.722 E.01733
G1 X208.998 Y208.37 E.44352
G1 X208.711 Y208.735 E.01743
G1 X217.016 Y217.039 E.44101
G1 X216.734 Y217.41 E.01747
G1 X208.434 Y209.11 E.44077
G1 X208.306 Y209.284 E.00813
G1 X208.097 Y209.425 E.00944
G1 X216.417 Y217.744 E.44181
G1 X216.068 Y218.047 E.01735
G1 X207.831 Y209.81 E.43746
G1 X207.827 Y210.458 E.02433
G1 X215.68 Y218.311 E.41707
G1 X215.257 Y218.539 E.01807
G1 X207.823 Y211.105 E.39478
G1 X207.819 Y211.753 E.02433
G1 X214.785 Y218.719 E.36994
G1 X214.582 Y218.784 E.00799
G1 X214.261 Y218.847 E.01229
G1 X207.815 Y212.401 E.34232
G1 X207.811 Y213.049 E.02433
G1 X213.684 Y218.922 E.31188
G1 X213.297 Y218.925 E.01455
G1 X213.012 Y218.901 E.01074
G1 X207.807 Y213.697 E.27638
G1 X207.804 Y214.344 E.02433
G1 X212.174 Y218.715 E.23209
G1 X211.596 Y218.482 E.0234
G1 X211.149 Y218.224 E.01936
G1 X210.765 Y217.938 E.01798
G1 X210.477 Y217.67 E.01478
G1 X208.338 Y215.53 E.11364
; WIPE_START
G1 X209.045 Y216.237 E-.38
; WIPE_END
G1 E-.02 F1800
M204 S6000
G17
G3 Z.6 I.882 J-.839 P1  F60000
G1 X180.736 Y186.469 Z.6
G1 Z.2
G1 E.4 F1800
; FEATURE: Inner wall
; LINE_WIDTH: 0.5
G1 F3000
M204 S500
G1 X191.622 Y186.53 E.40546
G1 X191.353 Y234.415 E1.78357
G1 X180.467 Y234.354 E.40546
G1 X180.736 Y186.529 E1.78133
M204 S6000
G1 X180.281 Y186.009 F60000
; FEATURE: Outer wall
G1 F3000
M204 S500
G1 X180.762 Y186.012 E.01792
G1 X192.081 Y186.076 E.42159
G1 X191.807 Y234.875 E1.81761
G1 X180.007 Y234.809 E.43951
G1 X180.281 Y186.069 E1.81538
; WIPE_START
G1 X180.762 Y186.012 E-.18424
G1 X181.278 Y186.015 E-.19576
; WIPE_END
G1 E-.02 F1800
M204 S6000
G17
G3 Z.6 I-.091 J1.214 P1  F60000
G1 X190.506 Y186.707 Z.6
G1 Z.2
G1 E.4 F1800
; FEATURE: Bottom surface
; LINE_WIDTH: 0.50127
G1 F6300
M204 S500
G1 X191.228 Y187.429 E.03815
G1 X191.224 Y188.073 E.02408
G1 X190.061 Y186.91 E.06146
G1 X189.409 Y186.906 E.02435
G1 X191.221 Y188.718 E.0957
G1 X191.217 Y189.363 E.02408
G1 X188.757 Y186.902 E.12994
G1 X188.105 Y186.899 E.02435
G1 X191.214 Y190.007 E.16418
G1 X191.21 Y190.652 E.02408
G1 X187.453 Y186.895 E.19842
G1 X186.802 Y186.891 E.02435
G1 X191.206 Y191.296 E.23267
G1 X191.203 Y191.941 E.02408
G1 X186.15 Y186.888 E.26691
G1 X185.498 Y186.884 E.02435
G1 X191.199 Y192.585 E.30115
G1 X191.196 Y193.23 E.02408
G1 X184.846 Y186.88 E.33539
G1 X184.194 Y186.877 E.02435
G1 X191.192 Y193.875 E.36963
G1 X191.188 Y194.519 E.02408
G1 X183.542 Y186.873 E.40387
G1 X182.89 Y186.869 E.02435
G1 X191.185 Y195.164 E.43811
G1 X191.181 Y195.808 E.02408
G1 X182.238 Y186.866 E.47235
G1 X181.587 Y186.862 E.02435
G1 X191.177 Y196.453 E.50659
G1 X191.174 Y197.098 E.02408
G1 X181.121 Y187.045 E.53099
G1 X181.117 Y187.689 E.02408
G1 X191.17 Y197.742 E.53099
G1 X191.167 Y198.387 E.02408
G1 X181.114 Y188.334 E.53099
G1 X181.11 Y188.979 E.02408
G1 X191.163 Y199.031 E.53099
G1 X191.159 Y199.676 E.02408
G1 X181.107 Y189.623 E.53099
G1 X181.103 Y190.268 E.02408
G1 X191.156 Y200.32 E.53099
G1 X191.152 Y200.965 E.02408
G1 X181.099 Y190.912 E.53099
G1 X181.096 Y191.557 E.02408
G1 X191.148 Y201.61 E.53099
G1 X191.145 Y202.254 E.02408
G1 X181.092 Y192.201 E.53099
G1 X181.088 Y192.846 E.02408
G1 X191.141 Y202.899 E.53099
G1 X191.138 Y203.543 E.02408
G1 X181.085 Y193.491 E.53099
G1 X181.081 Y194.135 E.02408
G1 X191.134 Y204.188 E.53099
G1 X191.13 Y204.833 E.02408
G1 X181.078 Y194.78 E.53099
G1 X181.074 Y195.424 E.02408
G1 X191.127 Y205.477 E.53099
G1 X191.123 Y206.122 E.02408
G1 X181.07 Y196.069 E.53099
G1 X181.067 Y196.714 E.02408
G1 X191.12 Y206.766 E.53099
G1 X191.116 Y207.411 E.02408
G1 X181.063 Y197.358 E.53099
G1 X181.06 Y198.003 E.02408
G1 X191.112 Y208.055 E.53099
G1 X191.109 Y208.7 E.02408
G1 X181.056 Y198.647 E.53099
G1 X181.052 Y199.292 E.02408
G1 X191.105 Y209.345 E.53099
G1 X191.101 Y209.989 E.02408
G1 X181.049 Y199.936 E.53099
G1 X181.045 Y200.581 E.02408
G1 X191.098 Y210.634 E.53099
G1 X191.094 Y211.278 E.02408
G1 X181.041 Y201.226 E.53099
G1 X181.038 Y201.87 E.02408
G1 X191.091 Y211.923 E.53099
G1 X191.087 Y212.568 E.02408
G1 X181.034 Y202.515 E.53099
G1 X181.031 Y203.159 E.02408
G1 X191.083 Y213.212 E.53099
G1 X191.08 Y213.857 E.02408
G1 X181.027 Y203.804 E.53099
G1 X181.023 Y204.449 E.02408
G1 X191.076 Y214.501 E.53099
G1 X191.072 Y215.146 E.02408
G1 X181.02 Y205.093 E.53099
G1 X181.016 Y205.738 E.02408
G1 X191.069 Y215.791 E.53099
G1 X191.065 Y216.435 E.02407
G1 X181.012 Y206.382 E.53099
G1 X181.009 Y207.027 E.02408
G1 X191.062 Y217.08 E.53099
G1 X191.058 Y217.724 E.02408
G1 X181.005 Y207.672 E.53099
G1 X181.002 Y208.316 E.02408
G1 X191.054 Y218.369 E.53099
G1 X191.051 Y219.013 E.02408
G1 X180.998 Y208.961 E.53099
G1 X180.994 Y209.605 E.02408
G1 X191.047 Y219.658 E.53099
G1 X191.043 Y220.303 E.02408
G1 X180.991 Y210.25 E.53099
G1 X180.987 Y210.894 E.02408
G1 X191.04 Y220.947 E.53099
G1 X191.036 Y221.592 E.02408
G1 X180.983 Y211.539 E.53099
G1 X180.98 Y212.184 E.02408
G1 X191.033 Y222.236 E.53099
G1 X191.029 Y222.881 E.02408
G1 X180.976 Y212.828 E.53099
G1 X180.973 Y213.473 E.02408
G1 X191.025 Y223.526 E.53099
G1 X191.022 Y224.17 E.02408
G1 X180.969 Y214.117 E.53099
G1 X180.965 Y214.762 E.02408
G1 X191.018 Y224.815 E.53099
G1 X191.015 Y225.459 E.02408
G1 X180.962 Y215.407 E.53099
G1 X180.958 Y216.051 E.02408
G1 X191.011 Y226.104 E.53099
G1 X191.007 Y226.748 E.02408
G1 X180.955 Y216.696 E.53099
G1 X180.951 Y217.34 E.02408
G1 X191.004 Y227.393 E.53099
G1 X191 Y228.038 E.02408
G1 X180.947 Y217.985 E.53099
G1 X180.944 Y218.629 E.02408
G1 X190.996 Y228.682 E.53099
G1 X190.993 Y229.327 E.02408
G1 X180.94 Y219.274 E.53099
G1 X180.936 Y219.919 E.02408
G1 X190.989 Y229.971 E.53099
G1 X190.986 Y230.616 E.02408
G1 X180.933 Y220.563 E.53099
G1 X180.929 Y221.208 E.02408
G1 X190.982 Y231.261 E.53099
G1 X190.978 Y231.905 E.02408
G1 X180.926 Y221.852 E.53099
G1 X180.922 Y222.497 E.02408
G1 X190.975 Y232.55 E.53099
G1 X190.971 Y233.194 E.02408
G1 X180.918 Y223.142 E.53099
G1 X180.915 Y223.786 E.02408
G1 X190.967 Y233.839 E.53099
G1 X190.966 Y234.025 E.00694
G1 X190.502 Y234.022 E.01733
G1 X180.911 Y224.431 E.50662
G1 X180.907 Y225.075 E.02408
G1 X189.851 Y234.018 E.47238
G1 X189.199 Y234.015 E.02435
G1 X180.904 Y225.72 E.43814
G1 X180.9 Y226.364 E.02408
G1 X188.547 Y234.011 E.4039
G1 X187.895 Y234.007 E.02435
G1 X180.897 Y227.009 E.36966
G1 X180.893 Y227.654 E.02408
G1 X187.243 Y234.004 E.33542
G1 X186.591 Y234 E.02435
G1 X180.889 Y228.298 E.30117
G1 X180.886 Y228.943 E.02408
G1 X185.939 Y233.996 E.26693
G1 X185.287 Y233.993 E.02435
G1 X180.882 Y229.587 E.23269
G1 X180.878 Y230.232 E.02408
G1 X184.636 Y233.989 E.19845
G1 X183.984 Y233.985 E.02435
G1 X180.875 Y230.877 E.16421
G1 X180.871 Y231.521 E.02408
G1 X183.332 Y233.982 E.12997
G1 X182.68 Y233.978 E.02435
G1 X180.868 Y232.166 E.09573
G1 X180.864 Y232.81 E.02408
G1 X182.028 Y233.974 E.06149
G1 X181.376 Y233.971 E.02435
G1 X180.656 Y233.25 E.03805
; OBJECT_ID: 1923
; WIPE_START
G1 X181.363 Y233.957 E-.38
; WIPE_END
G1 E-.02 F1800
; stop printing object, unique label id: 1401
M625
; start printing object, unique label id: 1923
M624 AAACAAAAAAA=
M204 S6000
G17
G3 Z.6 I.191 J1.202 P1  F60000
G1 X310.188 Y213.439 Z.6
G1 Z.2
G1 E.4 F1800
; FEATURE: Inner wall
; LINE_WIDTH: 0.5
G1 F3000
M204 S500
G1 X310.471 Y213.248 E.01273
G1 X311.027 Y212.495 E.03487
G1 X311.391 Y212.084 E.02044
G1 X311.794 Y211.7 E.02074
G1 X312.074 Y211.467 E.01355
G1 X312.397 Y211.04 E.01993
G1 X312.669 Y210.74 E.01509
G1 X312.895 Y210.527 E.0116
G1 X313.281 Y210.222 E.01831
G1 X313.656 Y209.982 E.01659
G1 X313.937 Y209.834 E.01184
G1 X314.188 Y209.722 E.01021
G1 X314.61 Y209.571 E.01671
G1 X315.044 Y209.462 E.01666
G1 X315.35 Y209.411 E.01157
G1 X315.843 Y209.373 E.0184
G1 X316.15 Y209.376 E.01143
G1 X316.719 Y209.437 E.02134
G1 X317.265 Y209.563 E.02088
G1 X317.841 Y209.776 E.02287
G1 X318.157 Y209.931 E.01311
G1 X318.462 Y210.113 E.01322
G1 X318.923 Y210.453 E.02134
G1 X319.276 Y210.782 E.01797
G1 X319.54 Y211.08 E.01485
G1 X319.855 Y211.506 E.01971
G1 X320.296 Y211.895 E.02191
G1 X320.755 Y212.382 E.02492
G1 X321.128 Y212.867 E.02279
G1 X321.334 Y213.177 E.01386
G1 X321.538 Y213.392 E.01103
G1 X321.878 Y213.586 E.01459
G1 X322.006 Y213.609 E.00485
G1 X322.024 Y214.014 E.01512
G1 X322 Y214.536 E.01943
G1 X321.919 Y215.144 E.02287
G1 X321.903 Y217.859 E.10111
G1 X321.982 Y218.522 E.02487
G1 X321.994 Y219.098 E.02146
G1 X321.973 Y219.397 E.01115
G1 X321.853 Y219.416 E.00451
G1 X321.514 Y219.601 E.01439
G1 X321.316 Y219.799 E.01042
G1 X320.813 Y220.487 E.03175
G1 X320.481 Y220.859 E.01856
G1 X320.296 Y221.043 E.00972
G1 X319.798 Y221.477 E.02461
G1 X319.48 Y221.898 E.01965
G1 X319.211 Y222.194 E.01489
G1 X318.849 Y222.523 E.01824
G1 X318.601 Y222.713 E.01163
G1 X318.225 Y222.953 E.0166
G1 X317.827 Y223.157 E.01666
G1 X317.537 Y223.276 E.01168
G1 X317.117 Y223.409 E.01641
G1 X316.515 Y223.528 E.02288
G1 X316.076 Y223.564 E.01639
G1 X315.718 Y223.562 E.01336
G1 X315.357 Y223.531 E.01347
G1 X315.008 Y223.474 E.01317
G1 X314.418 Y223.313 E.0228
G1 X313.861 Y223.079 E.02248
G1 X313.374 Y222.798 E.02096
G1 X312.954 Y222.485 E.01948
G1 X312.601 Y222.156 E.01798
G1 X312.336 Y221.857 E.01489
G1 X312.022 Y221.432 E.0197
G1 X311.574 Y221.037 E.02224
G1 X311.232 Y220.683 E.01832
G1 X310.952 Y220.348 E.01627
G1 X310.531 Y219.748 E.02728
G1 X310.331 Y219.54 E.01078
G1 X309.99 Y219.35 E.01453
G1 X309.871 Y219.329 E.0045
G1 X309.852 Y218.891 E.01633
G1 X309.882 Y213.814 E.18908
G1 X309.903 Y213.546 E.01003
G1 X310.138 Y213.472 E.00917
M204 S6000
G1 X309.67 Y213.117 F60000
; FEATURE: Outer wall
G1 F3000
M204 S500
G1 X309.766 Y213.11 E.00359
G1 X309.941 Y213.055 E.0068
G1 X310.15 Y212.913 E.00942
G1 X310.672 Y212.207 E.03269
G1 X311.061 Y211.766 E.02192
G1 X311.49 Y211.359 E.02204
G1 X311.741 Y211.15 E.01215
G1 X312.044 Y210.749 E.01874
G1 X312.342 Y210.42 E.01651
G1 X312.596 Y210.181 E.01301
G1 X313.015 Y209.849 E.0199
G1 X313.426 Y209.587 E.01816
G1 X313.737 Y209.423 E.0131
G1 X314.017 Y209.297 E.01143
G1 X314.477 Y209.133 E.0182
G1 X314.951 Y209.014 E.01818
G1 X315.295 Y208.957 E.01301
G1 X315.827 Y208.916 E.01988
G1 X316.176 Y208.919 E.01299
G1 X316.795 Y208.985 E.02319
G1 X317.397 Y209.124 E.02299
G1 X318.022 Y209.355 E.02483
G1 X318.375 Y209.529 E.01467
G1 X318.715 Y209.732 E.01474
G1 X319.215 Y210.101 E.02315
G1 X319.603 Y210.463 E.01975
G1 X319.896 Y210.793 E.01643
G1 X320.194 Y211.196 E.01866
G1 X320.614 Y211.567 E.02088
G1 X321.103 Y212.085 E.02655
G1 X321.5 Y212.601 E.02423
G1 X321.693 Y212.891 E.013
G1 X321.823 Y213.028 E.00704
G1 X322.036 Y213.15 E.00913
G1 X322.292 Y213.196 E.00969
G1 X322.424 Y213.173 E.00497
G1 X322.454 Y213.395 E.00836
G1 X322.482 Y214.015 E.02309
G1 X322.456 Y214.577 E.02095
G1 X322.376 Y215.176 E.02252
G1 X322.361 Y217.833 E.09898
G1 X322.438 Y218.49 E.02463
G1 X322.452 Y219.11 E.02308
G1 X322.389 Y219.838 E.02724
G1 X322.255 Y219.813 E.00507
G1 X322.004 Y219.855 E.0095
G1 X321.79 Y219.971 E.00905
G1 X321.664 Y220.097 E.00664
G1 X321.169 Y220.775 E.03127
G1 X320.813 Y221.174 E.0199
G1 X320.608 Y221.378 E.01079
G1 X320.134 Y221.79 E.0234
G1 X319.832 Y222.189 E.01864
G1 X319.535 Y222.517 E.01647
G1 X319.142 Y222.875 E.01979
G1 X318.863 Y223.087 E.01307
G1 X318.453 Y223.35 E.01812
G1 X318.019 Y223.572 E.01818
G1 X317.693 Y223.706 E.01309
G1 X317.231 Y223.853 E.01807
G1 X316.578 Y223.981 E.02481
G1 X316.094 Y224.021 E.01809
G1 X315.697 Y224.019 E.01477
G1 X315.301 Y223.985 E.01481
G1 X314.911 Y223.922 E.01473
G1 X314.268 Y223.746 E.02481
G1 X313.658 Y223.49 E.02467
G1 X313.122 Y223.181 E.02304
G1 X312.661 Y222.837 E.0214
G1 X312.274 Y222.476 E.01973
G1 X311.98 Y222.145 E.01646
G1 X311.683 Y221.742 E.01866
G1 X311.258 Y221.367 E.0211
G1 X310.892 Y220.989 E.01961
G1 X310.589 Y220.626 E.01761
G1 X310.177 Y220.04 E.02668
G1 X310.048 Y219.906 E.00693
G1 X309.835 Y219.786 E.00911
G1 X309.583 Y219.742 E.00953
G1 X309.452 Y219.766 E.00495
G1 X309.424 Y219.563 E.00763
G1 X309.394 Y218.899 E.02475
G1 X309.425 Y213.795 E.19011
G1 X309.486 Y213.101 E.02597
G1 X309.59 Y213.122 E.00393
G1 X309.61 Y213.121 E.00077
; WIPE_START
G1 X309.766 Y213.11 E-.05947
G1 X309.941 Y213.055 E-.06942
G1 X310.15 Y212.913 E-.09607
G1 X310.393 Y212.585 E-.15505
; WIPE_END
G1 E-.02 F1800
M204 S6000
G17
G3 Z.6 I-.066 J1.215 P1  F60000
G1 X321.108 Y213.167 Z.6
G1 Z.2
G1 E.4 F1800
; FEATURE: Bottom surface
; LINE_WIDTH: 0.50375
G1 F6300
M204 S500
G1 X318.963 Y211.022 E.1139
G1 X318.674 Y210.753 E.01484
G1 X318.247 Y210.437 E.01996
G1 X317.972 Y210.273 E.01202
G1 X317.688 Y210.133 E.01189
G1 X317.268 Y209.978 E.01681
G1 X321.621 Y214.331 E.23117
G1 X321.557 Y214.919 E.02221
G1 X316.435 Y209.797 E.272
G1 X316.127 Y209.764 E.01163
G1 X315.756 Y209.769 E.01395
G1 X321.528 Y215.542 E.30655
G1 X321.524 Y216.19 E.02434
G1 X315.169 Y209.835 E.33749
G1 X314.652 Y209.969 E.02009
G1 X321.521 Y216.838 E.3648
G1 X321.517 Y217.486 E.02434
G1 X314.181 Y210.15 E.38958
G1 X313.758 Y210.378 E.01807
G1 X321.549 Y218.169 E.41376
G1 X321.594 Y218.549 E.01435
G1 X321.601 Y218.873 E.01217
G1 X313.372 Y210.645 E.43698
G1 X313.02 Y210.943 E.01736
G1 X321.333 Y219.257 E.4415
G1 X321.279 Y219.287 E.00233
G1 X320.999 Y219.574 E.01507
G1 X312.704 Y211.28 E.44051
G1 X312.423 Y211.65 E.01747
G1 X320.724 Y219.951 E.44084
G1 X320.441 Y220.32 E.01746
G1 X312.085 Y211.964 E.44378
G1 X311.749 Y212.279 E.01731
G1 X320.13 Y220.661 E.44509
G1 X319.788 Y220.97 E.01733
G1 X311.436 Y212.619 E.44352
G1 X311.149 Y212.984 E.01743
G1 X319.454 Y221.288 E.44101
G1 X319.172 Y221.658 E.01747
G1 X310.873 Y213.358 E.44077
G1 X310.744 Y213.533 E.00813
G1 X310.536 Y213.673 E.00944
G1 X318.855 Y221.993 E.44181
G1 X318.507 Y222.296 E.01735
G1 X310.269 Y214.058 E.43746
G1 X310.265 Y214.706 E.02433
G1 X318.119 Y222.56 E.41707
G1 X317.695 Y222.788 E.01807
; --- Ausschnitt erster Düsenwechsel ---
; CP TOOLCHANGE START
; toolchange #1
; material : PLA -> TPU
;--------------------
M220 B
M220 S100
; WIPE_TOWER_START
G1 E-.4 F1800
G17
G3 Z.6 I1.217 J0 P1  F60000
G1 X230.145 Y257.712
G1 Z.2
G1 E.4 F1800
; LAYER_HEIGHT: 0.200000
; FEATURE: Prime tower
; LINE_WIDTH: 1.000000
; NOZZLE_CHANGE_START OF0 NF1 ON0 NN1
M204 S500
G1  X255.645 Y257.712  E2.0293 F7836
G1  Y258.712  E0.0796
G1  X230.145  E2.0293
; NOZZLE_CHANGE_END OF0 NF1 ON0 NN1
M400
M104 T1 S25 N0 C ;Multi extruder pre cooling

; WIPE_START
G1 F5400
M204 S500
G1 X231.145 Y258.712 E-1.9
; WIPE_END
G1 E-.1 F1800
M204 S6000
G17
G3 Z.6 I1.217 J0 P1  F5400
; filament end gcode 

; FilamentChangeGCodeStart
;======== H2D ========
;===== 20260528 =====
M993 A2 B2 C2 ; nozzle cam detection allow status save.
M993 A0 B0 C0 ; nozzle cam detection not allowed.


M1015.4 S0 ; disable E air printing detect


M620 S1A H-1
M1002 gcode_claim_action : 4
M204 S9000

G1 Z3.2 F1200

M400
M106 P1 S0
M106 P2 S0




M620.10 A0 F498.898 L0 H0.4 T240 P220 S1



M620.10 A1 F71.8414 L0 H0.4 T250 P230 S1



M620.11 P0 I0 B-1 E0



M620.11 K1 I0 B-1 R10 F623.623


M620.15 C230

M628 S1


M620.11 S1 L0 I0 B-1 R10 D8 E-10 F623.623


M629


M620.11 H0




T1 H-1
M73 E26

;deretract



; VFLUSH_START


;VG1 E0 F89


SYNC T0

; compensate for heating and cooling



; VFLUSH_END

M1002 set_filament_type:TPU

M400
M83


M620.10 R0
M628 S0
;VM109 S230
M629
M400

;prime_tower_interface

;prime_tower_interface

M983.3 F1.5 A0.4 R0

M400

G1 Y320 F30000
G1 X223.963

G1 Y295
G1 Y265 F18000
G1 Z3.2 F3000

M204 S500


M621 S1A
; --- Ausschnitt Layer 2 ---
; CHANGE_LAYER
; Z_HEIGHT: 0.4
; LAYER_HEIGHT: 0.2
; WIPE_START
G1 F2362.827
G1 X75.035 Y53.897 E-.21842
G1 X75.01 Y53.793 E-.10162
G1 X74.978 Y53.379 E-.39457
G1 X74.985 Y52.131 E-1.18539
; WIPE_END
G1 E-.09999 F600
; stop printing object, unique label id: 1111
M625
;======== H2D 20250710 layer_change ========
; layer num/total_layer_count: 2/57
; update layer progress
M73 L2
M991 S0 P1 ;notify layer change

M106 S255
M106 P2 S255
; open powerlost recovery
M1003 S1
; OBJECT_ID: 1401
; start printing object, unique label id: 1401
M624 AAEAAAAAAAA=
M204 S10000
G17
G3 Z.6 I-.92 J.797 P1  F60000
G1 X218.641 Y217.98 Z.6
G1 Z.4
G1 E2 F600
; FEATURE: Inner wall
; LINE_WIDTH: 0.45
; LAYER_HEIGHT: 0.2
G1 F2653.043
M204 S8000
G1 X218.802 Y218.125 E.00734
G1 X218.496 Y218.56 E.01801
G1 X218.142 Y218.98 E.01858
G1 X217.753 Y219.368 E.0186
G1 X217.377 Y219.685 E.01664
G1 X216.909 Y220.017 E.01941
G1 X216.39 Y220.321 E.02039
G1 X215.804 Y220.623 E.02231
G1 X215.29 Y220.834 E.01881
G1 X214.815 Y220.977 E.01679
G1 X214.305 Y221.08 E.0176
G1 X213.806 Y221.133 E.01698
G1 X213.284 Y221.139 E.01769
G1 X212.763 Y221.095 E.01768
G1 X212.252 Y221.003 E.01757
G1 X211.748 Y220.86 E.01773
G1 X211.221 Y220.653 E.01919
G1 X210.577 Y220.321 E.02451
G1 X209.986 Y219.967 E.02331
G1 X209.541 Y219.643 E.01862
G1 X209.088 Y219.244 E.02044
G1 X208.636 Y218.758 E.02247
G1 X208.218 Y218.199 E.02363
G1 X208.128 Y218.048 E.00594
G1 X208.291 Y217.915 E.00712
G1 X208.537 Y218.138 E.01122
G1 X208.831 Y218.533 E.01667
G1 X209.047 Y218.78 E.01111
G1 X209.454 Y219.183 E.01939
G1 X210.024 Y219.636 E.02461
G1 X210.38 Y219.867 E.01438
G1 X210.748 Y220.071 E.01423
G1 X211.13 Y220.249 E.01427
G1 X211.568 Y220.415 E.01587
G1 X211.975 Y220.536 E.01437
G1 X212.431 Y220.635 E.0158
G1 X212.849 Y220.694 E.0143
G1 X213.268 Y220.724 E.01421
G1 X213.688 Y220.724 E.01421
G1 X214.117 Y220.695 E.01454
G1 X214.875 Y220.566 E.02605
G1 X215.29 Y220.452 E.01455
G1 X215.693 Y220.31 E.01446
G1 X216.388 Y219.984 E.02601
G1 X216.757 Y219.764 E.01453
G1 X217.103 Y219.524 E.01424
G1 X217.429 Y219.261 E.01416
G1 X217.74 Y218.973 E.01437
G1 X218.126 Y218.551 E.01937
G1 X218.396 Y218.195 E.01511
G1 X218.596 Y218.02 E.00901
; WIPE_START
G1 X218.802 Y218.125 E-.22007
G1 X218.496 Y218.56 E-.50559
G1 X218.142 Y218.98 E-.52153
G1 X217.753 Y219.368 E-.52203
G1 X217.647 Y219.457 E-.13078
; WIPE_END
G1 E-.1 F600
M204 S10000
G1 X219.794 Y216.131 Z.8 F60000
G1 Z.4
G1 E2 F600
; FEATURE: Outer wall
; LINE_WIDTH: 0.42
G1 F2864.117
M204 S5000
G1 X219.848 Y216.134 E.00169
G1 X219.938 Y216.18 E.00316
G1 X219.973 Y216.223 E.00173
G1 X219.998 Y216.318 E.00309
G1 X219.886 Y216.744 E.01381
G1 X219.682 Y217.297 E.01847
G1 X219.436 Y217.819 E.0181
G1 X219.139 Y218.328 E.01849
G1 X218.807 Y218.8 E.01809
G1 X218.431 Y219.246 E.01828
G1 X218.018 Y219.657 E.01827
G1 X217.617 Y219.995 E.01644
G1 X217.122 Y220.346 E.01904
G1 X216.579 Y220.665 E.01975
G1 X215.822 Y221.039 E.02646
G1 X215.421 Y221.204 E.01361
G1 X214.91 Y221.358 E.01671
G1 X214.365 Y221.468 E.01745
G1 X213.829 Y221.525 E.01688
G1 X213.269 Y221.531 E.01755
G1 X212.712 Y221.484 E.01755
G1 X212.164 Y221.385 E.01746
G1 X211.623 Y221.232 E.01763
G1 X211.058 Y221.01 E.01902
G1 X211.007 Y220.983 E.00183
G1 X210.386 Y220.663 E.02189
G1 X209.769 Y220.294 E.02254
G1 X209.296 Y219.949 E.01837
G1 X208.814 Y219.525 E.02011
G1 X208.334 Y219.01 E.02209
G1 X207.891 Y218.417 E.02321
G1 X207.528 Y217.802 E.02238
G1 X207.237 Y217.165 E.02194
G1 X207.029 Y216.556 E.02019
G1 X206.956 Y216.238 E.01024
G1 X206.978 Y216.156 E.00265
G1 X207.045 Y216.089 E.00296
G1 X207.106 Y216.065 E.00207
G1 X207.181 Y216.065 E.00234
G1 X207.27 Y216.108 E.00311
G1 X207.517 Y216.465 E.01359
G1 X207.903 Y216.962 E.01974
G1 X208.29 Y217.384 E.01792
G1 X208.828 Y217.874 E.02283
G1 X209.137 Y218.286 E.01615
G1 X209.333 Y218.512 E.00938
G1 X209.715 Y218.889 E.01684
G1 X210.253 Y219.317 E.02154
G1 X210.582 Y219.53 E.0123
G1 X210.926 Y219.721 E.01233
G1 X211.282 Y219.887 E.01233
G1 X211.694 Y220.043 E.0138
G1 X212.073 Y220.156 E.0124
G1 X212.501 Y220.249 E.01373
G1 X212.891 Y220.304 E.01236
G1 X213.282 Y220.332 E.01231
G1 X213.675 Y220.332 E.01231
G1 X214.07 Y220.305 E.01243
G1 X214.79 Y220.183 E.0229
G1 X215.173 Y220.077 E.01244
G1 X215.544 Y219.947 E.01235
G1 X216.204 Y219.637 E.02286
G1 X216.544 Y219.434 E.01242
G1 X216.867 Y219.209 E.01234
G1 X217.172 Y218.964 E.01226
G1 X217.462 Y218.696 E.01238
G1 X217.825 Y218.299 E.01686
G1 X218.108 Y217.926 E.01468
G1 X218.562 Y217.529 E.01892
G1 X219 Y217.073 E.01982
G1 X219.285 Y216.73 E.01398
G1 X219.696 Y216.17 E.02181
G1 X219.738 Y216.153 E.00142
M204 S10000
G1 X219.729 Y216.482 F60000
; FEATURE: Gap infill
; LINE_WIDTH: 0.112831
G1 F15000
M204 S8000
G1 X219.686 Y216.575 E.00059
; LINE_WIDTH: 0.144658
G1 F10615.51
G1 X219.642 Y216.667 E.00086
; LINE_WIDTH: 0.178294
G1 F7977.897
G1 X219.58 Y216.786 E.00151
; LINE_WIDTH: 0.214676
G1 F6287.996
G1 X219.514 Y216.911 E.00202
; LINE_WIDTH: 0.258321
G1 F5013.909
G1 X219.44 Y217.038 E.00263
; LINE_WIDTH: 0.307757
G1 F4077.987
G1 X219.367 Y217.165 E.00323
; LINE_WIDTH: 0.355968
G1 F3449.954
G1 X219.267 Y217.322 E.00486
; LINE_WIDTH: 0.400135
G1 F3023.39
G1 X219.198 Y217.422 E.0036
; LINE_WIDTH: 0.440489
G1 F2716.512
G1 X219.128 Y217.521 E.00401
; LINE_WIDTH: 0.480843
G1 F2466.191
G1 X219.059 Y217.621 E.00442
; LINE_WIDTH: 0.514386
G1 F2290.731
G1 X218.846 Y217.901 E.01379
; WIPE_START
G1 X219.059 Y217.621 E-1.9
; WIPE_END
G1 E-.1 F600
M204 S10000
G1 X211.428 Y217.769 Z.8 F60000
G1 X208.08 Y217.834 Z.8
G1 Z.4
G1 E2 F600
; LINE_WIDTH: 0.51444
G1 F2290.466
M204 S8000
G1 X207.909 Y217.603 E.01128
; LINE_WIDTH: 0.490217
G1 F2414.505
G1 X207.841 Y217.501 E.00456
; LINE_WIDTH: 0.451982
G1 F2640.188
G1 X207.773 Y217.399 E.00417
; LINE_WIDTH: 0.413747
G1 F2912.409
G1 X207.706 Y217.297 E.00378
; LINE_WIDTH: 0.373521
G1 F3266.785
G1 X207.631 Y217.184 E.00372
; LINE_WIDTH: 0.333934
G1 F3711.167
G1 X207.546 Y217.043 E.00398
; LINE_WIDTH: 0.294481
G1 F4293.203
G1 X207.489 Y216.936 E.00254
; LINE_WIDTH: 0.253482
G1 F5129.13
G1 X207.431 Y216.828 E.00213
; LINE_WIDTH: 0.212484
G1 F6369.292
G1 X207.374 Y216.721 E.00172
; LINE_WIDTH: 0.171001
G1 F8432.188
G1 X207.315 Y216.611 E.00133
; LINE_WIDTH: 0.136374
G1 F11556.572
G1 X207.266 Y216.513 E.00085
; LINE_WIDTH: 0.10893
G1 F15000
G1 X207.217 Y216.415 E.0006
; WIPE_START
G1 X207.266 Y216.513 E-1.9
; WIPE_END
G1 E-.1 F600
M204 S10000
G1 X208.098 Y208.926 Z.8 F60000
G1 X208.369 Y206.451 Z.8
G1 Z.4
G1 E2 F600
; FEATURE: Inner wall
; LINE_WIDTH: 0.45
G1 F2653.043
M204 S8000
G1 X208.208 Y206.31 E.00725
G1 X208.438 Y205.968 E.01392
G1 X208.786 Y205.54 E.01867
G1 X209.207 Y205.11 E.02037
G1 X209.633 Y204.748 E.01891
G1 X210.07 Y204.437 E.01818
G1 X210.694 Y204.074 E.02443
G1 X211.284 Y203.777 E.02237
G1 X211.782 Y203.582 E.01808
G1 X212.269 Y203.443 E.01714
G1 X212.746 Y203.353 E.01644
G1 X213.271 Y203.304 E.01784
G1 X213.835 Y203.307 E.01909
G1 X214.353 Y203.362 E.01761
G1 X214.829 Y203.458 E.01646
G1 X215.315 Y203.602 E.01715
G1 X215.799 Y203.797 E.01765
G1 X216.416 Y204.116 E.02352
G1 X216.804 Y204.34 E.01517
G1 X217.24 Y204.632 E.01776
G1 X217.669 Y204.974 E.01856
G1 X218.107 Y205.393 E.02053
G1 X218.466 Y205.808 E.01856
G1 X218.87 Y206.387 E.02391
G1 X218.708 Y206.521 E.0071
G1 X218.464 Y206.302 E.0111
G1 X218.228 Y205.981 E.01347
G1 X217.882 Y205.584 E.01783
G1 X217.347 Y205.086 E.02475
G1 X216.716 Y204.633 E.02628
G1 X216.345 Y204.419 E.01451
G1 X215.968 Y204.235 E.01419
G1 X215.58 Y204.078 E.01417
G1 X215.179 Y203.947 E.01427
G1 X214.771 Y203.846 E.01423
G1 X214.359 Y203.772 E.01418
G1 X213.941 Y203.728 E.01423
G1 X213.515 Y203.713 E.01442
G1 X212.745 Y203.762 E.0261
G1 X212.322 Y203.832 E.01453
G1 X211.912 Y203.93 E.01426
G1 X211.513 Y204.055 E.01416
G1 X211.122 Y204.208 E.01423
G1 X210.742 Y204.387 E.01421
G1 X210.37 Y204.597 E.01447
G1 X209.772 Y205.013 E.02466
G1 X209.193 Y205.535 E.02637
G1 X208.841 Y205.93 E.01792
G1 X208.603 Y206.247 E.01339
G1 X208.414 Y206.412 E.00848
; WIPE_START
G1 X208.208 Y206.31 E-.21842
G1 X208.438 Y205.968 E-.39065
G1 X208.786 Y205.54 E-.52411
G1 X209.207 Y205.11 E-.57178
G1 X209.363 Y204.977 E-.19505
; WIPE_END
G1 E-.1 F600
M204 S10000
G1 X207.25 Y208.298 Z.8 F60000
G1 Z.4
G1 E2 F600
; FEATURE: Outer wall
; LINE_WIDTH: 0.42
G1 F2864.117
M204 S5000
G1 X207.176 Y208.308 E.00236
G1 X207.107 Y208.289 E.00223
G1 X207.045 Y208.241 E.00247
G1 X207.004 Y208.113 E.0042
G1 X207.151 Y207.585 E.01717
G1 X207.293 Y207.205 E.01272
G1 X207.458 Y206.834 E.01275
G1 X207.764 Y206.268 E.02018
G1 X208.122 Y205.735 E.02013
G1 X208.493 Y205.279 E.01843
G1 X208.939 Y204.823 E.01999
G1 X209.392 Y204.439 E.01862
G1 X209.858 Y204.107 E.01793
G1 X210.507 Y203.729 E.02356
G1 X211.095 Y203.433 E.02064
G1 X211.125 Y203.418 E.00103
G1 X211.656 Y203.21 E.01791
G1 X212.179 Y203.061 E.01703
G1 X212.691 Y202.965 E.01636
G1 X213.254 Y202.912 E.01771
G1 X213.857 Y202.916 E.01891
G1 X214.412 Y202.974 E.0175
G1 X214.924 Y203.077 E.01637
G1 X215.444 Y203.231 E.01703
G1 X215.962 Y203.44 E.01751
G1 X215.998 Y203.459 E.00126
G1 X216.604 Y203.772 E.02139
G1 X217.011 Y204.007 E.01473
G1 X217.472 Y204.315 E.01737
G1 X217.927 Y204.678 E.01827
G1 X218.391 Y205.123 E.02014
G1 X218.774 Y205.563 E.01829
G1 X219.117 Y206.036 E.0183
G1 X219.446 Y206.588 E.02017
G1 X219.762 Y207.273 E.02363
G1 X220.042 Y208.156 E.02904
G1 X220.029 Y208.267 E.00352
G1 X220 Y208.313 E.0017
G1 X219.938 Y208.361 E.00246
G1 X219.868 Y208.379 E.00226
G1 X219.794 Y208.368 E.00234
G1 X219.734 Y208.332 E.00222
G1 X219.372 Y207.824 E.01955
G1 X219.055 Y207.43 E.01587
G1 X218.621 Y206.969 E.01985
G1 X218.172 Y206.567 E.01889
G1 X217.922 Y206.227 E.01324
G1 X217.6 Y205.857 E.01536
G1 X217.098 Y205.39 E.02151
G1 X216.503 Y204.963 E.02295
G1 X216.161 Y204.765 E.0124
G1 X215.809 Y204.593 E.01229
G1 X215.446 Y204.446 E.01227
G1 X215.071 Y204.325 E.01236
G1 X214.689 Y204.229 E.01233
G1 X214.304 Y204.161 E.01227
G1 X213.913 Y204.119 E.01233
G1 X213.52 Y204.105 E.01232
G1 X212.79 Y204.152 E.02295
G1 X212.399 Y204.216 E.01241
G1 X212.016 Y204.308 E.01235
G1 X211.643 Y204.425 E.01226
G1 X211.277 Y204.568 E.01232
G1 X210.922 Y204.736 E.0123
G1 X210.578 Y204.929 E.01239
G1 X210.016 Y205.321 E.02148
G1 X209.472 Y205.812 E.02299
G1 X209.144 Y206.179 E.01542
G1 X208.892 Y206.515 E.01318
G1 X208.438 Y206.911 E.01888
G1 X207.999 Y207.368 E.01985
G1 X207.678 Y207.759 E.01589
G1 X207.31 Y208.263 E.01954
G1 X207.302 Y208.267 E.00029
M204 S10000
G1 X207.281 Y207.933 F60000
; FEATURE: Gap infill
; LINE_WIDTH: 0.120724
G1 F13881.108
M204 S8000
G1 X207.344 Y207.801 E.00095
; LINE_WIDTH: 0.168343
G1 F8610.917
G1 X207.408 Y207.669 E.00153
; LINE_WIDTH: 0.204756
G1 F6673.448
G1 X207.452 Y207.587 E.00124
; LINE_WIDTH: 0.242021
G1 F5424.399
G1 X207.527 Y207.457 E.00249
; LINE_WIDTH: 0.290802
G1 F4356.927
G1 X207.6 Y207.331 E.003
; LINE_WIDTH: 0.330582
G1 F3754.417
G1 X207.662 Y207.231 E.00281
; LINE_WIDTH: 0.362223
G1 F3382.373
G1 X207.723 Y207.131 E.00312
; LINE_WIDTH: 0.380376
G1 F3200.417
G1 X207.732 Y207.118 E.00042
; LINE_WIDTH: 0.406963
G1 F2966.682
G1 X207.808 Y207.006 E.00411
; LINE_WIDTH: 0.455533
G1 F2617.469
G1 X207.984 Y206.767 E.01018
; LINE_WIDTH: 0.504276
G1 F2340.927
G1 X208.16 Y206.529 E.01138
; WIPE_START
G1 X207.984 Y206.767 E-1.9
; WIPE_END
G1 E-.1 F600
M204 S10000
G1 X215.614 Y206.554 Z.8 F60000
G1 X219.138 Y206.455 Z.8
G1 Z.4
G1 E2 F600
; LINE_WIDTH: 0.519978
G1 F2263.878
M204 S8000
G1 X219.06 Y206.8 E.01403
G1 X219.126 Y206.897 E.00463
; LINE_WIDTH: 0.47163
G1 F2519.187
G1 X219.191 Y206.993 E.00416
; LINE_WIDTH: 0.433187
G1 F2767.336
G1 X219.257 Y207.09 E.00379
; LINE_WIDTH: 0.394745
G1 F3069.713
G1 X219.323 Y207.186 E.00342
; LINE_WIDTH: 0.359097
G1 F3415.809
G1 X219.392 Y207.297 E.00342
; LINE_WIDTH: 0.329138
G1 F3773.354
G1 X219.453 Y207.395 E.00275
; LINE_WIDTH: 0.297639
G1 F4239.972
G1 X219.5 Y207.481 E.00208
; LINE_WIDTH: 0.262834
G1 F4911.02
G1 X219.546 Y207.567 E.00179
; LINE_WIDTH: 0.228029
G1 F5834.414
G1 X219.593 Y207.653 E.00151
; LINE_WIDTH: 0.191021
G1 F7292.328
G1 X219.656 Y207.778 E.00172
; LINE_WIDTH: 0.152967
G1 F9813.992
G1 X219.717 Y207.897 E.00123
; LINE_WIDTH: 0.115598
G1 F14860.138
G1 X219.778 Y208.017 E.00081
; WIPE_START
G1 X219.717 Y207.897 E-1.9
; WIPE_END
G1 E-.1 F600
M204 S10000
G1 X214.387 Y213.36 Z.8 F60000
G1 X192.914 Y235.368 Z.8
G1 Z.4
G1 E2 F600
; FEATURE: Outer wall
; LINE_WIDTH: 0.42
G1 F2864.117
M204 S5000
G1 X192.288 Y235.988 E.02762
G1 X179.514 Y235.916 E.40052
G1 X178.895 Y235.289 E.02763
G1 X179.174 Y185.516 E1.56063
G1 X179.311 Y185.381 E.00605
G1 X179.801 Y184.897 E.02158
G1 X192.574 Y184.968 E.40052
G1 X193.194 Y185.595 E.02762
G1 X192.915 Y235.308 E1.55875
; WIPE_START
M204 S8000
G1 X192.288 Y235.988 E-.87814
G1 X191.212 Y235.981 E-1.02186
; WIPE_END
G1 E-.1 F600
M204 S10000
G1 X183.583 Y235.777 Z.8 F60000
G1 X178.276 Y235.634 Z.8
G1 Z.4
G1 E2 F600
G1 F2864.117
M204 S5000
G1 X178.201 Y235.448 E.00632
G1 X178.143 Y235.21 E.00768
G1 X178.117 Y234.889 E.01009
G1 X178.393 Y185.843 E1.53782
G1 X178.441 Y185.496 E.01098
G1 X178.553 Y185.167 E.0109
G1 X178.627 Y185.023 E.00509
G1 X178.831 Y184.735 E.01105
G1 X178.944 Y184.616 E.00515
G1 X179.152 Y184.445 E.00843
G1 X179.362 Y184.318 E.0077
G1 X179.683 Y184.191 E.01084
G1 X180.02 Y184.127 E.01075
G1 X192.183 Y184.186 E.38134
G1 X192.501 Y184.216 E.01003
G1 X192.782 Y184.291 E.00911
G1 X193.149 Y184.471 E.01283
G1 X193.369 Y184.638 E.00867
G1 X193.56 Y184.836 E.00863
G1 X193.786 Y185.184 E.01301
G1 X193.924 Y185.57 E.01285
G1 X193.969 Y185.879 E.00981
G1 X193.695 Y235.043 E1.5415
G1 X193.658 Y235.342 E.00947
G1 X193.579 Y235.611 E.00878
G1 X193.451 Y235.879 E.0093
G1 X193.281 Y236.121 E.00929
G1 X193.073 Y236.333 E.00931
G1 X192.847 Y236.498 E.00875
G1 X192.581 Y236.633 E.00935
G1 X192.313 Y236.718 E.00884
G1 X192.115 Y236.753 E.0063
G1 X191.906 Y236.765 E.00655
G1 X179.902 Y236.698 E.37638
G1 X179.714 Y236.687 E.00592
G1 X179.452 Y236.639 E.00835
G1 X179.188 Y236.547 E.00876
G1 X178.942 Y236.415 E.00876
G1 X178.722 Y236.248 E.00865
G1 X178.448 Y235.944 E.01285
G1 X178.306 Y235.707 E.00864
G1 X178.299 Y235.69 E.00059
M204 S10000
G1 X178.549 Y235.436 F60000
; FEATURE: Gap infill
; LINE_WIDTH: 0.393122
G1 F3083.933
M204 S8000
G1 X178.336 Y235.161 E.01014
M204 S10000
G1 X178.549 Y235.436 F60000
; LINE_WIDTH: 0.418244
G1 F2877.516
M204 S8000
G1 X178.763 Y235.711 E.01087
; LINE_WIDTH: 0.436134
G1 F2746.599
G1 X178.992 Y235.954 E.01094
G1 X179.149 Y236.091 E.00681
; LINE_WIDTH: 0.400841
G1 F3017.429
G1 X179.235 Y236.156 E.00321
; LINE_WIDTH: 0.368651
G1 F3315.623
G1 X179.322 Y236.22 E.00292
; LINE_WIDTH: 0.356903
G1 F3439.684
G1 X179.546 Y236.283 E.00608
; LINE_WIDTH: 0.429991
G1 F2790.185
G1 X179.915 Y236.308 E.01189
G1 X191.896 Y236.375 E.38562
G1 X192.224 Y236.358 E.01059
; LINE_WIDTH: 0.361185
G1 F3393.399
G1 X192.449 Y236.311 E.00609
M73 P4 R600
G1 X192.561 Y236.232 E.00362
; LINE_WIDTH: 0.399399
G1 F3029.632
G1 X192.646 Y236.171 E.00311
; LINE_WIDTH: 0.433829
G1 F2762.793
G1 X192.975 Y235.866 E.01457
G1 X193.125 Y235.688 E.00757
; LINE_WIDTH: 0.389356
G1 F3117.465
G1 X193.171 Y235.624 E.00228
; LINE_WIDTH: 0.362142
G1 F3383.225
G1 X193.217 Y235.559 E.0021
; LINE_WIDTH: 0.352494
G1 F3488.672
G1 X193.255 Y235.487 E.00209
G1 X193.276 Y235.359 E.00335
; LINE_WIDTH: 0.387371
G1 F3135.424
G1 X193.29 Y235.266 E.00268
; LINE_WIDTH: 0.428233
G1 F2802.922
G1 X193.306 Y235.018 E.00798
G1 X193.58 Y185.906 E1.57351
G1 X193.563 Y185.655 E.00805
; LINE_WIDTH: 0.347605
G1 F3544.653
G1 X193.54 Y185.516 E.00358
G1 X193.275 Y184.822 E.0188
M204 S10000
G1 X193.745 Y185.702 F60000
; LINE_WIDTH: 0.393149
G1 F3083.701
M204 S8000
G1 X193.496 Y185.393 E.01155
; LINE_WIDTH: 0.434208
G1 F2760.119
G1 X193.248 Y185.084 E.0129
G1 X192.947 Y184.799 E.01348
; LINE_WIDTH: 0.399477
G1 F3028.971
G1 X192.855 Y184.733 E.00335
; LINE_WIDTH: 0.354019
G1 F3471.572
G1 X192.658 Y184.619 E.0059
; LINE_WIDTH: 0.364292
G1 F3360.595
G1 X192.546 Y184.604 E.00301
; LINE_WIDTH: 0.393066
G1 F3084.432
G1 X192.434 Y184.589 E.00328
; LINE_WIDTH: 0.426156
G1 F2818.113
G1 X180.055 Y184.513 E.39447
; LINE_WIDTH: 0.408709
G1 F2952.522
G1 X179.92 Y184.525 E.00414
; LINE_WIDTH: 0.382576
G1 F3179.69
G1 X179.784 Y184.537 E.00385
; LINE_WIDTH: 0.346582
G1 F3556.588
G1 X179.004 Y184.838 E.02112
; WIPE_START
G1 X179.784 Y184.537 E-1.9
; WIPE_END
G1 E-.1 F600
M204 S10000
G1 X179.916 Y184.346 Z.8 F60000
G1 Z.4
G1 E2 F600
; LINE_WIDTH: 0.409859
G1 F2943.271
M204 S8000
G1 X179.378 Y184.765 E.02079
; LINE_WIDTH: 0.44169
G1 F2708.331
G1 X179.218 Y184.91 E.00718
G1 X179.04 Y185.106 E.00878
; LINE_WIDTH: 0.409245
G1 F2948.203
G1 X178.947 Y185.216 E.00439
; LINE_WIDTH: 0.375449
G1 F3247.842
G1 X178.87 Y185.324 E.00366
; LINE_WIDTH: 0.358735
G1 F3419.726
G1 X178.828 Y185.433 E.00306
G1 X178.803 Y185.582 E.00397
; LINE_WIDTH: 0.430082
G1 F2789.536
G1 X178.783 Y185.871 E.00932
G1 X178.517 Y235.15 E1.58643
; LINE_WIDTH: 0.383809
G1 F3168.188
G1 X178.539 Y235.339 E.0054
; LINE_WIDTH: 0.34925
G1 F3525.616
G1 X178.835 Y236.081 E.02035
; OBJECT_ID: 1923
; WIPE_START
G1 X178.539 Y235.339 E-1.9
; WIPE_END
G1 E-.1 F600
; stop printing object, unique label id: 1401
M625
; start printing object, unique label id: 1923
M624 AAACAAAAAAA=
M204 S10000
G1 X186.14 Y234.64 Z.8 F60000
G1 X321.08 Y222.229 Z.8
G1 Z.4
G1 E2 F600
; FEATURE: Inner wall
; LINE_WIDTH: 0.45
G1 F2653.043
M204 S8000
G1 X321.241 Y222.374 E.00734
; object ids of layer 2 start: 908,937,995,1053,1111,1169,1227,1343,1401,1459,1517,1575,1633,1691,1749,1807,1865,1923,1981,2039,2155,2213,2271
M624 //9/AAAAAAA=
;======== H2D 20260812========
; SKIPPABLE_START
; SKIPTYPE: timelapse
M622.1 S1 ; for prev firmware, default turned on

M1002 judge_flag timelapse_record_flag
M622 J1
    

    
        M971 S11 C10 O0 T0
        M1004 S5 P1  ; external shutter
    
    
    
M623
; SKIPPABLE_END

; object ids of this layer2 end: 908,937,995,1053,1111,1169,1227,1343,1401,1459,1517,1575,1633,1691,1749,1807,1865,1923,1981,2039,2155,2213,2271
M625
