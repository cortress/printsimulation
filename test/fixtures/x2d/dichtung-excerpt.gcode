; HEADER_BLOCK_START
; BambuStudio 02.07.01.62
; model printing time: 18h 28m 27s; total estimated time: 18h 33m 35s
; total layer number: 326
; total filament length [mm] : 47722.54,21676.29
; total filament volume [cm^3] : 114786.16,52137.58
; total filament weight [g] : 140.04,66.21
; model label id: 330,341
; object max height: 65.20,65.20
; filament_density: 1.22,1.27
; filament_diameter: 1.75,1.75
; max_z_height: 65.20
; filament: 1,2
; HEADER_BLOCK_END
; CONFIG_BLOCK_START
; accel_to_decel_enable = 0
; accel_to_decel_factor = 50%
; activate_air_filtration = 0,0
; additional_cooling_fan_speed = 70,70
; additional_fan_full_speed_layer = 0,0
; alternate_extra_wall = 0
; apply_scarf_seam_on_circles = 1
; auxiliary_fan = 1
; avoid_crossing_wall_includes_support = 0
; bed_custom_model = 
; bed_custom_texture = 
; bed_exclude_area = 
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
; chamber_temperatures = 30,30
; change_filament_gcode = ======== X2D filament_change gcode ==========\n;===== 2026/05/15 =====\n\nM620 S[next_filament_id]A B H[next_hotend]\n;M204 S9000\n{if toolchange_count > 1 && (z_hop_types[current_filament_id] == 0 || z_hop_types[current_filament_id] == 3)}\nG17\nG2 Z{z_after_toolchange + 0.4} I0.86 J0.86 P1 F10000 ; spiral lift a little from second lift\n{endif}\n\n;nozzle_change_gcode\n\nG1 Z{max_layer_z + 3.0} F1200\n\nM400\nM106 P1 S0\n\n{if toolchange_count == 2}\n; get travel path for change filament\n;M620.1 X[travel_point_1_x] Y[travel_point_1_y] F21000 P0\n;M620.1 X[travel_point_2_x] Y[travel_point_2_y] F21000 P1\n;M620.1 X[travel_point_3_x] Y[travel_point_3_y] F21000 P2\n{endif}\n\n{if ((filament_type[current_filament_id] == \"PLA\") || (filament_type[current_filament_id] == \"PLA-CF\") || (filament_type[current_filament_id] == \"PETG\")) && (nozzle_diameter_at_nozzle_id[current_nozzle_id] == 0.2)}\nM620.10 A0 F74.8347 L[flush_length] H{nozzle_diameter_at_nozzle_id[current_nozzle_id]} T{flush_temperatures[current_filament_id]} P[old_filament_temp] S1\n{else}\nM620.10 A0 F{flush_volumetric_speeds[current_filament_id]/2.4053*60} L[flush_length] H{nozzle_diameter_at_nozzle_id[current_nozzle_id]} T{flush_temperatures[current_filament_id]} P[old_filament_temp] S1\n{endif}\n\n{if ((filament_type[next_filament_id] == \"PLA\") || (filament_type[next_filament_id] == \"PLA-CF\") || (filament_type[next_filament_id] == \"PETG\")) && (nozzle_diameter_at_nozzle_id[next_nozzle_id] == 0.2)}\nM620.10 A1 F74.8347 L[flush_length] H{nozzle_diameter_at_nozzle_id[next_nozzle_id]} T{flush_temperatures[next_filament_id]} P[new_filament_temp] S1\n{else}\nM620.10 A1 F{flush_volumetric_speeds[next_filament_id]/2.4053*60} L[flush_length] H{nozzle_diameter_at_nozzle_id[next_nozzle_id]} T{flush_temperatures[next_filament_id]} P[new_filament_temp] S1\n{endif}\n\nM620.15 C{new_filament_temp - filament_cooling_before_tower[next_filament_id]}\n\n{if long_retraction_when_cut}\nM620.11 P1 L0 I[current_filament_id] B[current_hotend] E-{retraction_distance_when_cut} F{max((flush_volumetric_speeds[current_filament_id]/2.4053*60), 200)}\n{else}\nM620.11 P0 L0 I[current_filament_id] B[current_hotend] E0\n{endif}\n\n{if long_retraction_when_ec}\nM620.11 K1 I[current_filament_id] B[current_hotend] R{retraction_distance_when_ec} F{max((flush_volumetric_speeds[current_filament_id]/2.4053*60), 200)}\n{else}\nM620.11 K0 I[current_filament_id] B[current_hotend] R0\n{endif}\n\nM620.22 I[next_filament_id] P1    ; enable remote extruder runout auto purge.\n\nT[next_filament_id] H[next_hotend]\n\n;deretract\n{if filament_type[next_filament_id] == \"TPU\"}\n{else}\n{if filament_type[next_filament_id] == \"PA\"}\n;VG1 E1 F{max(new_filament_e_feedrate, 200)}\n;VG1 E1 F{max(new_filament_e_feedrate/2, 100)}\n{else}\n;VG1 E4 F{max(new_filament_e_feedrate, 200)}\n;VG1 E4 F{max(new_filament_e_feedrate/2, 100)}\n{endif}\n{endif}\n\n; VFLUSH_START\n{if flush_length>41.5}\n;VG1 E41.5 F{min(old_filament_e_feedrate,new_filament_e_feedrate)}\n;VG1 E{flush_length-41.5} F{new_filament_e_feedrate}\n{else}\n;VG1 E{flush_length} F{min(old_filament_e_feedrate,new_filament_e_feedrate)}\n{endif}\nSYNC T{ceil(flush_length / 125) * 5}\n; VFLUSH_END\n\nM1002 set_filament_type:{filament_type[next_filament_id]}\n\nM400\nM83\n{if next_filament_id < 255}\nM620.10 R{retract_length_toolchange[filament_map[next_filament_id]-1]}\nM628 S0\n;VM109 S[new_filament_temp]\nM629\nM400\n\n;prime_tower_interface\n{if is_prime_tower_interface && filament_tower_interface_purge_volume !=0}\nG150.1\nM620.13 W0 L{filament_tower_interface_purge_volume} T{filament_tower_interface_print_temp} R0.0\n{endif}\n;prime_tower_interface\n\nM983.3 F{filament_max_volumetric_speed[next_filament_id]/2.4} A0.4 R{retract_length_toolchange[filament_map[next_filament_id]-1]}\n\nM400\n\nG1 Z{max_layer_z + 3.0} F3000\n\n{else}\nG1 X[x_after_toolchange] Y[y_after_toolchange] Z[z_after_toolchange] F12000\n{endif}\n\n\nM621 S[next_filament_id]A B\n\nM622.1 S0 ;for prev version, default skip\nM1002 judge_flag powerloss_resume_flag\nM622 J1\nM983.3 F{filament_max_volumetric_speed[next_filament_id]/2.4} A0.4 R{retract_length_toolchange[filament_map[next_filament_id]-1]}\nM400\nG1 Z{max_layer_z + 3.0} F3000\nM1002 set_flag powerloss_resume_flag=0\nM623\n\nM620.6 I[next_filament_id] H[next_hotend] W1 ;enable ams air printing detect\n\n{if (filament_type[next_filament_id] == \"TPU\")}\nM1015.3 S1 H{nozzle_diameter_at_nozzle_id[next_nozzle_id]};enable tpu clog detect\n{else}\nM1015.3 S0;disable tpu clog detect\n{endif}\n\n{if (filament_type[next_filament_id] == \"PLA\") ||  (filament_type[next_filament_id] == \"PETG\")\n ||  (filament_type[next_filament_id] == \"PLA-CF\")  ||  (filament_type[next_filament_id] == \"PETG-CF\")}\nM1015.4 S1 K1 H{nozzle_diameter_at_nozzle_id[next_nozzle_id]} ;enable E air printing detect\n{else}\nM1015.4 S0 K0 H{nozzle_diameter_at_nozzle_id[next_nozzle_id]} ;disable E air printing detect\n{endif}\n\n{if layer_z <= (initial_layer_print_height + 0.001)}\nM204 S[initial_layer_acceleration]\n{else}\nM204 S[travel_acceleration]\n{endif}\n\nG1 Y256 F18000\n\n\n{if (overall_chamber_temperature < 40)}\n{if (layer_num + 1 <= close_additional_fan_first_x_layers[next_filament_id])}\n    M106 P2 S{first_x_layer_fan_speed[next_filament_id]*255.0/100.0 };set first x_layer fan\n	M106 P10 S{first_x_layer_fan_speed[next_filament_id]*255.0/100.0 };set first x_layer fan\n{elsif (layer_num + 1 < additional_fan_full_speed_layer[next_filament_id] && additional_fan_full_speed_layer[next_filament_id] > close_additional_fan_first_x_layers[next_filament_id])}\n    M106 P2 S{(first_x_layer_fan_speed[next_filament_id] + (additional_cooling_fan_speed[next_filament_id] - first_x_layer_fan_speed[next_filament_id]) * (layer_num + 1 - close_additional_fan_first_x_layers[next_filament_id]) / max(additional_fan_full_speed_layer[next_filament_id] - close_additional_fan_first_x_layers[next_filament_id], 1)) * 255.0/100.0}\n	M106 P10 S{(first_x_layer_fan_speed[next_filament_id] + (additional_cooling_fan_speed[next_filament_id] - first_x_layer_fan_speed[next_filament_id]) * (layer_num + 1 - close_additional_fan_first_x_layers[next_filament_id]) / max(additional_fan_full_speed_layer[next_filament_id] - close_additional_fan_first_x_layers[next_filament_id], 1)) * 255.0/100.0}\n{else}\n    {if (min_vitrification_temperature <= 50)}\n        {if (nozzle_diameter_at_nozzle_id[current_nozzle_id] == 0.2)}\n            M142 P1 R30 S35 U{max_additional_fan/100.0} V1.0 O40; set PLA/TPU ND0.2 chamber autocooling\n        {else}\n            M142 P1 R30 S40 U{max_additional_fan/100.0} V1.0 O45; set PLA/TPU ND0.4 chamber autocooling\n        {endif}\n    {else}\n        {if (nozzle_diameter_at_nozzle_id[current_nozzle_id] == 0.2)}\n            M142 P1 R35 S45 U{max_additional_fan/100.0} V0.5 O50; set PETG ND0.2 chamber autocooling\n        {else}\n            M142 P1 R35 S50 U{max_additional_fan/100.0} V0.5 O55; set PETG ND0.4 chamber autocooling\n        {endif}\n    {endif}\n{endif}\n{endif}\n;not set fan changing filament
; circle_compensation_manual_offset = 0
; circle_compensation_speed = 200,200
; close_additional_fan_first_x_layers = 1,1
; close_fan_the_first_x_layers = 1,1
; complete_print_exhaust_fan_speed = 70,70
; cool_plate_temp = 30,45
; cool_plate_temp_initial_layer = 30,45
; cooling_filter_enabled = 0
; cooling_perimeter_transition_distance = 10,10
; cooling_slowdown_logic = uniform_cooling,uniform_cooling
; counter_coef_1 = 0,0
; counter_coef_2 = 0.008,0.008
; counter_coef_3 = -0.041,-0.041
; counter_limit_max = 0.033,0.033
; counter_limit_min = -0.035,-0.035
; curr_bed_type = Textured PEI Plate
; default_acceleration = 10000,1000
; default_filament_colour = ;
; default_filament_profile = "Bambu PLA Basic @BBL X2D 0.4 nozzle"
; default_jerk = 0
; default_nozzle_volume_type = Standard,Standard
; default_print_profile = 0.20mm Standard @BBL X2D
; deretraction_speed = 30,20
; detect_floating_vertical_shell = 1
; detect_narrow_internal_solid_infill = 1
; detect_overhang_wall = 1
; detect_thin_wall = 0
; diameter_limit = 50,50
; different_settings_to_system = enable_prime_tower;enable_support;independent_support_layer_height;skeleton_infill_density;skin_infill_density;sparse_infill_density;sparse_infill_pattern;support_base_pattern_spacing;support_bottom_z_distance;support_filament;support_interface_filament;support_interface_pattern;support_interface_spacing;support_object_xy_distance;support_style;support_threshold_angle;support_top_z_distance;support_type;chamber_temperatures;nozzle_temperature;nozzle_temperature_initial_layer;chamber_temperatures;nozzle_temperature;nozzle_temperature_initial_layer;
; draft_shield = disabled
; during_print_exhaust_fan_speed = 70,70
; elefant_foot_compensation = 0.15
; embedding_wall_into_infill = 0
; enable_arc_fitting = 1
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
; enable_prime_tower = 0
; enable_support = 1
; enable_support_ironing = 0
; enable_tower_interface_features = 1
; enable_wrapping_detection = 0
; enforce_support_layers = 0
; eng_plate_temp = 35,55
; eng_plate_temp_initial_layer = 35,55
; ensure_vertical_shell_thickness = enabled
; exclude_object = 1
; extruder_ams_count = 1#0|4#0;1#0|4#0
; extruder_clearance_dist_to_rod = 33
; extruder_clearance_height_to_lid = 133
; extruder_clearance_height_to_rod = 32.8
; extruder_clearance_max_radius = 60
; extruder_colour = #018001;#018001
; extruder_max_nozzle_count = 1,1
; extruder_nozzle_stats = Standard#1;Standard#1
; extruder_offset = 0x0,0x0
; extruder_printable_area = 0x0,256x0,256x256,0x256#20.5x0,256x0,256x256,20.5x256
; extruder_printable_height = 261,256
; extruder_type = Direct Drive,Bowden
; extruder_variant_list = "Direct Drive Standard,Direct Drive High Flow";"Bowden Standard,Bowden High Flow"
; fan_cooling_layer_time = 100,100
; fan_direction = both
; fan_max_speed = 100,100
; fan_min_speed = 100,100
; filament_adaptive_volumetric_speed = 0,0
; filament_adhesiveness_category = 600,704
; filament_bridge_speed = 25,25
; filament_change_length = 10,10
; filament_change_length_nc = 10,10
; filament_colour = #000000;#FFFF80
; filament_colour_type = 1;1
; filament_cooling_before_tower = 10,10
; filament_cost = 41.99,79.98
; filament_density = 1.22,1.27
; filament_dev_ams_drying_ams_limitations = 1;1
; filament_dev_ams_drying_heat_distortion_temperature = 45,75
; filament_dev_ams_drying_temperature = 65,75,45,45,65,85,65,70
; filament_dev_ams_drying_time = 12,18,12,18,12,18,12,18
; filament_dev_chamber_drying_bed_temperature = 90,90
; filament_dev_chamber_drying_time = 16,12
; filament_dev_drying_cooling_temperature = 40,40
; filament_dev_drying_softening_temperature = 50,75
; filament_diameter = 1.75,1.75
; filament_enable_overhang_speed = 1,1
; filament_end_gcode = "; filament end gcode \n\n";"; filament end gcode \n\n"
; filament_extruder_compatibility = 8,0
; filament_extruder_variant = "Direct Drive Standard";"Bowden Standard"
; filament_flow_ratio = 1,1
; filament_flush_temp = 0,0
; filament_flush_temp_fast = 0,0
; filament_flush_volumetric_speed = 0,0
; filament_ids = GFU01;GFS04
; filament_is_mixed = 0,0
; filament_is_support = 0,1
; filament_map = 1,2
; filament_map_2 = 0,1
; filament_map_mode = Auto For Flush
; filament_max_volumetric_speed = 3.6,6
; filament_metal_stickiness = High,None
; filament_minimal_purge_on_wipe_tower = 15,15
; filament_mixed_components = ;
; filament_mixed_gradient = 0,0
; filament_mixed_gradient_curve = ;
; filament_mixed_gradient_per_part = 0,0
; filament_mixed_gradient_range = ;
; filament_mixed_sublayer_ratios = ;
; filament_multi_colour = #000000;#FFFF80
; filament_notes = 
; filament_nozzle_map = 0,1
; filament_overhang_1_4_speed = 0,0
; filament_overhang_2_4_speed = 50,50
; filament_overhang_3_4_speed = 30,30
; filament_overhang_4_4_speed = 10,10
; filament_overhang_totally_speed = 10,10
; filament_pre_cooling_temperature = 0,0
; filament_pre_cooling_temperature_nc = 0,0
; filament_preheat_temperature_delta = 10,10
; filament_prime_volume = 45,45
; filament_prime_volume_nc = 60,60
; filament_printable = 1,3
; filament_ramming_travel_time = 0,0
; filament_ramming_travel_time_nc = 0,0
; filament_ramming_volumetric_speed = -1,-1
; filament_ramming_volumetric_speed_nc = -1,-1
; filament_retract_length_nc = 14,14
; filament_retraction_length = 0.4,nil
; filament_scarf_gap = 0%,0%
; filament_scarf_height = 10%,10%
; filament_scarf_length = 10,10
; filament_scarf_seam_type = none,none
; filament_self_index = 1,2
; filament_settings_id = "220°C_Bambu TPU 95A @BBL X2D 0.4 nozzle";"200°C_Bambu PVA @BBL X2D 0.4 nozzle"
; filament_shrink = 100%,100%
; filament_soluble = 0,1
; filament_start_gcode = "; filament start gcode\n";"; filament start gcode\n"
; filament_tower_interface_pre_extrusion_dist = 10,10
; filament_tower_interface_pre_extrusion_length = 0,0
; filament_tower_interface_print_temp = 230,240
; filament_tower_interface_purge_volume = 20,20
; filament_tower_ironing_area = 4,4
; filament_type = TPU;PVA
; filament_velocity_adaptation_factor = 1,1
; filament_vendor = "Bambu Lab";"Bambu Lab"
; filament_volume_map = 0,0
; filename_format = {input_filename_base}_{filament_type[0]}_{print_time}.gcode
; fill_multiline = 1
; filter_out_gap_fill = 0
; first_layer_print_sequence = 0
; first_x_layer_fan_speed = 40,40
; first_x_layer_part_fan_speed = 0,0
; flush_into_infill = 0
; flush_into_objects = 0
; flush_into_support = 1
; flush_multiplier = 1,1
; flush_multiplier_fast = 1.2,1.2
; flush_volumes_matrix = 0,230,700,0,0,230,700,0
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
; group_algo_with_time = 1
; has_filament_switcher = 0
; has_scarf_joint_seam = 0
; head_wrap_detect_zone = 
; hole_coef_1 = 0,0
; hole_coef_2 = -0.008,-0.008
; hole_coef_3 = 0.23415,0.23415
; hole_limit_max = 0.22,0.22
; hole_limit_min = 0.088,0.088
; host_type = octoprint
; hot_plate_temp = 35,55
; hot_plate_temp_initial_layer = 35,55
; hotend_cooling_rate = 2,2
; hotend_heating_rate = 1.5,1.5
; impact_strength_z = 88.7,10
; independent_support_layer_height = 0
; infill_combination = 0
; infill_direction = 45
; infill_instead_top_bottom_surfaces = 0
; infill_jerk = 9
; infill_lock_depth = 1
; infill_rotate_step = 0
; infill_shift_step = 0.4
; infill_wall_overlap = 15%
; inherits_group = ;"Bambu TPU 95A @BBL X2D 0.4 nozzle";"Bambu PVA @BBL X2D 0.4 nozzle";
; initial_layer_acceleration = 500,500
; initial_layer_flow_ratio = 1
; initial_layer_infill_speed = 105,105
; initial_layer_jerk = 9
; initial_layer_line_width = 0.5
; initial_layer_print_height = 0.2
; initial_layer_speed = 50,50
; initial_layer_travel_acceleration = 6000,6000
; inner_wall_acceleration = 0,0
; inner_wall_jerk = 9
; inner_wall_line_width = 0.45
; inner_wall_speed = 300,200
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
; internal_solid_infill_speed = 250,200
; ironing_direction = 45
; ironing_fan_speed = -1,-1
; ironing_flow = 10%
; ironing_inset = 0.21
; ironing_pattern = zig-zag
; ironing_spacing = 0.15
; ironing_speed = 30
; ironing_type = no ironing
; is_infill_first = 0
; layer_change_gcode = ;======== X2D layer_change gcode ==========\n;===== 2026/05/15 =====\n\n{if (layer_num + 1 == 1)}\n{if (overall_chamber_temperature >= 40)}\n    ;not reset filter fan in first layer\n    ;not reset fan\n{endif}\n{endif}\n\n{if (layer_num + 1 <= close_additional_fan_first_x_layers[current_filament_id])}\n{if (overall_chamber_temperature < 40)}\n    M106 P2 S{first_x_layer_fan_speed[current_filament_id]*255.0/100.0}\n	M106 P10 S{first_x_layer_fan_speed[current_filament_id]*255.0/100.0}\n{endif}\n;not reset fan\n{elsif (layer_num + 1 < additional_fan_full_speed_layer[current_filament_id] && additional_fan_full_speed_layer[current_filament_id] > close_additional_fan_first_x_layers[current_filament_id])}\n{if (overall_chamber_temperature < 40)}\n    M106 P2 S{(first_x_layer_fan_speed[current_filament_id] + (additional_cooling_fan_speed[current_filament_id] - first_x_layer_fan_speed[current_filament_id]) * (layer_num + 1 - close_additional_fan_first_x_layers[current_filament_id]) / max(additional_fan_full_speed_layer[current_filament_id] - close_additional_fan_first_x_layers[current_filament_id], 1)) * 255.0/100.0}\n	M106 P10 S{(first_x_layer_fan_speed[current_filament_id] + (additional_cooling_fan_speed[current_filament_id] - first_x_layer_fan_speed[current_filament_id]) * (layer_num + 1 - close_additional_fan_first_x_layers[current_filament_id]) / max(additional_fan_full_speed_layer[current_filament_id] - close_additional_fan_first_x_layers[current_filament_id], 1)) * 255.0/100.0}\n{endif}\n;not reset fan\n{elsif (layer_num + 1 == max(close_additional_fan_first_x_layers[current_filament_id] + 1, additional_fan_full_speed_layer[current_filament_id]))}\n{if (overall_chamber_temperature < 40)}\n    ;updata chamber autocooling in Xth layer\n    {if (min_vitrification_temperature <= 50)}\n        {if (nozzle_diameter_at_nozzle_id[current_nozzle_id] == 0.2)}\n            M142 P1 R30 S35 U{max_additional_fan/100.0} V1.0 O40; set PLA/TPU ND0.2 chamber autocooling\n        {else}\n            M142 P1 R30 S40 U{max_additional_fan/100.0} V1.0 O45; set PLA/TPU ND0.4 chamber autocooling\n        {endif}\n    {else}\n        {if (nozzle_diameter_at_nozzle_id[current_nozzle_id] == 0.2)}\n            M142 P1 R35 S45 U{max_additional_fan/100.0} V0.5 O50; set PETG ND0.2 chamber autocooling\n        {else}\n            M142 P1 R35 S50 U{max_additional_fan/100.0} V0.5 O55; set PETG ND0.4 chamber autocooling\n        {endif}\n    {endif}\n{else}\n        ;not reset filter fan in Xth layer\n{endif}\n;not reset fan\n{endif}\n\n\n; update layer progress\nM73 L{layer_num+1}\nM991 S0 P{layer_num} ;notify layer change\n
; layer_height = 0.2
; line_width = 0.42
; locked_skeleton_infill_pattern = zigzag
; locked_skin_infill_pattern = crosszag
; long_retractions_when_cut = 0,0
; long_retractions_when_ec = 1,1
; machine_bed_mass_Y = 0
; machine_end_gcode = ;======== X2D end gcode ==========\n;===== 2026/05/18 =====\n\nM400 ; wait for buffer to clear\nG92 E0 ; zero the extruder\nM211 Z1\n\nG90\nG1 Z{max_layer_z + 0.4} F900 ; lower z a little\nM1002 judge_flag timelapse_record_flag\nM622 J1\n    G150.3\n    M400 ; wait all motion done\n    M991 S0 P-1 ;end smooth timelapse at safe pos\n    M400 S5 ;wait for last picture to be taken\nM623  ;end of \"timelapse_record_flag\"\n\nG90\nG1 Z{max_layer_z + 10} F900 ; lower z a little\n\nM140 S0 ; turn off bed\nM141 S0 ; turn off chamber heating\nM106 S0 ; turn off fan\nM106 P2 S0 ; turn off remote part cooling fan\nM106 P3 S0 ; turn off chamber cooling fan\nM106 P10 S0 ; turn off remote part1 cooling fan\n\n; pull back filament to AMS\nM620 S65279 B\n; M620.11 P1 L0 I65279 E-3\nT65279\nG150.1 F8000\nM621 S65279 B\n\nM620 S65535 B\n; M620.11 P1 L0 I65535 E-4\nT65535\nG150.1 F8000\nM621 S65535 B\n\nG150.3\n\nM104 S0 T0; turn off hotend\nM104 S0 T1; turn off hotend\n\nM400 ; wait all motion done\nM17 S\nM17 Z0.4 ; lower z motor current to reduce impact if there is something in the bottom\n{if (80.0 - max_layer_z/2) > 0}\n    {if (max_layer_z + 80.0 - max_layer_z/2) < 256}\n        G1 Z{max_layer_z + 80.0 - max_layer_z/2} F600\n        G1 Z{max_layer_z + 78.0 - max_layer_z/2}\n    {else}\n        G1 Z256 F600\n        G1 Z256\n    {endif}\n{else}\n    {if (max_layer_z + 4.0) < 256}\n        G1 Z{max_layer_z + 4.0} F600\n        G1 Z{max_layer_z + 2.0}\n    {else}\n        G1 Z256 F600\n        G1 Z256\n    {endif}\n{endif}\nM400 P100\nM17 R ; restore z current\n\nM220 S100  ; Reset feedrate magnitude\nM201.2 K1.0 ; Reset acc magnitude\nM73.2 R1.0 ;Reset left time magnitude\nM1002 set_gcode_claim_speed_level : 0\n\nM1015.3 S0 ;disable clog detect\nM1015.4 S0 K0 ;disable air printing detect\n\n;=====printer finish air purification=========\nM622.1 S0\nM1002 judge_flag print_finish_air_filt_flag\n\nM622 J1\nM1002 gcode_claim_action : 66\nM145 P1\nM106 P10 S255\nM400 S180\nM106 P10 S0\nM623\n\nM622 J2\nM1002 gcode_claim_action : 66\nM145 P0\nM106 P3 S255\nM400 S180\nM106 P3 S0\nM623\n;=====printer finish air purification=========\n\n;=====printer finish  sound=========\nM17\nM400 S1\nM1006 S1\nM1006 A53 B10 L50 C53 D10 M50 E53 F10 N50 \nM1006 A57 B10 L50 C57 D10 M50 E57 F10 N50 \nM1006 A0 B15 L0 C0 D15 M0 E0 F15 N0 \nM1006 A53 B10 L50 C53 D10 M50 E53 F10 N50 \nM1006 A57 B10 L50 C57 D10 M50 E57 F10 N50 \nM1006 A0 B15 L0 C0 D15 M0 E0 F15 N0 \nM1006 A48 B10 L50 C48 D10 M50 E48 F10 N50 \nM1006 A0 B15 L0 C0 D15 M0 E0 F15 N0 \nM1006 A60 B10 L50 C60 D10 M50 E60 F10 N50 \nM1006 W\n;=====printer finish  sound=========\nM400\nM18\n\n
; machine_hotend_change_time = 0
; machine_load_filament_time = 29
; machine_max_acceleration_e = 30000,5000,5000,5000
; machine_max_acceleration_extruding = 20000,20000,20000,20000
; machine_max_acceleration_retracting = 30000,5000,30000,5000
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
; machine_max_speed_e = 30,30,120,120
; machine_max_speed_x = 1000,1000,1000,1000
; machine_max_speed_y = 1000,1000,1000,1000
; machine_max_speed_z = 20,20,20,20
; machine_min_extruding_rate = 0,0
; machine_min_travel_rate = 0,0
; machine_pause_gcode = M400 U1
; machine_prepare_compensation_time = 260
; machine_start_gcode = ;M1002 set_flag extrude_cali_flag=1\n;M1002 set_flag g29_before_print_flag=1\n;M1002 set_flag auto_cali_toolhead_offset_flag=1\n;M1002 set_flag build_plate_detect_flag=1\n\n;======== X2D start gcode==========\n;===== 2026/05/18 =====\n\n  M140 S[bed_temperature_initial_layer_single] ; heat heatbed first\n  M993 A0 B0 C0 ; nozzle cam detection not allowed.\n  M400\n  ;M73 P99\n\n;=====printer start sound ===================\nM17\nM400 S1\nM1006 S1\nM1006 A53 B9 L50 C53 D9 M50 E53 F9 N50\nM1006 A56 B9 L50 C56 D9 M50 E56 F9 N50\nM1006 A61 B9 L50 C61 D9 M50 E61 F9 N50\nM1006 A53 B9 L50 C53 D9 M50 E53 F9 N50\nM1006 A56 B9 L50 C56 D9 M50 E56 F9 N50\nM1006 A61 B18 L50 C61 D18 M50 E61 F18 N50\nM1006 W\n;=====printer start sound ===================\n\n  M1012.1 T1100\n  M620 M ;enable remap\n  M622.1 S0\n  G383.4\n\n;===== avoid end stop =================\n  G91\n  G380 S2 Z22 F1200\n  G380 S2 Z-12 F1200\n  G90\n;===== avoid end stop =================\n\n;===== reset machine status =================\n  M204 S10000\n  M630 S0 P1\n  G90\n  M17 D ; reset motor current to default\n  M960 S5 P1 ; turn on logo lamp\n  M220 S100 ;Reset Feedrate\n  M1002 set_gcode_claim_speed_level: 5\n  M221 S100 ;Reset Flowrate\n  M73.2   R1.0 ;Reset left time magnitude\n  G29.1 Z{+0.0} ; clear z-trim value first\n  M983.1 M1\n  M982.2 S1 ; turn on cog noise reduction\n;===== reset machine status =================\n\n;==== set airduct mode ====\n{if (overall_chamber_temperature >= 40)}\nM145 P1 ; set airduct mode to heating mode for heating\nM106 P2 S0 ; turn off auxiliary fan\nM106 P10 S255 ; turn on filter fan\n{else}\nM145 P0 ; set airduct mode to cooling mode for cooling\nM106 P2 S255 ; turn on auxiliary fan for cooling\nM106 P10 S255 ; turn on auxiliary fan for cooling\nM106 P3 S127 ; turn on chamber fan for cooling\n;M140 S0 ; stop heatbed from heating\nM1002 gcode_claim_action : 29\nM191 S0 ; wait for chamber temp\nM106 P2 S102 ; turn on auxiliary fan\nM106 P10 S102 ; turn on chamber fan\nM142 P6 R30 S40 U0.6 V0.8 ; set PLA/TPU/PETG exhaust chamber autocooling\n{endif}\n;==== set airduct mode ====\n\n;===== start to heat heatbed & hotend==========\n  M1002 gcode_claim_action : 2\n  M1002 set_filament_type:{filament_type[initial_no_support_filament_id]}\n\n  ;===== set chamber temperature ==========\n  {if (overall_chamber_temperature >= 40)}\n    M145 P1 ; set airduct mode to heating mode\n    M141 S[overall_chamber_temperature] ; Let Chamber begin to heat\n  {endif}\n;===== set chamber temperature ==========\n\n  G29.2 S0 ; avoid invalid abl data\n\n;===== first homing start =====\n  M1002 gcode_claim_action : 13\n  G28 X T300 R\n  G150.1 F8000 ; wipe mouth to avoid filament stick to heatbed\n  G150.3\n  M972 S24 P0\n  M1002 gcode_claim_action : 74 ; Heatbed surface foreign object detection\n  M972 S26 P0 C0\n  G90\n  M83\n  G1 Y128 F30000\n  G1 X128\n  G28 Z P0 T400\n  M400\n;===== first homign end =====\n\n;===== detection start =====\n  M1002 gcode_claim_action : 11\n\n      M104 S0 T0\n      M104 S0 T1\n      M562 P1 E0 B1\n      M562 P2 E0 B1\n      M18 E\n      M400 P200\n      M1028 S1\n      M972 S19 P0   ;heatbed detection\n      M972 S31 P0   ;toolhead camera dirt detection\n      M1002 gcode_claim_action : 73 ; Build plate alignment detection\n      M972 S34 P0   ;print plate deviation detection\n      M1028 S0\n      M562 P1 E1 B1\n      M562 P2 E1 B1\n      M17 D\n\n  ;M400\n  M104 S{nozzle_temperature_initial_layer[initial_no_support_filament_id]} T{filament_map[initial_no_support_filament_id] % 2} ; rise temp in advance\n\n  {if max_print_z >= 145}\n    G151 P{filament_map[initial_no_support_filament_id] % 2} M ; plug the heat nozzle\n    M1002 gcode_claim_action : 75 ;  Detect obstacles at the botton of the heated bed\n    G3811 Z{max_print_z}  ; Detect obstacles at the bottom of the heated bed\n  {endif}\n;===== detection end =====\n\n;===== prepare print temperature and material ==========\n  M104 S{nozzle_temperature_initial_layer[initial_no_support_filament_id]-40} A ; rise temp in advance\n  M400\n  M211 X0 Y0 Z0 ;turn off soft endstop\n  M975 S1 ; turn on input shaping\n\n  G29.2 S0 ; avoid invalid abl data\n  G150.3\n{if ((filament_type[initial_no_support_filament_id] == \"PLA\") || (filament_type[initial_no_support_filament_id] == \"PLA-CF\") || (filament_type[initial_no_support_filament_id] == \"PETG\")) && (nozzle_diameter_at_nozzle_id[initial_nozzle_id] == 0.2)}\nM620.10 A0 F74.8347 H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]} T{flush_temperatures[initial_no_support_filament_id]} P{nozzle_temperature_initial_layer[initial_no_support_filament_id]} S1\nM620.10 A1 F74.8347 H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]} T{flush_temperatures[initial_no_support_filament_id]} P{nozzle_temperature_initial_layer[initial_no_support_filament_id]} S1\n{else}\nM620.10 A0 F{flush_volumetric_speeds[initial_no_support_filament_id]/2.4053*60} H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]} T{flush_temperatures[initial_no_support_filament_id]} P{nozzle_temperature_initial_layer[initial_no_support_filament_id]} S1\nM620.10 A1 F{flush_volumetric_speeds[initial_no_support_filament_id]/2.4053*60} H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]} T{flush_temperatures[initial_no_support_filament_id]} P{nozzle_temperature_initial_layer[initial_no_support_filament_id]} S1\n{endif}\n\n M620.11 P0 L0 I[initial_no_support_filament_id] B[initial_no_support_hotend] E0\n M620.11 K0 I[initial_no_support_filament_id] B[initial_no_support_hotend] R0\n\n  M620 S[initial_no_support_filament_id]A H[initial_no_support_hotend] B   ; switch material if AMS exist\n  M620.22 I[initial_no_support_filament_id] P1    ; enable remote extruder runout auto purge.\n  M1002 gcode_claim_action : 4\n  M1002 set_filament_type:UNKNOWN\n  M400\n  T[initial_no_support_filament_id] H[initial_no_support_hotend]\n  M400\n  M628 S0\n  M629\n  M400\n  M1002 set_filament_type:{filament_type[initial_no_support_filament_id]}\n  M621 S[initial_no_support_filament_id]A B\n  M104 S{nozzle_temperature_initial_layer[initial_no_support_filament_id]}\n  M400\n  M106 P1 S0\n  M400\n  G29.2 S1\n;===== prepare print temperature and material ==========\n\n;===== auto extrude cali start =========================\n  M975 S1\n  M1002 judge_flag extrude_cali_flag\n  M622 J0\n    M983.3 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2.4} A0.4 ; cali dynamic extrusion compensation\n  M623\n\n  M622 J1\n    M1002 set_filament_type:{filament_type[initial_no_support_filament_id]}\n    M1002 gcode_claim_action : 8\n    M109 S{nozzle_temperature[initial_no_support_filament_id]}\n    G90\n    M83\n    M983.3 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2.4} A0.4 ; cali dynamic extrusion compensation\n    M400\n    M106 P1 S255\n    M400 S5\n    M106 P1 S0\n    G150.3\n  M623\n\n  M622 J2\n    M1002 set_filament_type:{filament_type[initial_no_support_filament_id]}\n    M1002 gcode_claim_action : 8\n    M109 S{nozzle_temperature[initial_no_support_filament_id]}\n    G90\n    M83\n    M983.3 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2.4} A0.4 ; cali dynamic extrusion compensation\n    M400\n    M106 P1 S255\n    M400 S5\n    M106 P1 S0\n    G150.3\n  M623\n;===== auto extrude cali end =========================\n\n  {if hold_chamber_temp_for_flat_print}\n    G150.3\n    M1002 gcode_claim_action : 58\n    M104 S{first_layer_temperature[initial_no_support_filament_id]}\n    {if bed_temperature_initial_layer_single > 89}\n        {if overall_chamber_temperature < 40}\n            M1030 S1200\n            SYNC R0 T1200\n        {else}\n            M1030 S600\n            SYNC R0 T600\n        {endif}\n    {else}\n        M1030 S300\n        SYNC R0 T300\n    {endif}\n    M1030 C\n  {endif}\n\n  {if filament_type[initial_filament_id] == \"TPU\" || filament_type[initial_filament_id] == \"PVA\"}\n  {else}\n    M83\n    G1 E-3 F1800\n    M400 P500\n  {endif}\n  G150.2\n  G150.1 F8000\n  G150.2\n  G150.1 F8000\n\n  G91\n  G1 Y-16 F12000 ; move away from the trash bin\n  G90\n  M400\n\n  M104 S{nozzle_temperature_initial_layer[initial_no_support_filament_id]-80} A\n\n;===== wipe right nozzle start =====\n  M1002 gcode_claim_action : 14\n  G150 T{nozzle_temperature_initial_layer[initial_no_support_filament_id]}\n  M400\n;===== wipe left nozzle end =====\n\n{if filament_type[initial_filament_id] == \"PC\"}\n  M109 S170 A\n{else}\n  M109 S140 A\n{endif}\n  M106 S0 ; turn off fan , too noisy\n  G91\n  G1 Z5 F1200\n  G90\n  M400\n  G150.1\n\n{if (overall_chamber_temperature >= 40)}\nM1002 gcode_claim_action : 49\nM191 S[overall_chamber_temperature] ; wait for chamber temp\n{endif}\n\n;===== z ofst cali start =====\n  M190 S[bed_temperature_initial_layer_single]; ensure bed temp\n  G383 O0 M1 T140\n  M400\n;===== z ofst cali end =====\nG90\nM83\nG0 Y200 F18000\n\n;===== bed leveling ==================================\n  M1002 gcode_claim_action : 54\n  M190 S[bed_temperature_initial_layer_single]; ensure bed temp\n  M109 S140 A\n  M106 S0 ; turn off fan , too noisy\n  M1002 judge_flag g29_before_print_flag\n  M622 J1\n    M1002 gcode_claim_action : 1\n    {if hold_chamber_temp_for_flat_print}\n      G29 H R\n    {else}\n      G29 A1 X{first_layer_print_min[0]} Y{first_layer_print_min[1]} I{first_layer_print_size[0]} J{first_layer_print_size[1]} R\n    {endif}\n    M400\n  M623\n\n  M622 J2\n    M1002 gcode_claim_action : 1\n    {if hold_chamber_temp_for_flat_print}\n      G29 H R\n    {else}\n      G29 A2 X{first_layer_print_min[0]} Y{first_layer_print_min[1]} I{first_layer_print_size[0]} J{first_layer_print_size[1]} R\n    {endif}\n    M400\n  M623\n\n  M622 J0\n    G28 R\n  M623\n  G29.2 S1\n;===== bed leveling end ================================\n\n; cali eddy z pos\n;G383.13 T1 C1\n\nM104 S{nozzle_temperature_initial_layer[initial_no_support_filament_id]} A\n;===== mech mode sweep start =====\n  M1002 gcode_claim_action : 3\n  G90\n  G1 X128 Y128 F20000\n  G1 Z5 F1200\n  M400 P200\n  M970.3 Q1 A5 K0 O1\n  M974 Q1 S2 P0\n  M970.3 Q0 A7 K0 O1\n  M970.2 Q0 W73 K1 Z0.01\n  M974 Q0 S2 P0\n  M975 S1\n  M400\n;===== mech mode sweep end =====\n\nM104 S{nozzle_temperature_initial_layer[initial_filament_id]} A\nG150.3\n\n;===== xy ofst cali start =====\nM1002 judge_flag auto_cali_toolhead_offset_flag\n\nM622 J0\n    M1012.5 N1 R1\nM623\n\nM622 J1\n    M1002 gcode_claim_action : 39\n    M141 S0\n    M620.17 T0 S{nozzle_temperature_initial_layer[(first_non_support_filaments[0] != -1 ? first_non_support_filaments[0] : first_filaments[0])]} L{(first_non_support_filaments[0] != -1 ? first_non_support_filaments[0] : first_filaments[0])}\n    M620.17 T1 S{nozzle_temperature_initial_layer[(first_non_support_filaments[1] != -1 ? first_non_support_filaments[1] : first_filaments[1])]} L{(first_non_support_filaments[1] != -1 ? first_non_support_filaments[1] : first_filaments[1])}\n    M620 D[initial_no_support_hotend]\n    G383 O1 T{nozzle_temperature_initial_layer[initial_no_support_filament_id]} L{initial_no_support_filament_id}\n    M141 S[overall_chamber_temperature]\nM623\n\nM622 J2\n    M1002 gcode_claim_action : 39\n    M141 S0\n    M620.17 T0 S{nozzle_temperature_initial_layer[(first_non_support_filaments[0] != -1 ? first_non_support_filaments[0] : first_filaments[0])]} L{(first_non_support_filaments[0] != -1 ? first_non_support_filaments[0] : first_filaments[0])}\n    M620.17 T1 S{nozzle_temperature_initial_layer[(first_non_support_filaments[1] != -1 ? first_non_support_filaments[1] : first_filaments[1])]} L{(first_non_support_filaments[1] != -1 ? first_non_support_filaments[1] : first_filaments[1])}\n    M620 D[initial_no_support_hotend]\n    G383.3 T{nozzle_temperature_initial_layer[initial_no_support_filament_id]} L{initial_no_support_filament_id}\n    M141 S[overall_chamber_temperature]\nM623\n;===== xy ofst cali end =====\n\n  M104 S{nozzle_temperature_initial_layer[initial_filament_id]} A\n\n G150.3 ; move to garbage can to wait for temp\n\n;===== wait temperature reaching the reference value =======\n  M140 S[bed_temperature_initial_layer_single]\n  M190 S[bed_temperature_initial_layer_single]\n\n  ;========turn off light and fans =============\n  M960 S1 P0 ; turn off laser\n  M960 S2 P0 ; turn off laser\n  M106 S0 ; turn off cooling fan\n\n;===== wait temperature reaching the reference value =======\n\n  M1002 gcode_claim_action : 255\n  M400\n  M975 S1 ; turn on mech mode supression\n  M983.4 S0 ; turn off deformation compensation\n\n;============switch again==================\n  M211 X0 Y0 Z0 ;turn off soft endstop\n  G91\n  G1 Z6 F1200\n  G90\n  M1002 set_filament_type:{filament_type[initial_no_support_filament_id]}\n  M620 S[initial_no_support_filament_id]A H[initial_no_support_hotend] B\n  M620.22 I[initial_no_support_filament_id] P1    ; enable remote extruder runout auto purge.\n  M400\n  T[initial_no_support_filament_id] H[initial_no_support_hotend]\n  M400\n  M628 S0\n  M629\n  M400\n  M621 S[initial_no_support_filament_id]A B\n;============switch again==================\n\n;===== for Textured PEI Plate , lower the nozzle as the nozzle was touching topmost of the texture when homing ==\n  {if bed_temperature_initial_layer_single > 70}\n    {if curr_bed_type==\"Textured PEI Plate\"}\n      G29.1 Z{-0.003} ; for Textured PEI Plate\n    {else}\n      G29.1 Z{0.017}\n    {endif}\n  {else}\n    {if curr_bed_type==\"Textured PEI Plate\"}\n      G29.1 Z{0.002} ; for Textured PEI Plate\n    {else}\n      G29.1 Z{0.022}\n    {endif}\n  {endif}\n\n;===== nozzle load line ===============================\nM1002 gcode_claim_action : 51\n  G29.2 S1 ; ensure z comp turn on\n  G90\n  M83\n  M400 P50\n  M500 D1\n  M400 S3\n  M109 S{nozzle_temperature_initial_layer[initial_no_support_filament_id]}\n  G0 X100 Y0 F24000\n  M400\n  ;G130 O0 X100 Y-0.4 Z0.6 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2/2.4053} L40 E20 D5\n  G130 O0 X100 Y-0.2 Z0.6 F{filament_max_volumetric_speed[initial_no_support_filament_id]/2/2.4053} L40 E12 D4\nG90\n  G90\n  M83\n  G1 Z1\n  M400\n;===== noozle load line end ===========================\nM1002 gcode_claim_action : 0\n  G29.99\n\n;M993 A1 B1 C1 ; nozzle cam detection allowed.\n\nM620.6 I[initial_no_support_filament_id] H[initial_no_support_hotend] W1 ;enable ams air printing detect\n\n\n{if (filament_type[initial_no_support_filament_id] == \"TPU\")}\nM1015.3 S1 H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]};enable tpu clog detect\n{else}\nM1015.3 S0;disable tpu clog detect\n{endif}\n\n{if (filament_type[initial_no_support_filament_id] == \"PLA\") ||  (filament_type[initial_no_support_filament_id] == \"PETG\")\n ||  (filament_type[initial_no_support_filament_id] == \"PLA-CF\")  ||  (filament_type[initial_no_support_filament_id] == \"PETG-CF\")}\nM1015.4 S1 K1 H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]} ;enable E air printing detect\n{else}\nM1015.4 S0 K0 H{nozzle_diameter_at_nozzle_id[initial_nozzle_id]} ;disable E air printing detect\n{endif}\n\n
; machine_switch_extruder_time = 5
; machine_unload_filament_time = 29
; master_extruder_id = 1
; max_bridge_length = 0
; max_layer_height = 0.28,0.28
; max_travel_detour_distance = 0
; min_bead_width = 85%
; min_feature_size = 25%
; min_layer_height = 0.08,0.08
; minimum_sparse_infill_area = 15
; mmu_segmented_region_interlocking_depth = 0
; mmu_segmented_region_max_width = 0
; monotonic_travel_into_wall = 45%
; no_slow_down_for_cooling_on_outwalls = 0,0
; nozzle_diameter = 0.4,0.4
; nozzle_flush_dataset = 1,1
; nozzle_height = 4
; nozzle_temperature = 220,240
; nozzle_temperature_initial_layer = 220,240
; nozzle_temperature_range_high = 250,250
; nozzle_temperature_range_low = 200,210
; nozzle_type = hardened_steel,hardened_steel
; nozzle_volume = 92,92
; nozzle_volume_type = Standard,Standard
; only_one_wall_first_layer = 0
; ooze_prevention = 0
; other_layers_print_sequence = 0
; other_layers_print_sequence_nums = 0
; outer_wall_acceleration = 5000,1000
; outer_wall_jerk = 9
; outer_wall_line_width = 0.42
; outer_wall_speed = 200,50
; overhang_1_4_speed = 0,0
; overhang_2_4_speed = 50,50
; overhang_3_4_speed = 30,30
; overhang_4_4_speed = 10,10
; overhang_fan_speed = 100,100
; overhang_fan_threshold = 95%,50%
; overhang_threshold_participating_cooling = 95%,95%
; overhang_totally_speed = 10,10
; override_filament_scarf_seam_setting = 0
; override_process_overhang_speed = 0,0
; physical_extruder_map = 1,0
; post_process = 
; pre_start_fan_time = 0,0
; precise_outer_wall = 0
; precise_z_height = 0
; pressure_advance = 0.02,0.02
; prime_tower_brim_width = -1
; prime_tower_enable_framework = 0
; prime_tower_extra_rib_length = 0
; prime_tower_fillet_wall = 1
; prime_tower_flat_ironing = 1
; prime_tower_infill_gap = 150%
; prime_tower_lift_height = -1
; prime_tower_lift_speed = 90
; prime_tower_max_speed = 90
; prime_tower_rib_wall = 1
; prime_tower_rib_width = 8
; prime_tower_skip_points = 1
; prime_tower_width = 35
; prime_volume_mode = Default
; print_compatible_printers = "Bambu Lab X2D 0.4 nozzle"
; print_extruder_id = 1,2
; print_extruder_variant = "Direct Drive Standard";"Bowden Standard"
; print_flow_ratio = 1
; print_in_clockwise = 1
; print_sequence = by layer
; print_settings_id = 0.20mm Standard @BBL X2D
; printable_area = 0x0,256x0,256x256,0x256
; printable_height = 261
; printer_extruder_id = 1,2
; printer_extruder_variant = "Direct Drive Standard";"Bowden Standard"
; printer_model = Bambu Lab X2D
; printer_notes = 
; printer_settings_id = Bambu Lab X2D 0.4 nozzle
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
; retract_lift_below = 254,254
; retract_restart_extra = 0,0
; retract_restart_extra_toolchange = 0,0
; retract_when_changing_layer = 1,1
; retraction_distances_when_cut = 18,18
; retraction_distances_when_ec = 0,0
; retraction_length = 0.8,2
; retraction_minimum_travel = 1,1
; retraction_speed = 30,20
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
; skeleton_infill_density = 10%
; skeleton_infill_line_width = 0.45
; skin_infill_density = 10%
; skin_infill_depth = 2
; skin_infill_line_width = 0.45
; skirt_distance = 2
; skirt_height = 1
; skirt_loops = 0
; skirt_per_object = 1
; slice_closing_radius = 0.049
; slicing_mode = regular
; slow_down_for_layer_cooling = 1,1
; slow_down_layer_time = 8,7
; slow_down_min_speed = 10,20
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
; sparse_infill_density = 10%
; sparse_infill_filament = 0
; sparse_infill_lattice_angle_1 = -45
; sparse_infill_lattice_angle_2 = 45
; sparse_infill_line_width = 0.45
; sparse_infill_pattern = cubic
; sparse_infill_speed = 270,200
; spiral_mode = 0
; spiral_mode_max_xy_smoothing = 200%
; spiral_mode_smooth = 0
; standby_temperature_delta = -5
; start_end_points = 30x-3,54x245
; supertack_plate_temp = 0,35
; supertack_plate_temp_initial_layer = 0,35
; support_air_filtration = 0
; support_angle = 0
; support_base_pattern = default
; support_base_pattern_spacing = 4
; support_bottom_interface_spacing = 0.5
; support_bottom_z_distance = 0
; support_chamber_temp_control = 1
; support_cooling_filter = 0
; support_critical_regions_only = 0
; support_expansion = 0
; support_fast_purge_mode = 0
; support_filament = 2
; support_interface_bottom_layers = 2
; support_interface_filament = 2
; support_interface_loop_pattern = 0
; support_interface_not_for_body = 1
; support_interface_pattern = rectilinear
; support_interface_spacing = 0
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
; support_object_xy_distance = 0
; support_on_build_plate_only = 0
; support_remove_small_overhang = 1
; support_speed = 150,150
; support_style = snug
; support_threshold_angle = 15
; support_top_z_distance = 0
; support_type = normal(auto)
; symmetric_infill_y_axis = 0
; temperature_vitrification = 30,45
; template_custom_gcode = 
; textured_plate_temp = 35,55
; textured_plate_temp_initial_layer = 35,55
; thick_bridges = 0
; thumbnail_size = 50x50
; time_lapse_gcode = ;======== X2D timelapse gcode ========\n;======== 2026/05/08 ========\n; SKIPPABLE_START\n; SKIPTYPE: timelapse\nM622.1 S1 ; for prev firware, default turned on\n\nM1002 judge_flag timelapse_record_flag\n\nM622 J1\n    {if !spiral_mode && !(has_timelapse_safe_pos) }\n        {if most_used_physical_extruder_id!= curr_physical_extruder_id || timelapse_type == 1}\n            M83\n            G1 Z{max_layer_z + 0.4} F1200\n            M400\n        {endif}\n    {endif}\n\n    {if has_timelapse_safe_pos && !spiral_mode}\n        M9711 M{timelapse_type} E{most_used_physical_extruder_id} U{timelapse_pos_x} V{timelapse_pos_y} Z{layer_z + 0.4} S11 C10 O0 T3000\n    {else}\n        {if spiral_mode}\n            M971 S11 C10 O0\n            M1004 S5 P1  ; external shutter\n        {else}\n            M9711 M{timelapse_type} E{most_used_physical_extruder_id} Z{layer_z + 0.4} S11 C10 O0 T3000\n        {endif}\n    {endif}\n\n    {if !spiral_mode && !(has_timelapse_safe_pos) }\n        {if most_used_physical_extruder_id!= curr_physical_extruder_id || timelapse_type == 1}\n            G90\n            G1 Z{max_layer_z + 3.0} F1200\n            G91\n            G0 Y-20 F18000\n            G90\n            M83\n        {endif}\n    {endif}\nM623\n; SKIPPABLE_END\n
; timelapse_type = 0
; top_area_threshold = 200%
; top_color_penetration_layers = 5
; top_one_wall_type = all top
; top_shell_layers = 5
; top_shell_thickness = 1
; top_solid_infill_flow_ratio = 1,1
; top_surface_acceleration = 2000,1000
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
; tree_support_wall_count = -1
; upward_compatible_machine = "Bambu Lab A1 0.4 nozzle";"Bambu Lab P2S 0.4 nozzle";"Bambu Lab H2S 0.4 nozzle";"Bambu Lab H2D 0.4 nozzle";"Bambu Lab H2D Pro 0.4 nozzle";"Bambu Lab H2C 0.4 nozzle";"Bambu Lab A2L 0.4 nozzle"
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
; wipe_tower_x = 165
; wipe_tower_y = 206.096
; wrapping_detection_gcode = 
; wrapping_detection_layers = 20
; wrapping_exclude_area = 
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
;======== X2D layer_change gcode ==========
;===== 2026/05/15 =====







    M106 P2 S102
	M106 P10 S102

;not reset fan



; update layer progress
M73 L1
M991 S0 P0 ;notify layer change

M106 S0
; OBJECT_ID: 330
; start printing object, unique label id: 330
M624 AQAAAAAAAAA=
G1 X204.099 Y161.656 F60000
M204 S6000
G1 Z.4
G1 Z.2
G1 E.4 F1800
; FEATURE: Inner wall
; LINE_WIDTH: 0.5
G1 F2362.827
M204 S500
G1 X203.684 Y160.704 E.0395
G2 X198.792 Y154.851 I-14.355 J7.026 E.29274
G2 X198.051 Y154.304 I-5.775 J7.048 E.03502
G1 X196.909 Y153.587 E.05126
G2 X195.435 Y152.814 I-11.574 J20.29 E.06325
G2 X188.442 Y150.782 I-10.285 J22.346 E.27781
G1 X186.617 Y150.567 E.06983
G1 X185.834 Y150.506 E.02988
G2 X181.033 Y150.282 I-6.456 J86.841 E.18269
G1 X166.205 Y149.969 E.56367
G2 X149.211 Y149.751 I-27.591 J1490.637 E.64593
G2 X138.655 Y149.707 I-12.592 J1766.709 E.40121
G2 X125.819 Y149.722 I-5.285 J1019.462 E.48786
G1 X118.233 Y149.768 E.28832
G2 X104.295 Y149.947 I15.831 J1774.682 E.52974
G2 X90.381 Y150.237 I18.428 J1220.768 E.52895
G2 X81.747 Y150.474 I6.511 J393.537 E.32827
G2 X76.168 Y151.019 I1.427 J43.453 E.21319
G2 X69.746 Y153.032 I3.894 J23.669 E.25665
G2 X63.949 Y157.442 I7.954 J16.472 E.2787
G2 X63.124 Y158.486 I22.401 J18.546 E.05054
G2 X60.47 Y164.619 I12.572 J9.082 E.25601
G1 X60.323 Y165.328 E.02753
G2 X59.995 Y168.892 I28.771 J4.451 E.13611
G1 X59.949 Y171.396 E.09519
G2 X60.009 Y196.266 I1094.739 J9.806 E.94522
G2 X60.365 Y200.358 I28.7 J-.439 E.15626
G2 X62.622 Y206.363 I16.089 J-2.621 E.24542
G2 X64.785 Y209.039 I13.077 J-8.359 E.13103
G2 X67.403 Y211.217 I12.111 J-11.893 E.12963
G2 X74.247 Y214.194 I11.762 J-17.683 E.28515
G2 X80.187 Y215.056 I7.793 J-32.816 E.22844
G1 X81.076 Y215.113 E.03386
G2 X84.407 Y215.228 I7.933 J-181.554 E.12668
G1 X90.452 Y215.362 E.22977
G2 X116.287 Y215.76 I39.449 J-1720.757 E.98203
G2 X126.784 Y215.804 I12.507 J-1744.758 E.39895
G2 X147.472 Y215.741 I4.685 J-1869.956 E.7863
G2 X160.637 Y215.573 I-15.202 J-1711.817 E.5004
G2 X175.129 Y215.273 I-21.829 J-1402.573 E.5509
G1 X181.098 Y215.129 E.22694
G2 X187.442 Y214.753 I-1.491 J-78.687 E.24158
G2 X192.881 Y213.611 I-2.994 J-27.783 E.21158
G2 X199.468 Y210.051 I-6.217 J-19.38 E.28622
G1 X200.34 Y209.279 E.04423
G2 X204.823 Y201.591 I-10.737 J-11.413 E.34297
G2 X205.212 Y199.432 I-15.693 J-3.942 E.08344
G2 X205.414 Y197.263 I-21.27 J-3.077 E.08285
G2 X205.49 Y194.112 I-116.592 J-4.388 E.1198
G2 X205.467 Y171.249 I-1210.416 J-10.187 E.86895
G2 X205.32 Y167.128 I-62.92 J.174 E.15673
G1 X205.167 Y165.75 E.0527
G2 X204.148 Y161.793 I-17.252 J2.331 E.15567
G1 X204.12 Y161.713 E.00322
M204 S6000
G1 X203.676 Y161.841 F60000
; FEATURE: Outer wall
G1 F2362.827
M204 S500
G2 X201.799 Y158.478 I-14.43 J5.848 E.14674
G2 X201.046 Y157.544 I-141.92 J113.656 E.04561
G1 X200.214 Y156.661 E.04609
G2 X196.68 Y153.983 I-13.1 J13.617 E.16893
G2 X195.242 Y153.229 I-11.301 J19.8 E.06173
G2 X188.383 Y151.235 I-10.092 J21.93 E.27247
G1 X186.573 Y151.022 E.06927
G2 X181.019 Y150.739 I-7.298 J88.562 E.21137
G1 X166.196 Y150.426 E.5635
G2 X125.821 Y150.179 I-31.41 J1834.137 E1.53458
G2 X82.648 Y150.891 I7.835 J1782.684 E1.64109
G2 X76.714 Y151.387 I1.403 J52.55 E.22644
G2 X71.464 Y152.775 I4.101 J26.144 E.20676
G2 X65.199 Y156.773 I6.787 J17.543 E.28432
G2 X64.301 Y157.734 I9.051 J9.36 E.05005
G2 X63.499 Y158.748 I22.415 J18.551 E.04911
G2 X60.918 Y164.709 I12.192 J8.818 E.24886
G1 X60.774 Y165.404 E.02698
G2 X60.451 Y168.907 I28.228 J4.368 E.13377
G1 X60.406 Y171.402 E.09483
G2 X60.466 Y196.254 I1094.397 J9.802 E.94458
G2 X60.815 Y200.275 I28.303 J-.432 E.15351
G2 X63.009 Y206.119 I15.644 J-2.54 E.23882
G2 X65.107 Y208.714 I12.673 J-8.1 E.12709
G2 X67.663 Y210.841 I11.788 J-11.567 E.12661
G2 X74.354 Y213.75 I11.501 J-17.308 E.2787
G2 X80.218 Y214.6 I7.689 J-32.389 E.22552
G1 X81.099 Y214.656 E.03355
G2 X84.419 Y214.771 I7.919 J-181.289 E.12625
G1 X90.461 Y214.905 E.22971
G2 X182.786 Y214.614 I40.487 J-1801.104 E3.50933
G2 X189.107 Y214.059 I-1.353 J-51.669 E.24129
G2 X195.771 Y211.923 I-3.737 J-23.122 E.26697
G2 X201.679 Y207.116 I-7.814 J-15.642 E.29183
G2 X204.378 Y201.485 I-12.17 J-9.295 E.23899
G2 X204.759 Y199.376 I-15.24 J-3.836 E.08155
G2 X204.958 Y197.236 I-20.877 J-3.026 E.08169
G2 X205.033 Y194.108 I-116.423 J-4.365 E.11895
G2 X204.985 Y169.611 I-1194.999 J-9.883 E.93104
G2 X204.637 Y165.337 I-30.648 J.343 E.16311
G2 X203.698 Y161.897 I-15.391 J2.353 E.13583
; WIPE_START
G1 X203.27 Y160.899 E-.20633
G1 X202.836 Y160.094 E-.17367
; WIPE_END
G1 E-.02 F1800
M204 S6000
G1 X195.284 Y161.199 Z.6 F60000
G1 X47.303 Y182.843 Z.6
G1 Z.2
G1 E.4 F1800
; FEATURE: Inner wall
G1 F2362.827
M204 S500
G1 X47.338 Y216.971 E1.29707
G2 X47.695 Y219.759 I12.478 J-.181 E.10705
G2 X58.623 Y228.12 I10.88 J-2.898 E.56259
G1 X206.909 Y227.968 E5.63581
G2 X208.841 Y227.803 I-.368 J-15.713 E.07376
G1 X209.781 Y227.6 E.03653
G2 X218.171 Y216.797 I-2.801 J-10.835 E.5593
G1 X218.101 Y148.54 E2.59419
G2 X207.242 Y137.407 I-11.194 J.056 E.65345
G1 X206.817 Y137.391 E.01617
G1 X58.531 Y137.543 E5.63581
G2 X55.658 Y137.911 I.187 J12.852 E.11029
G2 X47.268 Y148.714 I2.801 J10.835 E.55929
G1 X47.303 Y182.783 E1.29484
M204 S6000
M73 P0 R1107
G1 X46.846 Y182.844 F60000
; FEATURE: Outer wall
G1 F2362.827
M204 S500
G1 X46.881 Y216.981 E1.29743
G2 X47.252 Y219.874 I12.972 J-.195 E.1111
G2 X58.614 Y228.577 I11.322 J-3.012 E.58515
G1 X206.919 Y228.425 E5.63651
G2 X210.854 Y227.749 I-.013 J-11.869 E.15248
G2 X218.628 Y216.805 I-3.876 J-10.987 E.54373
G1 X218.558 Y148.53 E2.59488
G2 X207.259 Y136.95 I-11.65 J.065 E.67972
G1 X206.825 Y136.934 E.0165
G1 X58.521 Y137.086 E5.63651
G2 X54.585 Y137.762 I.009 J11.844 E.15248
G2 X46.811 Y148.706 I3.876 J10.987 E.54373
G1 X46.846 Y182.784 E1.29517
; WIPE_START
G1 X46.848 Y184.784 E-.38
; WIPE_END
G1 E-.02 F1800
M204 S6000
G1 X54.212 Y182.777 Z.6 F60000
G1 X213.083 Y139.489 Z.6
G1 Z.2
G1 E.4 F1800
; FEATURE: Bottom surface
; LINE_WIDTH: 0.50061
G1 F2359.676
M204 S500
G1 X214.775 Y141.181 E.09107
G3 X216.436 Y143.49 I-7.63 J7.242 E.10856
G1 X212.04 Y139.094 E.23658
G1 X211.123 Y138.649 E.0388
G1 X210.841 Y138.543 E.01143
G1 X216.981 Y144.683 E.33046
G3 X217.309 Y145.657 I-5.577 J2.415 E.03917
G1 X209.865 Y138.213 E.40064
G2 X209.009 Y138.005 I-1.71 J5.16 E.03355
G1 X217.509 Y146.505 E.45746
G3 X217.627 Y147.27 I-4.419 J1.073 E.02951
G1 X208.234 Y137.877 E.50555
G2 X207.516 Y137.807 I-.809 J4.568 E.02746
G1 X217.688 Y147.979 E.54747
G3 X217.713 Y148.65 I-8.054 J.629 E.02559
G1 X206.843 Y137.781 E.58502
G2 X206.195 Y137.78 I-.332 J8.339 E.02466
G1 X217.713 Y149.298 E.61993
G1 X217.714 Y149.946 E.02466
G1 X205.549 Y137.781 E.65476
G1 X204.902 Y137.781 E.02461
G1 X217.715 Y150.594 E.6896
G1 X217.715 Y151.242 E.02466
G1 X204.255 Y137.782 E.72444
G1 X203.609 Y137.783 E.02461
G1 X217.716 Y151.89 E.75927
G1 X217.717 Y152.538 E.02466
G1 X202.962 Y137.783 E.79411
G1 X202.315 Y137.784 E.02461
G1 X217.717 Y153.186 E.82895
G1 X217.718 Y153.834 E.02466
G1 X201.669 Y137.785 E.86378
G1 X201.022 Y137.785 E.02461
G1 X217.719 Y154.482 E.89862
G1 X217.719 Y155.13 E.02466
G1 X200.376 Y137.786 E.93346
G1 X199.729 Y137.787 E.02461
G1 X217.72 Y155.778 E.96829
G1 X217.721 Y156.426 E.02466
G1 X199.082 Y137.787 E1.00313
G1 X198.436 Y137.788 E.02461
G1 X217.721 Y157.074 E1.03797
G1 X217.722 Y157.722 E.02466
G1 X197.789 Y137.789 E1.0728
G1 X197.143 Y137.789 E.02461
G1 X217.723 Y158.37 E1.10764
G1 X217.723 Y159.017 E.02466
G1 X196.496 Y137.79 E1.14248
G1 X195.849 Y137.791 E.02461
G1 X217.724 Y159.665 E1.17731
G1 X217.725 Y160.313 E.02466
G1 X195.203 Y137.791 E1.21215
G1 X194.556 Y137.792 E.02461
G1 X217.725 Y160.961 E1.24699
G1 X217.726 Y161.609 E.02466
G1 X193.91 Y137.793 E1.28182
G1 X193.263 Y137.793 E.02461
G1 X217.727 Y162.257 E1.31666
G1 X217.727 Y162.905 E.02466
G1 X192.616 Y137.794 E1.3515
G1 X191.97 Y137.795 E.02461
G1 X217.728 Y163.553 E1.38634
G1 X217.729 Y164.201 E.02466
G1 X191.323 Y137.795 E1.42117
G1 X190.677 Y137.796 E.02461
G1 X217.729 Y164.849 E1.45601
G1 X217.73 Y165.497 E.02466
G1 X190.03 Y137.797 E1.49085
G1 X189.383 Y137.797 E.02461
G1 X217.731 Y166.145 E1.52568
G1 X217.731 Y166.793 E.02466
G1 X188.737 Y137.798 E1.56052
G1 X188.09 Y137.799 E.02461
G1 X217.732 Y167.441 E1.59536
G1 X217.733 Y168.089 E.02466
G1 X187.444 Y137.799 E1.63019
G1 X186.797 Y137.8 E.02461
G1 X217.733 Y168.737 E1.66503
G1 X217.734 Y169.384 E.02466
G1 X186.15 Y137.801 E1.69987
G1 X185.504 Y137.801 E.02461
G1 X217.735 Y170.032 E1.7347
G1 X217.735 Y170.68 E.02466
G1 X184.857 Y137.802 E1.76954
G1 X184.21 Y137.803 E.02461
G1 X217.736 Y171.328 E1.80438
G1 X217.737 Y171.976 E.02466
G1 X183.564 Y137.803 E1.83921
G1 X182.917 Y137.804 E.02461
G1 X217.737 Y172.624 E1.87405
G1 X217.738 Y173.272 E.02466
G1 X182.271 Y137.805 E1.90889
G1 X181.624 Y137.805 E.02461
G1 X197.031 Y153.212 E.82921
G1 X195.671 Y152.499 E.05845
G1 X180.977 Y137.806 E.7908
G1 X180.331 Y137.807 E.02461
G1 X194.518 Y151.994 E.76358
G2 X193.476 Y151.599 I-5.825 J13.797 E.04243
G1 X179.684 Y137.807 E.74228
G1 X179.038 Y137.808 E.02461
G1 X192.511 Y151.282 E.72517
G2 X191.615 Y151.033 I-2.199 J6.179 E.03543
G1 X178.391 Y137.809 E.71173
G1 X177.744 Y137.809 E.02461
G1 X190.75 Y150.815 E.69996
G2 X189.935 Y150.647 I-1.729 J6.347 E.03167
G1 X177.098 Y137.81 E.69092
G1 X176.451 Y137.811 E.02461
M73 P0 R1106
G1 X189.14 Y150.5 E.68294
G2 X188.377 Y150.383 I-3.7 J21.718 E.0294
G1 X175.805 Y137.811 E.67664
G1 X175.158 Y137.812 E.02461
G1 X187.643 Y150.297 E.67195
G1 X186.909 Y150.211 E.02811
G1 X174.511 Y137.813 E.66726
G1 X173.865 Y137.813 E.02461
G1 X186.196 Y150.145 E.66369
G2 X185.498 Y150.094 I-2.849 J34.386 E.02663
G1 X173.218 Y137.814 E.66093
G1 X172.572 Y137.815 E.02461
G1 X184.804 Y150.047 E.65836
G2 X184.116 Y150.007 I-.995 J11.063 E.02622
G1 X171.925 Y137.815 E.65615
G1 X171.278 Y137.816 E.02461
G1 X183.444 Y149.982 E.65479
G1 X182.772 Y149.957 E.02559
G1 X170.632 Y137.817 E.65343
G1 X169.985 Y137.817 E.02461
G1 X182.101 Y149.933 E.65206
G1 X181.429 Y149.908 E.02559
G1 X169.339 Y137.818 E.6507
G1 X168.692 Y137.819 E.02461
G1 X180.761 Y149.888 E.64959
G1 X180.1 Y149.874 E.02517
G1 X168.045 Y137.819 E.6488
G1 X167.399 Y137.82 E.02461
G1 X179.439 Y149.86 E.64801
G1 X178.778 Y149.846 E.02517
G1 X166.752 Y137.821 E.64722
G1 X166.105 Y137.821 E.02461
G1 X178.116 Y149.832 E.64643
G1 X177.455 Y149.818 E.02517
G1 X165.459 Y137.822 E.64564
G1 X164.812 Y137.823 E.02461
G1 X176.794 Y149.804 E.64486
G1 X176.133 Y149.79 E.02517
G1 X164.166 Y137.823 E.64407
G1 X163.519 Y137.824 E.02461
G1 X175.471 Y149.776 E.64328
G1 X174.81 Y149.762 E.02517
G1 X162.872 Y137.825 E.64249
G1 X162.226 Y137.825 E.02461
G1 X174.149 Y149.748 E.6417
G1 X173.488 Y149.734 E.02517
G1 X161.579 Y137.826 E.64091
G1 X160.933 Y137.827 E.02461
G1 X172.826 Y149.72 E.64013
G1 X172.165 Y149.706 E.02517
G1 X160.286 Y137.827 E.63934
G1 X159.639 Y137.828 E.02461
G1 X171.504 Y149.692 E.63855
G1 X170.843 Y149.678 E.02517
G1 X158.993 Y137.829 E.63776
G1 X158.346 Y137.829 E.02461
G1 X170.181 Y149.664 E.63697
G1 X169.52 Y149.65 E.02517
G1 X157.7 Y137.83 E.63618
G1 X157.053 Y137.831 E.02461
G1 X168.859 Y149.636 E.6354
G1 X168.198 Y149.622 E.02517
G1 X156.406 Y137.831 E.63461
G1 X155.76 Y137.832 E.02461
G1 X167.536 Y149.608 E.63382
G1 X166.875 Y149.594 E.02517
G1 X155.113 Y137.833 E.63303
G1 X154.467 Y137.833 E.02461
G1 X166.214 Y149.58 E.63224
G1 X165.556 Y149.57 E.02503
G1 X153.82 Y137.834 E.63165
G1 X153.173 Y137.835 E.02461
G1 X164.899 Y149.56 E.63106
G1 X164.241 Y149.549 E.02503
G1 X152.527 Y137.835 E.63046
G1 X151.88 Y137.836 E.02461
G1 X163.583 Y149.539 E.62987
G1 X162.926 Y149.529 E.02503
G1 X151.234 Y137.837 E.62928
G1 X150.587 Y137.837 E.02461
G1 X162.268 Y149.518 E.62869
G1 X161.61 Y149.508 E.02503
G1 X149.94 Y137.838 E.6281
G1 X149.294 Y137.839 E.02461
G1 X160.953 Y149.498 E.6275
G1 X160.295 Y149.487 E.02503
G1 X148.647 Y137.839 E.62691
G1 X148.001 Y137.84 E.02461
G1 X159.64 Y149.48 E.62647
G1 X158.986 Y149.473 E.02489
G1 X147.354 Y137.841 E.62607
G1 X146.707 Y137.841 E.02461
G1 X158.332 Y149.466 E.62567
G1 X157.678 Y149.459 E.02489
G1 X146.061 Y137.842 E.62527
G1 X145.414 Y137.843 E.02461
G1 X157.024 Y149.453 E.62487
G1 X156.37 Y149.446 E.02489
G1 X144.767 Y137.843 E.62447
G1 X144.121 Y137.844 E.02461
G1 X155.716 Y149.439 E.62406
G1 X155.062 Y149.432 E.02489
G1 X143.474 Y137.845 E.62366
G1 X142.828 Y137.845 E.02461
G1 X154.408 Y149.425 E.62326
G1 X153.754 Y149.419 E.02489
G1 X142.181 Y137.846 E.62286
G1 X141.534 Y137.847 E.02461
G1 X153.1 Y149.412 E.62246
G1 X152.446 Y149.405 E.02489
G1 X140.888 Y137.847 E.62206
G1 X140.241 Y137.848 E.02461
G1 X151.792 Y149.398 E.62166
G1 X151.138 Y149.392 E.02489
G1 X139.595 Y137.849 E.62126
G1 X138.948 Y137.849 E.02461
G1 X150.484 Y149.385 E.62085
G1 X149.83 Y149.378 E.02489
G1 X138.301 Y137.85 E.62045
G1 X137.655 Y137.85 E.02461
G1 X149.175 Y149.371 E.62005
G1 X148.521 Y149.364 E.02489
G1 X137.008 Y137.851 E.61965
G1 X136.362 Y137.852 E.02461
G1 X147.867 Y149.358 E.61925
G1 X147.213 Y149.351 E.02489
G1 X135.715 Y137.852 E.61885
G1 X135.068 Y137.853 E.02461
G1 X146.562 Y149.347 E.61859
G1 X145.913 Y149.345 E.0247
G1 X134.422 Y137.854 E.61846
G1 X133.775 Y137.854 E.02461
G1 X145.264 Y149.343 E.61832
G1 X144.615 Y149.341 E.0247
G1 X133.129 Y137.855 E.61819
G1 X132.482 Y137.856 E.02461
G1 X143.965 Y149.339 E.61805
G1 X143.316 Y149.337 E.0247
G1 X131.835 Y137.856 E.61792
G1 X131.189 Y137.857 E.02461
G1 X142.667 Y149.336 E.61778
G1 X142.018 Y149.334 E.0247
G1 X130.542 Y137.858 E.61764
G1 X129.896 Y137.858 E.02461
G1 X141.369 Y149.332 E.61751
G1 X140.72 Y149.33 E.0247
G1 X129.249 Y137.859 E.61737
G1 X128.602 Y137.86 E.02461
G1 X140.071 Y149.328 E.61724
G1 X139.422 Y149.326 E.0247
G1 X127.956 Y137.86 E.6171
G1 X127.309 Y137.861 E.02461
G1 X138.772 Y149.324 E.61697
G1 X138.123 Y149.323 E.0247
G1 X126.662 Y137.862 E.61683
G1 X126.016 Y137.862 E.02461
G1 X137.474 Y149.321 E.6167
G1 X136.825 Y149.319 E.0247
G1 X125.369 Y137.863 E.61656
G1 X124.723 Y137.864 E.02461
G1 X136.176 Y149.317 E.61643
G1 X135.527 Y149.315 E.0247
G1 X124.076 Y137.864 E.61629
G1 X123.429 Y137.865 E.02461
G1 X134.878 Y149.313 E.61615
G1 X134.229 Y149.312 E.0247
G1 X122.783 Y137.866 E.61602
G1 X122.136 Y137.866 E.02461
G1 X133.579 Y149.31 E.61588
G1 X132.93 Y149.308 E.0247
G1 X121.49 Y137.867 E.61575
G1 X120.843 Y137.868 E.02461
G1 X132.281 Y149.306 E.61561
G2 X131.636 Y149.308 I-.15 J45.549 E.02454
G1 X120.196 Y137.868 E.61571
G1 X119.55 Y137.869 E.02461
G1 X130.992 Y149.311 E.61582
G1 X130.347 Y149.314 E.02453
G1 X118.903 Y137.87 E.61593
G1 X118.257 Y137.87 E.02461
G1 X129.703 Y149.317 E.61604
G1 X129.058 Y149.319 E.02453
G1 X117.61 Y137.871 E.61616
G1 X116.963 Y137.872 E.02461
G1 X128.414 Y149.322 E.61627
G1 X127.769 Y149.325 E.02453
G1 X116.317 Y137.872 E.61638
G1 X115.67 Y137.873 E.02461
G1 X127.125 Y149.328 E.61649
G1 X126.48 Y149.33 E.02453
G1 X115.024 Y137.874 E.6166
G1 X114.377 Y137.874 E.02461
G1 X125.836 Y149.333 E.61672
G1 X125.193 Y149.337 E.02447
G1 X113.73 Y137.875 E.61691
G1 X113.084 Y137.876 E.02461
G1 X124.55 Y149.342 E.61711
G1 X123.907 Y149.346 E.02447
G1 X112.437 Y137.876 E.61731
G1 X111.791 Y137.877 E.02461
G1 X123.264 Y149.35 E.61751
G1 X122.621 Y149.355 E.02447
G1 X111.144 Y137.878 E.61771
G1 X110.497 Y137.878 E.02461
G1 X121.978 Y149.359 E.6179
G1 X121.335 Y149.364 E.02447
G1 X109.851 Y137.879 E.6181
G1 X109.204 Y137.88 E.02461
G1 X120.692 Y149.368 E.6183
G1 X120.049 Y149.372 E.02447
G1 X108.557 Y137.88 E.6185
G1 X107.911 Y137.881 E.02461
G1 X119.406 Y149.377 E.6187
G1 X118.763 Y149.381 E.02447
G1 X107.264 Y137.882 E.6189
G1 X106.618 Y137.882 E.02461
G1 X118.121 Y149.385 E.61909
G1 X117.478 Y149.39 E.02447
G1 X105.971 Y137.883 E.61929
G1 X105.324 Y137.884 E.02461
G1 X116.835 Y149.394 E.61949
G1 X116.192 Y149.398 E.02447
G1 X104.678 Y137.884 E.61969
G1 X104.031 Y137.885 E.02461
G1 X115.55 Y149.404 E.61995
G1 X114.912 Y149.413 E.0243
G1 X103.385 Y137.886 E.62039
G1 X102.738 Y137.886 E.02461
G1 X114.273 Y149.421 E.62083
G1 X113.635 Y149.43 E.0243
G1 X102.091 Y137.887 E.62126
G1 X101.445 Y137.888 E.02461
G1 X112.996 Y149.439 E.6217
G1 X112.358 Y149.448 E.0243
G1 X100.798 Y137.888 E.62214
G1 X100.152 Y137.889 E.02461
G1 X111.719 Y149.457 E.62257
G1 X111.081 Y149.465 E.0243
M73 P0 R1105
G1 X99.505 Y137.89 E.62301
G1 X98.858 Y137.89 E.02461
G1 X110.442 Y149.474 E.62345
G1 X109.804 Y149.483 E.0243
G1 X98.212 Y137.891 E.62388
G1 X97.565 Y137.892 E.02461
G1 X109.165 Y149.492 E.62432
G1 X108.527 Y149.5 E.0243
G1 X96.919 Y137.892 E.62476
G1 X96.272 Y137.893 E.02461
G1 X107.888 Y149.509 E.62519
G1 X107.25 Y149.518 E.0243
G1 X95.625 Y137.894 E.62563
G1 X94.979 Y137.894 E.02461
G1 X106.611 Y149.527 E.62607
G1 X105.973 Y149.536 E.0243
G1 X94.332 Y137.895 E.6265
G1 X93.686 Y137.896 E.02461
G1 X105.334 Y149.544 E.62694
G1 X104.696 Y149.553 E.0243
G1 X93.039 Y137.896 E.62738
G1 X92.392 Y137.897 E.02461
G1 X104.058 Y149.563 E.62786
G1 X103.422 Y149.574 E.02421
G1 X91.746 Y137.898 E.62843
G1 X91.099 Y137.898 E.02461
G1 X102.786 Y149.585 E.629
G1 X102.15 Y149.596 E.02421
G1 X90.452 Y137.899 E.62956
G1 X89.806 Y137.9 E.02461
G1 X101.514 Y149.608 E.63013
G1 X100.878 Y149.619 E.02421
G1 X89.159 Y137.9 E.6307
G1 X88.513 Y137.901 E.02461
G1 X100.242 Y149.63 E.63127
G1 X99.606 Y149.641 E.02421
G1 X87.866 Y137.902 E.63183
G1 X87.219 Y137.902 E.02461
G1 X98.97 Y149.652 E.6324
G1 X98.334 Y149.664 E.02421
G1 X86.573 Y137.903 E.63297
G1 X85.926 Y137.904 E.02461
G1 X97.701 Y149.678 E.63373
G1 X97.069 Y149.694 E.02405
G1 X85.28 Y137.904 E.63452
G1 X84.633 Y137.905 E.02461
G1 X96.437 Y149.709 E.63532
G1 X95.805 Y149.725 E.02405
G1 X83.986 Y137.906 E.63611
G1 X83.34 Y137.906 E.02461
G1 X95.174 Y149.74 E.6369
G1 X94.542 Y149.756 E.02405
G1 X82.693 Y137.907 E.6377
G1 X82.047 Y137.908 E.02461
G1 X93.91 Y149.771 E.63849
G1 X93.278 Y149.786 E.02405
G1 X81.4 Y137.908 E.63929
G1 X80.753 Y137.909 E.02461
G1 X92.646 Y149.802 E.64008
G1 X92.014 Y149.817 E.02405
G1 X80.107 Y137.91 E.64087
G1 X79.46 Y137.91 E.02461
G1 X91.382 Y149.833 E.64167
G1 X90.751 Y149.848 E.02405
G1 X78.814 Y137.911 E.64246
G1 X78.167 Y137.912 E.02461
G1 X90.119 Y149.863 E.64325
G1 X89.487 Y149.879 E.02405
G1 X77.52 Y137.912 E.64405
G1 X76.874 Y137.913 E.02461
G1 X88.855 Y149.894 E.64484
G1 X88.223 Y149.91 E.02405
G1 X76.227 Y137.914 E.64563
G1 X75.581 Y137.914 E.02461
G1 X87.591 Y149.925 E.64643
G1 X86.959 Y149.94 E.02405
G1 X74.934 Y137.915 E.64722
G1 X74.287 Y137.916 E.02461
G1 X86.328 Y149.956 E.64802
G1 X85.696 Y149.971 E.02405
G1 X73.641 Y137.916 E.64881
G1 X72.994 Y137.917 E.02461
G1 X85.064 Y149.987 E.6496
G1 X84.432 Y150.002 E.02405
G1 X72.348 Y137.918 E.6504
G1 X71.701 Y137.918 E.02461
G1 X83.8 Y150.018 E.65119
G1 X83.168 Y150.033 E.02405
G1 X71.054 Y137.919 E.65198
G1 X70.408 Y137.92 E.02461
G1 X82.539 Y150.05 E.65289
G1 X81.924 Y150.083 E.02343
G1 X69.761 Y137.92 E.6546
G1 X69.114 Y137.921 E.02461
G1 X81.309 Y150.115 E.65631
G1 X80.694 Y150.148 E.02343
G1 X68.468 Y137.922 E.65802
G1 X67.821 Y137.922 E.02461
G1 X80.079 Y150.18 E.65973
G2 X79.471 Y150.219 I.14 J6.902 E.0232
G1 X67.175 Y137.923 E.66181
G1 X66.528 Y137.924 E.02461
G1 X78.881 Y150.277 E.66485
G1 X78.291 Y150.334 E.02256
G1 X65.881 Y137.924 E.6679
G1 X65.235 Y137.925 E.02461
G1 X77.708 Y150.398 E.67133
G1 X77.139 Y150.476 E.02188
G1 X64.588 Y137.926 E.67547
G1 X63.942 Y137.926 E.02461
G1 X76.57 Y150.554 E.67965
G1 X76.026 Y150.658 E.02105
G1 X63.295 Y137.927 E.6852
G1 X62.648 Y137.928 E.02461
G1 X75.483 Y150.762 E.69075
G1 X74.939 Y150.866 E.02106
G1 X62.002 Y137.928 E.69631
G1 X61.355 Y137.929 E.02461
G1 X74.413 Y150.986 E.70277
G1 X73.899 Y151.12 E.0202
G1 X60.709 Y137.93 E.70992
G1 X60.062 Y137.93 E.02461
G1 X73.385 Y151.254 E.71707
G2 X72.878 Y151.393 I.79 J3.858 E.02005
G1 X59.415 Y137.931 E.72457
G1 X58.769 Y137.932 E.02461
G1 X72.392 Y151.555 E.73323
G1 X71.907 Y151.717 E.01948
G1 X58.139 Y137.949 E.74099
G2 X57.524 Y137.982 I-.113 J3.65 E.02345
G1 X71.427 Y151.885 E.74828
G2 X70.964 Y152.069 I1.854 J5.338 E.01897
G1 X56.95 Y138.055 E.75425
G2 X56.398 Y138.149 I.276 J3.279 E.02137
G1 X70.511 Y152.263 E.75961
G1 X70.058 Y152.457 E.01876
G1 X55.865 Y138.264 E.76388
G2 X55.362 Y138.409 I.595 J3.022 E.01994
G1 X69.617 Y152.663 E.76721
G2 X69.195 Y152.889 I2.179 J4.593 E.01821
G1 X54.867 Y138.56 E.77115
G1 X54.405 Y138.746 E.01894
G1 X68.775 Y153.116 E.77338
G1 X68.354 Y153.343 E.01818
G1 X53.948 Y138.936 E.77537
G1 X53.517 Y139.153 E.01834
G1 X67.95 Y153.585 E.77675
G1 X67.557 Y153.839 E.01781
G1 X53.094 Y139.377 E.77839
G1 X52.693 Y139.623 E.01791
G1 X67.164 Y154.094 E.77882
G2 X66.776 Y154.354 I1.7 J2.948 E.01776
G1 X52.3 Y139.878 E.77912
G1 X51.927 Y140.152 E.01762
G1 X66.406 Y154.631 E.77927
G1 X66.036 Y154.908 E.0176
G1 X51.564 Y140.435 E.77893
G1 X51.218 Y140.737 E.01746
G1 X65.686 Y155.205 E.77869
G1 X65.34 Y155.506 E.01746
G1 X50.882 Y141.049 E.77809
G1 X50.564 Y141.378 E.01742
G1 X64.993 Y155.806 E.77657
G2 X64.664 Y156.125 I1.683 J2.071 E.01744
G1 X50.256 Y141.717 E.77541
G1 X49.965 Y142.073 E.0175
G1 X64.345 Y156.453 E.77394
G1 X64.026 Y156.781 E.01742
G1 X49.686 Y142.442 E.77177
G1 X49.422 Y142.825 E.01771
G1 X63.715 Y157.118 E.76929
G2 X63.423 Y157.473 I6.076 J5.299 E.0175
G1 X49.173 Y143.223 E.76694
G1 X48.937 Y143.634 E.01804
G1 X63.133 Y157.83 E.76403
G2 X62.858 Y158.203 I2.393 J2.052 E.01763
G1 X48.721 Y144.066 E.76086
G1 X48.514 Y144.506 E.01851
G1 X62.592 Y158.584 E.75769
G1 X62.326 Y158.965 E.01769
G1 X48.335 Y144.974 E.75302
G2 X48.164 Y145.451 I2.831 J1.282 E.01929
G1 X62.08 Y159.366 E.74895
G1 X61.84 Y159.774 E.01799
G1 X48.021 Y145.955 E.74373
G2 X47.897 Y146.478 I3.15 J1.026 E.02047
G1 X61.614 Y160.195 E.73824
G1 X61.394 Y160.622 E.0183
G1 X47.79 Y147.018 E.73217
G2 X47.721 Y147.597 I3.526 J.713 E.02219
G1 X61.189 Y161.065 E.72484
G2 X60.994 Y161.516 I3.111 J1.614 E.01875
G1 X47.675 Y148.198 E.71679
G2 X47.657 Y148.827 I8.396 J.567 E.02393
G1 X60.816 Y161.986 E.70828
G1 X60.639 Y162.457 E.01912
G1 X47.657 Y149.475 E.69871
G1 X47.658 Y150.122 E.02466
G1 X60.487 Y162.951 E.69046
G1 X60.339 Y163.451 E.01983
G1 X47.659 Y150.77 E.68248
G1 X47.659 Y151.418 E.02466
G1 X60.205 Y163.964 E.67521
G2 X60.094 Y164.501 I5.628 J1.435 E.02087
G1 X47.66 Y152.066 E.66924
; --- Ausschnitt erster Düsenwechsel ---
; filament end gcode 

======== X2D filament_change gcode ==========
;===== 2026/05/15 =====

M620 S1A B H-1
;M204 S9000


;nozzle_change_gcode

G1 Z3.2 F1200

M400
M106 P1 S0




M620.10 A0 F89.8017 L0 H0.4 T250 P220 S1



M620.10 A1 F149.669 L0 H0.4 T250 P240 S1


M620.15 C240


M620.11 P0 L0 I0 B-1 E0



M620.11 K1 I0 B-1 R0 F200


M620.22 I1 P1    ; enable remote extruder runout auto purge.

T1 H-1
M73 E207

;deretract


;VG1 E4 F200
;VG1 E4 F100



; VFLUSH_START

;VG1 E0 F89

SYNC T0
; VFLUSH_END

M1002 set_filament_type:PVA

M400
M83

M620.10 R2
M628 S0
;VM109 S240
M629
M400

;prime_tower_interface

;prime_tower_interface

M983.3 F2.5 A0.4 R2

M400

G1 Z3.2 F3000




M621 S1A B
; --- Ausschnitt Layer 2 ---
; CHANGE_LAYER
; Z_HEIGHT: 0.4
; LAYER_HEIGHT: 0.2
; WIPE_START
G1 F3000
G1 X46.717 Y88.504 E-1.12489
G1 X46.662 Y87.69 E-.77511
; WIPE_END
G1 E-.1 F1200
; stop printing object, unique label id: 341
M625
;======== X2D layer_change gcode ==========
;===== 2026/05/15 =====





    ;updata chamber autocooling in Xth layer
    
        
            M142 P1 R30 S40 U0.7 V1.0 O45; set PLA/TPU ND0.4 chamber autocooling
        
    

;not reset fan



; update layer progress
M73 L2
M991 S0 P1 ;notify layer change

M106 S255
; open powerlost recovery
M1003 S1
; OBJECT_ID: 330
; start printing object, unique label id: 330
M624 AQAAAAAAAAA=
M204 S10000
G17
G3 Z.6 I-.516 J1.102 P1  F60000
G1 X202.53 Y160.701 Z.6
G1 Z.4
G1 E2 F1200
; LINE_WIDTH: 0.42
G1 F4773.528
M204 S1000
G1 X202.521 Y160.684 E.00057
G1 X202.07 Y159.894 E.02854
G1 X201.566 Y159.127 E.02878
G1 X201.218 Y158.655 E.0184
G1 X200.564 Y157.861 E.03224
G1 X199.861 Y157.115 E.03213
G1 X199.55 Y156.826 E.01332
G1 X199.754 Y157.26 E.01503
G1 X199.764 Y157.39 E.00409
G1 X200.057 Y157.741 E.01434
G1 X200.1 Y157.796 E.00219
G1 X200.454 Y158.279 E.01877
G1 X201.003 Y159.001 E.02846
G1 X201.226 Y159.831 E.02695
G1 X201.205 Y159.995 E.00517
G1 X201.227 Y160.037 E.00148
G1 X201.525 Y160.643 E.02116
G1 X201.628 Y160.85 E.00726
G1 X201.638 Y160.869 E.00067
G1 X202.614 Y160.869 E.03062
G1 X202.792 Y161.223 E.01243
G1 X203.118 Y161.961 E.02529
G1 X203.489 Y162.977 E.03392
G1 X203.668 Y163.572 E.01946
G1 X203.845 Y164.262 E.02235
G1 X204.011 Y165.058 E.02549
G1 X204.042 Y165.246 E.00597
G1 X202.724 Y165.246 E.04133
G1 X202.694 Y165.301 E.00196
G1 X202.714 Y165.426 E.00397
G1 X202.817 Y166.065 E.02029
G1 X202.825 Y166.123 E.00183
G1 X202.953 Y167.326 E.03795
G1 X202.957 Y167.373 E.00148
G1 X203.036 Y168.617 E.03908
G1 X203.038 Y168.661 E.00138
G1 X203.06 Y169.623 E.03016
G1 X204.413 Y169.623 E.04242
G1 X204.414 Y169.645 E.0007
G1 X204.438 Y171.259 E.05059
G1 X204.461 Y174 E.08596
G1 X201.79 Y174 E.08374
G1 X201.796 Y178.377 E.13724
G1 X204.49 Y178.377 E.08446
G1 X204.505 Y182.68 E.13489
G1 X204.504 Y182.754 E.00235
G1 X201.802 Y182.754 E.08475
G1 X201.807 Y187.131 E.13724
G1 X204.498 Y187.131 E.08437
G1 X204.497 Y188.387 E.03935
G1 X204.478 Y191.509 E.09789
G1 X201.813 Y191.509 E.08354
G1 X201.816 Y193.959 E.07684
G1 X201.974 Y194.066 E.00596
G1 X202.142 Y194.207 E.00688
G1 X202.766 Y194.847 E.02803
G1 X203.09 Y195.667 E.02765
G1 X203.085 Y195.886 E.00686
G1 X204.435 Y195.886 E.04233
G1 X204.366 Y197.624 E.05454
G1 X204.293 Y198.544 E.02896
G1 X204.185 Y199.458 E.02885
G1 X204.053 Y200.263 E.02555
G1 X202.835 Y200.263 E.0382
G1 X202.838 Y200.269 E.00022
G1 X202.932 Y201.125 E.02701
G1 X202.734 Y201.817 E.02257
G1 X202.711 Y201.887 E.00231
G1 X202.566 Y202.29 E.01341
G1 X202.313 Y203.027 E.02444
G1 X202.287 Y203.096 E.0023
G1 X201.944 Y203.913 E.0278
G1 X201.825 Y204.207 E.00996
G1 X201.791 Y204.281 E.00254
G1 X201.615 Y204.637 E.01244
G1 X201.614 Y204.64 E.00011
G1 X202.586 Y204.64 E.03047
G1 X202.37 Y205.044 E.01436
G1 X202.023 Y205.627 E.02127
G1 X201.646 Y206.196 E.02141
G1 X201.169 Y206.842 E.0252
G1 X200.661 Y207.457 E.025
G1 X200.125 Y208.043 E.02489
G1 X199.594 Y208.567 E.0234
G1 X199.8 Y208.135 E.015
G1 X199.811 Y207.996 E.00439
G1 X200.103 Y207.64 E.01443
G1 X200.139 Y207.592 E.00189
G1 X200.305 Y207.367 E.00877
G1 X200.476 Y207.132 E.00911
G1 X200.688 Y206.851 E.01102
G1 X201.039 Y206.403 E.01784
G1 X201.272 Y205.559 E.02746
G1 X201.249 Y205.381 E.00564
G1 X201.306 Y205.265 E.00406
G1 X201.53 Y204.809 E.01593
; OBJECT_ID: 341
; WIPE_START
G1 X201.306 Y205.265 E-.48254
G1 X201.249 Y205.381 E-.12288
G1 X201.272 Y205.559 E-.17075
G1 X201.039 Y206.403 E-.83197
G1 X200.849 Y206.645 E-.29186
; WIPE_END
G1 E-.1 F1200
; stop printing object, unique label id: 330
M625
; start printing object, unique label id: 341
M624 AgAAAAAAAAA=
M204 S10000
G1 X201.023 Y199.015 Z.8 F60000
G1 X203.418 Y94.162 Z.8
G1 Z.4
G1 E2 F1200
G1 F4773.528
M204 S1000
G1 X203.193 Y94.618 E.01593
G1 X203.136 Y94.734 E.00406
G1 X203.159 Y94.912 E.00564
G1 X202.926 Y95.756 E.02746
G1 X202.575 Y96.204 E.01784
G1 X202.363 Y96.485 E.01102
G1 X202.192 Y96.72 E.00911
G1 X202.027 Y96.946 E.00877
G1 X201.99 Y96.993 E.00189
G1 X201.698 Y97.349 E.01443
G1 X201.687 Y97.488 E.00439
G1 X201.481 Y97.92 E.015
G1 X202.012 Y97.396 E.0234
G1 X202.549 Y96.811 E.02489
G1 X203.056 Y96.196 E.025
G1 X203.534 Y95.549 E.0252
G1 X203.911 Y94.98 E.02141
G1 X204.258 Y94.397 E.02127
G1 X204.473 Y93.993 E.01436
G1 X203.501 Y93.993 E.03047
G1 X203.503 Y93.99 E.00011
G1 X203.679 Y93.634 E.01244
G1 X203.712 Y93.56 E.00254
G1 X203.832 Y93.266 E.00996
G1 X204.175 Y92.449 E.0278
G1 X204.201 Y92.38 E.0023
G1 X204.454 Y91.643 E.02444
G1 X204.599 Y91.241 E.01341
G1 X204.622 Y91.17 E.00231
G1 X204.82 Y90.478 E.02257
G1 X204.726 Y89.622 E.02701
G1 X204.722 Y89.616 E.00022
G1 X205.941 Y89.616 E.0382
G1 X206.072 Y88.812 E.02555
G1 X206.18 Y87.898 E.02885
G1 X206.253 Y86.977 E.02896
G1 X206.323 Y85.239 E.05454
G1 X204.972 Y85.239 E.04233
G1 X204.977 Y85.02 E.00686
G1 X204.654 Y84.2 E.02765
G1 X204.029 Y83.56 E.02803
G1 X203.861 Y83.419 E.00688
G1 X203.704 Y83.312 E.00596
G1 X203.701 Y80.862 E.07684
G1 X206.365 Y80.862 E.08354
G1 X206.384 Y77.74 E.09789
G1 X206.386 Y76.485 E.03935
G1 X203.695 Y76.485 E.08437
G1 X203.689 Y72.108 E.13724
G1 X206.392 Y72.108 E.08475
G1 X206.392 Y72.033 E.00235
G1 X206.377 Y67.73 E.13489
G1 X203.683 Y67.73 E.08446
G1 X203.678 Y63.353 E.13724
G1 X206.348 Y63.353 E.08374
G1 X206.326 Y60.612 E.08596
G1 X206.302 Y58.999 E.05059
G1 X206.301 Y58.976 E.0007
G1 X204.948 Y58.976 E.04242
G1 X204.926 Y58.015 E.03016
G1 X204.924 Y57.971 E.00138
G1 X204.845 Y56.727 E.03908
G1 X204.841 Y56.68 E.00148
G1 X204.712 Y55.476 E.03795
G1 X204.705 Y55.418 E.00183
G1 X204.602 Y54.779 E.02029
G1 X204.581 Y54.654 E.00397
G1 X204.611 Y54.599 E.00196
G1 X205.929 Y54.599 E.04133
G1 X205.899 Y54.411 E.00597
G1 X205.732 Y53.615 E.02549
G1 X205.556 Y52.925 E.02235
G1 X205.377 Y52.33 E.01946
G1 X205.006 Y51.314 E.03392
G1 X204.68 Y50.577 E.02529
G1 X204.502 Y50.222 E.01243
G1 X203.525 Y50.222 E.03062
G1 X203.516 Y50.203 E.00067
G1 X203.412 Y49.996 E.00726
G1 X203.115 Y49.39 E.02116
G1 X203.093 Y49.348 E.00148
G1 X203.113 Y49.185 E.00517
G1 X202.891 Y48.354 E.02695
G1 X202.342 Y47.632 E.02846
G1 X201.988 Y47.149 E.01877
M73 P1 R1092
G1 X201.945 Y47.094 E.00219
G1 X201.651 Y46.743 E.01434
G1 X201.641 Y46.613 E.00409
G1 X201.438 Y46.179 E.01503
G1 X201.748 Y46.468 E.01332
G1 X202.451 Y47.214 E.03213
G1 X203.105 Y48.008 E.03224
G1 X203.453 Y48.48 E.0184
G1 X203.958 Y49.247 E.02878
G1 X204.409 Y50.038 E.02854
G1 X204.417 Y50.054 E.00057
; WIPE_START
G1 F5400
G1 X204.409 Y50.038 E-.01719
G1 X203.958 Y49.247 E-.86485
G1 X203.453 Y48.48 E-.87197
G1 X203.362 Y48.357 E-.14599
; WIPE_END
G1 E-.1 F1200
; stop printing object, unique label id: 341
M625
; filament end gcode 

M204 S10000
G17
G3 Z.8 I1.217 J0 P1  F60000
======== X2D filament_change gcode ==========
;===== 2026/05/15 =====

M620 S0A B H-1
;M204 S9000

G17
G2 Z0.8 I0.86 J0.86 P1 F10000 ; spiral lift a little from second lift


;nozzle_change_gcode

G1 Z3.4 F1200

M400
M106 P1 S0


; get travel path for change filament
;M620.1 X54 Y0 F21000 P0
;M620.1 X54 Y0 F21000 P1
;M620.1 X54 Y245 F21000 P2



M620.10 A0 F149.669 L0 H0.4 T250 P240 S1



M620.10 A1 F89.8017 L0 H0.4 T250 P220 S1


M620.15 C220


M620.11 P0 L0 I1 B1 E0



M620.11 K1 I1 B1 R0 F200


M620.22 I0 P1    ; enable remote extruder runout auto purge.

T0 H-1
M73 E206
M400
M104 T0 S25 N0 ;Multi extruder pre cooling

;deretract



; VFLUSH_START

;VG1 E0 F89

SYNC T0
; VFLUSH_END

M1002 set_filament_type:TPU

M400
M83

M620.10 R2
M628 S0
;VM109 S220
M629
M400

;prime_tower_interface

;prime_tower_interface

M983.3 F1.5 A0.4 R2

M400

G1 Z3.4 F3000




M621 S0A B

M622.1 S0 ;for prev version, default skip
M1002 judge_flag powerloss_resume_flag
M622 J1
M983.3 F1.5 A0.4 R2
M400
G1 Z3.4
M1002 set_flag powerloss_resume_flag=0
M623

M620.6 I0 H-1 W1 ;enable ams air printing detect


M1015.3 S1 H0.4;enable tpu clog detect



M1015.4 S0 K0 H0.4 ;disable E air printing detect



M204 S10000


G1 Y256 F18000




    
        
            M142 P1 R30 S40 U0.7 V1.0 O45; set PLA/TPU ND0.4 chamber autocooling
        
    


M106 S255
M104 S220 ; set nozzle temperature
; filament start gcode
; OBJECT_ID: 330
; start printing object, unique label id: 330
M624 AQAAAAAAAAA=
G1 X203.856 Y161.678 F60000
G1 Z.4
G1 E2 F1800
; FEATURE: Inner wall
; LINE_WIDTH: 0.45
G1 F2653.043
G1 X203.842 Y161.669 E.00056
G2 X202.745 Y159.48 I-15.144 J6.218 E.08297
G2 X197.79 Y154.414 I-14.263 J8.993 E.24167
G2 X191.478 Y151.63 I-11.729 J18.047 E.23453
G2 X186.645 Y150.809 I-7.608 J30.156 E.16611
G2 X181.024 Y150.52 I-7.79 J96.758 E.19052
G2 X156.849 Y150.065 I-48.655 J1941.142 E.81847
G2 X121.992 Y149.978 I-21.968 J1838.153 E1.17988
G1 X120.741 Y149.984 E.04234
G2 X82.584 Y150.674 I12.715 J1758.084 E1.2918
G2 X76.665 Y151.173 I1.119 J48.656 E.20119
G2 X70.333 Y153.016 I3.715 J24.564 E.22389
G2 X63.973 Y157.779 I7.442 J16.567 E.27115
G2 X60.77 Y164.294 I11.95 J9.92 E.24804
G2 X60.284 Y167.844 I24.347 J5.14 E.12138
G2 X60.187 Y171.399 I58.604 J3.382 E.12041
G2 X60.231 Y195.75 I1216.723 J9.936 E.82425
G2 X60.628 Y200.484 I32.365 J-.325 E.16096
G2 X66.668 Y210.396 I15.478 J-2.635 E.40244
G2 X73.753 Y213.824 I12.261 J-16.306 E.26812
G2 X79.435 Y214.768 I8.067 J-30.994 E.19522
G2 X84.414 Y214.99 I7.709 J-116.875 E.1687
G2 X181.092 Y214.892 I46.47 J-1839.95 E3.27281
G2 X187.554 Y214.501 I-1.528 J-78.805 E.2192
G2 X194.529 Y212.742 I-2.729 J-25.53 E.24429
G2 X201.258 Y207.977 I-6.989 J-17.003 E.28149
G2 X204.813 Y200.514 I-11.666 J-10.137 E.28326
G2 X205.155 Y197.671 I-25.578 J-4.519 E.09698
G2 X205.253 Y194.109 I-67.376 J-3.621 E.12061
G2 X205.205 Y169.626 I-1197.856 J-9.889 E.82875
G2 X204.943 Y165.865 I-36.418 J.641 E.12766
G2 X204.235 Y162.729 I-16.245 J2.022 E.10899
G1 X203.877 Y161.734 E.0358
M204 S250
G1 X203.478 Y161.816 F60000
; FEATURE: Outer wall
; LINE_WIDTH: 0.42
G1 F2864.117
M204 S5000
G2 X202.41 Y159.685 I-14.777 J6.07 E.07481
G2 X197.573 Y154.74 I-13.922 J8.782 E.21853
G2 X191.377 Y152.009 I-11.513 J17.723 E.2132
G2 X186.607 Y151.199 I-7.509 J29.783 E.15188
G2 X181.014 Y150.912 I-7.754 J96.405 E.17561
G2 X121.994 Y150.371 I-46.845 J1889.747 E1.8507
G1 X120.744 Y150.376 E.03917
G2 X82.599 Y151.066 I12.713 J1757.734 E1.19625
G2 X76.727 Y151.56 I1.105 J48.262 E.18487
G2 X70.496 Y153.373 I3.651 J24.172 E.20408
G2 X64.274 Y158.03 I7.278 J16.208 E.24566
G2 X61.152 Y164.379 I11.651 J9.67 E.22391
G2 X60.675 Y167.869 I23.927 J5.049 E.11054
G2 X60.579 Y171.404 I58.266 J3.359 E.11089
G2 X60.623 Y195.74 I1216.296 J9.932 E.76306
G2 X61.013 Y200.412 I31.999 J-.318 E.14712
G2 X66.906 Y210.085 I15.093 J-2.564 E.36377
G2 X73.857 Y213.446 I12.021 J-15.991 E.24359
G2 X79.465 Y214.377 I7.965 J-30.623 E.1785
G2 X84.423 Y214.598 I7.672 J-116.33 E.15562
G2 X181.08 Y214.5 I46.461 J-1839.537 E3.03097
G2 X187.507 Y214.111 I-1.517 J-78.431 E.20194
G2 X194.376 Y212.381 I-2.684 J-25.151 E.22284
G2 X200.962 Y207.719 I-6.837 J-16.642 E.25515
G2 X204.428 Y200.441 I-11.367 J-9.878 E.25587
G2 X204.764 Y197.648 I-25.137 J-4.44 E.08826
G2 X204.861 Y194.106 I-66.986 J-3.599 E.1111
G2 X204.813 Y169.636 I-1197.772 J-9.886 E.76725
G2 X204.555 Y165.919 I-35.995 J.629 E.11689
G2 X203.501 Y161.872 I-15.854 J1.968 E.1315
; WIPE_START
M204 S10000
G1 X203.153 Y161.053 E-.16897
G1 X202.873 Y160.496 E-.11847
G1 X202.632 Y160.073 E-.09256
; WIPE_END
G1 E-.02 F1800
G1 X195.08 Y161.178 Z.8 F60000
G1 X47.048 Y182.843 Z.8
G1 Z.4
G1 E.4 F1800
; FEATURE: Inner wall
; LINE_WIDTH: 0.45
G1 F2653.043
G1 X47.083 Y216.977 E1.15537
G2 X47.448 Y219.823 I12.755 J-.189 E.09735
G2 X58.618 Y228.375 I11.126 J-2.962 E.51226
G1 X206.914 Y228.223 E5.01966
G2 X210.786 Y227.558 I-.03 J-11.785 E.13361
G2 X218.426 Y216.801 I-3.808 J-10.796 E.47595
G1 X218.356 Y148.535 E2.31076
G2 X207.562 Y137.164 I-11.453 J.063 E.58449
G1 X206.821 Y137.136 E.0251
G1 X58.525 Y137.288 E5.01966
G2 X54.653 Y137.953 I.007 J11.653 E.13361
G2 X47.013 Y148.71 I3.808 J10.796 E.47596
G1 X47.048 Y182.783 E1.15336
M204 S250
G1 X46.656 Y182.844 F60000
; FEATURE: Outer wall
; LINE_WIDTH: 0.42
G1 F2864.117
M204 S5000
G1 X46.691 Y216.985 E1.07048
G2 X47.068 Y219.922 I13.177 J-.2 E.09304
G2 X58.611 Y228.767 I11.505 J-3.06 E.49048
G1 X206.923 Y228.615 E4.65022
G2 X210.917 Y227.928 I-.039 J-12.189 E.12767
G2 X218.818 Y216.808 I-3.94 J-11.166 E.45579
G1 X218.748 Y148.526 E2.14095
G2 X218.58 Y146.562 I-11.707 J.011 E.06189
G2 X207.823 Y136.784 I-11.699 J2.065 E.49046
G1 X207.58 Y136.772 E.00762
G1 X206.828 Y136.744 E.02359
G1 X58.516 Y136.896 E4.65022
G2 X54.522 Y137.583 I.01 J12.021 E.12768
G2 X46.621 Y148.703 I3.94 J11.166 E.4558
G1 X46.656 Y182.784 E1.06859
; WIPE_START
M204 S10000
G1 X46.658 Y184.784 E-.38
; WIPE_END
G1 E-.02 F1800
G1 X50.97 Y178.486 Z.8 F60000
G1 X67.413 Y154.474 Z.8
G1 Z.4
G1 E.4 F1800
; FEATURE: Internal solid infill
; LINE_WIDTH: 0.42
G1 F2864.114
G1 X84.292 Y137.595 E.74842
G1 X84.826 Y137.595 E.01674
G1 X69.231 Y153.189 E.69148
G3 X70.276 Y152.678 I10.84 J20.826 E.03646
G1 X85.359 Y137.594 E.66884
G1 X85.893 Y137.593 E.01674
G1 X71.2 Y152.286 E.6515
G3 X72.052 Y151.968 I4.1 J9.68 E.02849
G1 X86.427 Y137.593 E.63744
G1 X86.961 Y137.592 E.01674
G1 X72.846 Y151.707 E.62588
G3 X73.594 Y151.492 I3.038 J9.162 E.02442
G1 X87.495 Y137.592 E.61637
G1 X88.029 Y137.591 E.01674
G1 X74.312 Y151.308 E.60822
G3 X75.005 Y151.148 I2.677 J10.011 E.02232
G1 X88.562 Y137.591 E.60115
G1 X89.096 Y137.59 E.01674
G1 X75.679 Y151.007 E.59495
G1 X76.325 Y150.894 E.02058
G1 X89.63 Y137.59 E.58995
G1 X90.164 Y137.589 E.01674
G1 X76.959 Y150.794 E.58553
G3 X77.581 Y150.705 I1.386 J7.491 E.01971
G1 X90.698 Y137.589 E.58162
G1 X91.231 Y137.588 E.01674
G1 X78.175 Y150.644 E.57894
G1 X78.769 Y150.583 E.01873
G1 X91.765 Y137.587 E.57626
G1 X92.299 Y137.587 E.01674
G1 X79.363 Y150.522 E.57359
G3 X79.941 Y150.478 I.92 J8.16 E.01818
G1 X92.833 Y137.586 E.57164
G1 X93.367 Y137.586 E.01674
G1 X80.513 Y150.44 E.56996
G3 X81.078 Y150.408 I.997 J12.713 E.01774
G1 X93.901 Y137.585 E.56858
G1 X94.434 Y137.585 E.01674
G1 X81.636 Y150.383 E.5675
G1 X82.194 Y150.358 E.01752
G1 X94.968 Y137.584 E.56642
G1 X95.502 Y137.584 E.01674
G1 X82.749 Y150.337 E.56549
G1 X83.296 Y150.323 E.01715
G1 X96.036 Y137.583 E.56491
G1 X96.57 Y137.582 E.01674
G1 X83.843 Y150.309 E.56433
G1 X84.39 Y150.296 E.01715
G1 X97.103 Y137.582 E.56375
G1 X97.637 Y137.581 E.01674
G1 X84.937 Y150.282 E.56317
G1 X85.484 Y150.268 E.01715
G1 X98.171 Y137.581 E.56258
G1 X98.705 Y137.58 E.01674
G1 X86.031 Y150.255 E.562
G1 X86.578 Y150.241 E.01715
G1 X99.239 Y137.58 E.56142
G1 X99.773 Y137.579 E.01674
G1 X87.125 Y150.227 E.56084
G1 X87.671 Y150.214 E.01715
G1 X100.306 Y137.579 E.56025
G1 X100.84 Y137.578 E.01674
G1 X88.218 Y150.2 E.55967
G1 X88.765 Y150.186 E.01715
G1 X101.374 Y137.578 E.55909
G1 X101.908 Y137.577 E.01674
G1 X89.312 Y150.172 E.55851
G1 X89.859 Y150.159 E.01715
G1 X102.442 Y137.576 E.55792
G1 X102.975 Y137.576 E.01674
G1 X90.406 Y150.145 E.55734
G1 X90.953 Y150.131 E.01715
M73 P1 R1091
G1 X103.509 Y137.575 E.55676
G1 X104.043 Y137.575 E.01674
G1 X91.5 Y150.118 E.55618
G1 X92.047 Y150.104 E.01715
G1 X104.577 Y137.574 E.55559
G1 X105.111 Y137.574 E.01674
G1 X92.594 Y150.09 E.55501
G1 X93.141 Y150.077 E.01715
G1 X105.645 Y137.573 E.55443
G1 X106.178 Y137.573 E.01674
G1 X93.688 Y150.063 E.55385
G1 X94.235 Y150.049 E.01715
G1 X106.712 Y137.572 E.55326
G1 X107.246 Y137.571 E.01674
G1 X94.782 Y150.036 E.55268
G1 X95.329 Y150.022 E.01715
G1 X107.78 Y137.571 E.5521
G1 X108.314 Y137.57 E.01674
G1 X95.876 Y150.008 E.55152
G1 X96.423 Y149.995 E.01715
G1 X108.848 Y137.57 E.55094
G1 X109.381 Y137.569 E.01674
G1 X96.966 Y149.985 E.55054
G1 X97.508 Y149.976 E.01702
G1 X109.915 Y137.569 E.55014
G1 X110.449 Y137.568 E.01674
G1 X98.051 Y149.966 E.54974
G1 X98.594 Y149.956 E.01702
G1 X110.983 Y137.568 E.54934
G1 X111.517 Y137.567 E.01674
G1 X99.137 Y149.947 E.54894
G1 X99.68 Y149.937 E.01702
G1 X112.05 Y137.567 E.54854
G1 X112.584 Y137.566 E.01674
G1 X100.223 Y149.928 E.54814
G1 X100.765 Y149.918 E.01702
G1 X113.118 Y137.565 E.54774
G1 X113.652 Y137.565 E.01674
G1 X101.308 Y149.909 E.54734
G1 X101.851 Y149.899 E.01702
G1 X114.186 Y137.564 E.54694
G1 X114.72 Y137.564 E.01674
G1 X102.394 Y149.889 E.54654
G1 X102.937 Y149.88 E.01702
G1 X115.253 Y137.563 E.54614
G1 X115.787 Y137.563 E.01674
G1 X103.48 Y149.87 E.54574
G1 X104.022 Y149.861 E.01702
G1 X116.321 Y137.562 E.54534
G1 X116.855 Y137.562 E.01674
G1 X104.565 Y149.851 E.54494
G1 X105.108 Y149.842 E.01702
G1 X117.389 Y137.561 E.54454
G1 X117.922 Y137.561 E.01674
G1 X105.651 Y149.832 E.54414
G1 X106.194 Y149.822 E.01702
G1 X118.456 Y137.56 E.54374
G1 X118.99 Y137.559 E.01674
G1 X106.737 Y149.813 E.54334
G1 X107.279 Y149.803 E.01702
G1 X119.524 Y137.559 E.54294
G1 X120.058 Y137.558 E.01674
G1 X107.822 Y149.794 E.54254
G1 X108.365 Y149.784 E.01702
G1 X120.592 Y137.558 E.54214
G1 X121.125 Y137.557 E.01674
G1 X108.905 Y149.778 E.54188
G1 X109.444 Y149.772 E.01689
G1 X121.659 Y137.557 E.54166
G1 X122.193 Y137.556 E.01674
G1 X109.982 Y149.767 E.54144
G1 X110.521 Y149.761 E.01689
G1 X122.727 Y137.556 E.54123
G1 X123.261 Y137.555 E.01674
G1 X111.06 Y149.756 E.54101
G1 X111.599 Y149.75 E.01689
G1 X123.794 Y137.554 E.54079
G1 X124.328 Y137.554 E.01674
G1 X112.137 Y149.745 E.54057
G1 X112.676 Y149.74 E.01689
G1 X124.862 Y137.553 E.54035
G1 X125.396 Y137.553 E.01674
G1 X113.215 Y149.734 E.54014
G1 X113.753 Y149.729 E.01689
G1 X125.93 Y137.552 E.53992
G1 X126.464 Y137.552 E.01674
G1 X114.292 Y149.723 E.5397
G1 X114.831 Y149.718 E.01689
G1 X126.997 Y137.551 E.53948
G1 X127.531 Y137.551 E.01674
G1 X115.37 Y149.712 E.53927
G1 X115.908 Y149.707 E.01689
G1 X128.065 Y137.55 E.53905
G1 X128.599 Y137.55 E.01674
G1 X116.447 Y149.701 E.53883
G1 X116.986 Y149.696 E.01689
G1 X129.133 Y137.549 E.53861
G1 X129.667 Y137.548 E.01674
G1 X117.525 Y149.69 E.5384
G1 X118.063 Y149.685 E.01689
G1 X130.2 Y137.548 E.53818
G1 X130.734 Y137.547 E.01674
G1 X118.602 Y149.68 E.53796
G1 X119.141 Y149.674 E.01689
G1 X131.268 Y137.547 E.53774
G1 X131.802 Y137.546 E.01674
G1 X119.679 Y149.669 E.53753
G1 X120.218 Y149.663 E.01689
G1 X132.336 Y137.546 E.53731
G1 X132.869 Y137.545 E.01674
G1 X120.757 Y149.658 E.53709
G1 X121.296 Y149.652 E.01689
G1 X133.403 Y137.545 E.53687
G1 X133.937 Y137.544 E.01674
G1 X121.834 Y149.647 E.53666
G3 X122.371 Y149.644 I.554 J46.98 E.01682
G1 X134.471 Y137.544 E.53654
G1 X135.005 Y137.543 E.01674
G1 X122.906 Y149.641 E.53646
G1 X123.442 Y149.639 E.01679
G1 X135.539 Y137.542 E.53637
G1 X136.072 Y137.542 E.01674
G1 X123.978 Y149.636 E.53629
G1 X124.513 Y149.634 E.01679
G1 X136.606 Y137.541 E.53621
G1 X137.14 Y137.541 E.01674
G1 X125.049 Y149.632 E.53613
G1 X125.585 Y149.629 E.01679
G1 X137.674 Y137.54 E.53605
G1 X138.208 Y137.54 E.01674
G1 X126.12 Y149.627 E.53597
G1 X126.656 Y149.625 E.01679
G1 X138.741 Y137.539 E.53589
G1 X139.275 Y137.539 E.01674
G1 X127.192 Y149.622 E.53581
G1 X127.727 Y149.62 E.01679
G1 X139.809 Y137.538 E.53573
G1 X140.343 Y137.537 E.01674
G1 X128.263 Y149.617 E.53565
